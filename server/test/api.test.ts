import { after, before, describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { call, ref, signup, startTestEnv, ts, type Session, type TestEnv } from './helpers.ts';

let env: TestEnv;
let ana: Session;
let rui: Session;
let eva: Session;

before(async () => {
  env = await startTestEnv();
  ana = await signup(env, 'ana@example.com');
  rui = await signup(env, 'rui@example.com');
  eva = await signup(env, 'eva@example.com');
});

after(async () => {
  await env?.stop();
});

describe('auth', () => {
  it('rejects duplicate emails and short passwords', async () => {
    let r = await call(env, null, 'POST', '/v1/auth/signup', {
      email: 'ANA@example.com',
      password: 'secret123',
    });
    assert.equal(r.status, 409);
    r = await call(env, null, 'POST', '/v1/auth/signup', { email: 'x@example.com', password: '123' });
    assert.equal(r.status, 400);
  });

  it('logs in, refreshes (rotating) and rejects wrong passwords', async () => {
    let r = await call(env, null, 'POST', '/v1/auth/login', {
      email: 'ana@example.com',
      password: 'nope-nope',
    });
    assert.equal(r.status, 400);
    assert.equal(r.body.error.code, 'invalid-credential');

    r = await call(env, null, 'POST', '/v1/auth/login', {
      email: 'Ana@Example.com',
      password: 'secret123',
    });
    assert.equal(r.status, 200);
    assert.equal(r.body.user.uid, ana.uid);

    const refresh = r.body.refreshToken;
    r = await call(env, null, 'POST', '/v1/auth/refresh', { refreshToken: refresh });
    assert.equal(r.status, 200);
    // The old refresh token can't be reused.
    r = await call(env, null, 'POST', '/v1/auth/refresh', { refreshToken: refresh });
    assert.equal(r.status, 401);
  });

  it('returns the current user and rejects bad tokens', async () => {
    let r = await call(env, ana, 'GET', '/v1/auth/me');
    assert.equal(r.body.email, 'ana@example.com');
    r = await call(env, { ...ana, token: 'garbage' }, 'GET', '/v1/auth/me');
    assert.equal(r.status, 401);
    r = await call(env, null, 'GET', '/v1/auth/me');
    assert.equal(r.status, 401);
  });

  it('changes password', async () => {
    const s = await signup(env, 'pw@example.com', 'first-pass');
    let r = await call(env, s, 'POST', '/v1/auth/password', {
      currentPassword: 'first-pass',
      newPassword: 'second-pass',
    });
    assert.equal(r.status, 200);
    r = await call(env, null, 'POST', '/v1/auth/login', {
      email: 'pw@example.com',
      password: 'second-pass',
    });
    assert.equal(r.status, 200);
  });
});

describe('documents', () => {
  it('creates a user profile and reads it back with typed values', async () => {
    let r = await call(env, ana, 'PUT', `/v1/docs/User/${ana.uid}`, {
      data: {
        email: 'ana@example.com',
        display_name: 'Ana',
        uid: ana.uid,
        created_time: ts('2026-01-02T10:00:00.000Z'),
        Type: 'Artist',
        location: { city: 'Porto', latlng: { $geo: { lat: 41.15, lng: -8.61 } } },
        favourites: [],
        someLegacyField: 42,
      },
    });
    assert.equal(r.status, 200, JSON.stringify(r.body));
    r = await call(env, rui, 'GET', `/v1/docs/User/${ana.uid}`);
    assert.equal(r.body.exists, true);
    assert.deepEqual(r.body.doc.data.created_time, ts('2026-01-02T10:00:00.000Z'));
    assert.equal(r.body.doc.data.location.city, 'Porto');
    assert.equal(r.body.doc.data.someLegacyField, 42);
    assert.equal(r.body.doc.path, `User/${ana.uid}`);
  });

  it('validates field types', async () => {
    const r = await call(env, ana, 'PATCH', `/v1/docs/User/${ana.uid}`, {
      data: { created_time: 'yesterday' },
    });
    assert.equal(r.status, 400);
    assert.match(r.body.error.message, /created_time/);
  });

  it('enforces ownership of user profiles', async () => {
    let r = await call(env, rui, 'PATCH', `/v1/docs/User/${ana.uid}`, {
      data: { display_name: 'hacked' },
    });
    assert.equal(r.status, 403);
    // ...but others may add ratings.
    r = await call(env, rui, 'PATCH', `/v1/docs/User/${ana.uid}`, {
      data: {
        ratings: { $op: 'arrayUnion', elements: [{ avaliation: 5, comments: { authorRef: ref(`User/${rui.uid}`), commentString: 'Top' } }] },
      },
    });
    assert.equal(r.status, 200, JSON.stringify(r.body));
    assert.equal(r.body.data.ratings.length, 1);
    r = await call(env, null, 'GET', `/v1/docs/User/${ana.uid}`);
    assert.equal(r.status, 403);
  });

  it('applies arrayUnion / arrayRemove / delete transforms', async () => {
    const post1 = ref('Post/p1');
    const post2 = ref('Post/p2');
    let r = await call(env, ana, 'PATCH', `/v1/docs/User/${ana.uid}`, {
      data: { favourites: { $op: 'arrayUnion', elements: [post1, post2, post1] } },
    });
    assert.deepEqual(r.body.data.favourites, [post1, post2]);
    r = await call(env, ana, 'PATCH', `/v1/docs/User/${ana.uid}`, {
      data: { favourites: { $op: 'arrayRemove', elements: [post1] }, description: { $op: 'delete' } },
    });
    assert.deepEqual(r.body.data.favourites, [post2]);
    assert.equal('description' in r.body.data, false);
  });

  it('update fails on a missing document', async () => {
    const r = await call(env, ana, 'PATCH', '/v1/docs/Post/does-not-exist', { data: { title: 'x' } });
    assert.equal(r.status, 404);
  });

  it('supports Artist sub-collection and collection-group queries', async () => {
    let r = await call(env, ana, 'PUT', `/v1/docs/User/${ana.uid}/Artist/main`, {
      data: { instruments: [ref('Instruments/guitar')], repertoire: ['Fado'] },
    });
    assert.equal(r.status, 200, JSON.stringify(r.body));
    r = await call(env, rui, 'PUT', `/v1/docs/User/${ana.uid}/Artist/main`, { data: {} });
    assert.equal(r.status, 403);
    r = await call(env, rui, 'POST', '/v1/query', {
      collection: 'Artist',
      where: [{ field: 'instruments', op: 'array-contains', value: ref('Instruments/guitar') }],
    });
    assert.equal(r.body.docs.length, 1);
    assert.equal(r.body.docs[0].path, `User/${ana.uid}/Artist/main`);
  });

  it('creates posts with add(), lets others like but not edit them, and queries them', async () => {
    let r = await call(env, ana, 'POST', '/v1/collections/Post', {
      data: { title: 'Primeiro', user: ref(`User/${rui.uid}`), createdAt: ts('2026-01-01T00:00:00Z') },
    });
    assert.equal(r.status, 403, 'cannot create a post on behalf of someone else');

    const ids: string[] = [];
    for (const [i, title] of ['A', 'B', 'C'].entries()) {
      r = await call(env, ana, 'POST', '/v1/collections/Post', {
        data: {
          title,
          user: ref(`User/${ana.uid}`),
          createdAt: ts(`2026-01-0${i + 1}T00:00:00.000Z`),
          likes: [],
          instruments: [ref('Instruments/guitar')],
        },
      });
      assert.equal(r.status, 201, JSON.stringify(r.body));
      assert.equal(r.body.id.length, 20);
      ids.push(r.body.id);
    }

    r = await call(env, rui, 'PATCH', `/v1/docs/Post/${ids[0]}`, {
      data: { likes: { $op: 'arrayUnion', elements: [ref(`User/${rui.uid}`)] } },
    });
    assert.equal(r.status, 200);
    r = await call(env, rui, 'PATCH', `/v1/docs/Post/${ids[0]}`, { data: { title: 'mine now' } });
    assert.equal(r.status, 403);
    r = await call(env, rui, 'DELETE', `/v1/docs/Post/${ids[0]}`);
    assert.equal(r.status, 403);

    r = await call(env, rui, 'POST', '/v1/query', {
      collection: 'Post',
      where: [{ field: 'user', op: '==', value: ref(`User/${ana.uid}`) }],
      orderBy: [{ field: 'createdAt', direction: 'desc' }],
      limit: 2,
    });
    assert.deepEqual(
      r.body.docs.map((d: { data: { title: string } }) => d.data.title),
      ['C', 'B'],
    );

    r = await call(env, rui, 'POST', '/v1/query', {
      collection: 'Post',
      where: [{ field: 'likes', op: 'array-contains', value: ref(`User/${rui.uid}`) }],
    });
    assert.equal(r.body.docs.length, 1);

    r = await call(env, rui, 'POST', '/v1/count', {
      collection: 'Post',
      where: [{ field: 'title', op: 'in', value: ['A', 'C', 'Z'] }],
    });
    assert.equal(r.body.count, 2);

    r = await call(env, ana, 'DELETE', `/v1/docs/Post/${ids[2]}`);
    assert.equal(r.status, 200);
    r = await call(env, ana, 'GET', `/v1/docs/Post/${ids[2]}`);
    assert.equal(r.body.exists, false);
  });

  it('keeps chats and messages private to their members', async () => {
    let r = await call(env, ana, 'POST', '/v1/collections/chats', {
      data: {
        users: [ref(`User/${ana.uid}`), ref(`User/${rui.uid}`)],
        user_a: ref(`User/${ana.uid}`),
        user_b: ref(`User/${rui.uid}`),
        last_message_time: ts('2026-02-01T12:00:00Z'),
      },
    });
    assert.equal(r.status, 201, JSON.stringify(r.body));
    const chat = r.body.path;

    r = await call(env, rui, 'POST', '/v1/collections/chat_messages', {
      data: { chat: ref(chat), user: ref(`User/${rui.uid}`), text: 'Olá!', timestamp: ts('2026-02-01T12:00:00Z') },
    });
    assert.equal(r.status, 201, JSON.stringify(r.body));
    const message = r.body.path;

    r = await call(env, eva, 'POST', '/v1/collections/chat_messages', {
      data: { chat: ref(chat), user: ref(`User/${eva.uid}`), text: 'intrusa' },
    });
    assert.equal(r.status, 403);
    r = await call(env, eva, 'GET', `/v1/docs/${message}`);
    assert.equal(r.status, 403);
    r = await call(env, eva, 'GET', `/v1/docs/${chat}`);
    assert.equal(r.status, 403);

    // Query from a member vs an outsider.
    const q = {
      collection: 'chat_messages',
      where: [{ field: 'chat', op: '==', value: ref(chat) }],
      orderBy: [{ field: 'timestamp', direction: 'desc' }],
    };
    r = await call(env, ana, 'POST', '/v1/query', q);
    assert.equal(r.body.docs.length, 1);
    r = await call(env, eva, 'POST', '/v1/query', q);
    assert.equal(r.body.docs.length, 0);

    r = await call(env, rui, 'POST', '/v1/query', {
      collection: 'chats',
      where: [{ field: 'users', op: 'array-contains', value: ref(`User/${rui.uid}`) }],
      orderBy: [{ field: 'last_message_time', direction: 'desc' }],
    });
    assert.equal(r.body.docs.length, 1);
  });

  it('keeps Instruments read-only and public', async () => {
    let r = await call(env, ana, 'PUT', '/v1/docs/Instruments/guitar', { data: { name: 'Guitarra' } });
    assert.equal(r.status, 403);
    r = await call(env, null, 'POST', '/v1/query', { collection: 'Instruments' });
    assert.equal(r.status, 200);
  });

  it('rejects unknown collections and fields', async () => {
    let r = await call(env, ana, 'GET', '/v1/docs/Secrets/x');
    assert.equal(r.status, 400);
    r = await call(env, ana, 'POST', '/v1/query', {
      collection: 'Post',
      where: [{ field: 'nope', op: '==', value: 1 }],
    });
    assert.equal(r.status, 400);
  });
});

describe('cors', () => {
  it('allows the write methods from a configured origin', async () => {
    const res = await env.app.inject({
      method: 'OPTIONS',
      url: '/v1/docs/User/x',
      headers: {
        origin: 'http://localhost:3000',
        'access-control-request-method': 'PATCH',
      },
    });
    assert.equal(res.statusCode, 204);
    assert.equal(res.headers['access-control-allow-origin'], 'http://localhost:3000');
    for (const m of ['PUT', 'PATCH', 'DELETE']) {
      assert.match(String(res.headers['access-control-allow-methods']), new RegExp(m));
    }
  });
});

describe('account deletion', () => {
  it('removes the account and its profile documents', async () => {
    const s = await signup(env, 'bye@example.com');
    await call(env, s, 'PUT', `/v1/docs/User/${s.uid}`, { data: { display_name: 'Bye' } });
    await call(env, s, 'PUT', `/v1/docs/User/${s.uid}/Buyer/b`, { data: { advertisements: [] } });
    let r = await call(env, s, 'DELETE', '/v1/auth/me');
    assert.equal(r.status, 200);
    r = await call(env, ana, 'GET', `/v1/docs/User/${s.uid}`);
    assert.equal(r.body.exists, false);
    r = await call(env, null, 'POST', '/v1/auth/login', { email: 'bye@example.com', password: 'secret123' });
    assert.equal(r.status, 400);
  });
});

describe('text', () => {
  it('stores emoji, arrows and accents (the database is UTF-8)', async () => {
    const text = 'Fado à noite 🎸🎶 → já! — “ção” 日本';
    let r = await call(env, ana, 'PUT', `/v1/docs/User/${ana.uid}`, { data: { description: text } });
    assert.equal(r.status, 200, JSON.stringify(r.body));
    r = await call(env, ana, 'GET', `/v1/docs/User/${ana.uid}`);
    assert.equal(r.body.doc.data.description, text);
  });
});
