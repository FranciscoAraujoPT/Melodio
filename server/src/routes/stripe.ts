/**
 * Stripe endpoints (ported from firebase/functions).
 *
 *   POST /v1/stripe/payment-sheet  (was initStripePayment / initStripeTestPayment)
 *     {amount, currency, email?, name?, description?, live?: boolean}
 *     -> {success, paymentId, paymentIntent, ephemeralKey, customer} | {success: false, error}
 *
 *   POST /v1/stripe/call           (was the private "Stripe" API function)
 *     {callName, variables} -> {statusCode, headers, body}
 *     callName: AccountCall | CreateAccountLinkCall | RetriveAccountInformationCall | SessionsCall
 *
 * Secret keys only live in the server environment.
 */
import type { FastifyInstance } from 'fastify';
import type { Config } from '../config.ts';
import { badRequest, HttpError } from '../errors.ts';
import { requireAuth } from './auth.ts';

// Same API version the Firebase function pinned.
const STRIPE_VERSION = '2020-08-27';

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

export function registerStripeRoutes(app: FastifyInstance, { config }: { config: Config }) {
  const keyFor = (live: boolean) => {
    const key = live ? config.stripe.liveSecretKey : config.stripe.testSecretKey;
    if (!key) throw notConfigured();
    return key;
  };

  app.post('/v1/stripe/payment-sheet', async (req, reply) => {
    const user = requireAuth(req);
    const b = (req.body ?? {}) as Record<string, unknown>;
    const amount = b.amount;
    if (!Number.isInteger(amount) || (amount as number) <= 0) {
      throw badRequest('"amount" must be a positive integer (in cents).');
    }
    if (typeof b.currency !== 'string' || !/^[a-zA-Z]{3}$/.test(b.currency)) {
      throw badRequest('"currency" must be a 3-letter ISO code.');
    }
    const email = typeof b.email === 'string' && b.email ? b.email : user.email;
    const name = typeof b.name === 'string' ? b.name : undefined;
    const description = typeof b.description === 'string' ? b.description : undefined;
    const key = keyFor(b.live === true);

    try {
      const list = await stripeRequest(config, key, 'GET', '/v1/customers', { email, limit: 1 });
      if (list.statusCode >= 400) throw stripeError(list);
      let customer = (list.body as { data: { id: string }[] }).data[0];
      if (!customer) {
        const created = await stripeRequest(config, key, 'POST', '/v1/customers', { email, name });
        if (created.statusCode >= 400) throw stripeError(created);
        customer = created.body as { id: string };
      }
      const ephemeral = await stripeRequest(config, key, 'POST', '/v1/ephemeral_keys', {
        customer: customer.id,
      });
      if (ephemeral.statusCode >= 400) throw stripeError(ephemeral);
      const intent = await stripeRequest(config, key, 'POST', '/v1/payment_intents', {
        amount: amount as number,
        currency: b.currency.toLowerCase(),
        customer: customer.id,
        description,
      });
      if (intent.statusCode >= 400) throw stripeError(intent);
      const pi = intent.body as { id: string; client_secret: string };
      return {
        success: true,
        paymentId: pi.id,
        paymentIntent: pi.client_secret,
        ephemeralKey: (ephemeral.body as { secret: string }).secret,
        customer: customer.id,
      };
    } catch (e) {
      req.log.error(e, 'stripe payment-sheet failed');
      reply.code(502);
      return { success: false, error: (e as Error).message };
    }
  });

  app.post('/v1/stripe/call', async (req) => {
    requireAuth(req);
    const b = (req.body ?? {}) as { callName?: unknown; variables?: Record<string, unknown> };
    const v = (b.variables ?? {}) as Record<string, string | number | undefined>;
    const key = keyFor(config.stripe.connectMode === 'live');
    const s = (x: unknown) => (typeof x === 'string' || typeof x === 'number' ? x : undefined);

    switch (b.callName) {
      case 'AccountCall':
        return stripeRequest(config, key, 'POST', '/v1/accounts', {
          business_type: s(v.businessType),
          type: s(v.type),
          country: s(v.country),
          email: s(v.email),
        });
      case 'CreateAccountLinkCall':
        return stripeRequest(config, key, 'POST', '/v1/account_links', {
          account: s(v.account),
          type: s(v.type),
          refresh_url: s(v.refreshUrl),
          return_url: s(v.returnUrl),
        });
      case 'RetriveAccountInformationCall': {
        const id = String(s(v.accountID) ?? '');
        if (!/^acct_[A-Za-z0-9]+$/.test(id)) throw badRequest('Invalid "accountID".');
        return stripeRequest(config, key, 'GET', `/v1/accounts/${id}`);
      }
      case 'SessionsCall':
        return stripeRequest(
          config,
          key,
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
          v.connectedAccount ? { 'Stripe-Account': String(v.connectedAccount) } : {},
        );
      default:
        throw badRequest(`API Call "${String(b.callName)}" not defined as private API.`);
    }
  });
}
