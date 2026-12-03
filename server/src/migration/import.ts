/**
 * Copies a Firebase project into the Melodio database:
 *   Auth users (with password hashes when the hash config is given),
 *   Firestore documents of every known collection, and Storage files.
 *
 * Safe to run again: everything is an upsert, and a user who already changed
 * their password on the new server keeps it.
 */
import { createWriteStream } from 'node:fs';
import { mkdir, stat } from 'node:fs/promises';
import { dirname, join, resolve } from 'node:path';
import { Readable } from 'node:stream';
import { pipeline } from 'node:stream/promises';
import type { Db } from '../db/pool.ts';
import { encodeFirebaseHash, type FirebaseHashConfig } from '../auth/firebase-scrypt.ts';
import { checkFilePath } from '../routes/files.ts';
import { parseDocPath, type DocLocation } from '../paths.ts';
import { collections } from '../schema.ts';
import { upsertRow } from '../store.ts';
import type { Data } from '../values.ts';
import { documentOwner, fitColumns, toWire, UrlRewriter, Warnings } from './convert.ts';
import type { FirebaseSource } from './source.ts';

/** Owner of files that no user document points to. */
export const UNOWNED = '__migrated__';

export interface ImportOptions {
  /** Base URL written into documents for files (e.g. http://192.168.1.10:8080). */
  publicUrl: string;
  filesDir: string;
  /** Signs the rewritten file links (use the server's JWT_SECRET). */
  fileSecret: string;
  /** Firebase password hash parameters; without them users must reset their password. */
  hashConfig?: FirebaseHashConfig;
  dryRun?: boolean;
  skipFiles?: boolean;
  log?: (msg: string) => void;
}

export interface ImportReport {
  dryRun: boolean;
  documents: Record<string, number>;
  skippedCollections: string[];
  users: { imported: number; withPassword: number; withoutPassword: number; skipped: number };
  files: { copied: number; alreadyThere: number; unowned: number; skipped: number; missing: string[] };
  warnings: string[];
}

interface PreparedDoc {
  loc: DocLocation;
  data: Data;
  createTime?: Date;
  updateTime?: Date;
}

export async function importFirebase(
  source: FirebaseSource,
  db: Db,
  opts: ImportOptions,
): Promise<ImportReport> {
  const log = opts.log ?? (() => {});
  const warnings = new Warnings();
  const urls = new UrlRewriter(source.bucket, opts.publicUrl.replace(/\/+$/, ''), opts.fileSecret);
  const report: ImportReport = {
    dryRun: !!opts.dryRun,
    documents: {},
    skippedCollections: [],
    users: { imported: 0, withPassword: 0, withoutPassword: 0, skipped: 0 },
    files: { copied: 0, alreadyThere: 0, unowned: 0, skipped: 0, missing: [] },
    warnings: warnings.items,
  };

  // ---------------------------------------------------------- documents
  const topLevel = Object.values(collections).filter((c) => !c.parent).map((c) => c.name);
  const sub = Object.values(collections).filter((c) => c.parent).map((c) => c.name);
  const existing = await source.listCollections();
  report.skippedCollections = existing.filter((c) => !topLevel.includes(c));
  for (const c of report.skippedCollections) {
    warnings.add(`collection "${c}" is not part of the new schema and was not imported`);
  }

  const docs: PreparedDoc[] = [];
  for (const name of [...topLevel, ...sub]) {
    const isSub = sub.includes(name);
    if (!isSub && !existing.includes(name)) continue;
    const sourceDocs = await source.getDocuments(name, isSub);
    log(`Read ${sourceDocs.length} documents from ${name}`);
    for (const d of sourceDocs) {
      let loc: DocLocation;
      try {
        loc = parseDocPath(d.path);
      } catch {
        warnings.add(`${d.path}: path does not fit the new schema, skipped`);
        continue;
      }
      const owner = documentOwner(loc, d.data);
      const wire = toWire(d.data, { where: d.path, warnings, urls, owner }) as Data;
      const data = fitColumns(loc.collection, wire, d.path, warnings);
      docs.push({ loc, data, createTime: d.createTime, updateTime: d.updateTime });
      report.documents[name] = (report.documents[name] ?? 0) + 1;
    }
  }

  // ---------------------------------------------------------- users
  const sourceUsers = await source.listUsers();
  log(`Read ${sourceUsers.length} Auth users`);
  const takenEmails = new Map(
    (await db.query<{ uid: string; email: string }>('SELECT uid, lower(email) AS email FROM auth_users'))
      .rows.map((r) => [r.email, r.uid]),
  );
  const users = sourceUsers.flatMap((u) => {
    if (!u.email) {
      warnings.add(`auth user ${u.uid}: has no email (only email accounts are supported), skipped`);
      report.users.skipped++;
      return [];
    }
    const email = u.email.trim().toLowerCase();
    const holder = takenEmails.get(email);
    if (holder && holder !== u.uid) {
      warnings.add(`auth user ${u.uid}: ${email} already belongs to another account here, skipped`);
      report.users.skipped++;
      return [];
    }
    takenEmails.set(email, u.uid);
    const hash =
      opts.hashConfig && u.passwordHash && u.passwordSalt
        ? encodeFirebaseHash(opts.hashConfig, u.passwordSalt, u.passwordHash)
        : null;
    if (hash) report.users.withPassword++;
    else report.users.withoutPassword++;
    report.users.imported++;
    return [{ ...u, email, hash }];
  });
  if (report.users.withoutPassword && !opts.hashConfig) {
    warnings.add('no hash config given: imported users have no password and must reset it');
  }

  // ---------------------------------------------------------- files
  const files: { path: string; owner: string; size: number; contentType?: string }[] = [];
  if (!opts.skipFiles) {
    const sourceFiles = await source.listFiles();
    log(`Found ${sourceFiles.length} files in gs://${source.bucket}`);
    const inBucket = new Set(sourceFiles.map((f) => f.path));
    report.files.missing = [...urls.referenced.keys()].filter((p) => !inBucket.has(p));
    for (const p of report.files.missing) {
      warnings.add(`a document links to ${p}, which is not in the bucket`);
    }
    const root = resolve(opts.filesDir);
    for (const f of sourceFiles) {
      if (f.path.endsWith('/')) continue; // folder placeholder
      let path: string;
      try {
        path = checkFilePath(f.path);
      } catch {
        warnings.add(`file "${f.path}" has a name the server does not accept, skipped`);
        report.files.skipped++;
        continue;
      }
      const owner =
        path.match(/^users\/([^/]+)\//)?.[1] ?? urls.referenced.get(path) ?? UNOWNED;
      if (owner === UNOWNED) report.files.unowned++;
      files.push({ path, owner, size: f.size, contentType: f.contentType });
      if (opts.dryRun) continue;

      const dest = join(root, ...path.split('/'));
      const current = await stat(dest).catch(() => null);
      if (current && current.size === f.size) {
        report.files.alreadyThere++;
        continue;
      }
      await mkdir(dirname(dest), { recursive: true });
      await pipeline(Readable.from(await f.download()), createWriteStream(dest));
      report.files.copied++;
      if (report.files.copied % 50 === 0) log(`Copied ${report.files.copied} files...`);
    }
  }

  if (opts.dryRun) return report;

  // ---------------------------------------------------------- write
  const client = await db.connect();
  try {
    await client.query('BEGIN');
    for (const u of users) {
      await client.query(
        `INSERT INTO auth_users
           (uid, email, password_hash, password_algo, email_verified, disabled, created_at, last_login_at)
         VALUES ($1, $2, $3, 'firebase-scrypt', $4, $5, coalesce($6::timestamptz, now()), $7::timestamptz)
         ON CONFLICT (uid) DO UPDATE SET
           email = EXCLUDED.email,
           email_verified = EXCLUDED.email_verified,
           disabled = EXCLUDED.disabled,
           -- keep a password the user already set on the new server
           password_hash = CASE WHEN auth_users.password_algo = 'scrypt'
             AND auth_users.password_hash IS NOT NULL
             THEN auth_users.password_hash ELSE EXCLUDED.password_hash END,
           password_algo = CASE WHEN auth_users.password_algo = 'scrypt'
             AND auth_users.password_hash IS NOT NULL
             THEN 'scrypt' ELSE 'firebase-scrypt' END`,
        [
          u.uid,
          u.email,
          u.hash,
          u.emailVerified,
          u.disabled,
          u.creationTime ? new Date(u.creationTime) : null,
          u.lastSignInTime ? new Date(u.lastSignInTime) : null,
        ],
      );
    }
    for (const d of docs) {
      await upsertRow(client, d.loc, d.data, { createTime: d.createTime, updateTime: d.updateTime });
    }
    for (const f of files) {
      await client.query(
        `INSERT INTO files(path, owner_uid, content_type, size) VALUES ($1, $2, $3, $4)
         ON CONFLICT (path) DO UPDATE SET content_type = EXCLUDED.content_type, size = EXCLUDED.size`,
        [f.path, f.owner, f.contentType ?? null, f.size],
      );
    }
    await client.query('COMMIT');
  } catch (e) {
    await client.query('ROLLBACK');
    throw e;
  } finally {
    client.release();
  }
  return report;
}
