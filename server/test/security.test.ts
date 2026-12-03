/**
 * The attacks found in the security audit, each one now refused.
 */
import { after, before, describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { createHmac } from 'node:crypto';
import Fastify, { type FastifyInstance } from 'fastify';
import type { AddressInfo } from 'node:net';
import { call, ref, signup, startTestEnv, ts, type Session, type TestEnv } from './helpers.ts';

let env: TestEnv;
let ana: Session;
let rui: Session;
let eva: Session;
let stripe: FastifyInstance;
const WEBHOOK_SECRET = 'whsec_security';

before(async () => {
  stripe = Fastify();
  stripe.addContentTypeParser('application/x-www-form-urlencoded', { parseAs: 'string' }, (_r, b, d) => d(null, b));
  stripe.get('/v1/customers', async () => ({ data: [{ id: 'cus_1' }] }));
  stripe.post('/v1/ephemeral_keys', async () => ({ secret: 'ek' }));
  stripe.post('/v1/payment_intents', async () => ({ id: 'pi_proposal', client_secret: 'pi_secret' }));
  await stripe.listen({ port: 0, host: '127.0.0.1' });
  env = await startTestEnv(5496, {
    authRateLimit: 5,
    maxUserStorageBytes: 4096,
    stripe: {
      liveSecretKey: '',
      testSecretKey: 'sk_test_x',
      mode: 'test',
      webhookSecret: WEBHOOK_SECRET,
      apiBase: `http://127.0.0.1:${(stripe.server.address() as AddressInfo).port}`,
    },
  });
  ana = await signup(env, 'ana@example.com');
  rui = await signup(env, 'rui@example.com');
  eva = await signup(env, 'eva@example.com');
  await call(env, ana, 'PUT', `/v1/docs/User/${ana.uid}`, {
    data: { email: 'ana@example.com', phone_number: '+351900000000', display_name: 'Ana' },
  });
});

after(async () => {
  await env?.stop();
  await stripe?.close();
});

describe('private data', () => {
  it('hides email and phone from other users', async () => {
    let r = await call(env, rui, 'GET', `/v1/docs/User/${ana.uid}`);
    assert.equal(r.body.doc.data.display_name, 'Ana');
    assert.equal(r.body.doc.data.email, undefined);
    assert.equal(r.body.doc.data.phone_number, undefined);
    r = await call(env, rui, 'POST', '/v1/query', { collection: 'User' });
    assert.ok(r.body.docs.every((d: { data: Record<string, unknown> }) => d.data.email === undefined));
    r = await call(env, ana, 'GET', `/v1/docs/User/${ana.uid}`);
    assert.equal(r.body.doc.data.email, 'ana@example.com', 'the owner still sees it');
  });

  it("can't be used to probe who has an account", async () => {
    const r = await call(env, rui, 'POST', '/v1/query', {
      collection: 'User',
      where: [{ field: 'email', op: '==', value: 'ana@example.com' }],
    });
    assert.equal(r.status, 403);
  });
});

describe('ratings, likes and comments', () => {
  const rating = (author: string, text: string) => ({
    avaliation: 5,
    comments: { authorRef: ref(`User/${author}`), commentString: text },
  });

  it('lets users add or remove only their own rating', async () => {
    let r = await call(env, rui, 'PATCH', `/v1/docs/User/${ana.uid}`, {
      data: { ratings: { $op: 'arrayUnion', elements: [rating(rui.uid, 'Excelente')] } },
    });
    assert.equal(r.status, 200);
    r = await call(env, rui, 'PATCH', `/v1/docs/User/${ana.uid}`, {
      data: { ratings: { $op: 'arrayUnion', elements: [rating(eva.uid, 'forjada')] } },
    });
    assert.equal(r.status, 403, 'rating in someone else’s name');
    r = await call(env, eva, 'PATCH', `/v1/docs/User/${ana.uid}`, { data: { ratings: [] } });
    assert.equal(r.status, 403, 'wiping other people’s ratings');
    r = await call(env, rui, 'PATCH', `/v1/docs/User/${ana.uid}`, {
      data: { ratings: { $op: 'arrayRemove', elements: [rating(rui.uid, 'Excelente')] } },
    });
    assert.equal(r.status, 200, 'removing your own rating');
  });

  it('lets users like and comment only as themselves', async () => {
    const post = await call(env, ana, 'POST', '/v1/collections/Post', {
      data: { title: 'P', user: ref(`User/${ana.uid}`), likes: [ref(`User/${eva.uid}`)], comments: [] },
    });
    const path = post.body.path;
    let r = await call(env, rui, 'PATCH', `/v1/docs/${path}`, {
      data: { likes: { $op: 'arrayUnion', elements: [ref(`User/${rui.uid}`)] } },
    });
    assert.equal(r.status, 200);
    r = await call(env, rui, 'PATCH', `/v1/docs/${path}`, {
      data: { likes: { $op: 'arrayUnion', elements: [ref('User/fake1'), ref('User/fake2')] } },
    });
    assert.equal(r.status, 403, 'fake likes');
    r = await call(env, rui, 'PATCH', `/v1/docs/${path}`, {
      data: { likes: { $op: 'arrayRemove', elements: [ref(`User/${eva.uid}`)] } },
    });
    assert.equal(r.status, 403, 'removing someone else’s like');
    r = await call(env, rui, 'PATCH', `/v1/docs/${path}`, {
      data: { comments: { $op: 'arrayUnion', elements: [{ authorRef: ref(`User/${eva.uid}`), commentString: 'x' }] } },
    });
    assert.equal(r.status, 403, 'comment in someone else’s name');
    r = await call(env, rui, 'PATCH', `/v1/docs/${path}`, {
      data: { comments: { $op: 'arrayUnion', elements: [{ authorRef: ref(`User/${rui.uid}`), commentString: 'Boa!' }] } },
    });
    assert.equal(r.status, 200);
  });
});

describe('premium', () => {
  it("can't be granted by the app", async () => {
    let r = await call(env, ana, 'POST', '/v1/collections/Post', {
      data: { title: 'Grátis', user: ref(`User/${ana.uid}`), isPremium: true, premiumDateEnd: ts('2030-01-01T00:00:00Z') },
    });
    assert.equal(r.status, 403);
    r = await call(env, ana, 'POST', '/v1/collections/Advertisement', {
      data: { title: 'A', user: ref(`User/${ana.uid}`), isPremium: false },
    });
    assert.equal(r.status, 201, 'isPremium: false is fine');
    r = await call(env, ana, 'PATCH', `/v1/docs/${r.body.path}`, { data: { isPremium: true } });
    assert.equal(r.status, 403);
  });
});

describe('chats and proposals', () => {
  let chat = '';
  let message = '';
  let proposal = '';

  before(async () => {
    const c = await call(env, ana, 'POST', '/v1/collections/chats', {
      data: { users: [ref(`User/${ana.uid}`), ref(`User/${rui.uid}`), ref(`User/${eva.uid}`)] },
    });
    chat = c.body.path;
    const m = await call(env, ana, 'POST', '/v1/collections/chat_messages', {
      data: { chat: ref(chat), user: ref(`User/${ana.uid}`), text: 'Olá' },
    });
    message = m.body.path;
  });

  it("doesn't let members rewrite other people's messages", async () => {
    let r = await call(env, rui, 'PATCH', `/v1/docs/${message}`, { data: { text: 'alterado' } });
    assert.equal(r.status, 403);
    r = await call(env, ana, 'PATCH', `/v1/docs/${message}`, { data: { text: 'Olá a todos' } });
    assert.equal(r.status, 200, 'the author may edit');
    r = await call(env, rui, 'DELETE', `/v1/docs/${message}`);
    assert.equal(r.status, 403);
  });

  it('only lets members remove themselves, and never delete the chat', async () => {
    let r = await call(env, rui, 'PATCH', `/v1/docs/${chat}`, {
      data: { users: { $op: 'arrayRemove', elements: [ref(`User/${eva.uid}`)] } },
    });
    assert.equal(r.status, 403);
    r = await call(env, ana, 'DELETE', `/v1/docs/${chat}`);
    assert.equal(r.status, 403);
    r = await call(env, eva, 'PATCH', `/v1/docs/${chat}`, {
      data: { users: { $op: 'arrayRemove', elements: [ref(`User/${eva.uid}`)] } },
    });
    assert.equal(r.status, 200, 'leaving');
  });

  it('proposals: only the other member accepts, nobody marks them paid', async () => {
    let r = await call(env, ana, 'POST', '/v1/collections/chat_messages', {
      data: { chat: ref(chat), user: ref(`User/${ana.uid}`), proposal: { suggested_price: 150, suggested_title: 'Casamento', artist_agree: true } },
    });
    assert.equal(r.status, 403, 'created already accepted');
    r = await call(env, ana, 'POST', '/v1/collections/chat_messages', {
      data: { chat: ref(chat), user: ref(`User/${ana.uid}`), proposal: { suggested_price: 150, suggested_title: 'Casamento' } },
    });
    proposal = r.body.path;
    r = await call(env, ana, 'PATCH', `/v1/docs/${proposal}`, { data: { 'proposal.artist_agree': true } });
    assert.equal(r.status, 403, 'accepting your own proposal');
    r = await call(env, rui, 'PATCH', `/v1/docs/${proposal}`, { data: { 'proposal.suggested_price': 1, 'proposal.artist_agree': true } });
    assert.equal(r.status, 403, 'changing the price while accepting');
    r = await call(env, rui, 'PATCH', `/v1/docs/${proposal}`, { data: { 'proposal.artist_agree': true } });
    assert.equal(r.status, 200, 'accepted');
    r = await call(env, ana, 'PATCH', `/v1/docs/${proposal}`, { data: { 'proposal.paid': true } });
    assert.equal(r.status, 403, 'marking it paid without paying');
  });

  it('applies a proposal payment from a signed Stripe webhook', async () => {
    let r = await call(env, rui, 'POST', '/v1/stripe/payment-sheet', { product: 'proposal', target: proposal });
    assert.equal(r.status, 403, 'only who made the proposal pays it');
    r = await call(env, ana, 'POST', '/v1/stripe/payment-sheet', { product: 'proposal', target: proposal });
    assert.equal(r.status, 200, JSON.stringify(r.body));
    assert.equal(r.body.amount, 15000);

    const payload = JSON.stringify({ type: 'payment_intent.succeeded', data: { object: { id: 'pi_proposal' } } });
    const send = (signature: string) =>
      env.app.inject({ method: 'POST', url: '/v1/stripe/webhook', payload, headers: { 'content-type': 'application/json', 'stripe-signature': signature } });
    const t = Math.floor(Date.now() / 1000);
    let res = await send(`t=${t},v1=${'0'.repeat(64)}`);
    assert.equal(res.statusCode, 400, 'forged webhook');
    const sig = createHmac('sha256', WEBHOOK_SECRET).update(`${t}.${payload}`).digest('hex');
    res = await send(`t=${t},v1=${sig}`);
    assert.equal(res.statusCode, 200);
    r = await call(env, ana, 'GET', `/v1/docs/${proposal}`);
    assert.equal(r.body.doc.data.proposal.paid, true);
  });
});

describe('files', () => {
  const put = (s: Session, path: string, body: string, type = 'image/png') =>
    fetch(`${env.baseUrl}/v1/files/${path}`, { method: 'PUT', headers: { 'content-type': type, authorization: `Bearer ${s.token}` }, body });

  it('refuses web pages and other unexpected types', async () => {
    const r = await put(ana, `users/${ana.uid}/uploads/x.html`, '<script>alert(1)</script>', 'text/html');
    assert.equal(r.status, 415);
  });

  it('enforces the storage quota', async () => {
    let r = await put(ana, `users/${ana.uid}/uploads/a.png`, 'x'.repeat(3000));
    assert.equal(r.status, 200);
    r = await put(ana, `users/${ana.uid}/uploads/b.png`, 'x'.repeat(3000));
    assert.equal(r.status, 413);
    r = await put(ana, `users/${ana.uid}/uploads/a.png`, 'x'.repeat(3500));
    assert.equal(r.status, 200, 'replacing a file only counts the difference');
  });
});

describe('accounts', () => {
  it('limits login attempts', async () => {
    const codes: number[] = [];
    for (let i = 0; i < 7; i++) {
      const r = await call(env, null, 'POST', '/v1/auth/login', { email: 'eva@example.com', password: `wrong-${i}` });
      codes.push(r.status);
    }
    assert.deepEqual(codes.slice(0, 5), [400, 400, 400, 400, 400]);
    assert.equal(codes[6], 429);
  });

  it('serves the password reset page without running scripts', async () => {
    let res = await env.app.inject({ method: 'GET', url: '/reset-password?token=%22%3E%3Cscript%3E' });
    assert.equal(res.statusCode, 200);
    assert.ok(!res.body.includes('<script>'), 'token is escaped');
    assert.match(String(res.headers['content-security-policy']), /default-src 'none'/);
    res = await env.app.inject({
      method: 'POST',
      url: '/reset-password',
      headers: { 'content-type': 'application/x-www-form-urlencoded' },
      payload: 'token=bad&password=nova-password&confirm=nova-password',
    });
    assert.equal(res.statusCode, 400);
    assert.match(res.body, /inválido ou expirou/);
  });

  it('deletes everything of a deleted account, and its token stops working', async () => {
    const s = await signup(env, 'bye@example.com');
    const me = `User/${s.uid}`;
    await call(env, s, 'PUT', `/v1/docs/${me}`, { data: { display_name: 'Bye' } });
    const post = await call(env, s, 'POST', '/v1/collections/Post', { data: { title: 'x', user: ref(me) } });
    const chat = await call(env, s, 'POST', '/v1/collections/chats', { data: { users: [ref(me), ref(`User/${ana.uid}`)] } });
    await call(env, s, 'POST', '/v1/collections/chat_messages', { data: { chat: ref(chat.body.path), user: ref(me), text: 'adeus' } });
    await fetch(`${env.baseUrl}/v1/files/users/${s.uid}/uploads/f.png`, { method: 'PUT', headers: { 'content-type': 'image/png', authorization: `Bearer ${s.token}` }, body: 'img' });

    let r = await call(env, s, 'DELETE', '/v1/auth/me');
    assert.equal(r.status, 200);
    r = await call(env, s, 'PUT', `/v1/docs/${me}`, { data: { display_name: 'Zombie' } });
    assert.equal(r.status, 401, 'old token is refused');

    const count = async (sql: string, p: unknown[]) => Number((await env.db.query(sql, p)).rows[0].n);
    assert.equal(await count('SELECT count(*) n FROM posts WHERE id = $1', [post.body.id]), 0);
    assert.equal(await count('SELECT count(*) n FROM chat_messages WHERE "user" = $1', [me]), 0);
    assert.equal(await count('SELECT count(*) n FROM files WHERE owner_uid = $1', [s.uid]), 0);
    assert.equal(await count('SELECT count(*) n FROM users WHERE id = $1', [s.uid]), 0);
    const left = await env.db.query('SELECT users FROM chats WHERE id = $1', [chat.body.id]);
    assert.deepEqual(left.rows[0].users, [`User/${ana.uid}`]);
  });

  it('sends security headers', async () => {
    const res = await fetch(`${env.baseUrl}/health`);
    assert.equal(res.headers.get('x-content-type-options'), 'nosniff');
    assert.ok(res.headers.get('strict-transport-security'));
    assert.ok(res.headers.get('x-frame-options'));
  });
});
