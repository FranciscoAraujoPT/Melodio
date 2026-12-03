import EmbeddedPostgres from 'embedded-postgres';
import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import pg from 'pg';
import { buildApp } from '../src/app.ts';
import type { AddressInfo } from 'node:net';
import { loadConfig, type Config } from '../src/config.ts';
import { createPool, migrate, type Db } from '../src/db/pool.ts';

export interface TestEnv {
  app: Awaited<ReturnType<typeof buildApp>>['app'];
  db: Db;
  /** http://127.0.0.1:<port> of the listening API. */
  baseUrl: string;
  stop: () => Promise<void>;
}

/** Starts a throwaway Postgres + the API on a random local port. */
export async function startTestEnv(port = 5499, overrides: Partial<Config> = {}): Promise<TestEnv> {
  const dir = mkdtempSync(join(tmpdir(), 'melodio-pg-'));
  const filesDir = mkdtempSync(join(tmpdir(), 'melodio-files-'));
  const pgServer = new EmbeddedPostgres({
    databaseDir: dir,
    user: 'test',
    password: 'test',
    port,
    persistent: false,
  });
  await pgServer.initialise();
  await pgServer.start();
  const admin = new pg.Client(`postgres://test:test@localhost:${port}/postgres`);
  await admin.connect();
  // UTF-8 whatever the OS code page (Windows defaults to WIN1252).
  await admin.query(
    `CREATE DATABASE melodio_test ENCODING 'UTF8' LC_COLLATE 'C' LC_CTYPE 'C' TEMPLATE template0`,
  );
  await admin.end();

  const config = loadConfig({
    jwtSecret: 'test-secret-test-secret-test-secret',
    databaseUrl: `postgres://test:test@localhost:${port}/melodio_test`,
    filesDir: join(filesDir, 'files'),
    corsOrigins: ['http://localhost:3000'],
    // Tests sign up many users from one IP; security.test.ts checks the real limit.
    authRateLimit: 1000,
    ...overrides,
  });
  const db = createPool(config.databaseUrl);
  await migrate(db);
  const { app } = await buildApp({ db, config, logger: false });
  await app.listen({ port: 0, host: '127.0.0.1' });
  const address = app.server.address() as AddressInfo;

  return {
    app,
    db,
    baseUrl: `http://127.0.0.1:${address.port}`,
    stop: async () => {
      await app.close();
      await db.end();
      await pgServer.stop();
      rmSync(dir, { recursive: true, force: true });
      rmSync(filesDir, { recursive: true, force: true });
    },
  };
}

export interface Session {
  uid: string;
  token: string;
  refreshToken: string;
}

export async function signup(env: TestEnv, email: string, password = 'secret123'): Promise<Session> {
  const res = await env.app.inject({
    method: 'POST',
    url: '/v1/auth/signup',
    payload: { email, password },
  });
  if (res.statusCode !== 201) throw new Error(`signup failed: ${res.body}`);
  const body = res.json();
  return { uid: body.user.uid, token: body.accessToken, refreshToken: body.refreshToken };
}

/** Small request helper: call(env, session, 'PUT', '/v1/docs/User/x', {data: ...}). */
export async function call(
  env: TestEnv,
  session: Session | null,
  method: 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE',
  url: string,
  payload?: unknown,
) {
  const res = await env.app.inject({
    method,
    url,
    payload: payload as Record<string, unknown> | undefined,
    headers: session ? { authorization: `Bearer ${session.token}` } : {},
  });
  return { status: res.statusCode, body: res.body ? res.json() : null };
}

export const ref = (path: string) => ({ $ref: path });
export const ts = (iso: string) => ({ $ts: iso });
