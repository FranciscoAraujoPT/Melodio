/**
 * Wire format shared with the app (JSON):
 *   timestamp  -> {"$ts": "2026-01-01T00:00:00.000Z"}
 *   reference  -> {"$ref": "User/abc"}
 *   geo point  -> {"$geo": {"lat": 41.1, "lng": -8.6}}
 * Everything else is plain JSON. Write requests may also use field
 * transforms as the value of a top-level (optionally dotted) key:
 *   {"$op": "delete"} | {"$op": "serverTimestamp"}
 *   {"$op": "arrayUnion", "elements": [...]} | {"$op": "arrayRemove", "elements": [...]}
 *   {"$op": "increment", "by": 1}
 */
import { badRequest } from './errors.ts';
import { parseDocPath } from './paths.ts';
import type { CollectionDef, FieldDef } from './schema.ts';

export type Wire = null | boolean | number | string | Wire[] | { [k: string]: Wire };
export type Data = Record<string, Wire>;

const isObj = (v: unknown): v is Record<string, Wire> =>
  typeof v === 'object' && v !== null && !Array.isArray(v);

export const isTs = (v: unknown): v is { $ts: string } =>
  isObj(v) && typeof v.$ts === 'string' && Object.keys(v).length === 1;
export const isRef = (v: unknown): v is { $ref: string } =>
  isObj(v) && typeof v.$ref === 'string' && Object.keys(v).length === 1;
export const isOp = (v: unknown): v is { $op: string; elements?: Wire[]; by?: number } =>
  isObj(v) && typeof v.$op === 'string';

export const ref = (path: string) => ({ $ref: path });
export const ts = (d: Date) => ({ $ts: d.toISOString() });

/** Checks tagged values recursively and rejects transforms in nested positions. */
export function validateWire(v: unknown, where: string): asserts v is Wire {
  if (v === null || typeof v === 'boolean' || typeof v === 'string') return;
  if (typeof v === 'number') {
    if (!Number.isFinite(v)) throw badRequest(`${where}: numbers must be finite.`);
    return;
  }
  if (Array.isArray(v)) {
    v.forEach((e, i) => validateWire(e, `${where}[${i}]`));
    return;
  }
  if (!isObj(v)) throw badRequest(`${where}: unsupported value.`);
  if ('$op' in v) throw badRequest(`${where}: field transforms are only allowed at top level.`);
  if ('$ts' in v) {
    if (!isTs(v) || Number.isNaN(Date.parse(v.$ts))) throw badRequest(`${where}: invalid $ts.`);
    return;
  }
  if ('$ref' in v) {
    if (!isRef(v)) throw badRequest(`${where}: invalid $ref.`);
    parseDocPath(v.$ref);
    return;
  }
  if ('$geo' in v) {
    const g = v.$geo;
    if (!isObj(g) || typeof g.lat !== 'number' || typeof g.lng !== 'number') {
      throw badRequest(`${where}: invalid $geo.`);
    }
    return;
  }
  for (const [k, e] of Object.entries(v)) validateWire(e, `${where}.${k}`);
}

/** Stable JSON used for value equality (arrayUnion / arrayRemove). */
export function canonical(v: Wire): string {
  if (Array.isArray(v)) return `[${v.map(canonical).join(',')}]`;
  if (isObj(v)) {
    return `{${Object.keys(v)
      .sort()
      .map((k) => `${JSON.stringify(k)}:${canonical(v[k])}`)
      .join(',')}}`;
  }
  return JSON.stringify(v);
}

// ------------------------------------------------------------ applying writes

function setPath(target: Data, path: string[], value: Wire | undefined) {
  let node: Data = target;
  for (const key of path.slice(0, -1)) {
    if (!isObj(node[key])) node[key] = {};
    node = node[key] as Data;
  }
  const last = path[path.length - 1];
  if (value === undefined) delete node[last];
  else node[last] = value;
}

function getPath(source: Data, path: string[]): Wire | undefined {
  let node: Wire | undefined = source;
  for (const key of path) {
    if (!isObj(node)) return undefined;
    node = node[key];
  }
  return node;
}

function applyTransform(current: Wire | undefined, op: ReturnType<typeof asOp>, now: Date) {
  switch (op.$op) {
    case 'delete':
      return undefined;
    case 'serverTimestamp':
      return ts(now);
    case 'increment': {
      const base = typeof current === 'number' ? current : 0;
      return base + (op.by as number);
    }
    case 'arrayUnion': {
      const out = Array.isArray(current) ? [...current] : [];
      const seen = new Set(out.map(canonical));
      for (const e of op.elements as Wire[]) {
        const key = canonical(e);
        if (!seen.has(key)) {
          seen.add(key);
          out.push(e);
        }
      }
      return out;
    }
    case 'arrayRemove': {
      const remove = new Set((op.elements as Wire[]).map(canonical));
      return Array.isArray(current) ? current.filter((e) => !remove.has(canonical(e))) : [];
    }
  }
  throw badRequest(`Unknown transform "${op.$op}".`);
}

function asOp(v: { $op: string; elements?: unknown; by?: unknown }, where: string) {
  if (v.$op === 'arrayUnion' || v.$op === 'arrayRemove') {
    if (!Array.isArray(v.elements)) throw badRequest(`${where}: "elements" must be an array.`);
    validateWire(v.elements, `${where}.elements`);
  } else if (v.$op === 'increment') {
    if (typeof v.by !== 'number' || !Number.isFinite(v.by)) {
      throw badRequest(`${where}: "by" must be a number.`);
    }
  } else if (!['delete', 'serverTimestamp'].includes(v.$op)) {
    throw badRequest(`${where}: unknown transform "${v.$op}".`);
  }
  return v as { $op: string; elements?: Wire[]; by?: number };
}

export type WriteMode = 'set' | 'merge' | 'update';

/**
 * Computes the new document data.
 *  - set:    replaces the document with `patch`.
 *  - merge:  deep-merges `patch` into the document (like set(..., merge: true)).
 *  - update: top-level keys replace fields; dotted keys ('a.b') address nested fields.
 */
export function applyWrite(
  old: Data | null,
  patch: unknown,
  mode: WriteMode,
  now = new Date(),
): Data {
  if (!isObj(patch)) throw badRequest('Document data must be an object.');
  const out: Data = mode === 'set' ? {} : structuredClone(old ?? {});

  const assign = (path: string[], value: unknown, where: string) => {
    if (isOp(value)) {
      setPath(out, path, applyTransform(getPath(out, path), asOp(value, where), now));
      return;
    }
    if (mode === 'merge' && isObj(value) && !isTs(value) && !isRef(value) && !('$geo' in value)) {
      for (const [k, v] of Object.entries(value)) assign([...path, k], v, `${where}.${k}`);
      if (Object.keys(value).length === 0 && getPath(out, path) === undefined) setPath(out, path, {});
      return;
    }
    validateWire(value, where);
    setPath(out, path, value);
  };

  for (const [key, value] of Object.entries(patch)) {
    if (key === '' || key.startsWith('$')) throw badRequest(`Invalid field name "${key}".`);
    const path = mode === 'update' ? key.split('.') : [key];
    if (path.some((p) => p === '')) throw badRequest(`Invalid field path "${key}".`);
    assign(path, value, key);
  }
  return out;
}

// ------------------------------------------------------------ row <-> data

function typeError(field: string, expected: string): never {
  throw badRequest(`Field "${field}" must be ${expected}.`);
}

/** Converts a wire value to the parameter stored in the column. */
export function toColumn(field: string, def: FieldDef, v: Wire): unknown {
  if (v === null) return null;
  switch (def.type) {
    case 'string':
      return typeof v === 'string' ? v : typeError(field, 'a string');
    case 'number':
      return typeof v === 'number' ? v : typeError(field, 'a number');
    case 'int':
      return Number.isInteger(v) ? v : typeError(field, 'an integer');
    case 'bool':
      return typeof v === 'boolean' ? v : typeError(field, 'a boolean');
    case 'timestamp':
      return isTs(v) ? new Date(v.$ts) : typeError(field, 'a timestamp ({"$ts": ...})');
    case 'ref':
      return isRef(v) ? v.$ref : typeError(field, 'a reference ({"$ref": ...})');
    case 'ref[]':
      if (!Array.isArray(v) || !v.every(isRef)) typeError(field, 'a list of references');
      return (v as { $ref: string }[]).map((r) => r.$ref);
    case 'string[]':
      if (!Array.isArray(v) || !v.every((e) => typeof e === 'string')) {
        typeError(field, 'a list of strings');
      }
      return v;
    case 'json':
      return JSON.stringify(v);
  }
}

/** Converts a column value back to its wire value. */
export function fromColumn(def: FieldDef, v: unknown): Wire | undefined {
  if (v === null || v === undefined) return undefined;
  switch (def.type) {
    case 'timestamp':
      return ts(v as Date);
    case 'ref':
      return ref(v as string);
    case 'ref[]':
      return (v as string[]).map(ref);
    default:
      return v as Wire;
  }
}

export interface Doc {
  path: string;
  id: string;
  data: Data;
  createTime: string;
  updateTime: string;
}

export function rowToData(coll: CollectionDef, row: Record<string, unknown>): Data {
  const data: Data = { ...((row.extra as Data) ?? {}) };
  for (const [field, def] of Object.entries(coll.fields)) {
    const v = fromColumn(def, row[def.column]);
    if (v !== undefined) data[field] = v;
  }
  return data;
}

/** Splits document data into column parameters and the `extra` jsonb. */
export function dataToColumns(coll: CollectionDef, data: Data) {
  const columns: Record<string, unknown> = {};
  for (const [field, def] of Object.entries(coll.fields)) {
    columns[def.column] = field in data ? toColumn(field, def, data[field]) : null;
  }
  const extra: Data = {};
  for (const [k, v] of Object.entries(data)) if (!(k in coll.fields)) extra[k] = v;
  columns.extra = JSON.stringify(extra);
  return columns;
}
