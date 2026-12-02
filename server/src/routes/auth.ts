import type { FastifyInstance, FastifyRequest } from 'fastify';
import { randomBytes } from 'node:crypto';
import type { Config } from '../config.ts';
import type { Db } from '../db/pool.ts';
import { badRequest, conflict, HttpError, unauthenticated } from '../errors.ts';
import { newId } from '../paths.ts';
import type { Store } from '../store.ts';
import {
  hashPassword,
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

  app.post('/v1/auth/signup', async (req, reply) => {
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

  app.post('/v1/auth/login', async (req) => {
    const email = str(req.body, 'email');
    const password = str(req.body, 'password');
    const row = await findByEmail(email);
    if (!row) throw invalidCredentials();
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

  app.post('/v1/auth/password', async (req) => {
    const row = await findByUid(requireAuth(req).uid);
    if (!row) throw unauthenticated();
    await checkUserPassword(row, str(req.body, 'currentPassword'));
    await setPassword(row.uid, checkPassword(str(req.body, 'newPassword')));
    // Sign out other devices; this one gets a fresh session.
    await revokeAllRefreshTokens(db, row.uid);
    return session(row);
  });

  app.post('/v1/auth/email', async (req) => {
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

  // There is no mail server yet: the reset token is written to the server log.
  app.post('/v1/auth/password-reset', async (req) => {
    const row = await findByEmail(str(req.body, 'email'));
    if (row) {
      const token = randomBytes(32).toString('base64url');
      await db.query(
        `INSERT INTO password_reset_tokens(token_hash, uid, expires_at)
         VALUES ($1, $2, now() + interval '1 hour')`,
        [sha256(token), row.uid],
      );
      req.log.warn(
        { email: row.email, token },
        'password reset requested (no mail server configured)',
      );
    }
    // Same answer either way so the endpoint can't be used to probe emails.
    return { ok: true };
  });

  app.post('/v1/auth/password-reset/confirm', async (req) => {
    const password = checkPassword(str(req.body, 'newPassword'));
    const { rows } = await db.query<{ uid: string }>(
      `UPDATE password_reset_tokens SET used_at = now()
       WHERE token_hash = $1 AND used_at IS NULL AND expires_at > now() RETURNING uid`,
      [sha256(str(req.body, 'token'))],
    );
    if (!rows[0]) throw badRequest('The reset link is invalid or has expired.');
    await setPassword(rows[0].uid, password);
    await revokeAllRefreshTokens(db, rows[0].uid);
    return { ok: true };
  });

  app.delete('/v1/auth/me', async (req) => {
    const { uid } = requireAuth(req);
    // Remove the profile documents, then the account (refresh tokens cascade).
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
    await store.adminDelete(`User/${uid}`);
    await db.query('DELETE FROM auth_users WHERE uid = $1', [uid]);
    return { ok: true };
  });
}
