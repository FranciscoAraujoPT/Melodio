-- Stripe payments created by the server. The server decides the amount and
-- applies the result (premium post/ad, paid proposal) only after Stripe
-- confirms the payment succeeded, so the app can't grant itself anything.
CREATE TABLE payments (
  id          text PRIMARY KEY,          -- Stripe PaymentIntent id
  uid         text NOT NULL,             -- who pays
  product     text NOT NULL,             -- post_basic | post_premium | proposal
  target      text NOT NULL,             -- document the payment is for
  amount      integer NOT NULL,          -- cents
  currency    text NOT NULL,
  mode        text NOT NULL,             -- test | live
  applied_at  timestamptz,               -- when the result was applied
  created_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX payments_uid_idx ON payments (uid);
