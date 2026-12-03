import { after, before, describe, it } from 'node:test';
import assert from 'node:assert/strict';
import Fastify, { type FastifyInstance } from 'fastify';
import type { AddressInfo } from 'node:net';
import WebSocket from 'ws';
import { call, ref, signup, startTestEnv, ts, type Session, type TestEnv } from './helpers.ts';

let env: TestEnv;
let ana: Session;
let rui: Session;
let eva: Session;

// ------------------------------------------------------------ fake Stripe API

const stripeCalls: { method: string; url: string; body: string; headers: Record<string, unknown> }[] = [];
let fakeStripe: FastifyInstance;
let fakePaymentStatus = 'requires_payment_method';

async function startFakeStripe() {
  fakeStripe = Fastify();
  fakeStripe.addContentTypeParser(
    'application/x-www-form-urlencoded',
    { parseAs: 'string' },
    (_req, body, done) => done(null, body),
  );
  fakeStripe.addHook('onRequest', async (req) => {
    if (req.headers.authorization !== 'Bearer sk_test_fake') {
      throw Object.assign(new Error('bad key'), { statusCode: 401 });
    }
  });
  fakeStripe.addHook('preHandler', async (req) => {
    stripeCalls.push({
      method: req.method,
      url: req.url,
      body: (req.body as string) ?? '',
      headers: req.headers,
    });
  });
  fakeStripe.get('/v1/customers', async () => ({ data: [] }));
  fakeStripe.post('/v1/customers', async () => ({ id: 'cus_123' }));
  fakeStripe.post('/v1/ephemeral_keys', async () => ({ secret: 'ek_secret' }));
  fakeStripe.post('/v1/payment_intents', async () => ({ id: 'pi_1', client_secret: 'pi_1_secret' }));
  fakeStripe.post('/v1/accounts', async () => ({ id: 'acct_42', object: 'account' }));
  fakeStripe.get('/v1/payment_intents/:id', async () => ({ id: 'pi_1', status: fakePaymentStatus }));
  fakeStripe.get('/v1/accounts/:id', async () => ({ id: 'acct_42', charges_enabled: true }));
  await fakeStripe.listen({ port: 0, host: '127.0.0.1' });
  return `http://127.0.0.1:${(fakeStripe.server.address() as AddressInfo).port}`;
}

before(async () => {
  const stripeBase = await startFakeStripe();
  env = await startTestEnv(5498, {
    maxUploadBytes: 1024,
    stripe: {
      liveSecretKey: '',
      testSecretKey: 'sk_test_fake',
      mode: 'test',
      webhookSecret: 'whsec_test',
      apiBase: stripeBase,
    },
  });
  ana = await signup(env, 'ana@example.com');
  rui = await signup(env, 'rui@example.com');
  eva = await signup(env, 'eva@example.com');
});

after(async () => {
  await env?.stop();
  await fakeStripe?.close();
});

// ------------------------------------------------------------ files

async function upload(s: Session | null, path: string, body: string | Buffer, type = 'image/png') {
  const res = await fetch(`${env.baseUrl}/v1/files/${path}`, {
    method: 'PUT',
    headers: { 'content-type': type, ...(s ? { authorization: `Bearer ${s.token}` } : {}) },
    body: typeof body === 'string' ? body : new Uint8Array(body),
  });
  return { status: res.status, body: await res.json() };
}

describe('files', () => {
  it('uploads, serves with Range support and returns a public URL', async () => {
    const path = `users/${ana.uid}/uploads/1700000000_0.png`;
    const r = await upload(ana, path, 'hello-png-bytes');
    assert.equal(r.status, 200, JSON.stringify(r.body));
    assert.match(r.body.url, new RegExp(`^${env.baseUrl}/v1/files/${path}\\?t=[\\w-]{32}$`));
    assert.equal(r.body.size, 15);

    // Without the signed token the file is not served (unless you own it).
    let denied = await fetch(`${env.baseUrl}/v1/files/${path}`);
    assert.equal(denied.status, 403);
    denied = await fetch(`${r.body.url.slice(0, -4)}AAAA`);
    assert.equal(denied.status, 403);
    const own = await fetch(`${env.baseUrl}/v1/files/${path}`, {
      headers: { authorization: `Bearer ${ana.token}` },
    });
    assert.equal(own.status, 200);
    assert.equal(own.headers.get('x-content-type-options'), 'nosniff');

    let res = await fetch(r.body.url);
    assert.equal(res.status, 200);
    assert.equal(await res.text(), 'hello-png-bytes');
    assert.equal(res.headers.get('content-type'), 'image/png');

    res = await fetch(r.body.url, { headers: { range: 'bytes=0-4' } });
    assert.equal(res.status, 206);
    assert.equal(await res.text(), 'hello');
  });

  it('protects other users’ folders and files', async () => {
    let r = await upload(rui, `users/${ana.uid}/uploads/x.png`, 'nope');
    assert.equal(r.status, 403);
    r = await upload(rui, 'thumbnails/shared.png', 'rui');
    assert.equal(r.status, 200);
    r = await upload(ana, 'thumbnails/shared.png', 'ana');
    assert.equal(r.status, 403);
    r = await upload(null, 'thumbnails/anon.png', 'x');
    assert.equal(r.status, 401);

    let d = await call(env, ana, 'DELETE', '/v1/files/thumbnails/shared.png');
    assert.equal(d.status, 403);
    d = await call(env, rui, 'DELETE', '/v1/files/thumbnails/shared.png');
    assert.equal(d.status, 200);
    const res = await fetch(`${env.baseUrl}/v1/files/thumbnails/shared.png`);
    assert.equal(res.status, 404);
  });

  it('rejects bad paths and files over the size limit', async () => {
    let r = await upload(ana, 'thumbnails/..%2F..%2Fescape.png', 'x');
    assert.equal(r.status, 400);
    r = await upload(ana, 'thumbnails/big.png', Buffer.alloc(2048));
    assert.equal(r.status, 413);
    const res = await fetch(`${env.baseUrl}/v1/files/thumbnails/big.png`);
    assert.equal(res.status, 404);
  });
});

// ------------------------------------------------------------ realtime

class Listener {
  ws: WebSocket;
  messages: Record<string, unknown>[] = [];
  private waiters: (() => void)[] = [];

  constructor(token?: string) {
    this.ws = new WebSocket(`${env.baseUrl.replace('http', 'ws')}/v1/listen`, {
      headers: token ? { authorization: `Bearer ${token}` } : {},
    });
    this.ws.on('message', (raw) => {
      this.messages.push(JSON.parse(raw.toString()));
      this.waiters.splice(0).forEach((w) => w());
    });
  }

  open() {
    return new Promise<void>((resolve, reject) => {
      this.ws.once('open', () => resolve());
      this.ws.once('error', reject);
    });
  }

  send(msg: unknown) {
    this.ws.send(JSON.stringify(msg));
  }

  /** Waits for the next message matching `pred` (that has not been consumed yet). */
  async next(pred: (m: Record<string, unknown>) => boolean, timeoutMs = 3000) {
    const deadline = Date.now() + timeoutMs;
    for (;;) {
      const i = this.messages.findIndex(pred);
      if (i >= 0) return this.messages.splice(i, 1)[0] as Record<string, any>;
      const left = deadline - Date.now();
      if (left <= 0) throw new Error(`timeout; got ${JSON.stringify(this.messages)}`);
      await new Promise<void>((resolve) => {
        const t = setTimeout(resolve, left);
        this.waiters.push(() => {
          clearTimeout(t);
          resolve();
        });
      });
    }
  }

  close() {
    this.ws.close();
  }
}

const snapshotOf = (id: string) => (m: Record<string, unknown>) => m.type === 'snapshot' && m.id === id;

describe('realtime', () => {
  it('pushes document changes to listeners', async () => {
    await call(env, ana, 'PUT', `/v1/docs/User/${ana.uid}`, { data: { display_name: 'Ana' } });
    const l = new Listener(rui.token);
    await l.open();
    l.send({ type: 'subscribe', id: 'u', doc: `User/${ana.uid}` });
    let m = await l.next(snapshotOf('u'));
    assert.equal(m.doc.data.display_name, 'Ana');

    await call(env, ana, 'PATCH', `/v1/docs/User/${ana.uid}`, { data: { display_name: 'Ana Maria' } });
    m = await l.next(snapshotOf('u'));
    assert.equal(m.doc.data.display_name, 'Ana Maria');

    await call(env, ana, 'DELETE', `/v1/docs/User/${ana.uid}`);
    m = await l.next(snapshotOf('u'));
    assert.equal(m.exists, false);
    l.close();
  });

  it('pushes query results and keeps chat messages private', async () => {
    const chat = await call(env, ana, 'POST', '/v1/collections/chats', {
      data: { users: [ref(`User/${ana.uid}`), ref(`User/${rui.uid}`)] },
    });
    const chatPath = chat.body.path;
    const query = {
      collection: 'chat_messages',
      where: [{ field: 'chat', op: '==', value: ref(chatPath) }],
      orderBy: [{ field: 'timestamp', direction: 'desc' }],
    };

    const member = new Listener();
    await member.open();
    member.send({ type: 'auth', token: rui.token });
    await member.next((m) => m.type === 'ready');
    member.send({ type: 'subscribe', id: 'msgs', query });
    assert.deepEqual((await member.next(snapshotOf('msgs'))).docs, []);

    const outsider = new Listener(eva.token);
    await outsider.open();
    outsider.send({ type: 'subscribe', id: 'msgs', query });
    assert.deepEqual((await outsider.next(snapshotOf('msgs'))).docs, []);

    await call(env, ana, 'POST', '/v1/collections/chat_messages', {
      data: { chat: ref(chatPath), user: ref(`User/${ana.uid}`), text: 'Olá Rui', timestamp: ts('2026-03-01T10:00:00Z') },
    });
    const m = await member.next(snapshotOf('msgs'));
    assert.equal(m.docs.length, 1);
    assert.equal(m.docs[0].data.text, 'Olá Rui');

    // Nothing changed for the outsider, so no new snapshot arrives.
    await assert.rejects(outsider.next(snapshotOf('msgs'), 300), /timeout/);

    // Subscribing to a chat you're not in fails.
    outsider.send({ type: 'subscribe', id: 'c', doc: chatPath });
    const err = await outsider.next((x) => x.type === 'error' && x.id === 'c');
    assert.equal(err.error.code, 'permission-denied');
    member.close();
    outsider.close();
  });

  it('rejects bad tokens', async () => {
    const l = new Listener();
    await l.open();
    l.send({ type: 'auth', token: 'nope' });
    const m = await l.next((x) => x.type === 'error');
    assert.equal(m.error.code, 'invalid-token');
    l.close();
  });
});

// ------------------------------------------------------------ stripe

describe('stripe', () => {
  let postPath = '';

  it('charges the server price for a post and only applies it once Stripe confirms', async () => {
    const post = await call(env, ana, 'POST', '/v1/collections/Post', {
      data: { title: 'Para destacar', user: ref(`User/${ana.uid}`) },
    });
    postPath = post.body.path;
    const r = await call(env, ana, 'POST', '/v1/stripe/payment-sheet', {
      product: 'post_premium',
      target: postPath,
      amount: 1, // ignored: the server decides the price
    });
    assert.equal(r.status, 200, JSON.stringify(r.body));
    assert.equal(r.body.paymentId, 'pi_1');
    assert.equal(r.body.amount, 699);
    const intent = stripeCalls.find((c) => c.url === '/v1/payment_intents')!;
    assert.match(intent.body, /amount=699/);
    assert.match(intent.body, /currency=eur/);
    assert.equal(intent.headers['stripe-version'], '2020-08-27');
    assert.ok(stripeCalls.some((c) => c.url.startsWith('/v1/customers?') && c.url.includes('ana%40example.com')));

    // Not paid yet: nothing changes.
    let c = await call(env, ana, 'POST', '/v1/stripe/confirm', { paymentId: 'pi_1' });
    assert.deepEqual(c.body, { applied: false, status: 'requires_payment_method' });
    let doc = await call(env, ana, 'GET', `/v1/docs/${postPath}`);
    assert.equal(doc.body.doc.data.isPremium, undefined);

    fakePaymentStatus = 'succeeded';
    c = await call(env, ana, 'POST', '/v1/stripe/confirm', { paymentId: 'pi_1' });
    assert.deepEqual(c.body, { applied: true });
    doc = await call(env, ana, 'GET', `/v1/docs/${postPath}`);
    assert.equal(doc.body.doc.data.isPremium, true);
    const days = (Date.parse(doc.body.doc.data.premiumDateEnd.$ts) - Date.now()) / 86_400_000;
    assert.ok(days > 29.9 && days < 30.1, `premium for ${days} days`);
  });

  it("won't sell other people's posts or unknown products, and needs a login", async () => {
    let r = await call(env, rui, 'POST', '/v1/stripe/payment-sheet', { product: 'post_basic', target: postPath });
    assert.equal(r.status, 403);
    r = await call(env, ana, 'POST', '/v1/stripe/payment-sheet', { product: 'free', target: postPath });
    assert.equal(r.status, 400);
    r = await call(env, null, 'POST', '/v1/stripe/payment-sheet', { product: 'post_basic', target: postPath });
    assert.equal(r.status, 401);
    // Someone else can't confirm Ana's payment.
    r = await call(env, rui, 'POST', '/v1/stripe/confirm', { paymentId: 'pi_1' });
    assert.equal(r.status, 404);
  });

  it('limits Stripe Connect calls to the artist\u2019s own account', async () => {
    let r = await call(env, ana, 'POST', '/v1/stripe/call', { callName: 'AccountCall', variables: { country: 'PT' } });
    assert.equal(r.status, 403, 'not an artist yet');
    await call(env, ana, 'PUT', `/v1/docs/User/${ana.uid}/Artist/main`, { data: { instruments: [] } });
    r = await call(env, ana, 'POST', '/v1/stripe/call', {
      callName: 'AccountCall',
      variables: { type: 'express', country: 'PT', email: 'ana@example.com' },
    });
    assert.equal(r.status, 200);
    assert.equal(r.body.body.id, 'acct_42');
    assert.match(stripeCalls.find((c) => c.url === '/v1/accounts')!.body, /country=PT/);
    const artist = await call(env, ana, 'GET', `/v1/docs/User/${ana.uid}/Artist/main`);
    assert.equal(artist.body.doc.data.stripeAccountID, 'acct_42', 'stored by the server');

    // The app can't write the account id itself...
    r = await call(env, ana, 'PATCH', `/v1/docs/User/${ana.uid}/Artist/main`, { data: { stripeAccountID: 'acct_x' } });
    assert.equal(r.status, 403);
    // ...nor look at someone else's account.
    r = await call(env, rui, 'POST', '/v1/stripe/call', {
      callName: 'RetriveAccountInformationCall',
      variables: { accountID: 'acct_42' },
    });
    assert.equal(r.status, 403);
    r = await call(env, ana, 'POST', '/v1/stripe/call', {
      callName: 'RetriveAccountInformationCall',
      variables: { accountID: 'acct_42' },
    });
    assert.equal(r.status, 200);

    r = await call(env, ana, 'POST', '/v1/stripe/call', { callName: 'DropTables', variables: {} });
    assert.equal(r.status, 400);
    r = await call(env, null, 'POST', '/v1/stripe/call', { callName: 'AccountCall', variables: {} });
    assert.equal(r.status, 401);
  });
});
