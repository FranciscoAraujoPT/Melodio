/**
 * Personalised video feed (ranking in src/feed/ranking.ts).
 *
 *   POST /v1/feed         {filters?, exclude?, limit?, explain?} -> {docs, ranking?}
 *     filters: {instruments?: ["Instruments/x"], styles?: ["MusicStyles/y"],
 *               location?: {lat, lng}, radiusKm?}
 *     exclude: ids of posts already shown in this session (paging)
 *     explain: true adds each video's score and its parts (for checking)
 *   POST /v1/feed/events  {events: [{kind: "watch", post, watchMs, durationMs?}
 *                                  | {kind: "profile", post}]}
 *
 * Searches (filters with instruments/styles on a first page) are recorded
 * automatically so they shape the next feeds.
 */
import type { FastifyInstance } from 'fastify';
import type { Db } from '../db/pool.ts';
import { badRequest } from '../errors.ts';
import { collections } from '../schema.ts';
import type { Store } from '../store.ts';
import {
  distanceKm,
  rankFeed,
  type Candidate,
  type LatLng,
  type PostInfo,
  type PostStats,
  type Viewer,
} from '../feed/ranking.ts';
import { requireAuth } from './auth.ts';

const MAX_CANDIDATES = 1000;
const ID = /^[A-Za-z0-9_-]{1,128}$/;
const TAG = /^(Instruments|MusicStyles)\/[A-Za-z0-9_-]{1,128}$/;

const uidOf = (ref: unknown) =>
  typeof ref === 'string' && ref.startsWith('User/') ? ref.slice(5) : null;

/** Reads {latlng: {$geo: {lat, lng}}} from a stored location. */
function latLngOf(location: unknown): LatLng | null {
  const geo = (location as { latlng?: { $geo?: LatLng } } | null)?.latlng?.$geo;
  return geo && typeof geo.lat === 'number' && typeof geo.lng === 'number' ? geo : null;
}

function stringList(v: unknown, name: string, re: RegExp, max: number): string[] {
  if (v === undefined || v === null) return [];
  if (!Array.isArray(v) || v.length > max || !v.every((e) => typeof e === 'string' && re.test(e))) {
    throw badRequest(`"${name}" must be a list of at most ${max} ids.`);
  }
  return v as string[];
}

function parseFeedBody(body: unknown) {
  const b = (body ?? {}) as Record<string, unknown>;
  const f = (b.filters ?? {}) as Record<string, unknown>;
  const instruments = stringList(f.instruments, 'filters.instruments', TAG, 50);
  const styles = stringList(f.styles, 'filters.styles', TAG, 50);
  const location = f.location == null ? null : latLngOf({ latlng: { $geo: f.location } });
  if (f.location != null && !location) throw badRequest('"filters.location" must be {lat, lng}.');
  const radiusKm = typeof f.radiusKm === 'number' && f.radiusKm > 0 ? f.radiusKm : null;
  const exclude = stringList(b.exclude, 'exclude', ID, 2000);
  const limit = typeof b.limit === 'number' ? Math.min(20, Math.max(1, Math.floor(b.limit))) : 5;
  const explain = b.explain === true;
  return { instruments, styles, location, radiusKm, exclude, limit, explain };
}

type Row = Record<string, unknown>;

const info = (r: Row): PostInfo => ({
  id: r.id as string,
  creator: uidOf(r.user),
  instruments: (r.instruments as string[] | null) ?? [],
  styles: (r.styles as string[] | null) ?? [],
  likes: ((r.likes as string[] | null) ?? []).map(uidOf).filter((u): u is string => !!u),
});

async function loadViewer(db: Db, uid: string | null): Promise<{ viewer: Viewer; history: Map<string, PostInfo> }> {
  const viewer: Viewer = {
    uid,
    ownTags: [],
    favourites: [],
    location: null,
    searches: [],
    watches: [],
    profileVisits: [],
  };
  const history = new Map<string, PostInfo>();
  if (!uid) return { viewer, history };

  const [user, artist, events] = await Promise.all([
    db.query(`SELECT favourites, location FROM users WHERE id = $1`, [uid]),
    db.query(`SELECT instruments, music_styles FROM artists WHERE parent_id = $1`, [uid]),
    db.query(
      `SELECT kind, post_id, watch_ms, duration_ms, tags, created_at FROM feed_events
       WHERE uid = $1 AND created_at > now() - interval '90 days'
       ORDER BY created_at DESC LIMIT 1000`,
      [uid],
    ),
  ]);
  const u = user.rows[0];
  if (u) {
    viewer.favourites = ((u.favourites as string[] | null) ?? []).map(uidOf).filter((x): x is string => !!x);
    viewer.location = latLngOf(u.location);
  }
  for (const a of artist.rows) {
    viewer.ownTags.push(...((a.instruments as string[] | null) ?? []), ...((a.music_styles as string[] | null) ?? []));
  }
  for (const e of events.rows) {
    const at = e.created_at as Date;
    if (e.kind === 'search') viewer.searches.push({ tags: (e.tags as string[] | null) ?? [], at });
    else if (e.kind === 'watch') {
      viewer.watches.push({ postId: e.post_id, watchMs: e.watch_ms ?? 0, durationMs: e.duration_ms, at });
    } else if (e.kind === 'profile') viewer.profileVisits.push({ postId: e.post_id, at });
  }

  // Tags of the posts behind those events and of the posts they liked,
  // even when they aren't candidates now (e.g. outside today's search).
  const ids = [...new Set([...viewer.watches, ...viewer.profileVisits].map((w) => w.postId))];
  const { rows } = await db.query(
    `SELECT id, "user", instruments, styles, likes FROM posts
     WHERE id = ANY($1::text[]) OR $2 = ANY(likes)`,
    [ids, `User/${uid}`],
  );
  for (const r of rows) history.set(r.id, info(r));
  return { viewer, history };
}

export function registerFeedRoutes(app: FastifyInstance, deps: { db: Db; store: Store }) {
  const { db, store } = deps;

  app.post('/v1/feed', async (req) => {
    const { uid } = requireAuth(req);
    const p = parseFeedBody(req.body);

    // Videos of visible creators, matching the search (any of the instruments
    // and any of the styles asked for), not already shown in this session.
    const { rows } = await db.query(
      `SELECT p.*, u.location AS creator_location
       FROM posts p JOIN users u ON p."user" = 'User/' || u.id
       WHERE jsonb_array_length(COALESCE(p.media_content->'videos', '[]'::jsonb)) > 0
         AND u.visibility IS DISTINCT FROM false
         AND (cardinality($1::text[]) = 0 OR p.instruments && $1::text[])
         AND (cardinality($2::text[]) = 0 OR p.styles && $2::text[])
         AND NOT (p.id = ANY($3::text[]))
       ORDER BY p.created_at DESC NULLS LAST
       LIMIT ${MAX_CANDIDATES}`,
      [p.instruments, p.styles, p.exclude],
    );
    const now = new Date();
    const candidates: (Candidate & { row: Row })[] = [];
    for (const r of rows) {
      const creatorLocation = latLngOf(r.creator_location);
      if (p.location && p.radiusKm) {
        if (!creatorLocation || distanceKm(p.location, creatorLocation) > p.radiusKm) continue;
      }
      const end = r.premium_date_end as Date | null;
      candidates.push({
        ...info(r),
        createdAt: (r.created_at as Date | null) ?? null,
        premium: r.is_premium === true && (!end || end > now),
        creatorLocation,
        row: r,
      });
    }

    const [{ viewer, history }, statsRows] = await Promise.all([
      loadViewer(db, uid),
      db.query(
        `SELECT post_id,
                count(DISTINCT uid)::int AS views,
                count(*) FILTER (WHERE watch_ms >= 2000 AND (
                  (duration_ms > 0 AND watch_ms >= 0.8 * duration_ms) OR
                  (COALESCE(duration_ms, 0) = 0 AND watch_ms >= 12000)))::int AS completes
         FROM feed_events WHERE kind = 'watch' AND post_id = ANY($1::text[])
         GROUP BY post_id`,
        [candidates.map((c) => c.id)],
      ),
    ]);
    const stats = new Map<string, PostStats>(
      statsRows.rows.map((s) => [s.post_id, { views: s.views, completes: s.completes }]),
    );

    // A new search shapes the following feeds.
    const searched = [...p.instruments, ...p.styles];
    if (uid && searched.length && p.exclude.length === 0) {
      await db.query(`INSERT INTO feed_events (uid, kind, tags) VALUES ($1, 'search', $2)`, [uid, searched]);
      viewer.searches.unshift({ tags: searched, at: now });
    }

    const ranked = rankFeed(candidates, viewer, { stats, history }, {
      now,
      limit: p.limit,
      filters: { instruments: p.instruments, styles: p.styles },
    });
    const byId = new Map(candidates.map((c) => [c.id, c.row]));
    const docs = await store.filterReadable(
      req.auth,
      collections.Post,
      ranked.map((r) => byId.get(r.id)!),
    );
    if (!p.explain) return { docs };
    const round = (x: number) => Math.round(x * 1000) / 1000;
    return {
      docs,
      ranking: ranked.map((r) => ({
        id: r.id,
        title: byId.get(r.id)!.title,
        score: round(r.score),
        parts: Object.fromEntries(Object.entries(r.parts).map(([k, v]) => [k, round(v)])),
      })),
    };
  });

  app.post('/v1/feed/events', async (req) => {
    const { uid } = requireAuth(req);
    const events = (req.body as { events?: unknown } | null)?.events;
    if (!Array.isArray(events) || events.length === 0 || events.length > 50) {
      throw badRequest('"events" must be a list of 1 to 50 events.');
    }
    const ms = (v: unknown) =>
      typeof v === 'number' && Number.isFinite(v) && v >= 0 ? Math.min(Math.round(v), 3_600_000) : null;
    const values: unknown[] = [];
    const tuples: string[] = [];
    for (const e of events as Record<string, unknown>[]) {
      const post = e?.post;
      if (typeof post !== 'string' || !ID.test(post)) throw badRequest('Each event needs a "post" id.');
      if (e.kind === 'watch') {
        const watch = ms(e.watchMs);
        if (watch === null) throw badRequest('"watchMs" must be a number of milliseconds.');
        values.push(uid, 'watch', post, watch, ms(e.durationMs) || null);
      } else if (e.kind === 'profile') {
        values.push(uid, 'profile', post, null, null);
      } else {
        throw badRequest('"kind" must be "watch" or "profile".');
      }
      const n = values.length;
      tuples.push(`($${n - 4}, $${n - 3}, $${n - 2}, $${n - 1}, $${n})`);
    }
    await db.query(
      `INSERT INTO feed_events (uid, kind, post_id, watch_ms, duration_ms) VALUES ${tuples.join(', ')}`,
      values,
    );
    // Keep half a year of history.
    await db.query(`DELETE FROM feed_events WHERE uid = $1 AND created_at < now() - interval '180 days'`, [uid]);
    return { ok: true };
  });
}
