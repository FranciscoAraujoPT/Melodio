/**
 * File storage (replaces Firebase Storage).
 *
 *   PUT    /v1/files/{path}   raw bytes in the body, Content-Type = file type
 *                             -> {path, url, size, contentType}
 *   GET    /v1/files/{path}   public, supports Range (video streaming)
 *   DELETE /v1/files/{path}   owner only
 *
 * Paths keep the app's layout (users/{uid}/uploads/..., thumbnails/...,
 * pdf_previews/...). Anything under users/{uid}/ may only be written by that
 * user; any other path belongs to whoever uploaded it first.
 */
import type { FastifyInstance, FastifyRequest } from 'fastify';
import fastifyStatic from '@fastify/static';
import { createWriteStream } from 'node:fs';
import { mkdir, rename, rm } from 'node:fs/promises';
import { dirname, join, resolve } from 'node:path';
import { randomUUID } from 'node:crypto';
import { Transform, type Readable } from 'node:stream';
import { pipeline } from 'node:stream/promises';
import type { Config } from '../config.ts';
import type { Db } from '../db/pool.ts';
import { badRequest, forbidden, HttpError, notFound } from '../errors.ts';
import { requireAuth } from './auth.ts';

const SEGMENT_RE = /^[A-Za-z0-9_.\-@+=,() ]{1,200}$/;

export function checkFilePath(raw: string): string {
  const path = raw.replace(/^\/+/, '');
  const segs = path.split('/');
  if (
    path.length > 512 ||
    segs.length > 12 ||
    segs.some((s) => !SEGMENT_RE.test(s) || s === '.' || s === '..' || s.trim() !== s)
  ) {
    throw badRequest(`Invalid file path "${raw}".`);
  }
  return path;
}

const encodePath = (path: string) => path.split('/').map(encodeURIComponent).join('/');

export function fileUrl(config: Config, req: FastifyRequest, path: string) {
  const base = config.publicUrl || `${req.protocol}://${req.host}`;
  return `${base}/v1/files/${encodePath(path)}`;
}

const tooLarge = (max: number) =>
  new HttpError(413, 'file-too-large', `File is larger than ${Math.round(max / 1048576)} MB.`);

export async function registerFileRoutes(
  app: FastifyInstance,
  { db, config }: { db: Db; config: Config },
) {
  const root = resolve(config.filesDir);
  const tmpDir = resolve(config.filesDir, '..', '.files-tmp');
  await mkdir(root, { recursive: true });
  await mkdir(tmpDir, { recursive: true });

  await app.register(async (scope) => {
    await scope.register(fastifyStatic, { root, serve: false });

    // Uploads are raw bytes of any type: hand the stream to the handler.
    scope.removeAllContentTypeParsers();
    scope.addContentTypeParser('*', (_req, payload, done) => done(null, payload));

    const wildcard = (req: FastifyRequest) =>
      checkFilePath(decodeURIComponent((req.params as { '*': string })['*']));

    const owner = async (path: string) =>
      (await db.query<{ owner_uid: string }>('SELECT owner_uid FROM files WHERE path = $1', [path]))
        .rows[0]?.owner_uid;

    scope.put('/v1/files/*', async (req) => {
      const { uid } = requireAuth(req);
      const path = wildcard(req);
      const m = path.match(/^users\/([^/]+)\//);
      if (m && m[1] !== uid) throw forbidden('You can only upload to your own folder.');
      const current = await owner(path);
      if (current && current !== uid) throw forbidden('This file belongs to another user.');

      const declared = Number(req.headers['content-length'] ?? 0);
      if (declared > config.maxUploadBytes) throw tooLarge(config.maxUploadBytes);

      const tmp = join(tmpDir, randomUUID());
      let size = 0;
      const limiter = new Transform({
        transform(chunk: Buffer, _enc, cb) {
          size += chunk.length;
          if (size > config.maxUploadBytes) cb(tooLarge(config.maxUploadBytes));
          else cb(null, chunk);
        },
      });
      try {
        const body = req.body as Readable | undefined;
        if (!body) throw badRequest('Empty upload.');
        await pipeline(body, limiter, createWriteStream(tmp));
        if (size === 0) throw badRequest('Empty upload.');
        const dest = join(root, ...path.split('/'));
        await mkdir(dirname(dest), { recursive: true });
        await rename(tmp, dest);
      } catch (e) {
        await rm(tmp, { force: true });
        throw e;
      }

      const contentType = (req.headers['content-type'] ?? 'application/octet-stream').split(';')[0];
      await db.query(
        `INSERT INTO files(path, owner_uid, content_type, size) VALUES ($1, $2, $3, $4)
         ON CONFLICT (path) DO UPDATE
           SET content_type = EXCLUDED.content_type, size = EXCLUDED.size, updated_at = now()`,
        [path, uid, contentType, size],
      );
      return { path, url: fileUrl(config, req, path), size, contentType };
    });

    // Public, like Firebase download URLs.
    scope.get('/v1/files/*', async (req, reply) => {
      const path = wildcard(req);
      if (!(await owner(path))) throw notFound('File not found.');
      return reply.sendFile(path, root, { cacheControl: true, maxAge: '1d' });
    });

    scope.delete('/v1/files/*', async (req) => {
      const { uid } = requireAuth(req);
      const path = wildcard(req);
      const current = await owner(path);
      if (!current) throw notFound('File not found.');
      if (current !== uid) throw forbidden('This file belongs to another user.');
      await db.query('DELETE FROM files WHERE path = $1', [path]);
      await rm(join(root, ...path.split('/')), { force: true });
      return { ok: true };
    });
  });
}
