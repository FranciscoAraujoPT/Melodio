/**
 * Document store on top of Postgres: get / set / update / delete / query with
 * the same semantics the app relied on in Firestore, plus access rules.
 */
import { EventEmitter } from 'node:events';
import type pg from 'pg';
import type { AuthUser } from './auth/tokens.ts';
import type { Db } from './db/pool.ts';
import { badRequest, forbidden, notFound, conflict } from './errors.ts';
import { docPath, newId, parseDocPath, type CollectionLocation, type DocLocation } from './paths.ts';
import { redactData, rules, type RuleContext } from './rules.ts';
import { q, type CollectionDef, type FieldDef } from './schema.ts';
import {
  applyWrite,
  dataToColumns,
  rowToData,
  toColumn,
  validateWire,
  type Data,
  type Doc,
  type Wire,
  type WriteMode,
} from './values.ts';

export interface ChangeEvent {
  path: string;
  collection: string;
  parentId?: string;
  /** null when the document was deleted. */
  doc: Doc | null;
}

type Queryable = Db | pg.PoolClient;

const MAX_LIMIT = 5000;

export class Store {
  /** Emits 'change' (ChangeEvent) after every committed write; used for realtime. */
  readonly events = new EventEmitter();

  constructor(private db: Db) {
    this.events.setMaxListeners(0);
  }

  // ------------------------------------------------------------ helpers

  private whereKey(loc: DocLocation, offset = 1) {
    return loc.collection.parent
      ? { sql: `id = $${offset} AND parent_id = $${offset + 1}`, params: [loc.id, loc.parentId] }
      : { sql: `id = $${offset}`, params: [loc.id] };
  }

  private async loadRow(c: Queryable, loc: DocLocation, lock = false) {
    const key = this.whereKey(loc);
    const { rows } = await c.query(
      `SELECT * FROM ${q(loc.collection.table)} WHERE ${key.sql}${lock ? ' FOR UPDATE' : ''}`,
      key.params,
    );
    return rows[0] as Record<string, unknown> | undefined;
  }

  private toDoc(coll: CollectionDef, row: Record<string, unknown>): Doc {
    return {
      path: docPath(coll, row.id as string, row.parent_id as string | undefined),
      id: row.id as string,
      data: rowToData(coll, row),
      createTime: (row._created_at as Date).toISOString(),
      updateTime: (row._updated_at as Date).toISOString(),
    };
  }

  private ruleContext(auth: AuthUser | null, c: Queryable = this.db): RuleContext {
    const cache = new Map<string, Promise<Data | null>>();
    return {
      auth,
      load: (path) => {
        if (!cache.has(path)) {
          cache.set(
            path,
            (async () => {
              const loc = parseDocPath(path);
              const row = await this.loadRow(c, loc);
              return row ? rowToData(loc.collection, row) : null;
            })(),
          );
        }
        return cache.get(path)!;
      },
    };
  }

  private async transaction<T>(fn: (c: pg.PoolClient) => Promise<T>): Promise<T> {
    const c = await this.db.connect();
    try {
      await c.query('BEGIN');
      const result = await fn(c);
      await c.query('COMMIT');
      return result;
    } catch (e) {
      await c.query('ROLLBACK');
      throw e;
    } finally {
      c.release();
    }
  }

  // ------------------------------------------------------------ reads

  async get(auth: AuthUser | null, path: string): Promise<Doc | null> {
    const loc = parseDocPath(path);
    const row = await this.loadRow(this.db, loc);
    if (!row) {
      // Like Firestore: reading a missing document is allowed if a read of it would be.
      if (!auth && loc.collection.name !== 'Instruments' && loc.collection.name !== 'MusicStyles') {
        throw forbidden();
      }
      return null;
    }
    const doc = this.toDoc(loc.collection, row);
    const ctx = this.ruleContext(auth);
    if (!(await rules[loc.collection.name].read(ctx, loc, doc.data))) throw forbidden();
    return { ...doc, data: redactData(ctx, loc, doc.data) };
  }

  // ------------------------------------------------------------ writes

  /**
   * set:    create or replace          (Firestore set)
   * merge:  create or deep-merge       (Firestore set with merge: true)
   * update: update an existing doc     (Firestore update; 404 when missing)
   * create: create, fail if it exists  (Firestore create / add)
   */
  async write(
    auth: AuthUser | null,
    path: string,
    patch: unknown,
    mode: WriteMode | 'create',
  ): Promise<Doc> {
    const loc = parseDocPath(path);
    const doc = await this.transaction(async (c) => {
      const row = await this.loadRow(c, loc, true);
      if (mode === 'update' && !row) throw notFound(`No document to update: ${loc.path}`);
      if (mode === 'create' && row) throw conflict(`Document already exists: ${loc.path}`);

      const before = row ? rowToData(loc.collection, row) : null;
      const after = applyWrite(before, patch, mode === 'create' ? 'set' : mode);
      const ctx = this.ruleContext(auth, c);
      if (!(await rules[loc.collection.name].write(ctx, loc, before, after))) throw forbidden();

      return this.toDoc(loc.collection, await upsertRow(c, loc, after));
    });
    this.emit(loc, doc);
    return doc;
  }

  /** Firestore add(): creates a document with a new random id. */
  async add(auth: AuthUser | null, coll: CollectionLocation, data: unknown): Promise<Doc> {
    if (coll.collection.parent && !coll.parentId) {
      throw badRequest(`"${coll.collection.name}" needs a parent document path.`);
    }
    return this.write(auth, docPath(coll.collection, newId(), coll.parentId), data, 'create');
  }

  async delete(auth: AuthUser | null, path: string): Promise<void> {
    const loc = parseDocPath(path);
    const deleted = await this.transaction(async (c) => {
      const row = await this.loadRow(c, loc, true);
      if (!row) {
        if (!auth) throw forbidden();
        return false; // deleting a missing document is a no-op, like Firestore
      }
      const before = rowToData(loc.collection, row);
      const ctx = this.ruleContext(auth, c);
      if (!(await rules[loc.collection.name].write(ctx, loc, before, null))) throw forbidden();
      const key = this.whereKey(loc);
      await c.query(`DELETE FROM ${q(loc.collection.table)} WHERE ${key.sql}`, key.params);
      return true;
    });
    if (deleted) this.emit(loc, null);
  }

  /**
   * Writes without rule checks: only for the server's own changes (premium
   * after a verified payment, Stripe account ids, account deletion cleanup).
   */
  async adminWrite(path: string, patch: unknown, mode: WriteMode): Promise<Doc> {
    const loc = parseDocPath(path);
    const doc = await this.transaction(async (c) => {
      const row = await this.loadRow(c, loc, true);
      if (mode === 'update' && !row) throw notFound(`No document to update: ${loc.path}`);
      const before = row ? rowToData(loc.collection, row) : null;
      const after = applyWrite(before, patch, mode);
      return this.toDoc(loc.collection, await upsertRow(c, loc, after));
    });
    this.emit(loc, doc);
    return doc;
  }

  /** Deletes without rule checks (server-side cleanup, e.g. account deletion). */
  async adminDelete(path: string): Promise<void> {
    const loc = parseDocPath(path);
    const key = this.whereKey(loc);
    const { rowCount } = await this.db.query(
      `DELETE FROM ${q(loc.collection.table)} WHERE ${key.sql}`,
      key.params,
    );
    if (rowCount) this.emit(loc, null);
  }

  private emit(loc: DocLocation, doc: Doc | null) {
    const event: ChangeEvent = {
      path: loc.path,
      collection: loc.collection.name,
      parentId: loc.parentId,
      doc,
    };
    this.events.emit('change', event);
  }

  // ------------------------------------------------------------ queries

  /** Private fields can't be used to filter other users' documents (e.g. probe emails). */
  private checkPrivateFilters(spec: QuerySpec) {
    const hidden = rules[spec.target.collection.name].privateFields ?? [];
    const used = [...spec.where.map((w) => w.field), ...spec.orderBy.map((o) => o.field)];
    if (used.some((f) => hidden.includes(f))) {
      throw forbidden(`Queries can't use private fields (${hidden.join(', ')}).`);
    }
  }

  async query(auth: AuthUser | null, spec: QuerySpec): Promise<Doc[]> {
    this.checkPrivateFilters(spec);
    const { sql, params } = buildQuery(spec);
    const { rows } = await this.db.query(sql, params);
    return this.filterReadable(auth, spec.target.collection, rows);
  }

  async count(auth: AuthUser | null, spec: QuerySpec): Promise<number> {
    const r = rules[spec.target.collection.name];
    // When reading doesn't depend on the document, Postgres can count directly.
    if (r.readAll) {
      this.checkPrivateFilters(spec);
      if (!(await r.read(this.ruleContext(auth), null as never, {}))) return 0;
      const { sql, params } = buildQuery(spec);
      const { rows } = await this.db.query<{ n: number }>(
        `SELECT count(*)::int AS n FROM (${sql}) t`,
        params,
      );
      return rows[0].n;
    }
    return (await this.query(auth, spec)).length;
  }

  /** Drops documents the user may not read (instead of failing the whole query). */
  async filterReadable(
    auth: AuthUser | null,
    coll: CollectionDef,
    rows: Record<string, unknown>[],
  ): Promise<Doc[]> {
    const ctx = this.ruleContext(auth);
    const out: Doc[] = [];
    for (const row of rows) {
      const doc = this.toDoc(coll, row);
      const loc = parseDocPath(doc.path);
      if (await rules[coll.name].read(ctx, loc, doc.data)) {
        out.push({ ...doc, data: redactData(ctx, loc, doc.data) });
      }
    }
    return out;
  }

  /** Checks whether `auth` may read `doc` (used by realtime listeners). */
  async canRead(auth: AuthUser | null, doc: Doc): Promise<boolean> {
    const loc = parseDocPath(doc.path);
    return rules[loc.collection.name].read(this.ruleContext(auth), loc, doc.data);
  }
}

/**
 * Inserts or replaces a document row (no access rules). Optional `times`
 * keep the original create/update times (used by the Firebase import).
 */
export async function upsertRow(
  c: Queryable,
  loc: DocLocation,
  data: Data,
  times?: { createTime?: Date; updateTime?: Date },
): Promise<Record<string, unknown>> {
  const columns = dataToColumns(loc.collection, data);
  if (loc.collection.parent) columns.parent_id = loc.parentId;
  columns.id = loc.id;
  if (times?.createTime) columns._created_at = times.createTime;
  if (times?.updateTime) columns._updated_at = times.updateTime;
  const names = Object.keys(columns);
  const pk = loc.collection.parent ? ['parent_id', 'id'] : ['id'];
  const updates = names
    .filter((n) => !pk.includes(n) && n !== '_created_at')
    .map((n) => `${q(n)} = EXCLUDED.${q(n)}`);
  if (!times?.updateTime) updates.push('_updated_at = now()');
  const { rows } = await c.query(
    `INSERT INTO ${q(loc.collection.table)} (${names.map(q).join(', ')})
     VALUES (${names.map((_, i) => `$${i + 1}`).join(', ')})
     ON CONFLICT (${pk.map(q).join(', ')}) DO UPDATE SET ${updates.join(', ')}
     RETURNING *`,
    Object.values(columns),
  );
  return rows[0];
}

// ------------------------------------------------------------ query building

export type WhereOp =
  | '=='
  | '!='
  | '<'
  | '<='
  | '>'
  | '>='
  | 'array-contains'
  | 'array-contains-any'
  | 'in'
  | 'not-in';

export interface QuerySpec {
  target: CollectionLocation;
  where: { field: string; op: WhereOp; value: Wire }[];
  orderBy: { field: string; direction: 'asc' | 'desc' }[];
  limit?: number;
  offset?: number;
}

const PG_ARRAY_TYPE: Partial<Record<FieldDef['type'], string>> = {
  string: 'text[]',
  ref: 'text[]',
  number: 'double precision[]',
  int: 'bigint[]',
  bool: 'boolean[]',
  timestamp: 'timestamptz[]',
};

const elementDef = (def: FieldDef): FieldDef | null =>
  def.type === 'ref[]'
    ? { column: def.column, type: 'ref' }
    : def.type === 'string[]'
      ? { column: def.column, type: 'string' }
      : null;

function fieldDef(coll: CollectionDef, field: string): FieldDef {
  const def = coll.fields[field];
  if (!def) throw badRequest(`Cannot query on unknown field "${field}" of ${coll.name}.`);
  return def;
}

export function buildQuery(spec: QuerySpec): { sql: string; params: unknown[] } {
  const coll = spec.target.collection;
  const params: unknown[] = [];
  const p = (v: unknown) => {
    params.push(v);
    return `$${params.length}`;
  };
  const conds: string[] = [];
  if (spec.target.parentId) conds.push(`parent_id = ${p(spec.target.parentId)}`);

  for (const { field, op, value } of spec.where) {
    validateWire(value, `where ${field}`);
    const def = fieldDef(coll, field);
    const col = q(def.column);
    const elem = elementDef(def);
    const list = () => {
      if (!Array.isArray(value)) throw badRequest(`"${op}" on "${field}" needs a list value.`);
      if (value.length > 30) throw badRequest(`"${op}" supports at most 30 values.`);
      return value;
    };
    switch (op) {
      case '==':
        conds.push(value === null ? `${col} IS NULL` : `${col} = ${p(toColumn(field, def, value))}`);
        break;
      case '!=':
        conds.push(
          value === null
            ? `${col} IS NOT NULL`
            : `${col} IS NOT NULL AND ${col} <> ${p(toColumn(field, def, value))}`,
        );
        break;
      case '<':
      case '<=':
      case '>':
      case '>=':
        if (elem || def.type === 'json') throw badRequest(`"${op}" is not supported on "${field}".`);
        conds.push(`${col} ${op} ${p(toColumn(field, def, value))}`);
        break;
      case 'array-contains':
        if (elem) {
          conds.push(`${p(toColumn(field, elem, value))} = ANY(${col})`);
        } else if (def.type === 'json') {
          conds.push(
            `EXISTS (SELECT 1 FROM jsonb_array_elements(CASE WHEN jsonb_typeof(${col}) = 'array'
               THEN ${col} ELSE '[]'::jsonb END) e WHERE e = ${p(JSON.stringify(value))}::jsonb)`,
          );
        } else {
          throw badRequest(`"array-contains" needs a list field, "${field}" is not one.`);
        }
        break;
      case 'array-contains-any': {
        if (!elem) throw badRequest(`"array-contains-any" needs a list field, "${field}" is not one.`);
        const values = list().map((v) => toColumn(field, elem, v));
        conds.push(`${col} && ${p(values)}::text[]`);
        break;
      }
      case 'in':
      case 'not-in': {
        const pgType = PG_ARRAY_TYPE[def.type];
        if (!pgType) throw badRequest(`"${op}" is not supported on "${field}".`);
        const values = list().map((v) => toColumn(field, def, v));
        conds.push(
          op === 'in'
            ? `${col} = ANY(${p(values)}::${pgType})`
            : `${col} IS NOT NULL AND ${col} <> ALL(${p(values)}::${pgType})`,
        );
        break;
      }
      default:
        throw badRequest(`Unknown operator "${op}".`);
    }
  }

  const order: string[] = [];
  for (const { field, direction } of spec.orderBy) {
    const def = fieldDef(coll, field);
    if (def.type === 'json') throw badRequest(`Cannot order by "${field}".`);
    // Firestore leaves out documents that do not have the ordered field.
    conds.push(`${q(def.column)} IS NOT NULL`);
    order.push(`${q(def.column)} ${direction === 'desc' ? 'DESC' : 'ASC'}`);
  }
  if (coll.parent) order.push('parent_id ASC');
  order.push('id ASC');

  let sql = `SELECT * FROM ${q(coll.table)}`;
  if (conds.length) sql += ` WHERE ${conds.join(' AND ')}`;
  sql += ` ORDER BY ${order.join(', ')}`;
  const limit = Math.min(spec.limit ?? MAX_LIMIT, MAX_LIMIT);
  sql += ` LIMIT ${p(limit)}`;
  if (spec.offset) sql += ` OFFSET ${p(spec.offset)}`;
  return { sql, params };
}
