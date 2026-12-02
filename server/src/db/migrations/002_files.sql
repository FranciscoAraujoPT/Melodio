-- Uploaded files (replaces Firebase Storage). Bytes live on disk under
-- FILES_DIR/<path>; this table records who owns each path.
CREATE TABLE files (
  path         text PRIMARY KEY,
  owner_uid    text NOT NULL,
  content_type text,
  size         bigint NOT NULL,
  created_at   timestamptz NOT NULL DEFAULT now(),
  updated_at   timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX files_owner_idx ON files (owner_uid);
