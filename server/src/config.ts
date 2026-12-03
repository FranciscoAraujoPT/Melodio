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
  /** Base URL used in file links; when empty it is taken from the request host. */
  publicUrl: string;
  filesDir: string;
  maxUploadBytes: number;
  /** Total bytes one user may store. */
  maxUserStorageBytes: number;
  /** Auth endpoints: attempts per minute per IP (and per email for login). */
  authRateLimit: number;
  /** Sending email (password reset). Empty smtpUrl: the link is only logged. */
  mail: { smtpUrl: string; from: string };
  stripe: {
    liveSecretKey: string;
    testSecretKey: string;
    /** Which key the server uses for every Stripe call. Decided here, never by the app. */
    mode: 'test' | 'live';
    /** Signing secret of the Stripe webhook endpoint (whsec_...). */
    webhookSecret: string;
    apiBase: string;
  };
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
    publicUrl: (process.env.PUBLIC_URL ?? '').replace(/\/+$/, ''),
    filesDir: process.env.FILES_DIR ?? './data/files',
    maxUploadBytes: Number(process.env.MAX_UPLOAD_MB ?? 200) * 1024 * 1024,
    maxUserStorageBytes: Number(process.env.MAX_USER_STORAGE_MB ?? 1024) * 1024 * 1024,
    authRateLimit: Number(process.env.AUTH_RATE_LIMIT ?? 10),
    mail: {
      smtpUrl: process.env.SMTP_URL ?? '',
      from: process.env.MAIL_FROM ?? 'Melodio <no-reply@melodio.app>',
    },
    stripe: {
      liveSecretKey: process.env.STRIPE_SECRET_KEY ?? '',
      testSecretKey: process.env.STRIPE_TEST_SECRET_KEY ?? '',
      mode: process.env.STRIPE_MODE === 'live' ? 'live' : 'test',
      webhookSecret: process.env.STRIPE_WEBHOOK_SECRET ?? '',
      apiBase: process.env.STRIPE_API_BASE ?? 'https://api.stripe.com',
    },
    ...overrides,
  };
  if (!config.jwtSecret || config.jwtSecret === 'change-me') {
    throw new Error('JWT_SECRET is not set. Copy .env.example to .env and set it.');
  }
  return config;
}
