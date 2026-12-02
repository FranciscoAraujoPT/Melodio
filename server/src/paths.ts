import { randomInt } from 'node:crypto';
import { collections, type CollectionDef } from './schema.ts';
import { badRequest } from './errors.ts';

export interface DocLocation {
  collection: CollectionDef;
  id: string;
  /** Parent document id, for sub-collections. */
  parentId?: string;
  path: string;
}

export interface CollectionLocation {
  collection: CollectionDef;
  parentId?: string;
}

const ID_RE = /^(?!\.\.?$)[^/\s]{1,256}$/;

function checkId(id: string) {
  if (!ID_RE.test(id)) throw badRequest(`Invalid document id "${id}".`);
}

function lookup(name: string): CollectionDef {
  const def = collections[name];
  if (!def) throw badRequest(`Unknown collection "${name}".`);
  return def;
}

function split(path: string): string[] {
  const segs = path.replace(/^\/+|\/+$/g, '').split('/');
  if (segs.some((s) => s === '')) throw badRequest(`Invalid path "${path}".`);
  return segs;
}

/** Parses 'Coll/id' or 'Parent/pid/Coll/id'. */
export function parseDocPath(path: string): DocLocation {
  const segs = split(path);
  if (segs.length === 2) {
    const collection = lookup(segs[0]);
    if (collection.parent) {
      throw badRequest(`"${collection.name}" is a sub-collection of "${collection.parent}".`);
    }
    checkId(segs[1]);
    return { collection, id: segs[1], path: segs.join('/') };
  }
  if (segs.length === 4) {
    const collection = lookup(segs[2]);
    if (collection.parent !== segs[0]) {
      throw badRequest(`"${segs[2]}" is not a sub-collection of "${segs[0]}".`);
    }
    checkId(segs[1]);
    checkId(segs[3]);
    return { collection, id: segs[3], parentId: segs[1], path: segs.join('/') };
  }
  throw badRequest(`Invalid document path "${path}".`);
}

/**
 * Parses 'Coll' or 'Parent/pid/Coll'. A bare sub-collection name ('Artist')
 * means a collection-group query across all parents.
 */
export function parseCollectionPath(path: string): CollectionLocation {
  const segs = split(path);
  if (segs.length === 1) return { collection: lookup(segs[0]) };
  if (segs.length === 3) {
    const collection = lookup(segs[2]);
    if (collection.parent !== segs[0]) {
      throw badRequest(`"${segs[2]}" is not a sub-collection of "${segs[0]}".`);
    }
    checkId(segs[1]);
    return { collection, parentId: segs[1] };
  }
  throw badRequest(`Invalid collection path "${path}".`);
}

export function docPath(collection: CollectionDef, id: string, parentId?: string): string {
  return collection.parent
    ? `${collection.parent}/${parentId}/${collection.name}/${id}`
    : `${collection.name}/${id}`;
}

const ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

/** 20-character random id, same shape as Firestore auto ids. */
export function newId(): string {
  let id = '';
  for (let i = 0; i < 20; i++) id += ALPHABET[randomInt(ALPHABET.length)];
  return id;
}
