/**
 * Starts a local Postgres 17 (official binaries shipped via npm) on port 5433,
 * storing data in server/data/pg. Keeps running until Ctrl+C.
 * Alternative: `docker compose up -d` with docker-compose.yml.
 */
import EmbeddedPostgres from 'embedded-postgres';
import { existsSync } from 'node:fs';
import pg from 'pg';

const dataDir = './data/pg';
const firstRun = !existsSync(`${dataDir}/PG_VERSION`);

const server = new EmbeddedPostgres({
  databaseDir: dataDir,
  user: 'melodio',
  password: 'melodio',
  port: 5433,
  persistent: true,
});

if (firstRun) await server.initialise();
await server.start();

if (firstRun) {
  const client = new pg.Client('postgres://melodio:melodio@localhost:5433/postgres');
  await client.connect();
  await client.query('CREATE DATABASE melodio');
  await client.end();
}

console.log('Postgres ready at postgres://melodio:melodio@localhost:5433/melodio');
console.log('Press Ctrl+C to stop.');

const stop = async () => {
  await server.stop();
  process.exit(0);
};
process.on('SIGINT', stop);
process.on('SIGTERM', stop);
