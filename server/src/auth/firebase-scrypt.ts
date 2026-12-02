/**
 * Verifies password hashes exported from Firebase Auth ("modified scrypt").
 *
 * Firebase derives a key with scrypt(password, salt + saltSeparator,
 * N = 2^memCost, r = rounds, p = 1, 32 bytes) and stores
 * AES-256-CTR(key, iv = 0) applied to the project's signer key.
 *
 * Imported users keep a self-contained hash string
 *   fbscrypt$<rounds>$<memCost>$<saltSeparatorB64>$<signerKeyB64>$<saltB64>$<hashB64>
 * and are re-hashed with the server's own scrypt on their first login.
 */
import { createCipheriv, scrypt as scryptCb, timingSafeEqual } from 'node:crypto';

export interface FirebaseHashConfig {
  /** base64_signer_key from the Firebase console. */
  signerKey: string;
  /** base64_salt_separator. */
  saltSeparator: string;
  rounds: number;
  memCost: number;
}

const scrypt = (password: Buffer, salt: Buffer, N: number, r: number) =>
  new Promise<Buffer>((resolve, reject) =>
    scryptCb(password, salt, 32, { N, r, p: 1, maxmem: 256 * N * r + 1024 * 1024 }, (err, key) =>
      err ? reject(err) : resolve(key),
    ),
  );

export async function firebaseScryptHash(
  password: string,
  saltB64: string,
  config: FirebaseHashConfig,
): Promise<Buffer> {
  const salt = Buffer.concat([
    Buffer.from(saltB64, 'base64'),
    Buffer.from(config.saltSeparator, 'base64'),
  ]);
  const key = await scrypt(Buffer.from(password, 'utf8'), salt, 2 ** config.memCost, config.rounds);
  const cipher = createCipheriv('aes-256-ctr', key, Buffer.alloc(16, 0));
  return Buffer.concat([cipher.update(Buffer.from(config.signerKey, 'base64')), cipher.final()]);
}

export function encodeFirebaseHash(
  config: FirebaseHashConfig,
  saltB64: string,
  hashB64: string,
): string {
  return [
    'fbscrypt',
    config.rounds,
    config.memCost,
    config.saltSeparator,
    config.signerKey,
    saltB64,
    hashB64,
  ].join('$');
}

export async function verifyFirebaseScrypt(password: string, stored: string): Promise<boolean> {
  const [tag, rounds, memCost, saltSeparator, signerKey, saltB64, hashB64] = stored.split('$');
  if (tag !== 'fbscrypt' || !hashB64) return false;
  const expected = Buffer.from(hashB64, 'base64');
  const actual = await firebaseScryptHash(password, saltB64, {
    rounds: Number(rounds),
    memCost: Number(memCost),
    saltSeparator,
    signerKey,
  });
  // Firebase stores the full cipher output; compare the same length.
  const a = actual.subarray(0, expected.length);
  return a.length === expected.length && timingSafeEqual(a, expected);
}
