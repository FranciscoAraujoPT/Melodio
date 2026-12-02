/**
 * Realtime listeners over WebSocket (replaces Firestore snapshots()).
 *
 * Connect to /v1/listen. Messages are JSON.
 *
 * Client -> server
 *   {"type": "auth", "token": "<accessToken>"}           (or send an Authorization header)
 *   {"type": "subscribe", "id": "s1", "doc": "Post/abc"}
 *   {"type": "subscribe", "id": "s2", "query": {<same body as POST /v1/query>}}
 *   {"type": "unsubscribe", "id": "s1"}
 *
 * Server -> client
 *   {"type": "ready", "uid": "..." | null}                 (answer to auth)
 *   {"type": "snapshot", "id": "s1", "exists": true, "doc": {...}}
 *   {"type": "snapshot", "id": "s2", "docs": [...]}
 *   {"type": "error", "id": "s1", "error": {"code", "message"}}   (subscription is dropped)
 *
 * A snapshot is sent right after subscribing and again whenever the result changes.
 */
import type { FastifyInstance } from 'fastify';
import websocket from '@fastify/websocket';
import type { WebSocket } from 'ws';
import type { Config } from '../config.ts';
import { HttpError } from '../errors.ts';
import { verifyAccessToken, type AuthUser } from '../auth/tokens.ts';
import { parseDocPath } from '../paths.ts';
import type { ChangeEvent, QuerySpec, Store } from '../store.ts';
import type { Doc } from '../values.ts';
import { parseQuery } from './docs.ts';

const MAX_SUBSCRIPTIONS = 200;
const DEBOUNCE_MS = 25;

/** Changes in these collections can change what is readable in others. */
const DEPENDENTS: Record<string, string[]> = {
  chats: ['chat_messages'],
};

type Sub =
  | { kind: 'doc'; path: string; collection: string; last?: string; timer?: NodeJS.Timeout }
  | { kind: 'query'; spec: QuerySpec; last?: string; timer?: NodeJS.Timeout };

const signature = (docs: (Doc | null)[]) =>
  docs.map((d) => (d ? `${d.path}@${d.updateTime}` : 'null')).join('|');

export async function registerRealtimeRoutes(
  app: FastifyInstance,
  { store, config }: { store: Store; config: Config },
) {
  await app.register(websocket, { options: { maxPayload: 256 * 1024 } });

  app.get('/v1/listen', { websocket: true }, (socket: WebSocket, req) => {
    let auth: AuthUser | null = req.auth;
    const subs = new Map<string, Sub>();

    const send = (msg: unknown) => {
      if (socket.readyState === socket.OPEN) socket.send(JSON.stringify(msg));
    };
    const sendError = (id: string | undefined, e: unknown) => {
      const err =
        e instanceof HttpError
          ? { code: e.code, message: e.message }
          : { code: 'internal', message: 'Internal server error.' };
      if (!(e instanceof HttpError)) req.log.error(e);
      send({ type: 'error', id, error: err });
    };

    const refresh = async (id: string, force = false) => {
      const sub = subs.get(id);
      if (!sub) return;
      try {
        if (sub.kind === 'doc') {
          const doc = await store.get(auth, sub.path);
          const sig = signature([doc]);
          if (!subs.has(id) || (!force && sig === sub.last)) return;
          sub.last = sig;
          send({ type: 'snapshot', id, exists: doc !== null, doc });
        } else {
          const docs = await store.query(auth, sub.spec);
          const sig = signature(docs);
          if (!subs.has(id) || (!force && sig === sub.last)) return;
          sub.last = sig;
          send({ type: 'snapshot', id, docs });
        }
      } catch (e) {
        subs.delete(id);
        sendError(id, e);
      }
    };

    const schedule = (id: string, sub: Sub) => {
      if (sub.timer) return;
      sub.timer = setTimeout(() => {
        sub.timer = undefined;
        void refresh(id);
      }, DEBOUNCE_MS);
    };

    const onChange = (event: ChangeEvent) => {
      const affected = new Set([event.collection, ...(DEPENDENTS[event.collection] ?? [])]);
      for (const [id, sub] of subs) {
        if (sub.kind === 'doc') {
          if (sub.path === event.path || (affected.has(sub.collection) && event.collection !== sub.collection)) {
            schedule(id, sub);
          }
        } else {
          const target = sub.spec.target;
          if (!affected.has(target.collection.name)) continue;
          if (
            event.collection === target.collection.name &&
            target.parentId &&
            target.parentId !== event.parentId
          ) {
            continue;
          }
          schedule(id, sub);
        }
      }
    };
    store.events.on('change', onChange);

    // Keep idle connections (and proxies) alive.
    const ping = setInterval(() => socket.ping(), 30_000);

    socket.on('message', async (raw) => {
      let msg: Record<string, unknown>;
      try {
        msg = JSON.parse(raw.toString());
      } catch {
        return send({ type: 'error', error: { code: 'invalid-argument', message: 'Invalid JSON.' } });
      }
      const id = typeof msg.id === 'string' ? msg.id : undefined;
      try {
        switch (msg.type) {
          case 'auth': {
            const user = typeof msg.token === 'string' ? verifyAccessToken(config, msg.token) : null;
            if (!user) throw new HttpError(401, 'invalid-token', 'Invalid or expired access token.');
            auth = user;
            send({ type: 'ready', uid: auth.uid });
            // Re-evaluate everything with the new identity.
            for (const subId of subs.keys()) void refresh(subId, true);
            return;
          }
          case 'subscribe': {
            if (!id) throw new HttpError(400, 'invalid-argument', 'Subscriptions need an "id".');
            if (subs.has(id)) throw new HttpError(400, 'invalid-argument', `Id "${id}" is in use.`);
            if (subs.size >= MAX_SUBSCRIPTIONS) {
              throw new HttpError(400, 'resource-exhausted', 'Too many subscriptions.');
            }
            if (typeof msg.doc === 'string') {
              const loc = parseDocPath(msg.doc);
              subs.set(id, { kind: 'doc', path: loc.path, collection: loc.collection.name });
            } else if (msg.query && typeof msg.query === 'object') {
              subs.set(id, { kind: 'query', spec: parseQuery(msg.query) });
            } else {
              throw new HttpError(400, 'invalid-argument', 'Subscribe needs "doc" or "query".');
            }
            await refresh(id, true);
            return;
          }
          case 'unsubscribe': {
            const sub = id ? subs.get(id) : undefined;
            if (sub?.timer) clearTimeout(sub.timer);
            if (id) subs.delete(id);
            return;
          }
          default:
            throw new HttpError(400, 'invalid-argument', `Unknown message type "${String(msg.type)}".`);
        }
      } catch (e) {
        sendError(id, e);
      }
    });

    socket.on('close', () => {
      clearInterval(ping);
      store.events.off('change', onChange);
      for (const sub of subs.values()) if (sub.timer) clearTimeout(sub.timer);
      subs.clear();
    });
  });
}
