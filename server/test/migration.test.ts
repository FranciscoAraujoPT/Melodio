import { after, before, describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { firebaseScryptHash, verifyFirebaseScrypt, encodeFirebaseHash } from '../src/auth/firebase-scrypt.ts';
import { parseHashConfig } from '../src/migration/hash-config.ts';
import { importFirebase, UNOWNED } from '../src/migration/import.ts';
import type { FirebaseSource, SourceDoc, SourceFile, SourceUser } from '../src/migration/source.ts';
import { call, startTestEnv, type TestEnv } from './helpers.ts';
import { fileUrlFor } from '../src/routes/files.ts';

const SECRET = 'test-secret-test-secret-test-secret';

// Official test vector of Firebase's modified scrypt (github.com/firebase/scrypt).
const HASH_CONFIG = {
  signerKey: 'jxspr8Ki0RYycVU8zykbdLGjFQ3McFUH0uiiTvC8pVMXAn210wjLNmdZJzxUECKbm0QsEmYUSDzZvpjeJ9WmXA==',
  saltSeparator: 'Bw==',
  rounds: 8,
  memCost: 14,
};
const VECTOR = {
  password: 'user1password',
  salt: '42xEC+ixf3L2lw==',
  hash: 'lSrfV15cpx95/sZS2W9c9Kp6i/LVgQNDNC/qzrCnh1SAyZvqmZqAjTdn3aoItz+VHjoZilo78198JAdRuid5lQ==',
};

// ------------------------------------------------------------ fake Firestore values

class Timestamp {
  constructor(public seconds: number, public nanoseconds = 0) {}
  toDate() {
    return new Date(this.seconds * 1000 + this.nanoseconds / 1e6);
  }
}
class DocumentReference {
  constructor(public path: string) {}
  get id() {
    return this.path.split('/').pop()!;
  }
  get parent() {
    return null;
  }
}
class GeoPoint {
  constructor(public latitude: number, public longitude: number) {}
}

const BUCKET = 'melodio-test.firebasestorage.app';
const fbUrl = (path: string) =>
  `https://firebasestorage.googleapis.com/v0/b/${BUCKET}/o/${encodeURIComponent(path)}?alt=media&token=abc`;

const ANA = 'anaUid000000000000000000000';
const RUI = 'ruiUid000000000000000000000';

function fakeSource(): FirebaseSource & { downloads: number } {
  const docs: Record<string, SourceDoc[]> = {
    User: [
      {
        path: `User/${ANA}`,
        data: {
          email: 'Ana@Example.com',
          display_name: 'Ana',
          uid: ANA,
          created_time: new Timestamp(1_700_000_000),
          Type: 'Artist',
          photo_url: fbUrl(`users/${ANA}/uploads/avatar.png`),
          location: { city: 'Porto', latlng: new GeoPoint(41.15, -8.61) },
          favourites: [new DocumentReference('Post/p1')],
          visibility: 'true', // wrong type, should be coerced to a boolean
        },
        createTime: new Date('2025-01-01T00:00:00Z'),
        updateTime: new Date('2025-02-01T00:00:00Z'),
      },
      { path: `User/${RUI}`, data: { display_name: 'Rui', uid: RUI, Type: 'Buyer' } },
    ],
    Artist: [
      {
        path: `User/${ANA}/Artist/main`,
        data: { instruments: [new DocumentReference('Instruments/guitarra')], repertoire: ['Fado'] },
      },
    ],
    Buyer: [],
    Instruments: [{ path: 'Instruments/guitarra', data: { name: 'Guitarra', uid: 'guitarra' } }],
    MusicStyles: [],
    Post: [
      {
        path: 'Post/p1',
        data: {
          title: 'Primeiro',
          user: new DocumentReference(`User/${ANA}`),
          createdAt: new Timestamp(1_700_000_100),
          mediaContent: {
            images: [{ imageUrl: fbUrl('posts/p1/photo.jpg'), order: 0 }],
            videos: [{ videoUrl: fbUrl('posts/p1/gone.mp4'), order: 1 }],
          },
          likes: [new DocumentReference(`User/${RUI}`)],
          isPremium: 'maybe', // can't be a boolean: kept aside
        },
      },
    ],
    Advertisement: [],
    chats: [],
    chat_messages: [],
    Legacy: [{ path: 'Legacy/x', data: { a: 1 } }],
  };
  const users: SourceUser[] = [
    {
      uid: ANA,
      email: 'ana@example.com',
      emailVerified: true,
      disabled: false,
      passwordHash: VECTOR.hash,
      passwordSalt: VECTOR.salt,
      providerIds: ['password'],
    },
    { uid: RUI, email: 'rui@example.com', emailVerified: false, disabled: false, providerIds: ['google.com'] },
    { uid: 'phoneOnly', emailVerified: false, disabled: false, providerIds: ['phone'] },
  ];
  const fileBytes: Record<string, string> = {
    [`users/${ANA}/uploads/avatar.png`]: 'avatar-bytes',
    'posts/p1/photo.jpg': 'photo-bytes',
    'thumbnails/orphan.png': 'orphan',
  };
  const source = {
    projectId: 'melodio-test',
    bucket: BUCKET,
    downloads: 0,
    listCollections: async () => Object.keys(docs).filter((c) => c !== 'Artist' && c !== 'Buyer'),
    getDocuments: async (id: string) => structuredClone(docs[id] ?? []).map((d, i) => ({
      ...d,
      // structuredClone drops class instances' prototypes; use the originals.
      data: (docs[id] ?? [])[i].data,
    })),
    listUsers: async () => users,
    listFiles: async () =>
      Object.entries(fileBytes).map(
        ([path, body]): SourceFile => ({
          path,
          size: Buffer.byteLength(body),
          contentType: path.endsWith('.png') ? 'image/png' : 'image/jpeg',
          download: async () => {
            source.downloads++;
            return Buffer.from(body);
          },
        }),
      ),
  };
  return source;
}

// ------------------------------------------------------------ tests

let env: TestEnv;
let filesDir: string;

before(async () => {
  filesDir = mkdtempSync(join(tmpdir(), 'melodio-mig-'));
  env = await startTestEnv(5497, { filesDir });
});

after(async () => {
  await env?.stop();
  rmSync(filesDir, { recursive: true, force: true });
});

describe('firebase scrypt', () => {
  it('matches the official test vector', async () => {
    const h = await firebaseScryptHash(VECTOR.password, VECTOR.salt, HASH_CONFIG);
    assert.equal(h.toString('base64'), VECTOR.hash);
    const stored = encodeFirebaseHash(HASH_CONFIG, VECTOR.salt, VECTOR.hash);
    assert.equal(await verifyFirebaseScrypt(VECTOR.password, stored), true);
    assert.equal(await verifyFirebaseScrypt('wrong', stored), false);
  });

  it('parses the hash parameters block copied from the console', () => {
    const text = `hash_config {
  algorithm: SCRYPT,
  base64_signer_key: ${HASH_CONFIG.signerKey},
  base64_salt_separator: Bw==,
  rounds: 8,
  mem_cost: 14,
}`;
    assert.deepEqual(parseHashConfig(text), HASH_CONFIG);
    assert.deepEqual(parseHashConfig(JSON.stringify(HASH_CONFIG)), HASH_CONFIG);
  });
});

describe('import', () => {
  const opts = () => ({
    publicUrl: 'http://192.168.1.10:8080/',
    filesDir,
    fileSecret: SECRET,
    hashConfig: HASH_CONFIG,
  });

  it('dry run reports without writing anything', async () => {
    const source = fakeSource();
    const report = await importFirebase(source, env.db, { ...opts(), dryRun: true });
    assert.equal(report.documents.User, 2);
    assert.equal(source.downloads, 0);
    const { rows } = await env.db.query('SELECT count(*)::int AS n FROM users');
    assert.equal(rows[0].n, 0);
  });

  it('imports users, documents and files', async () => {
    const source = fakeSource();
    const report = await importFirebase(source, env.db, opts());

    assert.deepEqual(report.documents, {
      User: 2,
      Instruments: 1,
      Post: 1,
      Artist: 1,
    });
    assert.deepEqual(report.skippedCollections, ['Legacy']);
    assert.deepEqual(report.users, { imported: 2, withPassword: 1, withoutPassword: 1, skipped: 1 });
    assert.equal(report.files.copied, 3);
    assert.equal(report.files.unowned, 1);
    assert.deepEqual(report.files.missing, ['posts/p1/gone.mp4']);
    assert.ok(report.warnings.some((w) => w.includes('isPremium') && w.includes('__invalid')));

    // Ana signs in with her old Firebase password...
    let r = await call(env, null, 'POST', '/v1/auth/login', {
      email: 'ana@example.com',
      password: VECTOR.password,
    });
    assert.equal(r.status, 200, JSON.stringify(r.body));
    assert.equal(r.body.user.uid, ANA);
    assert.equal(r.body.user.emailVerified, true);
    const session = { uid: ANA, token: r.body.accessToken, refreshToken: r.body.refreshToken };
    // ...and the hash is upgraded to the server's own scrypt.
    const algo = await env.db.query('SELECT password_algo FROM auth_users WHERE uid = $1', [ANA]);
    assert.equal(algo.rows[0].password_algo, 'scrypt');

    // Documents keep their types; links point to the new server.
    r = await call(env, session, 'GET', `/v1/docs/User/${ANA}`);
    const user = r.body.doc.data;
    assert.equal(user.created_time.$ts, '2023-11-14T22:13:20.000Z');
    assert.deepEqual(user.location.latlng, { $geo: { lat: 41.15, lng: -8.61 } });
    assert.deepEqual(user.favourites, [{ $ref: 'Post/p1' }]);
    assert.equal(user.visibility, true);
    assert.equal(
      user.photo_url,
      fileUrlFor('http://192.168.1.10:8080', SECRET, `users/${ANA}/uploads/avatar.png`),
    );
    assert.equal(r.body.doc.createTime, '2025-01-01T00:00:00.000Z');

    r = await call(env, session, 'GET', '/v1/docs/Post/p1');
    assert.equal(r.body.doc.data.isPremium, undefined);
    assert.equal(r.body.doc.data.isPremium__invalid, 'maybe');
    assert.equal(
      r.body.doc.data.mediaContent.images[0].imageUrl,
      fileUrlFor('http://192.168.1.10:8080', SECRET, 'posts/p1/photo.jpg'),
    );

    r = await call(env, session, 'POST', '/v1/query', {
      collection: 'Artist',
      where: [{ field: 'instruments', op: 'array-contains', value: { $ref: 'Instruments/guitarra' } }],
    });
    assert.equal(r.body.docs.length, 1);

    // Files are served, and owned by whoever the documents say.
    const res = await fetch(fileUrlFor(env.baseUrl, SECRET, 'posts/p1/photo.jpg'));
    assert.equal(await res.text(), 'photo-bytes');
    const owners = await env.db.query('SELECT path, owner_uid FROM files ORDER BY path');
    assert.deepEqual(
      Object.fromEntries(owners.rows.map((o) => [o.path, o.owner_uid])),
      {
        'posts/p1/photo.jpg': ANA,
        'thumbnails/orphan.png': UNOWNED,
        [`users/${ANA}/uploads/avatar.png`]: ANA,
      },
    );
    assert.ok(existsSync(join(filesDir, 'thumbnails', 'orphan.png')));

    // Rui (Google account) has no password: login fails until he resets it.
    r = await call(env, null, 'POST', '/v1/auth/login', { email: 'rui@example.com', password: 'x' });
    assert.equal(r.status, 400);
  });

  it('can run again without duplicating or undoing changes', async () => {
    // Ana changes her password on the new server.
    let r = await call(env, null, 'POST', '/v1/auth/login', {
      email: 'ana@example.com',
      password: VECTOR.password,
    });
    const session = { uid: ANA, token: r.body.accessToken, refreshToken: r.body.refreshToken };
    r = await call(env, session, 'POST', '/v1/auth/password', {
      currentPassword: VECTOR.password,
      newPassword: 'nova-password',
    });
    assert.equal(r.status, 200);

    const source = fakeSource();
    const report = await importFirebase(source, env.db, opts());
    assert.equal(report.files.alreadyThere, 3);
    assert.equal(source.downloads, 0);
    const { rows } = await env.db.query('SELECT count(*)::int AS n FROM users');
    assert.equal(rows[0].n, 2);

    r = await call(env, null, 'POST', '/v1/auth/login', {
      email: 'ana@example.com',
      password: 'nova-password',
    });
    assert.equal(r.status, 200, 'the new password survives a second import');
  });
});
