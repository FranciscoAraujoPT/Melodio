-- Melodio initial schema.
--
-- Each former Firestore collection is a table. Document ids are kept as text
-- (Firestore ids are migrated as-is). References to other documents are stored
-- as document paths such as 'User/abc' or 'User/abc/Artist/xyz', which keeps the
-- app's DocumentReference model working. Nested structs (location, media,
-- comments, ratings, proposal) are jsonb. `extra` keeps any field that is not a
-- known column so nothing is lost during the migration.

-- ---------------------------------------------------------------- auth

CREATE TABLE auth_users (
  uid            text PRIMARY KEY,
  email          text NOT NULL,
  password_hash  text,
  -- 'scrypt' for passwords set on this server, 'firebase-scrypt' for hashes
  -- imported from Firebase Auth (re-hashed with scrypt on next login).
  password_algo  text NOT NULL DEFAULT 'scrypt',
  email_verified boolean NOT NULL DEFAULT false,
  disabled       boolean NOT NULL DEFAULT false,
  created_at     timestamptz NOT NULL DEFAULT now(),
  last_login_at  timestamptz
);
CREATE UNIQUE INDEX auth_users_email_key ON auth_users (lower(email));

CREATE TABLE refresh_tokens (
  token_hash text PRIMARY KEY,
  uid        text NOT NULL REFERENCES auth_users(uid) ON DELETE CASCADE,
  expires_at timestamptz NOT NULL,
  revoked_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX refresh_tokens_uid_idx ON refresh_tokens (uid);

CREATE TABLE password_reset_tokens (
  token_hash text PRIMARY KEY,
  uid        text NOT NULL REFERENCES auth_users(uid) ON DELETE CASCADE,
  expires_at timestamptz NOT NULL,
  used_at    timestamptz
);

-- ---------------------------------------------------------------- data

-- Collection 'User' (document id = auth uid).
CREATE TABLE users (
  id            text PRIMARY KEY,
  email         text,
  display_name  text,
  photo_url     text,
  uid           text,
  created_time  timestamptz,
  phone_number  text,
  type          text,
  ratings       jsonb,
  favourites    text[],
  description   text,
  location      jsonb,
  visibility    boolean,
  extra         jsonb NOT NULL DEFAULT '{}',
  _created_at   timestamptz NOT NULL DEFAULT now(),
  _updated_at   timestamptz NOT NULL DEFAULT now()
);

-- Sub-collection 'User/{uid}/Artist'.
CREATE TABLE artists (
  parent_id              text NOT NULL,
  id                     text NOT NULL,
  instruments            text[],
  music_styles           text[],
  posts                  text[],
  repertoire             text[],
  stripe_account_id      text,
  stripe_charges_enable  boolean,
  extra                  jsonb NOT NULL DEFAULT '{}',
  _created_at            timestamptz NOT NULL DEFAULT now(),
  _updated_at            timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (parent_id, id)
);
CREATE INDEX artists_instruments_idx ON artists USING gin (instruments);
CREATE INDEX artists_music_styles_idx ON artists USING gin (music_styles);

-- Sub-collection 'User/{uid}/Buyer'.
CREATE TABLE buyers (
  parent_id       text NOT NULL,
  id              text NOT NULL,
  advertisements  text[],
  extra           jsonb NOT NULL DEFAULT '{}',
  _created_at     timestamptz NOT NULL DEFAULT now(),
  _updated_at     timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (parent_id, id)
);

-- Collection 'Instruments'.
CREATE TABLE instruments (
  id          text PRIMARY KEY,
  name        text,
  uid         text,
  extra       jsonb NOT NULL DEFAULT '{}',
  _created_at timestamptz NOT NULL DEFAULT now(),
  _updated_at timestamptz NOT NULL DEFAULT now()
);

-- Collection 'MusicStyles'.
CREATE TABLE music_styles (
  id          text PRIMARY KEY,
  name        text,
  uid         text,
  extra       jsonb NOT NULL DEFAULT '{}',
  _created_at timestamptz NOT NULL DEFAULT now(),
  _updated_at timestamptz NOT NULL DEFAULT now()
);

-- Collection 'Post'.
CREATE TABLE posts (
  id                text PRIMARY KEY,
  media_content     jsonb,
  comments          jsonb,
  title             text,
  song_name         text,
  instruments       text[],
  styles            text[],
  likes             text[],
  "user"            text,
  uid               text,
  created_at        timestamptz,
  is_premium        boolean,
  premium_date_end  timestamptz,
  extra             jsonb NOT NULL DEFAULT '{}',
  _created_at       timestamptz NOT NULL DEFAULT now(),
  _updated_at       timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX posts_user_idx ON posts ("user");
CREATE INDEX posts_created_at_idx ON posts (created_at DESC);

-- Collection 'Advertisement'.
CREATE TABLE advertisements (
  id                text PRIMARY KEY,
  title             text,
  description       text,
  location          jsonb,
  date_initial      timestamptz,
  date_final        timestamptz,
  price             double precision,
  "user"            text,
  uid               text,
  is_premium        boolean,
  premium_date_end  timestamptz,
  extra             jsonb NOT NULL DEFAULT '{}',
  _created_at       timestamptz NOT NULL DEFAULT now(),
  _updated_at       timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX advertisements_user_idx ON advertisements ("user");

-- Collection 'chats'.
CREATE TABLE chats (
  id                    text PRIMARY KEY,
  last_message          text,
  last_message_time     timestamptz,
  group_chat_id         bigint,
  users                 text[],
  user_a                text,
  user_b                text,
  last_message_sent_by  text,
  last_message_seen_by  text[],
  active_users          text[],
  extra                 jsonb NOT NULL DEFAULT '{}',
  _created_at           timestamptz NOT NULL DEFAULT now(),
  _updated_at           timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX chats_users_idx ON chats USING gin (users);
CREATE INDEX chats_last_message_time_idx ON chats (last_message_time DESC);

-- Collection 'chat_messages'.
CREATE TABLE chat_messages (
  id              text PRIMARY KEY,
  chat            text,
  text            text,
  "timestamp"     timestamptz,
  image           text,
  video           text,
  "user"          text,
  is_notification boolean,
  file            text,
  proposal        jsonb,
  extra           jsonb NOT NULL DEFAULT '{}',
  _created_at     timestamptz NOT NULL DEFAULT now(),
  _updated_at     timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX chat_messages_chat_idx ON chat_messages (chat, "timestamp" DESC);
