import { loadConfig } from './config.ts';
import { createPool, migrate } from './db/pool.ts';
import { buildApp } from './app.ts';

const config = loadConfig();
const db = createPool(config.databaseUrl);
const { rows } = await db.query(`SELECT pg_encoding_to_char(encoding) AS enc FROM pg_database WHERE datname = current_database()`);
if (rows[0]?.enc !== 'UTF8') {
  console.warn(
    `WARNING: the database encoding is ${rows[0]?.enc}, not UTF8: emoji and many symbols can't be saved. ` +
      'Recreate it with ENCODING UTF8 (npm run db converts the local one).',
  );
}
const applied = await migrate(db);
if (applied.length) console.log(`Applied migrations: ${applied.join(', ')}`);

const { app } = await buildApp({ db, config });
await app.listen({ port: config.port, host: '0.0.0.0' });

const shutdown = async () => {
  await app.close();
  await db.end();
  process.exit(0);
};
process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
