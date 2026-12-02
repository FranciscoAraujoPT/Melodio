# Melodio API server

Node.js + Fastify + PostgreSQL. Replaces Firebase (Auth + Firestore) for the app.

## Run locally

```powershell
cd server
npm install
copy .env.example .env   # then set JWT_SECRET to a long random string
npm run db               # terminal 1: local Postgres 17 on port 5433 (data in server/data/pg)
npm run dev              # terminal 2: API on http://localhost:8080 (applies migrations on start)
```

With Docker Desktop you can use `docker compose up -d` instead of `npm run db`.

```powershell
npm test        # end-to-end tests against a throwaway Postgres
npm run typecheck
```

## API

All bodies are JSON. Send `Authorization: Bearer <accessToken>` when signed in.
Errors look like `{"error": {"code": "permission-denied", "message": "..."}}`.

### Auth

| Method | Path | Body |
| --- | --- | --- |
| POST | `/v1/auth/signup` | `{email, password}` |
| POST | `/v1/auth/login` | `{email, password}` |
| POST | `/v1/auth/refresh` | `{refreshToken}` (rotates the token) |
| POST | `/v1/auth/logout` | `{refreshToken}` |
| GET | `/v1/auth/me` | |
| POST | `/v1/auth/password` | `{currentPassword, newPassword}` |
| POST | `/v1/auth/email` | `{password, newEmail}` |
| POST | `/v1/auth/password-reset` | `{email}` (token is logged; no mail server yet) |
| POST | `/v1/auth/password-reset/confirm` | `{token, newPassword}` |
| DELETE | `/v1/auth/me` | deletes the account and its User/Artist/Buyer docs |

Sign-in responses: `{user: {uid, email, emailVerified}, accessToken, refreshToken, expiresIn}`.
Access tokens last 1 hour, refresh tokens 30 days.

### Documents

Paths keep the Firestore layout: `User/{uid}`, `User/{uid}/Artist/{id}`, `Post/{id}`, ...

| Method | Path | Meaning |
| --- | --- | --- |
| GET | `/v1/docs/{path}` | `{exists, doc}` |
| PUT | `/v1/docs/{path}` `[?merge=true]` | set / set with merge, body `{data}` |
| PATCH | `/v1/docs/{path}` | update existing doc (404 if missing), body `{data}` |
| DELETE | `/v1/docs/{path}` | delete |
| POST | `/v1/collections/{collectionPath}` | add with generated id, body `{data}` |
| POST | `/v1/query` | `{collection, where, orderBy, limit, offset}` → `{docs}` |
| POST | `/v1/count` | same body → `{count}` |

A doc is `{path, id, data, createTime, updateTime}`. Special values in `data`:
`{"$ts": "ISO date"}`, `{"$ref": "User/abc"}`, `{"$geo": {"lat": 0, "lng": 0}}`.
Write transforms: `{"$op": "arrayUnion" | "arrayRemove", "elements": [...]}`,
`{"$op": "delete"}`, `{"$op": "serverTimestamp"}`, `{"$op": "increment", "by": 1}`.

Query operators: `== != < <= > >= array-contains array-contains-any in not-in`.
A bare sub-collection name (`"Artist"`) queries across all users.

Access rules live in `src/rules.ts`; table layout in `src/db/migrations/`.
