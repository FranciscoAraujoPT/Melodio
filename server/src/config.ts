import { readFileSync, existsSync } from 'node:fs';

/** Minimal .env loader so we don't need an extra dependency. */
function loadDotEnv(path = '.env') {
  if (!existsSync(path)) return;
  for (const line of readFileSync(path, 'utf8').split(/\r?\n/)) {
    const m = line.match(/^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)\s*$/);
    if (!m || line.trimStart().startsWith('#')) continue;
    const [, key, raw] = m;
    if (process.env[key] === undefined) {
      process.env[key] = raw.replace(/^(['"])(.*)\1$/, '$2');
    }
  }
}

loadDotEnv();

export interface Config {
  port: number;
  databaseUrl: string;
  jwtSecret: string;
  corsOrigins: string[];
  accessTokenTtlSeconds: number;
  refreshTokenTtlDays: number;
}

export function loadConfig(overrides: Partial<Config> = {}): Config {
  const config: Config = {
    port: Number(process.env.PORT ?? 8080),
    databaseUrl:
      process.env.DATABASE_URL ?? 'postgres://melodio:melodio@localhost:5433/melodio',
    jwtSecret: process.env.JWT_SECRET ?? '',
    corsOrigins: (process.env.CORS_ORIGINS ?? '')
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean),
    accessTokenTtlSeconds: 60 * 60,
    refreshTokenTtlDays: 30,
    ...overrides,
  };
  if (!config.jwtSecret || config.jwtSecret === 'change-me') {
    throw new Error('JWT_SECRET is not set. Copy .env.example to .env and set it.');
  }
  return config;
}
