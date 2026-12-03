/**
 * Starts a local Postgres 17 (official binaries shipped via npm) on port 5433,
 * storing data in server/data/pg. Keeps running until Ctrl+C.
 * Alternative: `docker compose up -d` with docker-compose.yml.
 *
 * The database is always UTF-8. On Windows initdb used to pick the system
 * code page (WIN1252), which can't store emoji or symbols like "→": an
 * existing database like that is converted on start (the old one is kept
 * as melodio_win1252 until you drop it).
 */
import EmbeddedPostgres from 'embedded-postgres';
import { existsSync } from 'node:fs';
import pg from 'pg';
import { migrate } from '../db/pool.ts';

const dataDir = './data/pg';
const url = (db: string) => `postgres://melodio:melodio@localhost:5433/${db}`;
const firstRun = !existsSync(`${dataDir}/PG_VERSION`);

const server = new EmbeddedPostgres({
  databaseDir: dataDir,
  user: 'melodio',
  password: 'melodio',
  port: 5433,
  persistent: true,
  initdbFlags: ['--encoding=UTF8', '--locale=C'],
});

if (firstRun) await server.initialise();
await server.start();

const CREATE_UTF8 = `ENCODING 'UTF8' LC_COLLATE 'C' LC_CTYPE 'C' TEMPLATE template0`;
const admin = new pg.Client(url('postgres'));
await admin.connect();
const { rows } = await admin.query(
  `SELECT datname, pg_encoding_to_char(encoding) AS enc FROM pg_database WHERE datname = 'melodio'`,
);
if (rows.length === 0) {
  await admin.query(`CREATE DATABASE melodio ${CREATE_UTF8}`);
} else if (rows[0].enc !== 'UTF8') {
  console.log(`Converting database melodio from ${rows[0].enc} to UTF8...`);
  await admin.query(`DROP DATABASE IF EXISTS melodio_utf8`);
  await admin.query(`CREATE DATABASE melodio_utf8 ${CREATE_UTF8}`);
  await copyDatabase(url('melodio'), url('melodio_utf8'));
  await admin.query(`DROP DATABASE IF EXISTS melodio_win1252`);
  await admin.query(`ALTER DATABASE melodio RENAME TO melodio_win1252`);
  await admin.query(`ALTER DATABASE melodio_utf8 RENAME TO melodio`);
  console.log('Done. The old copy is melodio_win1252 (DROP DATABASE melodio_win1252 to remove it).');
}
await admin.end();

console.log(`Postgres ready at ${url('melodio')}`);
console.log('Press Ctrl+C to stop.');

const stop = async () => {
  await server.stop();
  process.exit(0);
};
process.on('SIGINT', stop);
process.on('SIGTERM', stop);

/** Creates the tables in `to` and copies every row of `from` (text is re-encoded by pg). */
async function copyDatabase(from: string, to: string) {
  const src = new pg.Pool({ connectionString: from });
  const dst = new pg.Pool({ connectionString: to });
  await migrate(dst);
  const tables = (
    await src.query<{ t: string }>(
      `SELECT table_name AS t FROM information_schema.tables
       WHERE table_schema = 'public' AND table_type = 'BASE TABLE'`,
    )
  ).rows.map((r) => r.t);
  const dstTables = new Set(
    (await dst.query<{ t: string }>(`SELECT table_name AS t FROM information_schema.tables WHERE table_schema = 'public'`))
      .rows.map((r) => r.t),
  );
  const migrationsTable = (await dst.query(`SELECT to_regclass('schema_migrations') AS r`)).rows[0].r;

  const c = await dst.connect();
  try {
    await c.query('BEGIN');
    await c.query(`SET session_replication_role = replica`); // skip FK checks while copying
    for (const t of tables) {
      if (!dstTables.has(t) || t === migrationsTable) continue;
      const cols = (
        await c.query<{ c: string; type: string }>(
          `SELECT column_name AS c, data_type AS type FROM information_schema.columns
           WHERE table_schema = 'public' AND table_name = $1 ORDER BY ordinal_position`,
          [t],
        )
      ).rows;
      const q = (s: string) => `"${s.replace(/"/g, '""')}"`;
      const { rows: data } = await src.query(`SELECT ${cols.map((x) => q(x.c)).join(', ')} FROM ${q(t)}`);
      await c.query(`DELETE FROM ${q(t)}`);
      for (const row of data) {
        const values = cols.map((x) =>
          x.type === 'jsonb' || x.type === 'json' ? (row[x.c] == null ? null : JSON.stringify(row[x.c])) : row[x.c],
        );
        await c.query(
          `INSERT INTO ${q(t)} (${cols.map((x) => q(x.c)).join(', ')})
           VALUES (${cols.map((_, i) => `$${i + 1}`).join(', ')})`,
          values,
        );
      }
      console.log(`  ${t}: ${data.length} rows`);
    }
    // Serial columns continue after the copied ids.
    const seqs = await c.query<{ t: string; c: string }>(
      `SELECT table_name AS t, column_name AS c FROM information_schema.columns
       WHERE table_schema = 'public' AND column_default LIKE 'nextval(%'`,
    );
    for (const s of seqs.rows) {
      await c.query(
        `SELECT setval(pg_get_serial_sequence($1, $2), COALESCE((SELECT max("${s.c}") FROM "${s.t}"), 0) + 1, false)`,
        [s.t, s.c],
      );
    }
    await c.query('COMMIT');
  } catch (e) {
    await c.query('ROLLBACK');
    throw e;
  } finally {
    c.release();
    await src.end();
    await dst.end();
  }
}
