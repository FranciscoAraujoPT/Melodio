import type { FastifyInstance, FastifyRequest } from 'fastify';
import { randomBytes } from 'node:crypto';
import { rm } from 'node:fs/promises';
import { join, resolve } from 'node:path';
import { createMailer } from '../mail.ts';
import type { Config } from '../config.ts';
import type { Db } from '../db/pool.ts';
import { badRequest, conflict, HttpError, unauthenticated } from '../errors.ts';
import { newId } from '../paths.ts';
import type { Store } from '../store.ts';
import {
  hashPassword,
  verifyScrypt,
  verifyPassword,
  type PasswordAlgo,
  type PasswordVerifiers,
} from '../auth/passwords.ts';
import {
  consumeRefreshToken,
  issueRefreshToken,
  revokeAllRefreshTokens,
  sha256,
  signAccessToken,
  type AuthUser,
} from '../auth/tokens.ts';

interface AuthRow {
  uid: string;
  email: string;
  password_hash: string | null;
  password_algo: PasswordAlgo;
  email_verified: boolean;
  disabled: boolean;
}

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

function str(body: unknown, key: string): string {
  const v = (body as Record<string, unknown> | null)?.[key];
  if (typeof v !== 'string' || !v) throw badRequest(`"${key}" is required.`);
  return v;
}

function checkEmail(email: string) {
  if (!EMAIL_RE.test(email)) throw badRequest('The email address is badly formatted.');
  return email.trim().toLowerCase();
}

function checkPassword(password: string) {
  // Same minimum as Firebase Auth.
  if (password.length < 6) throw badRequest('Password should be at least 6 characters.');
  return password;
}

export function requireAuth(req: FastifyRequest): AuthUser {
  if (!req.auth) throw unauthenticated();
  return req.auth;
}

const invalidCredentials = () =>
  new HttpError(400, 'invalid-credential', 'The email or password is incorrect.');

export function registerAuthRoutes(
  app: FastifyInstance,
  deps: { db: Db; config: Config; store: Store; verifiers: PasswordVerifiers },
) {
  const { db, config, store, verifiers } = deps;
  const mailer = createMailer(config, app.log);

  // Brute-force protection: few attempts per minute per IP (and per email for login).
  const limited = (perEmail = false) => ({
    config: {
      rateLimit: {
        max: config.authRateLimit,
        timeWindow: '1 minute',
        keyGenerator: (req: FastifyRequest) => {
          const email = (req.body as Record<string, unknown> | null)?.email;
          return perEmail && typeof email === 'string'
            ? `${req.ip}:${email.trim().toLowerCase()}`
            : req.ip;
        },
      },
    },
  });

  // Used when the email doesn't exist, so the answer takes as long as a real check.
  let dummyHash: Promise<string> | null = null;
  const burnTime = async (password: string) => {
    dummyHash ??= hashPassword(randomBytes(16).toString('hex'));
    await verifyScrypt(password, await dummyHash);
  };

  const session = async (row: Pick<AuthRow, 'uid' | 'email' | 'email_verified'>) => ({
    user: { uid: row.uid, email: row.email, emailVerified: row.email_verified },
    accessToken: signAccessToken(config, { uid: row.uid, email: row.email }),
    refreshToken: await issueRefreshToken(db, config, row.uid),
    expiresIn: config.accessTokenTtlSeconds,
  });

  const findByEmail = async (email: string) =>
    (await db.query<AuthRow>('SELECT * FROM auth_users WHERE lower(email) = lower($1)', [email]))
      .rows[0];
  const findByUid = async (uid: string) =>
    (await db.query<AuthRow>('SELECT * FROM auth_users WHERE uid = $1', [uid])).rows[0];

  const setPassword = async (uid: string, password: string) =>
    db.query(
      `UPDATE auth_users SET password_hash = $2, password_algo = 'scrypt' WHERE uid = $1`,
      [uid, await hashPassword(password)],
    );

  /** Checks a password; upgrades imported Firebase hashes to scrypt on success. */
  const checkUserPassword = async (row: AuthRow, password: string) => {
    if (row.disabled) throw new HttpError(403, 'user-disabled', 'This account has been disabled.');
    if (!(await verifyPassword(password, row.password_hash, row.password_algo, verifiers))) {
      throw invalidCredentials();
    }
    if (row.password_algo !== 'scrypt') await setPassword(row.uid, password);
  };

  app.post('/v1/auth/signup', limited(), async (req, reply) => {
    const email = checkEmail(str(req.body, 'email'));
    const password = checkPassword(str(req.body, 'password'));
    if (await findByEmail(email)) {
      throw conflict('The email address is already in use by another account.');
    }
    const uid = newId() + newId().slice(0, 8); // 28 chars, like Firebase uids
    const { rows } = await db.query<AuthRow>(
      `INSERT INTO auth_users(uid, email, password_hash, password_algo, last_login_at)
       VALUES ($1, $2, $3, 'scrypt', now()) RETURNING *`,
      [uid, email, await hashPassword(password)],
    );
    reply.code(201);
    return session(rows[0]);
  });

  app.post('/v1/auth/login', limited(true), async (req) => {
    const email = str(req.body, 'email');
    const password = str(req.body, 'password');
    const row = await findByEmail(email);
    if (!row) {
      await burnTime(password);
      throw invalidCredentials();
    }
    await checkUserPassword(row, password);
    await db.query('UPDATE auth_users SET last_login_at = now() WHERE uid = $1', [row.uid]);
    return session(row);
  });

  app.post('/v1/auth/refresh', async (req) => {
    const uid = await consumeRefreshToken(db, str(req.body, 'refreshToken'));
    const row = uid ? await findByUid(uid) : undefined;
    if (!row || row.disabled) throw unauthenticated('Session expired. Please sign in again.');
    return session(row);
  });

  app.post('/v1/auth/logout', async (req) => {
    const token = (req.body as Record<string, unknown> | null)?.refreshToken;
    if (typeof token === 'string') await consumeRefreshToken(db, token);
    return { ok: true };
  });

  app.get('/v1/auth/me', async (req) => {
    const row = await findByUid(requireAuth(req).uid);
    if (!row) throw unauthenticated();
    return { uid: row.uid, email: row.email, emailVerified: row.email_verified };
  });

  app.post('/v1/auth/password', limited(), async (req) => {
    const row = await findByUid(requireAuth(req).uid);
    if (!row) throw unauthenticated();
    await checkUserPassword(row, str(req.body, 'currentPassword'));
    await setPassword(row.uid, checkPassword(str(req.body, 'newPassword')));
    // Sign out other devices; this one gets a fresh session.
    await revokeAllRefreshTokens(db, row.uid);
    return session(row);
  });

  app.post('/v1/auth/email', limited(), async (req) => {
    const row = await findByUid(requireAuth(req).uid);
    if (!row) throw unauthenticated();
    await checkUserPassword(row, str(req.body, 'password'));
    const email = checkEmail(str(req.body, 'newEmail'));
    const existing = await findByEmail(email);
    if (existing && existing.uid !== row.uid) {
      throw conflict('The email address is already in use by another account.');
    }
    await db.query('UPDATE auth_users SET email = $2, email_verified = false WHERE uid = $1', [
      row.uid,
      email,
    ]);
    return session({ ...row, email, email_verified: false });
  });

  /** Emails a reset link (or logs it when SMTP is not configured). */
  app.post('/v1/auth/password-reset', limited(), async (req) => {
    const row = await findByEmail(str(req.body, 'email'));
    if (row && !row.disabled) {
      const token = randomBytes(32).toString('base64url');
      await db.query(
        `INSERT INTO password_reset_tokens(token_hash, uid, expires_at)
         VALUES ($1, $2, now() + interval '1 hour')`,
        [sha256(token), row.uid],
      );
      const base = config.publicUrl || `${req.protocol}://${req.host}`;
      const link = `${base}/reset-password?token=${token}`;
      await mailer.send(
        row.email,
        'Melodio: definir nova password',
        'Recebemos um pedido para alterar a password da tua conta Melodio.\n\n' +
          `Abre este link para escolheres uma nova password (válido durante 1 hora):\n${link}\n\n` +
          'Se não foste tu, ignora este email.',
      );
    }
    // Same answer either way so the endpoint can't be used to probe emails.
    return { ok: true };
  });

  const resetWithToken = async (token: string, newPassword: string) => {
    const password = checkPassword(newPassword);
    const { rows } = await db.query<{ uid: string }>(
      `UPDATE password_reset_tokens SET used_at = now()
       WHERE token_hash = $1 AND used_at IS NULL AND expires_at > now() RETURNING uid`,
      [sha256(token)],
    );
    if (!rows[0]) throw badRequest('The reset link is invalid or has expired.');
    await setPassword(rows[0].uid, password);
    await revokeAllRefreshTokens(db, rows[0].uid);
  };

  app.post('/v1/auth/password-reset/confirm', limited(), async (req) => {
    await resetWithToken(str(req.body, 'token'), str(req.body, 'newPassword'));
    return { ok: true };
  });

  // Small page opened from the reset email (plain HTML form, no scripts).
  const page = (body: string) =>
    '<!doctype html><html lang="pt"><head><meta charset="utf-8">' +
    '<meta name="viewport" content="width=device-width,initial-scale=1"><title>Melodio</title>' +
    '<style>body{font-family:system-ui,sans-serif;max-width:420px;margin:48px auto;padding:0 16px;color:#4a3045}' +
    'input,button{width:100%;padding:12px;margin:8px 0;border-radius:8px;border:1px solid #8ec6bf;font-size:16px;box-sizing:border-box}' +
    `button{background:#f57f4f;color:#fff;border:0}</style></head><body>${body}</body></html>`;
  const escapeHtml = (v: string) => v.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
  const pageCsp = "default-src 'none'; style-src 'unsafe-inline'; form-action 'self'";

  app.register(async (scope) => {
    scope.addContentTypeParser(
      'application/x-www-form-urlencoded',
      { parseAs: 'string' },
      (_req, body, done) => done(null, Object.fromEntries(new URLSearchParams(body as string))),
    );
    scope.get('/reset-password', async (req, reply) => {
      const token = String((req.query as Record<string, unknown>).token ?? '');
      reply.type('text/html').header('Content-Security-Policy', pageCsp);
      return page(
        '<h2>Nova password</h2><form method="post" action="/reset-password">' +
          `<input type="hidden" name="token" value="${escapeHtml(token)}">` +
          '<input type="password" name="password" placeholder="Nova password (mínimo 6 caracteres)" minlength="6" required>' +
          '<input type="password" name="confirm" placeholder="Repete a password" minlength="6" required>' +
          '<button type="submit">Guardar</button></form>',
      );
    });
    scope.post('/reset-password', limited(), async (req, reply) => {
      const b = (req.body ?? {}) as Record<string, string>;
      reply.type('text/html').header('Content-Security-Policy', pageCsp);
      if (b.password !== b.confirm) {
        reply.code(400);
        return page('<p>As passwords não são iguais. Volta atrás e tenta de novo.</p>');
      }
      try {
        await resetWithToken(b.token ?? '', b.password ?? '');
        return page('<h2>Password alterada</h2><p>Já podes entrar na app Melodio com a nova password.</p>');
      } catch (e) {
        reply.code(400);
        const expired = (e as Error).message.startsWith('The reset link');
        return page(
          `<p>${expired ? 'O link é inválido ou expirou. Pede um novo na app.' : 'A password tem de ter pelo menos 6 caracteres.'}</p>`,
        );
      }
    });
  });

  /** Deletes the account and everything that belongs to it (GDPR). */
  app.delete('/v1/auth/me', async (req) => {
    const { uid } = requireAuth(req);
    const me = `User/${uid}`;
    const ids = async (sql: string) =>
      (await db.query<{ id: string }>(sql, [me])).rows.map((r) => r.id);

    for (const id of await ids('SELECT id FROM posts WHERE "user" = $1')) {
      await store.adminDelete(`Post/${id}`);
    }
    for (const id of await ids('SELECT id FROM advertisements WHERE "user" = $1')) {
      await store.adminDelete(`Advertisement/${id}`);
    }
    for (const id of await ids('SELECT id FROM chat_messages WHERE "user" = $1')) {
      await store.adminDelete(`chat_messages/${id}`);
    }
    // Leave every conversation; one nobody is left in is removed.
    for (const id of await ids('SELECT id FROM chats WHERE $1 = ANY(users)')) {
      const chat = await store.adminWrite(
        `chats/${id}`,
        {
          users: { $op: 'arrayRemove', elements: [{ $ref: me }] },
          activeUsers: { $op: 'arrayRemove', elements: [{ $ref: me }] },
        },
        'update',
      );
      if (!Array.isArray(chat.data.users) || chat.data.users.length === 0) {
        await store.adminDelete(`chats/${id}`);
      }
    }
    for (const [sub, table] of [
      ['Artist', 'artists'],
      ['Buyer', 'buyers'],
    ]) {
      const { rows } = await db.query<{ id: string }>(
        `SELECT id FROM ${table} WHERE parent_id = $1`,
        [uid],
      );
      for (const r of rows) await store.adminDelete(`User/${uid}/${sub}/${r.id}`);
    }
    await store.adminDelete(me);

    // Uploaded files (database rows and bytes on disk).
    const root = resolve(config.filesDir);
    const files = await db.query<{ path: string }>(
      'DELETE FROM files WHERE owner_uid = $1 RETURNING path',
      [uid],
    );
    for (const f of files.rows) await rm(join(root, ...f.path.split('/')), { force: true });

    await db.query('DELETE FROM auth_users WHERE uid = $1', [uid]);
    return { ok: true };
  });
}
