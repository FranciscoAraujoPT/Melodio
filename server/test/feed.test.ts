/**
 * Video feed ranking: the scoring rules on their own, then the API.
 */
import { after, before, describe, it } from 'node:test';
import assert from 'node:assert/strict';
import {
  buildProfile,
  quality,
  rankFeed,
  watchSignal,
  type Candidate,
  type Viewer,
} from '../src/feed/ranking.ts';
import { call, ref, signup, startTestEnv, ts, type Session, type TestEnv } from './helpers.ts';

const NOW = new Date('2026-06-01T12:00:00Z');
const hoursAgo = (h: number) => new Date(NOW.getTime() - h * 3_600_000);
const noRandom = () => 0;

const post = (id: string, extra: Partial<Candidate> = {}): Candidate => ({
  id,
  creator: `creator-${id}`,
  instruments: [],
  styles: [],
  likes: [],
  createdAt: hoursAgo(24),
  premium: false,
  creatorLocation: null,
  ...extra,
});

const viewer = (extra: Partial<Viewer> = {}): Viewer => ({
  uid: 'me',
  ownTags: [],
  favourites: [],
  location: null,
  searches: [],
  watches: [],
  profileVisits: [],
  ...extra,
});

const order = (candidates: Candidate[], v: Viewer, stats = new Map()) =>
  rankFeed(candidates, v, { stats }, { now: NOW, random: noRandom, limit: 20 }).map((r) => r.id);

describe('ranking rules', () => {
  it('reads watch time as interest', () => {
    assert.equal(watchSignal({ watchMs: 1000, durationMs: 30_000 }), -1, 'skipped at once');
    assert.equal(watchSignal({ watchMs: 27_000, durationMs: 30_000 }), 1, 'watched to the end');
    assert.equal(watchSignal({ watchMs: 50_000, durationMs: 30_000 }), 1.5, 'watched again');
    assert.ok(watchSignal({ watchMs: 6000, durationMs: 30_000 }) < 0, 'gave up early');
    assert.equal(watchSignal({ watchMs: 16_000, durationMs: null }), 1, 'no duration: ~15 s is full');
  });

  it('puts what they searched for first', () => {
    const fado = post('fado', { styles: ['MusicStyles/fado'] });
    const rock = post('rock', { styles: ['MusicStyles/rock'] });
    const v = viewer({ searches: [{ tags: ['MusicStyles/fado'], at: hoursAgo(2) }] });
    assert.deepEqual(order([rock, fado], v), ['fado', 'rock']);
  });

  it('learns from skips and full watches', () => {
    const seenRock = post('r1', { styles: ['MusicStyles/rock'] });
    const seenFado = post('f1', { styles: ['MusicStyles/fado'] });
    const v = viewer({
      watches: [
        { postId: 'r1', watchMs: 900, durationMs: 30_000, at: hoursAgo(1) },
        { postId: 'f1', watchMs: 30_000, durationMs: 30_000, at: hoursAgo(1) },
      ],
    });
    const profile = buildProfile(v, new Map([seenRock, seenFado].map((p) => [p.id, p])), NOW);
    assert.ok(profile.tags.get('MusicStyles/fado')! > 0);
    assert.ok(profile.tags.get('MusicStyles/rock')! < 0);
    const newRock = post('r2', { styles: ['MusicStyles/rock'] });
    const newFado = post('f2', { styles: ['MusicStyles/fado'] });
    const ids = order([newRock, newFado, seenRock, seenFado], v);
    assert.ok(ids.indexOf('f2') < ids.indexOf('r2'));
  });

  it('recommends what people with the same taste liked', () => {
    const liked = post('a', { likes: ['me', 'bob'] });
    const bobAlsoLiked = post('c', { likes: ['bob'] });
    const other = post('d', { likes: ['zoe'] });
    const ids = order([other, bobAlsoLiked, liked], viewer());
    assert.ok(ids.indexOf('c') < ids.indexOf('d'));
  });

  it('pushes down videos already seen or liked, and their own', () => {
    const seen = post('seen');
    const mine = post('mine', { creator: 'me' });
    const fresh = post('fresh');
    const v = viewer({ watches: [{ postId: 'seen', watchMs: 30_000, durationMs: 30_000, at: hoursAgo(1) }] });
    assert.equal(order([seen, mine, fresh], v)[0], 'fresh');
  });

  it("doesn't judge a new video on a couple of views", () => {
    assert.ok(quality(60, { views: 100, completes: 50 }) > quality(1, { views: 1, completes: 1 }));
    assert.ok(quality(0, { views: 200, completes: 0 }) < quality(0, undefined), 'ignored by many < new');
  });

  it('gives a boost to newer and promoted videos', () => {
    const old = post('old', { createdAt: hoursAgo(24 * 30) });
    const recent = post('recent', { createdAt: hoursAgo(1) });
    assert.deepEqual(order([old, recent], viewer()), ['recent', 'old']);
    const promoted = post('promo', { createdAt: hoursAgo(24 * 30), premium: true });
    assert.equal(order([old, promoted], viewer())[0], 'promo');
  });

  it('mixes creators instead of showing one creator in a row', () => {
    const star = (id: string) => post(id, { creator: 'star', likes: ['x', 'y', 'z'], createdAt: hoursAgo(1) });
    const ids = order([star('s1'), star('s2'), star('s3'), post('other')], viewer());
    assert.ok(ids.slice(0, 3).includes('other'), ids.join(','));
  });
});

describe('feed API', () => {
  let env: TestEnv;
  let ana: Session;
  let rui: Session;
  let eva: Session;
  const video = { videos: [{ order: 0, videoUrl: 'http://x/v.mp4' }], images: [], sounds: [] };

  const addPost = async (s: Session, title: string, instruments: string[], styles: string[], hours = 5) => {
    const r = await call(env, s, 'POST', '/v1/collections/Post', {
      data: {
        title,
        user: ref(`User/${s.uid}`),
        instruments: instruments.map(ref),
        styles: styles.map(ref),
        likes: [],
        mediaContent: video,
        createdAt: ts(new Date(Date.now() - hours * 3_600_000).toISOString()),
      },
    });
    assert.equal(r.status, 201, JSON.stringify(r.body));
    return r.body.id as string;
  };
  const feed = async (s: Session | null, body: object = {}) => {
    const r = await call(env, s, 'POST', '/v1/feed', body);
    assert.equal(r.status, 200, JSON.stringify(r.body));
    return (r.body.docs as { id: string; data: { title: string } }[]).map((d) => d.data.title);
  };

  const ids: Record<string, string> = {};

  before(async () => {
    env = await startTestEnv(5495);
    ana = await signup(env, 'ana@example.com');
    rui = await signup(env, 'rui@example.com');
    eva = await signup(env, 'eva@example.com');
    for (const s of [ana, rui]) {
      await call(env, s, 'PUT', `/v1/docs/User/${s.uid}`, { data: { display_name: s.uid, visibility: true } });
    }
    await call(env, eva, 'PUT', `/v1/docs/User/${eva.uid}`, { data: { display_name: 'Eva', visibility: false } });

    ids.fado1 = await addPost(ana, 'fado1', ['Instruments/guitarra'], ['MusicStyles/fado']);
    ids.fado2 = await addPost(ana, 'fado2', ['Instruments/guitarra'], ['MusicStyles/fado']);
    ids.rock1 = await addPost(ana, 'rock1', ['Instruments/bateria'], ['MusicStyles/rock']);
    ids.rock2 = await addPost(ana, 'rock2', ['Instruments/bateria'], ['MusicStyles/rock']);
    await addPost(eva, 'hidden', ['Instruments/guitarra'], ['MusicStyles/fado']);
    const r = await call(env, ana, 'POST', '/v1/collections/Post', {
      data: { title: 'photo only', user: ref(`User/${ana.uid}`), mediaContent: { videos: [], images: [] } },
    });
    assert.equal(r.status, 201);
  });

  after(async () => env?.stop());

  it('lists only videos of visible creators', async () => {
    const titles = await feed(rui, { limit: 20 });
    assert.deepEqual(titles.sort(), ['fado1', 'fado2', 'rock1', 'rock2']);
    assert.equal((await call(env, null, 'POST', '/v1/feed', {})).status, 401);
  });

  it('filters by instruments and styles, and pages without repeats', async () => {
    assert.deepEqual((await feed(rui, { filters: { styles: ['MusicStyles/rock'] }, limit: 20 })).sort(), [
      'rock1',
      'rock2',
    ]);
    const first = await feed(ana, { limit: 2 });
    const firstIds = first.map((t) => ids[t]);
    const second = await feed(ana, { limit: 2, exclude: firstIds });
    assert.equal(second.length, 2);
    assert.ok(second.every((t) => !first.includes(t)));
    assert.equal((await feed(ana, { limit: 2, exclude: Object.values(ids) })).length, 0);
  });

  it('records searches and feed events, and rejects bad input', async () => {
    let r = await call(env, null, 'POST', '/v1/feed/events', { events: [{ kind: 'watch', post: ids.fado1, watchMs: 1 }] });
    assert.equal(r.status, 401);
    r = await call(env, rui, 'POST', '/v1/feed/events', { events: [{ kind: 'like', post: ids.fado1 }] });
    assert.equal(r.status, 400);
    r = await call(env, rui, 'POST', '/v1/feed/events', { events: [{ kind: 'watch', post: '../x', watchMs: 1 }] });
    assert.equal(r.status, 400);
    r = await call(env, rui, 'POST', '/v1/feed', { filters: { styles: ['User/x'] } });
    assert.equal(r.status, 400, 'only instrument/style ids are accepted');

    await feed(rui, { filters: { styles: ['MusicStyles/fado'] } });
    const { rows } = await env.db.query(
      `SELECT tags FROM feed_events WHERE uid = $1 AND kind = 'search' ORDER BY id`,
      [rui.uid],
    );
    assert.deepEqual(rows.map((x) => x.tags), [['MusicStyles/rock'], ['MusicStyles/fado']]);
    await feed(rui, { filters: { styles: ['MusicStyles/fado'] }, exclude: [ids.fado1] });
    const n = await env.db.query(`SELECT count(*)::int AS n FROM feed_events WHERE uid = $1 AND kind = 'search'`, [rui.uid]);
    assert.equal(n.rows[0].n, 2, 'next pages of the same search are not counted again');
  });

  it('learns what they like: fado first after watching fado and skipping rock', async () => {
    const r = await call(env, rui, 'POST', '/v1/feed/events', {
      events: [
        { kind: 'watch', post: ids.fado1, watchMs: 30_000, durationMs: 30_000 },
        { kind: 'watch', post: ids.rock1, watchMs: 800, durationMs: 30_000 },
        { kind: 'watch', post: ids.rock1, watchMs: 500, durationMs: 30_000 },
        { kind: 'profile', post: ids.fado1 },
      ],
    });
    assert.equal(r.status, 200);
    await call(env, rui, 'PATCH', `/v1/docs/Post/${ids.fado1}`, { data: { likes: [ref(`User/${rui.uid}`)] } });
    for (let i = 0; i < 5; i++) {
      const titles = await feed(rui, { limit: 4 });
      assert.ok(titles.indexOf('fado2') < titles.indexOf('rock2'), titles.join(','));
    }
  });

  it('forgets the events with the account', async () => {
    assert.equal((await call(env, rui, 'DELETE', '/v1/auth/me')).status, 200);
    const { rows } = await env.db.query(`SELECT count(*)::int AS n FROM feed_events WHERE uid = $1`, [rui.uid]);
    assert.equal(rows[0].n, 0);
  });
});
