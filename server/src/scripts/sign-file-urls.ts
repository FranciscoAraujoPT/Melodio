/**
 * Adds (or refreshes) the signed `?t=` token on every file link stored in the
 * database. Run it once on data saved before links were signed, and again
 * after changing JWT_SECRET:  npm run sign-file-urls
 */
import { loadConfig } from '../config.ts';
import { createPool } from '../db/pool.ts';
import { fileToken } from '../routes/files.ts';

const config = loadConfig();
const db = createPool(config.databaseUrl);

// A file link: .../v1/files/<path>[?t=<token>]
const LINK = /(\/v1\/files\/)([^"?#\s\\]+)(\?t=[A-Za-z0-9_-]*)?/g;

function sign(text: string): string {
  return text.replace(LINK, (_m, prefix: string, encoded: string) => {
    let path: string;
    try {
      path = encoded.split('/').map(decodeURIComponent).join('/');
    } catch {
      return _m;
    }
    return `${prefix}${encoded}?t=${fileToken(config.jwtSecret, path)}`;
  });
}

const { rows: columns } = await db.query<{ table_name: string; column_name: string; data_type: string }>(
  `SELECT table_name, column_name, data_type FROM information_schema.columns
   WHERE table_schema = 'public' AND data_type IN ('text', 'jsonb')
     AND table_name NOT IN ('auth_users', 'refresh_tokens', 'password_reset_tokens', 'files', 'payments', 'schema_migrations')`,
);

let changed = 0;
for (const { table_name: table, column_name: column, data_type: type } of columns) {
  const t = `"${table}"`;
  const c = `"${column}"`;
  const { rows } = await db.query<{ ctid: string; v: string }>(
    `SELECT ctid::text AS ctid, ${c}::text AS v FROM ${t} WHERE ${c}::text LIKE '%/v1/files/%'`,
  );
  for (const row of rows) {
    const next = sign(row.v);
    if (next === row.v) continue;
    await db.query(`UPDATE ${t} SET ${c} = $1::${type} WHERE ctid = $2::tid`, [next, row.ctid]);
    changed++;
  }
}
console.log(`Signed file links in ${changed} value(s).`);
await db.end();
