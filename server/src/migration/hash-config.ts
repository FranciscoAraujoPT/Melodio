import type { FirebaseHashConfig } from '../auth/firebase-scrypt.ts';

/**
 * Reads the "Password hash parameters" from the Firebase console, either as
 * JSON or as the block the console shows (hash_config { base64_signer_key: ... }).
 */
export function parseHashConfig(text: string): FirebaseHashConfig {
  const pick = (...keys: string[]) => {
    for (const key of keys) {
      const m = text.match(new RegExp(`"?${key}"?\\s*[:=]\\s*"?([^",\\s}]+)"?`));
      if (m) return m[1];
    }
    throw new Error(`Hash config is missing "${keys[0]}".`);
  };
  return {
    signerKey: pick('base64_signer_key', 'signerKey'),
    saltSeparator: pick('base64_salt_separator', 'saltSeparator'),
    rounds: Number(pick('rounds')),
    memCost: Number(pick('mem_cost', 'memCost')),
  };
}
