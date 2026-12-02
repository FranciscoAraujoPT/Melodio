import type { FastifyInstance, FastifyRequest } from 'fastify';
import { badRequest } from '../errors.ts';
import { parseCollectionPath } from '../paths.ts';
import type { QuerySpec, Store, WhereOp } from '../store.ts';
import type { Wire } from '../values.ts';

const OPS: WhereOp[] = [
  '==',
  '!=',
  '<',
  '<=',
  '>',
  '>=',
  'array-contains',
  'array-contains-any',
  'in',
  'not-in',
];

const wildcard = (req: FastifyRequest) =>
  decodeURIComponent((req.params as { '*': string })['*']);

function bodyData(req: FastifyRequest): unknown {
  const body = req.body as { data?: unknown } | null;
  if (!body || typeof body !== 'object' || !('data' in body)) {
    throw badRequest('Body must be {"data": {...}}.');
  }
  return body.data;
}

/**
 * Body: {
 *   "collection": "Post" | "User/{uid}/Artist" | "Artist" (collection group),
 *   "where": [{"field": "user", "op": "==", "value": {"$ref": "User/abc"}}],
 *   "orderBy": [{"field": "createdAt", "direction": "desc"}],
 *   "limit": 20, "offset": 0
 * }
 */
export function parseQuery(body: unknown): QuerySpec {
  const b = (body ?? {}) as Record<string, unknown>;
  if (typeof b.collection !== 'string') throw badRequest('"collection" is required.');
  const where = b.where ?? [];
  const orderBy = b.orderBy ?? [];
  if (!Array.isArray(where) || !Array.isArray(orderBy)) {
    throw badRequest('"where" and "orderBy" must be lists.');
  }
  const intOrUndefined = (v: unknown, name: string) => {
    if (v === undefined || v === null) return undefined;
    if (!Number.isInteger(v) || (v as number) < 0) {
      throw badRequest(`"${name}" must be a non-negative integer.`);
    }
    return v as number;
  };
  return {
    target: parseCollectionPath(b.collection),
    where: where.map((w: unknown) => {
      const { field, op, value } = (w ?? {}) as Record<string, unknown>;
      if (typeof field !== 'string' || !OPS.includes(op as WhereOp) || value === undefined) {
        throw badRequest('Each where clause needs "field", a valid "op" and "value".');
      }
      return { field, op: op as WhereOp, value: value as Wire };
    }),
    orderBy: orderBy.map((o: unknown) => {
      const { field, direction = 'asc' } = (o ?? {}) as Record<string, unknown>;
      if (typeof field !== 'string' || (direction !== 'asc' && direction !== 'desc')) {
        throw badRequest('Each orderBy needs "field" and direction "asc" or "desc".');
      }
      return { field, direction };
    }),
    limit: intOrUndefined(b.limit, 'limit'),
    offset: intOrUndefined(b.offset, 'offset'),
  };
}

export function registerDocRoutes(app: FastifyInstance, store: Store) {
  app.get('/v1/docs/*', async (req) => {
    const doc = await store.get(req.auth, wildcard(req));
    return { exists: doc !== null, doc };
  });

  // set (replace), or set with merge when ?merge=true
  app.put('/v1/docs/*', async (req) => {
    const merge = (req.query as Record<string, string>).merge === 'true';
    return store.write(req.auth, wildcard(req), bodyData(req), merge ? 'merge' : 'set');
  });

  // update an existing document
  app.patch('/v1/docs/*', async (req) =>
    store.write(req.auth, wildcard(req), bodyData(req), 'update'),
  );

  app.delete('/v1/docs/*', async (req) => {
    await store.delete(req.auth, wildcard(req));
    return { ok: true };
  });

  // add: create with a generated id
  app.post('/v1/collections/*', async (req, reply) => {
    const doc = await store.add(req.auth, parseCollectionPath(wildcard(req)), bodyData(req));
    reply.code(201);
    return doc;
  });

  app.post('/v1/query', async (req) => ({
    docs: await store.query(req.auth, parseQuery(req.body)),
  }));

  app.post('/v1/count', async (req) => ({
    count: await store.count(req.auth, parseQuery(req.body)),
  }));
}
