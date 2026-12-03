/**
 * Stripe (ported from firebase/functions, now with the server in charge of
 * prices and results).
 *
 *   POST /v1/stripe/payment-sheet  {product, target}
 *     product: post_basic | post_premium (target: Post/… or Advertisement/… you own)
 *              proposal (target: chat_messages/… — an accepted proposal you made)
 *     -> {success, paymentId, paymentIntent, ephemeralKey, customer} | {success: false, error}
 *     The amount comes from the server, never from the app.
 *
 *   POST /v1/stripe/confirm        {paymentId}
 *     Asks Stripe whether the payment succeeded and, if so, applies it
 *     (premium for N days, or proposal marked as paid). Safe to call twice.
 *
 *   POST /v1/stripe/webhook        Stripe → server (signed with STRIPE_WEBHOOK_SECRET);
 *     applies payments even if the app closed before confirming.
 *
 *   POST /v1/stripe/call           {callName, variables} -> {statusCode, headers, body}
 *     Stripe Connect for artists, limited to the caller's own account.
 *
 * Secret keys only live in the server environment; STRIPE_MODE picks test or live.
 */
import type { FastifyInstance, FastifyRequest } from 'fastify';
import { createHmac, timingSafeEqual } from 'node:crypto';
import type { Config } from '../config.ts';
import type { Db } from '../db/pool.ts';
import { badRequest, forbidden, HttpError, notFound } from '../errors.ts';
import { parseDocPath } from '../paths.ts';
import type { Store } from '../store.ts';
import { isRef, type Wire } from '../values.ts';
import { requireAuth } from './auth.ts';

// Same API version the Firebase function pinned.
const STRIPE_VERSION = '2020-08-27';

/** What can be bought, and for how much. Prices in cents. */
export const PRODUCTS: Record<string, { amount?: number; days?: number; label: string }> = {
  post_basic: { amount: 299, days: 10, label: 'Destaque Get Started (10 dias)' },
  post_premium: { amount: 699, days: 30, label: 'Destaque Premium (30 dias)' },
  proposal: { label: 'Pagamento de proposta' },
};

type Params = Record<string, string | number | boolean | null | undefined>;

interface StripeResult {
  statusCode: number;
  headers: Record<string, string>;
  body: unknown;
}

function formEncode(params: Params) {
  const form = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) {
    if (v !== undefined && v !== null && v !== '') form.append(k, String(v));
  }
  return form;
}

export async function stripeRequest(
  config: Config,
  key: string,
  method: 'GET' | 'POST',
  path: string,
  params: Params = {},
  extraHeaders: Record<string, string> = {},
): Promise<StripeResult> {
  const form = formEncode(params);
  const query = method === 'GET' && [...form].length ? `?${form}` : '';
  const res = await fetch(`${config.stripe.apiBase}${path}${query}`, {
    method,
    headers: {
      Authorization: `Bearer ${key}`,
      'Stripe-Version': STRIPE_VERSION,
      ...(method === 'POST' ? { 'Content-Type': 'application/x-www-form-urlencoded' } : {}),
      ...extraHeaders,
    },
    body: method === 'POST' ? form : undefined,
  });
  const text = await res.text();
  let body: unknown = text;
  try {
    body = JSON.parse(text);
  } catch {
    // keep the raw text
  }
  return {
    statusCode: res.status,
    headers: { 'content-type': res.headers.get('content-type') ?? '' },
    body,
  };
}

const stripeError = (r: StripeResult) => {
  const message = (r.body as { error?: { message?: string } })?.error?.message;
  return new Error(message ?? `Stripe request failed (${r.statusCode})`);
};

const notConfigured = () =>
  new HttpError(503, 'stripe-not-configured', 'Stripe is not configured on the server.');

const refPath = (v: Wire | undefined) => (isRef(v) ? v.$ref : null);

/** Verifies the Stripe-Signature header (t=…,v1=…) of a webhook call. */
export function verifyStripeSignature(
  secret: string,
  payload: string,
  header: string | undefined,
  toleranceSeconds = 300,
): boolean {
  if (!secret || !header) return false;
  const parts = Object.fromEntries(
    header.split(',').map((p) => {
      const i = p.indexOf('=');
      return [p.slice(0, i), p.slice(i + 1)];
    }),
  );
  const signatures = header
    .split(',')
    .filter((p) => p.startsWith('v1='))
    .map((p) => p.slice(3));
  const t = Number(parts.t);
  if (!t || Math.abs(Date.now() / 1000 - t) > toleranceSeconds) return false;
  const expected = createHmac('sha256', secret).update(`${t}.${payload}`).digest('hex');
  return signatures.some(
    (s) => s.length === expected.length && timingSafeEqual(Buffer.from(s), Buffer.from(expected)),
  );
}

interface PaymentRow {
  id: string;
  uid: string;
  product: string;
  target: string;
  amount: number;
  applied_at: Date | null;
}

export function registerStripeRoutes(
  app: FastifyInstance,
  { config, db, store }: { config: Config; db: Db; store: Store },
) {
  const key = () => {
    const k =
      config.stripe.mode === 'live' ? config.stripe.liveSecretKey : config.stripe.testSecretKey;
    if (!k) throw notConfigured();
    return k;
  };

  /** Checks what is being bought and returns the amount the server charges. */
  const priceFor = async (uid: string, product: string, target: string) => {
    const p = PRODUCTS[product];
    if (!p) throw badRequest(`Unknown product "${product}".`);
    const loc = parseDocPath(target);
    const doc = await store.get({ uid, email: '' }, loc.path);
    if (!doc) throw notFound('That item no longer exists.');
    if (product === 'proposal') {
      if (loc.collection.name !== 'chat_messages') throw badRequest('Not a proposal.');
      const proposal = doc.data.proposal as Record<string, Wire> | undefined;
      if (!proposal) throw badRequest('This message is not a proposal.');
      if (refPath(doc.data.user) !== `User/${uid}`) throw forbidden('Only who made the proposal pays it.');
      if (proposal.artist_agree !== true) throw badRequest('The proposal was not accepted yet.');
      if (proposal.paid === true) throw badRequest('This proposal is already paid.');
      const price = Number(proposal.suggested_price);
      if (!Number.isFinite(price) || price <= 0) throw badRequest('The proposal has no price.');
      return { amount: Math.round(price * 100), label: `${p.label}: ${proposal.suggested_title ?? ''}` };
    }
    if (loc.collection.name !== 'Post' && loc.collection.name !== 'Advertisement') {
      throw badRequest('Only posts and ads can be promoted.');
    }
    if (refPath(doc.data.user) !== `User/${uid}`) throw forbidden('You can only promote your own posts.');
    return { amount: p.amount!, label: p.label };
  };

  /** Applies a succeeded payment once (premium days, or proposal paid). */
  const apply = async (payment: PaymentRow) => {
    const claimed = await db.query(
      'UPDATE payments SET applied_at = now() WHERE id = $1 AND applied_at IS NULL',
      [payment.id],
    );
    if (!claimed.rowCount) return false; // already applied
    const p = PRODUCTS[payment.product];
    if (payment.product === 'proposal') {
      await store.adminWrite(payment.target, { 'proposal.paid': true }, 'update');
    } else {
      const current = await store.get({ uid: payment.uid, email: '' }, payment.target);
      const end = current?.data.premiumDateEnd as { $ts?: string } | undefined;
      const from = Math.max(Date.now(), end?.$ts ? Date.parse(end.$ts) : 0);
      const until = new Date(from + p.days! * 86_400_000);
      await store.adminWrite(
        payment.target,
        { isPremium: true, premiumDateEnd: { $ts: until.toISOString() } },
        'update',
      );
    }
    return true;
  };

  app.post('/v1/stripe/payment-sheet', async (req, reply) => {
    const user = requireAuth(req);
    const b = (req.body ?? {}) as Record<string, unknown>;
    if (typeof b.product !== 'string' || typeof b.target !== 'string') {
      throw badRequest('"product" and "target" are required.');
    }
    const { amount, label } = await priceFor(user.uid, b.product, b.target);
    const k = key();
    const currency = 'eur';
    try {
      const list = await stripeRequest(config, k, 'GET', '/v1/customers', {
        email: user.email,
        limit: 1,
      });
      if (list.statusCode >= 400) throw stripeError(list);
      let customer = (list.body as { data: { id: string }[] }).data[0];
      if (!customer) {
        const created = await stripeRequest(config, k, 'POST', '/v1/customers', {
          email: user.email,
          'metadata[uid]': user.uid,
        });
        if (created.statusCode >= 400) throw stripeError(created);
        customer = created.body as { id: string };
      }
      const ephemeral = await stripeRequest(config, k, 'POST', '/v1/ephemeral_keys', {
        customer: customer.id,
      });
      if (ephemeral.statusCode >= 400) throw stripeError(ephemeral);
      const intent = await stripeRequest(config, k, 'POST', '/v1/payment_intents', {
        amount,
        currency,
        customer: customer.id,
        description: label,
        'metadata[uid]': user.uid,
        'metadata[product]': b.product,
        'metadata[target]': b.target,
      });
      if (intent.statusCode >= 400) throw stripeError(intent);
      const pi = intent.body as { id: string; client_secret: string };
      await db.query(
        `INSERT INTO payments(id, uid, product, target, amount, currency, mode)
         VALUES ($1, $2, $3, $4, $5, $6, $7)`,
        [pi.id, user.uid, b.product, b.target, amount, currency, config.stripe.mode],
      );
      return {
        success: true,
        paymentId: pi.id,
        paymentIntent: pi.client_secret,
        ephemeralKey: (ephemeral.body as { secret: string }).secret,
        customer: customer.id,
        amount,
      };
    } catch (e) {
      req.log.error(e, 'stripe payment-sheet failed');
      reply.code(502);
      return { success: false, error: (e as Error).message };
    }
  });

  app.post('/v1/stripe/confirm', async (req) => {
    const user = requireAuth(req);
    const id = (req.body as Record<string, unknown> | null)?.paymentId;
    if (typeof id !== 'string') throw badRequest('"paymentId" is required.');
    const { rows } = await db.query<PaymentRow>('SELECT * FROM payments WHERE id = $1', [id]);
    const payment = rows[0];
    if (!payment || payment.uid !== user.uid) throw notFound('Payment not found.');
    if (payment.applied_at) return { applied: true };
    const pi = await stripeRequest(config, key(), 'GET', `/v1/payment_intents/${id}`);
    if (pi.statusCode >= 400) throw new HttpError(502, 'stripe-error', stripeError(pi).message);
    const status = (pi.body as { status?: string }).status;
    if (status !== 'succeeded') return { applied: false, status };
    await apply(payment);
    return { applied: true };
  });

  // Stripe needs the exact raw body to check the signature.
  app.register(async (scope) => {
    scope.removeAllContentTypeParsers();
    scope.addContentTypeParser('*', { parseAs: 'string' }, (_req, body, done) => done(null, body));
    scope.post('/v1/stripe/webhook', async (req, reply) => {
      const raw = req.body as string;
      if (
        !verifyStripeSignature(
          config.stripe.webhookSecret,
          raw,
          req.headers['stripe-signature'] as string | undefined,
        )
      ) {
        reply.code(400);
        return { error: { code: 'invalid-signature', message: 'Invalid Stripe signature.' } };
      }
      const event = JSON.parse(raw) as { type: string; data: { object: { id: string } } };
      if (event.type === 'payment_intent.succeeded') {
        const { rows } = await db.query<PaymentRow>('SELECT * FROM payments WHERE id = $1', [
          event.data.object.id,
        ]);
        if (rows[0]) await apply(rows[0]);
      }
      return { received: true };
    });
  });

  // Where Stripe sends the artist after (or when it interrupts) the onboarding.
  const backToApp = (title: string, text: string) =>
    '<!doctype html><html lang="pt"><head><meta charset="utf-8">' +
    '<meta name="viewport" content="width=device-width,initial-scale=1"><title>Melodio</title>' +
    '<style>body{font-family:system-ui,sans-serif;max-width:420px;margin:48px auto;padding:0 16px;color:#4a3045}</style>' +
    `</head><body><h2>${title}</h2><p>${text}</p></body></html>`;
  const pageHeaders = { 'content-type': 'text/html; charset=utf-8', 'content-security-policy': "default-src 'none'; style-src 'unsafe-inline'" };
  app.get('/stripe/return', async (_req, reply) =>
    reply.headers(pageHeaders).send(backToApp('Registo enviado', 'Já podes voltar à app Melodio. Os pagamentos ficam ativos quando o Stripe concluir a verificação.')),
  );
  app.get('/stripe/refresh', async (_req, reply) =>
    reply.headers(pageHeaders).send(backToApp('O link expirou', 'Volta à app Melodio e abre de novo as Definições de Pagamento.')),
  );

  /** The caller's Artist document, which holds their Stripe Connect account. */
  const artistOf = async (uid: string) => {
    const { rows } = await db.query<{ id: string; stripe_account_id: string | null }>(
      'SELECT id, stripe_account_id FROM artists WHERE parent_id = $1 ORDER BY _created_at LIMIT 1',
      [uid],
    );
    return rows[0];
  };

  app.post('/v1/stripe/call', async (req: FastifyRequest) => {
    const { uid } = requireAuth(req);
    const b = (req.body ?? {}) as { callName?: unknown; variables?: Record<string, unknown> };
    const v = (b.variables ?? {}) as Record<string, string | number | undefined>;
    const k = key();
    const s = (x: unknown) => (typeof x === 'string' || typeof x === 'number' ? x : undefined);
    const artist = await artistOf(uid);

    switch (b.callName) {
      case 'AccountCall': {
        if (!artist) throw forbidden('Only artists can receive payments.');
        if (artist.stripe_account_id) {
          // Already has one: return it instead of creating another.
          return { statusCode: 200, headers: {}, body: { id: artist.stripe_account_id } };
        }
        const r = await stripeRequest(config, k, 'POST', '/v1/accounts', {
          business_type: s(v.businessType),
          type: s(v.type),
          country: s(v.country),
          email: s(v.email),
          'metadata[uid]': uid,
        });
        const id = (r.body as { id?: string })?.id;
        if (r.statusCode < 400 && id) {
          await store.adminWrite(`User/${uid}/Artist/${artist.id}`, { stripeAccountID: id }, 'update');
        }
        return r;
      }
      case 'CreateAccountLinkCall': {
        if (!artist?.stripe_account_id || s(v.account) !== artist.stripe_account_id) {
          throw forbidden('That is not your Stripe account.');
        }
        return stripeRequest(config, k, 'POST', '/v1/account_links', {
          account: artist.stripe_account_id,
          type: s(v.type),
          refresh_url: s(v.refreshUrl),
          return_url: s(v.returnUrl),
        });
      }
      case 'RetriveAccountInformationCall': {
        if (!artist?.stripe_account_id || s(v.accountID) !== artist.stripe_account_id) {
          throw forbidden('That is not your Stripe account.');
        }
        const r = await stripeRequest(config, k, 'GET', `/v1/accounts/${artist.stripe_account_id}`);
        const enabled = (r.body as { charges_enabled?: boolean })?.charges_enabled;
        if (r.statusCode < 400 && typeof enabled === 'boolean') {
          await store.adminWrite(
            `User/${uid}/Artist/${artist.id}`,
            { stripeChargesEnable: enabled },
            'update',
          );
        }
        return r;
      }
      case 'SessionsCall': {
        const connected = String(s(v.connectedAccount) ?? '');
        const owner = await db.query('SELECT 1 FROM artists WHERE stripe_account_id = $1', [
          connected,
        ]);
        if (!connected || !owner.rowCount) throw forbidden('Unknown artist account.');
        return stripeRequest(
          config,
          k,
          'POST',
          '/v1/checkout/sessions',
          {
            cancel_url: s(v.cancelUrl),
            success_url: s(v.successUrl),
            'line_items[0][price_data][currency]': s(v.currency),
            'line_items[0][price_data][product_data][name]': s(v.productName),
            'line_items[0][price_data][unit_amount]': s(v.unitAmount),
            'line_items[0][quantity]': s(v.quantity),
            mode: 'payment',
          },
          { 'Stripe-Account': connected },
        );
      }
      default:
        throw badRequest(`API Call "${String(b.callName)}" not defined as private API.`);
    }
  });
}

