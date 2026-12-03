/**
 * Video feed ranking, in the spirit of TikTok's "For you": every request
 * scores the candidate videos for the person asking and returns the best
 * ones not shown yet.
 *
 *   score = 0.30 relevance       what they like (searches, likes, watch time,
 *                                profiles opened, favourites, own instruments)
 *         + 0.20 collaborative   liked by people who like the same videos
 *         + 0.25 quality         like and full-watch rate (smoothed for new videos)
 *         + 0.10 freshness       halves every 3 days
 *         + 0.05 proximity       creator close to the viewer
 *         + 0.10 premium         paid promotion still active
 *         + 0.25 search match    share of the searched instruments/styles it has
 *         + exploration          random nudge, bigger for videos few have seen
 *
 * then multiplied down for videos already seen/liked and the viewer's own,
 * and re-ordered so the same creator or style doesn't repeat back to back.
 * Everything here is pure (no database) so it can be tested directly.
 */

export interface LatLng {
  lat: number;
  lng: number;
}

/** A post that may be shown. Tags are instrument/style paths ("Instruments/x"). */
export interface Candidate {
  id: string;
  creator: string | null; // creator uid
  instruments: string[];
  styles: string[];
  likes: string[]; // uids
  createdAt: Date | null;
  premium: boolean; // isPremium and not expired
  creatorLocation: LatLng | null;
}

/** Feed statistics of a post: distinct viewers and full watches. */
export interface PostStats {
  views: number;
  completes: number;
}

export interface WatchEvent {
  postId: string;
  watchMs: number;
  durationMs: number | null;
  at: Date;
}

/** Everything known about the viewer. */
export interface Viewer {
  uid: string | null;
  ownTags: string[]; // instruments/styles of their artist profile
  favourites: string[]; // creator uids
  location: LatLng | null;
  searches: { tags: string[]; at: Date }[];
  watches: WatchEvent[];
  profileVisits: { postId: string; at: Date }[];
}

/** Tags and creator of posts the viewer interacted with (may not be candidates). */
export type PostInfo = Pick<Candidate, 'id' | 'creator' | 'instruments' | 'styles' | 'likes'>;

export interface FeedFilters {
  instruments: string[];
  styles: string[];
}

export interface RankOptions {
  now?: Date;
  limit?: number;
  filters?: FeedFilters;
  random?: () => number;
}

export interface Ranked {
  id: string;
  score: number;
  parts: Record<string, number>;
}

const DAY = 86_400_000;
const HOUR = 3_600_000;

const clamp = (x: number, lo = 0, hi = 1) => Math.min(hi, Math.max(lo, x));
const halfLife = (ageMs: number, half: number) => Math.pow(0.5, Math.max(0, ageMs) / half);
const tagsOf = (p: Pick<Candidate, 'instruments' | 'styles'>) => [...p.instruments, ...p.styles];

export function distanceKm(a: LatLng, b: LatLng): number {
  const rad = Math.PI / 180;
  const dLat = (b.lat - a.lat) * rad;
  const dLng = (b.lng - a.lng) * rad;
  const h =
    Math.sin(dLat / 2) ** 2 + Math.cos(a.lat * rad) * Math.cos(b.lat * rad) * Math.sin(dLng / 2) ** 2;
  return 6371 * 2 * Math.atan2(Math.sqrt(h), Math.sqrt(1 - h));
}

/**
 * How much a watch says about interest, from -1 (skipped at once) to 1.5
 * (watched more than once). Without a duration, ~15 s counts as a full watch.
 */
export function watchSignal(w: Pick<WatchEvent, 'watchMs' | 'durationMs'>): number {
  if (w.watchMs < 2000) return -1;
  const ratio = w.durationMs && w.durationMs > 0 ? w.watchMs / w.durationMs : w.watchMs / 15_000;
  if (ratio >= 1.5) return 1.5;
  if (ratio >= 0.8) return 1;
  return clamp((ratio - 0.3) * 1.4, -0.5, 1);
}

export const isComplete = (w: Pick<WatchEvent, 'watchMs' | 'durationMs'>) => watchSignal(w) >= 1;

export interface Profile {
  tags: Map<string, number>; // -1..1
  creators: Map<string, number>; // -1..1
}

/** Builds the viewer's taste from what they did, recent actions weighing more. */
export function buildProfile(viewer: Viewer, posts: Map<string, PostInfo>, now = new Date()): Profile {
  const tags = new Map<string, number>();
  const creators = new Map<string, number>();
  const add = (m: Map<string, number>, k: string | null, w: number) => {
    if (k) m.set(k, (m.get(k) ?? 0) + w);
  };
  const recent = (at: Date) => halfLife(now.getTime() - at.getTime(), 14 * DAY);

  for (const t of viewer.ownTags) add(tags, t, 1.5);
  for (const c of viewer.favourites) add(creators, c, 3);
  for (const s of viewer.searches) for (const t of s.tags) add(tags, t, 1.5 * recent(s.at));

  if (viewer.uid) {
    for (const p of posts.values()) {
      if (!p.likes.includes(viewer.uid)) continue;
      for (const t of tagsOf(p)) add(tags, t, 2);
      add(creators, p.creator, 2);
    }
  }
  for (const w of viewer.watches) {
    const p = posts.get(w.postId);
    if (!p) continue;
    const s = watchSignal(w) * recent(w.at);
    for (const t of tagsOf(p)) add(tags, t, s);
    add(creators, p.creator, s);
  }
  for (const v of viewer.profileVisits) {
    const p = posts.get(v.postId);
    if (!p) continue;
    const r = recent(v.at);
    for (const t of tagsOf(p)) add(tags, t, 0.5 * r);
    add(creators, p.creator, 1.5 * r);
  }

  const squash = (m: Map<string, number>) => new Map([...m].map(([k, v]) => [k, Math.tanh(v / 3)]));
  return { tags: squash(tags), creators: squash(creators) };
}

/**
 * "People who liked what you liked also liked": neighbours are users who
 * liked the same posts as the viewer (or posts the viewer watched fully),
 * weighted by overlap and damped for people who like everything.
 */
export function collaborative(
  uid: string | null,
  liked: Set<string>,
  posts: Iterable<PostInfo>,
): Map<string, number> {
  const all = [...posts];
  const out = new Map<string, number>();
  if (!uid || liked.size === 0) return out;

  const overlap = new Map<string, number>();
  const total = new Map<string, number>();
  for (const p of all) {
    for (const u of p.likes) {
      if (u === uid) continue;
      total.set(u, (total.get(u) ?? 0) + 1);
      if (liked.has(p.id)) overlap.set(u, (overlap.get(u) ?? 0) + 1);
    }
  }
  let max = 0;
  for (const p of all) {
    let s = 0;
    for (const u of p.likes) {
      const o = overlap.get(u);
      if (o) s += o / Math.sqrt(total.get(u)!);
    }
    // Divided by the video's popularity (cosine-like): otherwise a video
    // everyone likes would look "similar" to every taste.
    s /= Math.sqrt(p.likes.length || 1);
    if (s > 0) {
      out.set(p.id, s);
      max = Math.max(max, s);
    }
  }
  for (const [k, v] of out) out.set(k, v / max);
  return out;
}

/**
 * Like and full-watch rate per viewer, smoothed towards an average video
 * (0.5) so a new video isn't judged on 2 views, plus some social proof.
 */
export function quality(likes: number, stats: PostStats | undefined): number {
  const views = Math.max(stats?.views ?? 0, likes);
  const rate = (likes + 0.5 * (stats?.completes ?? 0) + 2.5) / (views + 5);
  return 0.6 * clamp(rate) + 0.4 * clamp(Math.log1p(likes) / Math.log1p(50));
}

export function rankFeed(
  candidates: Candidate[],
  viewer: Viewer,
  context: {
    stats: Map<string, PostStats>;
    /** Posts the viewer interacted with, for the profile (candidates are added). */
    history?: Map<string, PostInfo>;
  },
  options: RankOptions = {},
): Ranked[] {
  const now = options.now ?? new Date();
  const random = options.random ?? Math.random;
  const limit = options.limit ?? 10;
  const filterTags = [...(options.filters?.instruments ?? []), ...(options.filters?.styles ?? [])];

  const known = new Map(context.history ?? []);
  for (const c of candidates) known.set(c.id, c);
  const profile = buildProfile(viewer, known, now);

  // Seen recently, and liked / fully watched (what collaborative starts from).
  const seen = new Map<string, boolean>(); // id -> watched fully
  const liked = new Set<string>();
  for (const w of viewer.watches) {
    if (now.getTime() - w.at.getTime() > 3 * DAY) continue;
    seen.set(w.postId, (seen.get(w.postId) ?? false) || isComplete(w));
  }
  for (const w of viewer.watches) if (isComplete(w)) liked.add(w.postId);
  if (viewer.uid) for (const p of known.values()) if (p.likes.includes(viewer.uid)) liked.add(p.id);
  const cf = collaborative(viewer.uid, liked, known.values());

  const scored: (Ranked & { c: Candidate })[] = candidates.map((c) => {
    const tags = tagsOf(c);
    const affs = tags.map((t) => profile.tags.get(t) ?? 0);
    const tagAff = affs.length ? 0.6 * Math.max(...affs) + 0.4 * (affs.reduce((a, b) => a + b, 0) / affs.length) : 0;
    const creatorAff = (c.creator && profile.creators.get(c.creator)) || 0;
    const stats = context.stats.get(c.id);

    const parts: Record<string, number> = {
      relevance: clamp((0.75 * tagAff + 0.25 * creatorAff + 1) / 2),
      collaborative: cf.get(c.id) ?? 0,
      quality: quality(c.likes.length, stats),
      freshness: c.createdAt ? halfLife(now.getTime() - c.createdAt.getTime(), 72 * HOUR) : 0.3,
      proximity:
        viewer.location && c.creatorLocation
          ? 1 / (1 + distanceKm(viewer.location, c.creatorLocation) / 30)
          : 0,
      premium: c.premium ? 1 : 0,
      searchMatch: filterTags.length ? tags.filter((t) => filterTags.includes(t)).length / filterTags.length : 0,
      exploration: ((stats?.views ?? 0) < 10 ? 0.08 : 0) * random() + 0.04 * random(),
    };
    let score =
      0.3 * parts.relevance +
      0.2 * parts.collaborative +
      0.25 * parts.quality +
      0.1 * parts.freshness +
      0.05 * parts.proximity +
      0.1 * parts.premium +
      0.25 * parts.searchMatch +
      parts.exploration;

    // Push down what they've seen, already liked, or made themselves.
    let penalty = 1;
    if (seen.has(c.id)) penalty *= seen.get(c.id) ? 0.25 : 0.5;
    if (viewer.uid && c.likes.includes(viewer.uid)) penalty *= 0.3;
    if (viewer.uid && c.creator === viewer.uid) penalty *= 0.3;
    parts.penalty = penalty;
    score *= penalty;
    return { id: c.id, score, parts, c };
  });

  // Greedy re-rank for variety: no creator twice within 3, no same style back to back.
  const pool = scored.sort((a, b) => b.score - a.score);
  const out: Ranked[] = [];
  const picked: Candidate[] = [];
  while (out.length < limit && pool.length) {
    let best = 0;
    let bestScore = -Infinity;
    for (let i = 0; i < pool.length; i++) {
      const { c, score } = pool[i];
      if (score <= bestScore) break; // sorted: nothing further can win
      let s = score;
      if (c.creator && picked.slice(-2).some((p) => p.creator === c.creator)) s *= 0.6;
      const prev = picked[picked.length - 1];
      if (prev && c.styles.length && c.styles[0] === prev.styles[0]) s *= 0.85;
      if (s > bestScore) {
        bestScore = s;
        best = i;
      }
    }
    const [chosen] = pool.splice(best, 1);
    picked.push(chosen.c);
    out.push({ id: chosen.id, score: bestScore, parts: chosen.parts });
  }
  return out;
}
