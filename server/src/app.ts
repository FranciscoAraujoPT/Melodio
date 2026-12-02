import Fastify, { type FastifyInstance } from 'fastify';
import cors from '@fastify/cors';
import type { Config } from './config.ts';
import type { Db } from './db/pool.ts';
import { HttpError } from './errors.ts';
import { Store } from './store.ts';
import { verifyAccessToken, type AuthUser } from './auth/tokens.ts';
import type { PasswordVerifiers } from './auth/passwords.ts';
import { verifyFirebaseScrypt } from './auth/firebase-scrypt.ts';
import { registerAuthRoutes } from './routes/auth.ts';
import { registerDocRoutes } from './routes/docs.ts';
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

  app.decorateRequest('auth', null);
  app.addHook('onRequest', async (req) => {
    const header = req.headers.authorization;
    if (!header) return;
    const token = header.startsWith('Bearer ') ? header.slice(7) : '';
    const user = token ? verifyAccessToken(config, token) : null;
    if (!user) throw new HttpError(401, 'invalid-token', 'Invalid or expired access token.');
    req.auth = user;
  });

  app.setErrorHandler((err, req, reply) => {
    if (err instanceof HttpError) {
      return reply.code(err.statusCode).send({ error: { code: err.code, message: err.message } });
    }
    const status = (err as { statusCode?: number }).statusCode;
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
  registerStripeRoutes(app, { config });

  return { app, store };
}
