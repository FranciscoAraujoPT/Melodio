import { randomBytes, scrypt as scryptCb, timingSafeEqual, type ScryptOptions } from 'node:crypto';

const scrypt = (password: string | Buffer, salt: Buffer, keylen: number, opts: ScryptOptions) =>
  new Promise<Buffer>((resolve, reject) =>
    scryptCb(password, salt, keylen, opts, (err, key) => (err ? reject(err) : resolve(key))),
  );

const N = 16384;
const R = 8;
const P = 1;
const KEYLEN = 64;

/** Returns 'scrypt$N$r$p$salt$hash' (base64). */
export async function hashPassword(password: string): Promise<string> {
  const salt = randomBytes(16);
  const key = await scrypt(password, salt, KEYLEN, { N, r: R, p: P });
  return ['scrypt', N, R, P, salt.toString('base64'), key.toString('base64')].join('$');
}

export async function verifyScrypt(password: string, stored: string): Promise<boolean> {
  const [algo, n, r, p, saltB64, hashB64] = stored.split('$');
  if (algo !== 'scrypt' || !hashB64) return false;
  const expected = Buffer.from(hashB64, 'base64');
  const key = await scrypt(password, Buffer.from(saltB64, 'base64'), expected.length, {
    N: Number(n),
    r: Number(r),
    p: Number(p),
  });
  return timingSafeEqual(key, expected);
}

export type PasswordAlgo = 'scrypt' | 'firebase-scrypt';

export interface PasswordVerifiers {
  /** Verifies hashes imported from Firebase Auth (added with the data migration). */
  firebaseScrypt?: (password: string, stored: string) => Promise<boolean>;
}

export async function verifyPassword(
  password: string,
  stored: string | null,
  algo: PasswordAlgo,
  verifiers: PasswordVerifiers = {},
): Promise<boolean> {
  if (!stored) return false;
  if (algo === 'scrypt') return verifyScrypt(password, stored);
  if (algo === 'firebase-scrypt' && verifiers.firebaseScrypt) {
    return verifiers.firebaseScrypt(password, stored);
  }
  return false;
}
