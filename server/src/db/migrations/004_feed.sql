-- What people do in the video feed, used to rank it (see src/feed/ranking.ts).
--   watch:   a video was on screen for watch_ms (duration_ms when known)
--   profile: the creator's profile was opened from the video
--   search:  a Discover search; tags holds the instruments/styles searched
-- Rows go away with the account (ON DELETE CASCADE).
CREATE TABLE feed_events (
  id          bigserial PRIMARY KEY,
  uid         text NOT NULL REFERENCES auth_users(uid) ON DELETE CASCADE,
  kind        text NOT NULL CHECK (kind IN ('watch', 'profile', 'search')),
  post_id     text,
  watch_ms    integer,
  duration_ms integer,
  tags        text[],
  created_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX feed_events_uid_idx ON feed_events (uid, created_at DESC);
CREATE INDEX feed_events_post_idx ON feed_events (post_id) WHERE post_id IS NOT NULL;
