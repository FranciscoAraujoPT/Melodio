import jwt from 'jsonwebtoken';
import { createHash, randomBytes } from 'node:crypto';
import type { Db } from '../db/pool.ts';
import type { Config } from '../config.ts';

export interface AuthUser {
  uid: string;
  email: string;
}

export function signAccessToken(config: Config, user: AuthUser): string {
  return jwt.sign({ email: user.email }, config.jwtSecret, {
    algorithm: 'HS256',
    subject: user.uid,
    expiresIn: config.accessTokenTtlSeconds,
  });
}

export function verifyAccessToken(config: Config, token: string): AuthUser | null {
  try {
    const payload = jwt.verify(token, config.jwtSecret, { algorithms: ['HS256'] });
    if (typeof payload === 'string' || !payload.sub) return null;
    return { uid: payload.sub, email: String(payload.email ?? '') };
  } catch {
    return null;
  }
}

export const sha256 = (s: string) => createHash('sha256').update(s).digest('hex');

export async function issueRefreshToken(db: Db, config: Config, uid: string): Promise<string> {
  const token = randomBytes(32).toString('base64url');
  await db.query(
    `INSERT INTO refresh_tokens(token_hash, uid, expires_at)
     VALUES ($1, $2, now() + make_interval(days => $3))`,
    [sha256(token), uid, config.refreshTokenTtlDays],
  );
  return token;
}

/** Revokes the given refresh token and returns its uid if it was valid. */
export async function consumeRefreshToken(db: Db, token: string): Promise<string | null> {
  const { rows } = await db.query<{ uid: string }>(
    `UPDATE refresh_tokens SET revoked_at = now()
     WHERE token_hash = $1 AND revoked_at IS NULL AND expires_at > now()
     RETURNING uid`,
    [sha256(token)],
  );
  return rows[0]?.uid ?? null;
}

export async function revokeAllRefreshTokens(db: Db, uid: string) {
  await db.query(
    'UPDATE refresh_tokens SET revoked_at = now() WHERE uid = $1 AND revoked_at IS NULL',
    [uid],
  );
}
