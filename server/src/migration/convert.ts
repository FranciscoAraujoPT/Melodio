/**
 * Converts Firestore data to the server's wire format and makes it fit the
 * typed columns, without losing anything: values that can't be converted
 * are kept in `extra` under '<field>__invalid' and reported.
 */
import { parseDocPath, type DocLocation } from '../paths.ts';
import type { CollectionDef, FieldDef } from '../schema.ts';
import { toColumn, type Data, type Wire } from '../values.ts';
import { fileUrlFor } from '../routes/files.ts';

export class Warnings {
  readonly items: string[] = [];
  add(msg: string) {
    this.items.push(msg);
  }
}

// ------------------------------------------------------------ storage URLs

/**
 * Recognises links to the Firebase Storage bucket and rewrites them to the
 * API's /v1/files/ URLs, remembering which paths are referenced and by whom.
 */
export class UrlRewriter {
  /** storage path -> uid of a user whose document references it */
  readonly referenced = new Map<string, string | undefined>();

  constructor(
    private bucket: string,
    private publicUrl: string,
    /** Secret used to sign file links (the server's JWT_SECRET). */
    private fileSecret: string,
  ) {}

  /** Returns the storage path for a Firebase Storage URL of our bucket, or null. */
  storagePath(url: string): string | null {
    let u: URL;
    try {
      u = new URL(url);
    } catch {
      return null;
    }
    if (u.protocol === 'gs:' && u.host === this.bucket) {
      return decodeURIComponent(u.pathname.replace(/^\//, ''));
    }
    if (u.host === 'firebasestorage.googleapis.com') {
      const m = u.pathname.match(/^\/v0\/b\/([^/]+)\/o\/(.+)$/);
      if (m && m[1] === this.bucket) return decodeURIComponent(m[2]);
    }
    if (u.host === 'storage.googleapis.com') {
      const m = u.pathname.match(/^\/([^/]+)\/(.+)$/);
      if (m && m[1] === this.bucket) return decodeURIComponent(m[2]);
    }
    return null;
  }

  rewrite(value: string, owner: string | undefined): string {
    const path = this.storagePath(value);
    if (!path) return value;
    if (!this.referenced.get(path)) this.referenced.set(path, owner);
    return fileUrlFor(this.publicUrl, this.fileSecret, path);
  }
}

// ------------------------------------------------------------ values

const isPlainObject = (v: unknown): v is Record<string, unknown> =>
  typeof v === 'object' && v !== null && Object.getPrototypeOf(v) === Object.prototype;

/**
 * Firestore value -> wire value. Uses the shape of the objects (not their
 * classes) so it works with firebase-admin objects and with test fakes.
 */
export function toWire(
  v: unknown,
  ctx: { where: string; warnings: Warnings; urls: UrlRewriter; owner?: string },
): Wire {
  if (v === null || v === undefined) return null;
  if (typeof v === 'string') return ctx.urls.rewrite(v, ctx.owner);
  if (typeof v === 'boolean') return v;
  if (typeof v === 'number') {
    if (Number.isFinite(v)) return v;
    ctx.warnings.add(`${ctx.where}: non-finite number ${v} replaced by null`);
    return null;
  }
  if (v instanceof Date) return { $ts: v.toISOString() };
  if (Array.isArray(v)) {
    return v.map((e, i) => toWire(e, { ...ctx, where: `${ctx.where}[${i}]` }));
  }
  if (typeof v === 'object') {
    const o = v as Record<string, unknown>;
    // Timestamp
    if (typeof o.toDate === 'function' && typeof o.seconds === 'number') {
      return { $ts: (o.toDate as () => Date)().toISOString() };
    }
    // DocumentReference
    if (typeof o.path === 'string' && typeof o.id === 'string' && 'parent' in o) {
      try {
        parseDocPath(o.path);
        return { $ref: o.path };
      } catch {
        ctx.warnings.add(`${ctx.where}: reference to unknown path "${o.path}" kept as text`);
        return o.path;
      }
    }
    // GeoPoint
    if (typeof o.latitude === 'number' && typeof o.longitude === 'number') {
      return { $geo: { lat: o.latitude, lng: o.longitude } };
    }
    // Bytes / Buffer
    if (v instanceof Uint8Array || typeof o.toBase64 === 'function') {
      ctx.warnings.add(`${ctx.where}: binary value stored as base64 text`);
      return v instanceof Uint8Array
        ? Buffer.from(v).toString('base64')
        : (o.toBase64 as () => string)();
    }
    if (isPlainObject(o) || Object.getPrototypeOf(o) === null) {
      const out: Record<string, Wire> = {};
      for (const [k, e] of Object.entries(o)) {
        out[k] = toWire(e, { ...ctx, where: `${ctx.where}.${k}` });
      }
      return out;
    }
  }
  ctx.warnings.add(`${ctx.where}: unsupported value (${Object.prototype.toString.call(v)}) dropped`);
  return null;
}

// ------------------------------------------------------------ fitting the columns

function asRef(v: Wire): Wire | undefined {
  if (typeof v !== 'string') return undefined;
  try {
    return { $ref: parseDocPath(v.replace(/^\/+/, '')).path };
  } catch {
    return undefined;
  }
}

/** Tries to turn `v` into something the column accepts. */
function coerce(def: FieldDef, v: Wire): Wire | undefined {
  switch (def.type) {
    case 'string':
      return typeof v === 'number' || typeof v === 'boolean' ? String(v) : undefined;
    case 'number':
      return typeof v === 'string' && v.trim() !== '' && Number.isFinite(Number(v))
        ? Number(v)
        : undefined;
    case 'int':
      if (typeof v === 'number') return Math.round(v);
      return typeof v === 'string' && /^-?\d+$/.test(v.trim()) ? Number(v) : undefined;
    case 'bool':
      return v === 'true' ? true : v === 'false' ? false : undefined;
    case 'timestamp':
      if (typeof v === 'number') return { $ts: new Date(v).toISOString() };
      if (typeof v === 'string' && !Number.isNaN(Date.parse(v))) {
        return { $ts: new Date(v).toISOString() };
      }
      return undefined;
    case 'ref':
      return asRef(v);
    case 'ref[]': {
      if (!Array.isArray(v)) return undefined;
      const refs = v.map((e) =>
        typeof e === 'object' && e !== null && '$ref' in e ? e : asRef(e),
      );
      return refs.every((r) => r !== undefined) ? (refs as Wire[]) : undefined;
    }
    case 'string[]':
      return Array.isArray(v) ? v.map((e) => (typeof e === 'string' ? e : JSON.stringify(e))) : undefined;
    case 'json':
      return undefined;
  }
}

/** Makes `data` fit the collection's typed columns. */
export function fitColumns(coll: CollectionDef, data: Data, where: string, warnings: Warnings): Data {
  const out: Data = { ...data };
  for (const [field, def] of Object.entries(coll.fields)) {
    if (!(field in out)) continue;
    const value = out[field];
    try {
      toColumn(field, def, value);
      continue;
    } catch {
      // fall through to coercion
    }
    const fixed = coerce(def, value);
    if (fixed !== undefined) {
      try {
        toColumn(field, def, fixed);
        out[field] = fixed;
        warnings.add(`${where}.${field}: converted to ${def.type}`);
        continue;
      } catch {
        // keep going
      }
    }
    delete out[field];
    out[`${field}__invalid`] = value;
    warnings.add(`${where}.${field}: not a valid ${def.type}, kept as "${field}__invalid"`);
  }
  return out;
}

/** Uid of the user a document belongs to (used as owner of files it links to). */
export function documentOwner(loc: DocLocation, raw: Record<string, unknown>): string | undefined {
  if (loc.collection.name === 'User') return loc.id;
  if (loc.collection.parent === 'User') return loc.parentId;
  const user = raw.user as { path?: unknown } | undefined;
  if (user && typeof user.path === 'string') {
    const m = user.path.match(/^User\/([^/]+)$/);
    if (m) return m[1];
  }
  return undefined;
}
