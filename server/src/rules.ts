/**
 * Access rules (replace firestore.rules, which allowed anyone to read and
 * write everything). Every rule receives the signed-in user (or null).
 *
 *  - read:  may the user see this document?
 *  - write: may the user change `before` into `after`?
 *           before === null -> create, after === null -> delete.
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

interface Rules {
  read: ReadRule;
  write: WriteRule;
}

const me = (ctx: RuleContext) => (ctx.auth ? `User/${ctx.auth.uid}` : null);
const signedIn = (ctx: RuleContext) => ctx.auth !== null;
const refPath = (v: Wire | undefined) => (isRef(v) ? v.$ref : null);
const refList = (v: Wire | undefined) =>
  Array.isArray(v) ? v.filter(isRef).map((r) => r.$ref) : [];

/** True when only `allowed` fields differ between before and after. */
function onlyChanged(before: Data, after: Data, allowed: string[]): boolean {
  const keys = new Set([...Object.keys(before), ...Object.keys(after)]);
  for (const k of keys) {
    if (allowed.includes(k)) continue;
    const a = before[k] === undefined ? undefined : canonical(before[k]);
    const b = after[k] === undefined ? undefined : canonical(after[k]);
    if (a !== b) return false;
  }
  return true;
}

/** Documents owned through a `user` reference field (Post, Advertisement). */
function ownedByUserField(othersMayChange: string[] = []): Rules {
  return {
    read: signedIn,
    write: (ctx, _loc, before, after) => {
      const uid = me(ctx);
      if (!uid) return false;
      if (!before) return refPath(after!.user) === uid;
      if (!after) return refPath(before.user) === uid;
      if (refPath(before.user) === uid) return refPath(after.user) === uid;
      return onlyChanged(before, after, othersMayChange);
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
  // Managed by admins (seed / migration scripts), not by the app.
  write: () => false,
};

/** Sub-collections of User/{uid}: only that user writes. */
const ownedByParent: Rules = {
  read: signedIn,
  write: (ctx, loc) => !!ctx.auth && loc.parentId === ctx.auth.uid,
};

export const rules: Record<string, Rules> = {
  User: {
    read: signedIn,
    write: (ctx, loc, before, after) => {
      if (!ctx.auth) return false;
      if (loc.id === ctx.auth.uid) return true;
      // Other users may only add ratings to a profile.
      return !!before && !!after && onlyChanged(before, after, ['ratings']);
    },
  },
  Artist: ownedByParent,
  Buyer: ownedByParent,
  Instruments: readOnlyCatalog,
  MusicStyles: readOnlyCatalog,
  // Anyone signed in may like or comment on a post.
  Post: ownedByUserField(['likes', 'comments']),
  Advertisement: ownedByUserField(),
  chats: {
    read: (ctx, _loc, data) => !!ctx.auth && refList(data.users).includes(me(ctx)!),
    write: (ctx, _loc, before, after) => {
      const uid = me(ctx);
      if (!uid) return false;
      if (!before) return refList(after!.users).includes(uid);
      return refList(before.users).includes(uid);
    },
  },
  chat_messages: {
    read: (ctx, _loc, data) => isChatMember(ctx, refPath(data.chat)),
    write: async (ctx, _loc, before, after) => {
      const uid = me(ctx);
      if (!uid) return false;
      if (!before) {
        return refPath(after!.user) === uid && isChatMember(ctx, refPath(after!.chat));
      }
      if (!after) return refPath(before.user) === uid;
      // Any member may update a message (e.g. accept a proposal), not move it.
      return (
        refPath(before.chat) === refPath(after.chat) &&
        isChatMember(ctx, refPath(before.chat))
      );
    },
  },
};
