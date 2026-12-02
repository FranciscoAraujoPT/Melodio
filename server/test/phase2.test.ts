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
  await fakeStripe.listen({ port: 0, host: '127.0.0.1' });
  return `http://127.0.0.1:${(fakeStripe.server.address() as AddressInfo).port}`;
}

before(async () => {
  const stripeBase = await startFakeStripe();
  env = await startTestEnv(5498, {
    maxUploadBytes: 1024,
    stripe: { liveSecretKey: '', testSecretKey: 'sk_test_fake', connectMode: 'test', apiBase: stripeBase },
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
    assert.equal(r.body.url, `${env.baseUrl}/v1/files/${path}`);
    assert.equal(r.body.size, 15);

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
    r = await upload(ana, 'thumbnails/big.bin', Buffer.alloc(2048), 'application/octet-stream');
    assert.equal(r.status, 413);
    const res = await fetch(`${env.baseUrl}/v1/files/thumbnails/big.bin`);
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
  it('creates a PaymentSheet payment like the old Firebase function', async () => {
    const r = await call(env, ana, 'POST', '/v1/stripe/payment-sheet', {
      amount: 499,
      currency: 'EUR',
      description: 'Post premium',
    });
    assert.equal(r.status, 200, JSON.stringify(r.body));
    assert.deepEqual(r.body, {
      success: true,
      paymentId: 'pi_1',
      paymentIntent: 'pi_1_secret',
      ephemeralKey: 'ek_secret',
      customer: 'cus_123',
    });
    const intent = stripeCalls.find((c) => c.url === '/v1/payment_intents')!;
    assert.match(intent.body, /amount=499/);
    assert.match(intent.body, /currency=eur/);
    assert.equal(intent.headers['stripe-version'], '2020-08-27');
    // Defaults to the signed-in user's email.
    assert.ok(stripeCalls.some((c) => c.url.startsWith('/v1/customers?') && c.url.includes('ana%40example.com')));
  });

  it('validates input, requires auth and reports missing live keys', async () => {
    let r = await call(env, ana, 'POST', '/v1/stripe/payment-sheet', { amount: 4.99, currency: 'eur' });
    assert.equal(r.status, 400);
    r = await call(env, null, 'POST', '/v1/stripe/payment-sheet', { amount: 499, currency: 'eur' });
    assert.equal(r.status, 401);
    r = await call(env, ana, 'POST', '/v1/stripe/payment-sheet', { amount: 499, currency: 'eur', live: true });
    assert.equal(r.status, 503);
  });

  it('proxies the private Stripe Connect calls', async () => {
    let r = await call(env, ana, 'POST', '/v1/stripe/call', {
      callName: 'AccountCall',
      variables: { type: 'express', country: 'PT', email: 'ana@example.com' },
    });
    assert.equal(r.status, 200);
    assert.equal(r.body.statusCode, 200);
    assert.equal(r.body.body.id, 'acct_42');
    const acc = stripeCalls.find((c) => c.url === '/v1/accounts')!;
    assert.match(acc.body, /country=PT/);

    r = await call(env, ana, 'POST', '/v1/stripe/call', { callName: 'DropTables', variables: {} });
    assert.equal(r.status, 400);
    r = await call(env, null, 'POST', '/v1/stripe/call', { callName: 'AccountCall', variables: {} });
    assert.equal(r.status, 401);
  });
});
