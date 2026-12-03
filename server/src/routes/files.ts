/**
 * File storage (replaces Firebase Storage).
 *
 *   PUT    /v1/files/{path}   raw bytes in the body, Content-Type = file type
 *                             -> {path, url, size, contentType}
 *   GET    /v1/files/{path}?t={token}   needs the signed token from the upload
 *                             URL (like Firebase download tokens), or the
 *                             owner's login; supports Range (video streaming)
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
import { createHmac, randomUUID, timingSafeEqual } from 'node:crypto';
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

/** Signed download token for a path (an unguessable capability, like Firebase's). */
export function fileToken(secret: string, path: string): string {
  return createHmac('sha256', secret).update(`file:${path}`).digest('base64url').slice(0, 32);
}

function validToken(secret: string, path: string, token: unknown): boolean {
  if (typeof token !== 'string' || token.length !== 32) return false;
  const expected = Buffer.from(fileToken(secret, path));
  const given = Buffer.from(token);
  return given.length === expected.length && timingSafeEqual(given, expected);
}

export function fileUrlFor(base: string, secret: string, path: string) {
  return `${base.replace(/\/+$/, '')}/v1/files/${encodePath(path)}?t=${fileToken(secret, path)}`;
}

export function fileUrl(config: Config, req: FastifyRequest, path: string) {
  return fileUrlFor(config.publicUrl || `${req.protocol}://${req.host}`, config.jwtSecret, path);
}

/** Types the app uploads. Media is shown inline; anything else is downloaded. */
const INLINE_EXT = new Set([
  'png', 'jpg', 'jpeg', 'gif', 'webp', 'heic', 'heif', 'bmp',
  'mp4', 'mov', 'm4v', 'webm', '3gp',
  'mp3', 'm4a', 'aac', 'wav', 'ogg', 'oga', 'opus', 'flac',
]);
const ATTACHMENT_EXT = new Set(['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'csv']);
const extOf = (path: string) => (path.match(/\.([A-Za-z0-9]+)$/)?.[1] ?? '').toLowerCase();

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
      const ext = extOf(path);
      if (!INLINE_EXT.has(ext) && !ATTACHMENT_EXT.has(ext)) {
        throw new HttpError(415, 'unsupported-file-type', `Files of type ".${ext}" are not allowed.`);
      }
      const m = path.match(/^users\/([^/]+)\//);
      if (m && m[1] !== uid) throw forbidden('You can only upload to your own folder.');
      const current = await owner(path);
      if (current && current !== uid) throw forbidden('This file belongs to another user.');

      const declared = Number(req.headers['content-length'] ?? 0);
      if (declared > config.maxUploadBytes) throw tooLarge(config.maxUploadBytes);
      const used = Number(
        (
          await db.query<{ n: string }>(
            'SELECT coalesce(sum(size), 0) AS n FROM files WHERE owner_uid = $1 AND path <> $2',
            [uid, path],
          )
        ).rows[0].n,
      );
      const quotaLeft = config.maxUserStorageBytes - used;
      if (declared > quotaLeft) {
        throw new HttpError(413, 'storage-quota', 'You have used all your storage space.');
      }

      const tmp = join(tmpDir, randomUUID());
      let size = 0;
      const limiter = new Transform({
        transform(chunk: Buffer, _enc, cb) {
          size += chunk.length;
          if (size > config.maxUploadBytes) cb(tooLarge(config.maxUploadBytes));
          else if (size > quotaLeft) {
            cb(new HttpError(413, 'storage-quota', 'You have used all your storage space.'));
          } else cb(null, chunk);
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

    // Needs the signed token from the upload URL, or the owner's login.
    scope.get('/v1/files/*', async (req, reply) => {
      const path = wildcard(req);
      const fileOwner = await owner(path);
      if (!fileOwner) throw notFound('File not found.');
      const token = (req.query as Record<string, unknown>).t;
      if (!validToken(config.jwtSecret, path, token) && req.auth?.uid !== fileOwner) {
        throw forbidden('This link is not valid.');
      }
      // Never let a browser run an uploaded file as a page.
      reply.header('X-Content-Type-Options', 'nosniff');
      reply.header('Content-Security-Policy', "default-src 'none'; sandbox");
      if (!INLINE_EXT.has(extOf(path))) {
        reply.header('Content-Disposition', `attachment; filename="${path.split('/').pop()}"`);
      }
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
