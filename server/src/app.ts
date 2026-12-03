import Fastify, { type FastifyInstance } from 'fastify';
import cors from '@fastify/cors';
import helmet from '@fastify/helmet';
import rateLimit from '@fastify/rate-limit';
import type { Config } from './config.ts';
import type { Db } from './db/pool.ts';
import { HttpError } from './errors.ts';
import { Store } from './store.ts';
import { verifyAccessToken, type AuthUser } from './auth/tokens.ts';
import type { PasswordVerifiers } from './auth/passwords.ts';
import { verifyFirebaseScrypt } from './auth/firebase-scrypt.ts';
import { registerAuthRoutes } from './routes/auth.ts';
import { registerDocRoutes } from './routes/docs.ts';
import { registerFeedRoutes } from './routes/feed.ts';
import { registerFileRoutes } from './routes/files.ts';
import { registerRealtimeRoutes } from './routes/realtime.ts';
import { registerStripeRoutes } from './routes/stripe.ts';

declare module 'fastify' {
  interface FastifyRequest {
    auth: AuthUser | null;
  }
}

export interface AppDeps {
  db: Db;
  config: Config;
  verifiers?: PasswordVerifiers;
  logger?: boolean;
}

export async function buildApp({
  db,
  config,
  // Hashes imported from Firebase Auth (see src/migration).
  verifiers = { firebaseScrypt: verifyFirebaseScrypt },
  logger = true,
}: AppDeps) {
  const app: FastifyInstance = Fastify({ logger, bodyLimit: 5 * 1024 * 1024 });
  const store = new Store(db);

  await app.register(cors, {
    origin: config.corsOrigins.length ? config.corsOrigins : false,
    credentials: true,
    // The default only allows GET/HEAD/POST; the API also uses PUT/PATCH/DELETE.
    methods: ['GET', 'HEAD', 'POST', 'PUT', 'PATCH', 'DELETE'],
  });

  // Security headers. Files are loaded by the app from another origin, so
  // resources may be embedded cross-origin; file responses set their own CSP.
  await app.register(helmet, {
    crossOriginResourcePolicy: { policy: 'cross-origin' },
    crossOriginEmbedderPolicy: false,
  });

  // Generous global limit; auth routes have much stricter ones (routes/auth.ts).
  await app.register(rateLimit, { max: 600, timeWindow: '1 minute' });

  app.decorateRequest('auth', null);
  app.addHook('onRequest', async (req) => {
    const header = req.headers.authorization;
    if (!header) return;
    const token = header.startsWith('Bearer ') ? header.slice(7) : '';
    const user = token ? verifyAccessToken(config, token) : null;
    if (!user) throw new HttpError(401, 'invalid-token', 'Invalid or expired access token.');
    // A token outlives a deleted or disabled account by up to an hour: check it.
    const { rows } = await db.query<{ disabled: boolean }>(
      'SELECT disabled FROM auth_users WHERE uid = $1',
      [user.uid],
    );
    if (!rows[0] || rows[0].disabled) {
      throw new HttpError(401, 'invalid-token', 'This account no longer exists or is disabled.');
    }
    req.auth = user;
  });

  app.setErrorHandler((err, req, reply) => {
    if (err instanceof HttpError) {
      return reply.code(err.statusCode).send({ error: { code: err.code, message: err.message } });
    }
    const status = (err as { statusCode?: number }).statusCode;
    if (status === 429) {
      return reply.code(429).send({
        error: { code: 'too-many-requests', message: 'Too many attempts. Try again in a minute.' },
      });
    }
    if (status && status >= 400 && status < 500) {
      return reply
        .code(status)
        .send({ error: { code: 'invalid-argument', message: (err as Error).message } });
    }
    req.log.error(err);
    return reply.code(500).send({ error: { code: 'internal', message: 'Internal server error.' } });
  });

  app.get('/health', async () => {
    await db.query('SELECT 1');
    return { ok: true };
  });

  registerAuthRoutes(app, { db, config, store, verifiers });
  registerDocRoutes(app, store);
  await registerFileRoutes(app, { db, config });
  await registerRealtimeRoutes(app, { store, config });
  registerStripeRoutes(app, { config, db, store });
  registerFeedRoutes(app, { db, store });

  return { app, store };
}
