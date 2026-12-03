/**
 * Access rules (replace firestore.rules, which allowed anyone to read and
 * write everything). Every rule receives the signed-in user (or null).
 *
 *  - read:    may the user see this document?
 *  - redact:  fields removed from documents the user may see but does not own.
 *  - write:   may the user change `before` into `after`?
 *             before === null -> create, after === null -> delete.
 *  - readAll: true when `read` does not depend on the document (lets counts run in SQL).
 *
 * Fields that only the server may change (premium status, payment results)
 * are listed in SERVER_ONLY and refused for every client write.
 */
import type { AuthUser } from './auth/tokens.ts';
import type { DocLocation } from './paths.ts';
import { canonical, isRef, type Data, type Wire } from './values.ts';

export interface RuleContext {
  auth: AuthUser | null;
  /** Loads another document's data (used to check chat membership). */
  load: (path: string) => Promise<Data | null>;
}

type ReadRule = (ctx: RuleContext, loc: DocLocation, data: Data) => boolean | Promise<boolean>;
type WriteRule = (
  ctx: RuleContext,
  loc: DocLocation,
  before: Data | null,
  after: Data | null,
) => boolean | Promise<boolean>;

export interface Rules {
  read: ReadRule;
  write: WriteRule;
  redact?: (ctx: RuleContext, loc: DocLocation) => string[];
  readAll?: boolean;
  /** Fields that may not be used in queries by other users (they would leak private data). */
  privateFields?: string[];
}

const me = (ctx: RuleContext) => (ctx.auth ? `User/${ctx.auth.uid}` : null);
const signedIn = (ctx: RuleContext) => ctx.auth !== null;
const refPath = (v: Wire | undefined) => (isRef(v) ? v.$ref : null);
const refList = (v: Wire | undefined) =>
  Array.isArray(v) ? v.filter(isRef).map((r) => r.$ref) : [];
const same = (a: Wire | undefined, b: Wire | undefined) =>
  (a === undefined ? undefined : canonical(a)) === (b === undefined ? undefined : canonical(b));

/** Fields no client may set or change; the server sets them after a verified payment. */
export const SERVER_ONLY: Record<string, string[]> = {
  Post: ['isPremium', 'premiumDateEnd'],
  Advertisement: ['isPremium', 'premiumDateEnd'],
  Artist: ['stripeAccountID', 'stripeChargesEnable'],
};

/** Keys whose values differ between before and after. */
function changedKeys(before: Data, after: Data): string[] {
  const keys = new Set([...Object.keys(before), ...Object.keys(after)]);
  return [...keys].filter((k) => !same(before[k], after[k]));
}

const onlyChanged = (before: Data, after: Data, allowed: string[]) =>
  changedKeys(before, after).every((k) => allowed.includes(k));

/**
 * True when every element added to or removed from the list `field` belongs
 * to the user (as decided by `ownedByMe`). Used for likes, comments, ratings.
 */
function listChangesAreMine(
  before: Data,
  after: Data,
  field: string,
  ownedByMe: (element: Wire) => boolean,
): boolean {
  const a = Array.isArray(before[field]) ? (before[field] as Wire[]) : [];
  const b = Array.isArray(after[field]) ? (after[field] as Wire[]) : [];
  const count = (list: Wire[]) => {
    const m = new Map<string, number>();
    for (const e of list) m.set(canonical(e), (m.get(canonical(e)) ?? 0) + 1);
    return m;
  };
  const ca = count(a);
  const cb = count(b);
  const keys = new Set([...ca.keys(), ...cb.keys()]);
  for (const k of keys) {
    if ((ca.get(k) ?? 0) === (cb.get(k) ?? 0)) continue;
    const element = (a.find((e) => canonical(e) === k) ?? b.find((e) => canonical(e) === k))!;
    if (!ownedByMe(element)) return false;
  }
  return true;
}

/** Server-only fields must not be set on create nor changed on update. */
function touchesServerOnly(collection: string, before: Data | null, after: Data | null): boolean {
  const fields = SERVER_ONLY[collection] ?? [];
  if (!after) return false;
  return fields.some((f) =>
    before ? !same(before[f], after[f]) : after[f] !== undefined && after[f] !== null && after[f] !== false,
  );
}

const authorOf = (comment: Wire): string | null =>
  comment && typeof comment === 'object' && !Array.isArray(comment)
    ? refPath((comment as Record<string, Wire>).authorRef)
    : null;

/** Rating = {avaliation, comments: {authorRef, commentString}}. */
const ratingAuthor = (rating: Wire): string | null =>
  rating && typeof rating === 'object' && !Array.isArray(rating)
    ? authorOf((rating as Record<string, Wire>).comments)
    : null;

/** Documents owned through a `user` reference field (Post, Advertisement). */
function ownedByUserField(others: (ctx: RuleContext, before: Data, after: Data) => boolean): Rules {
  return {
    read: signedIn,
    readAll: true,
    write: (ctx, loc, before, after) => {
      const uid = me(ctx);
      if (!uid) return false;
      if (touchesServerOnly(loc.collection.name, before, after)) return false;
      if (!before) return refPath(after!.user) === uid;
      if (!after) return refPath(before.user) === uid;
      if (refPath(before.user) === uid) return refPath(after.user) === uid;
      return others(ctx, before, after);
    },
  };
}

const isChatMember = async (ctx: RuleContext, chatPath: string | null) => {
  if (!chatPath || !ctx.auth) return false;
  const chat = await ctx.load(chatPath);
  return !!chat && refList(chat.users).includes(me(ctx)!);
};

const readOnlyCatalog: Rules = {
  read: () => true,
  readAll: true,
  // Managed by admins (seed / migration scripts), not by the app.
  write: () => false,
};

/** Sub-collections of User/{uid}: only that user writes. */
const ownedByParent: Rules = {
  read: signedIn,
  readAll: true,
  write: (ctx, loc, before, after) =>
    !!ctx.auth &&
    loc.parentId === ctx.auth.uid &&
    !touchesServerOnly(loc.collection.name, before, after),
};

export const rules: Record<string, Rules> = {
  User: {
    read: signedIn,
    readAll: true,
    // Email and phone are only visible to their owner.
    redact: (ctx, loc) => (ctx.auth?.uid === loc.id ? [] : ['email', 'phone_number']),
    privateFields: ['email', 'phone_number'],
    write: (ctx, loc, before, after) => {
      if (!ctx.auth) return false;
      if (loc.id === ctx.auth.uid) return true;
      // Other users may only add or remove their own rating.
      return (
        !!before &&
        !!after &&
        onlyChanged(before, after, ['ratings']) &&
        listChangesAreMine(before, after, 'ratings', (r) => ratingAuthor(r) === me(ctx))
      );
    },
  },
  Artist: ownedByParent,
  Buyer: ownedByParent,
  Instruments: readOnlyCatalog,
  MusicStyles: readOnlyCatalog,
  // Anyone signed in may like or comment on a post, but only as themselves.
  Post: ownedByUserField(
    (ctx, before, after) =>
      onlyChanged(before, after, ['likes', 'comments']) &&
      listChangesAreMine(before, after, 'likes', (l) => refPath(l) === me(ctx)) &&
      listChangesAreMine(before, after, 'comments', (c) => authorOf(c) === me(ctx)),
  ),
  Advertisement: ownedByUserField(() => false),
  chats: {
    read: (ctx, _loc, data) => !!ctx.auth && refList(data.users).includes(me(ctx)!),
    write: (ctx, _loc, before, after) => {
      const uid = me(ctx);
      if (!uid) return false;
      if (!before) return refList(after!.users).includes(uid);
      if (!refList(before.users).includes(uid)) return false;
      // Deleting a conversation would erase it for everyone: members leave instead.
      if (!after) return false;
      // Members may invite people, but only remove themselves.
      for (const field of ['users', 'activeUsers']) {
        const removed = refList(before[field]).filter((u) => !refList(after[field]).includes(u));
        if (removed.some((u) => u !== uid)) return false;
      }
      return true;
    },
  },
  chat_messages: {
    read: (ctx, _loc, data) => isChatMember(ctx, refPath(data.chat)),
    write: async (ctx, _loc, before, after) => {
      const uid = me(ctx);
      if (!uid) return false;
      if (!before) {
        const proposal = after!.proposal as Record<string, Wire> | undefined;
        if (proposal && (proposal.artist_agree === true || proposal.paid !== undefined)) {
          return false; // a new proposal can't arrive already accepted or paid
        }
        return refPath(after!.user) === uid && isChatMember(ctx, refPath(after!.chat));
      }
      if (!after) return refPath(before.user) === uid;
      if (refPath(before.chat) !== refPath(after.chat)) return false;
      if (refPath(before.user) !== refPath(after.user)) return false;
      if (!(await isChatMember(ctx, refPath(before.chat)))) return false;
      // The author may edit their own message, but not a proposal's outcome.
      const proposalBefore = (before.proposal ?? {}) as Record<string, Wire>;
      const proposalAfter = (after.proposal ?? {}) as Record<string, Wire>;
      if (!same(proposalBefore.paid, proposalAfter.paid)) return false;
      if (refPath(before.user) === uid) {
        return same(proposalBefore.artist_agree, proposalAfter.artist_agree);
      }
      // The other member may only accept a proposal.
      const { artist_agree: agreeBefore, ...restBefore } = proposalBefore;
      const { artist_agree: agreeAfter, ...restAfter } = proposalAfter;
      return (
        onlyChanged(before, after, ['proposal']) &&
        same(restBefore, restAfter) &&
        agreeBefore !== true &&
        agreeAfter === true
      );
    },
  },
};

/** Removes the fields the user may not see. */
export function redactData(ctx: RuleContext, loc: DocLocation, data: Data): Data {
  const hidden = rules[loc.collection.name].redact?.(ctx, loc) ?? [];
  if (!hidden.length) return data;
  const out = { ...data };
  for (const f of hidden) delete out[f];
  return out;
}
