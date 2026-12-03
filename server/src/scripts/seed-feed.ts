/**
 * Fills the LOCAL database with artists, videos and test profiles that show
 * each part of the feed ranking (src/feed/ranking.ts):   npm run seed:feed
 *
 * Every test profile logs in with password Teste-12345 (emails below,
 * @melodio.test). Run it again to start over: it removes its own data
 * (ids starting with "seed") first and never touches anything else.
 * Videos are generated with ffmpeg (title, artist and style written on them).
 * Check the result with:  npm run feed:explain
 */
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, statSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { hashPassword } from '../auth/passwords.ts';
import { loadConfig } from '../config.ts';
import { createPool, migrate } from '../db/pool.ts';
import { parseDocPath } from '../paths.ts';
import { fileUrlFor } from '../routes/files.ts';
import { upsertRow } from '../store.ts';

const PASSWORD = 'Teste-12345';
const email = (key: string) => `${key}@melodio.test`;

const config = loadConfig();
const host = new URL(config.databaseUrl).hostname;
if (!['localhost', '127.0.0.1', '::1'].includes(host) || config.stripe.mode === 'live') {
  console.error('seed:feed only runs on a local database (and never with STRIPE_MODE=live).');
  process.exit(1);
}

const NOW = Date.now();
const hoursAgo = (h: number) => new Date(NOW - h * 3_600_000);
const iso = (d: Date) => ({ $ts: d.toISOString() });
const ref = (path: string) => ({ $ref: path });
const inst = (id: string) => `Instruments/${id}`;
const style = (id: string) => `MusicStyles/${id}`;

const CITIES: Record<string, { lat: number; lng: number }> = {
  Lisboa: { lat: 38.7223, lng: -9.1393 },
  Porto: { lat: 41.1579, lng: -8.6291 },
  Coimbra: { lat: 40.2033, lng: -8.4103 },
  Braga: { lat: 41.5454, lng: -8.4265 },
  Faro: { lat: 37.0194, lng: -7.9304 },
};
const location = (city: string) => ({ city, name: city, country: 'Portugal', latlng: { $geo: CITIES[city] } });

// ------------------------------------------------------------------ content

interface Creator {
  key: string;
  name: string;
  city: string;
  instruments: string[];
  styles: string[];
  color: string;
  hidden?: boolean;
}
const creators: Creator[] = [
  { key: 'mariana', name: 'Mariana Fado', city: 'Lisboa', instruments: ['voz'], styles: ['fado'], color: '8E3B46' },
  { key: 'joao', name: 'João Guitarra', city: 'Porto', instruments: ['guitarra'], styles: ['fado'], color: '7A4B2A' },
  { key: 'rita', name: 'Rita Rock', city: 'Porto', instruments: ['bateria'], styles: ['rock'], color: '2B2D42' },
  { key: 'tiago', name: 'Tiago Riff', city: 'Lisboa', instruments: ['guitarra'], styles: ['rock'], color: '3D405B' },
  { key: 'ines', name: 'Inês Jazz', city: 'Lisboa', instruments: ['saxofone'], styles: ['jazz'], color: '1D3557' },
  { key: 'pedro', name: 'Pedro Piano', city: 'Coimbra', instruments: ['piano'], styles: ['jazz'], color: '264653' },
  { key: 'sofia', name: 'Sofia Pop', city: 'Faro', instruments: ['voz'], styles: ['pop'], color: 'C9184A' },
  { key: 'luis', name: 'Luís Violino', city: 'Braga', instruments: ['violino'], styles: ['erudita'], color: '5F0F40' },
  { key: 'bia', name: 'Bia Samba', city: 'Lisboa', instruments: ['timbales'], styles: ['samba'], color: '2A9D8F' },
  { key: 'nuno', name: 'DJ Nuno', city: 'Porto', instruments: [], styles: ['eletronica'], color: '6A4C93' },
  { key: 'oculto', name: 'Perfil Oculto', city: 'Lisboa', instruments: ['voz'], styles: ['fado'], color: '444444', hidden: true },
];

interface Post {
  key: string;
  creator: string;
  title: string;
  hours: number; // age
  instruments?: string[]; // default: the creator's
  likes?: number; // likes from listeners 1-16
  views?: number; // listeners who watched (>= likes)
  completes?: number; // of those, watched to the end
  likedBy?: string[]; // extra likers (listener or profile keys)
  premium?: 'active' | 'expired';
}
const posts: Post[] = [
  { key: 'm1', creator: 'mariana', title: 'Saudade em Alfama', hours: 20, likes: 4, views: 7, completes: 5 },
  { key: 'm2', creator: 'mariana', title: 'Noite de Fado', hours: 50, instruments: ['voz', 'guitarra'], likes: 3, views: 6, completes: 4 },
  { key: 'm3', creator: 'mariana', title: 'Fado Antigo (40 dias)', hours: 24 * 40, likes: 5, views: 8, completes: 6 },
  { key: 'j1', creator: 'joao', title: 'Guitarra Portuguesa ao Vivo', hours: 10, likes: 3, views: 5, completes: 3 },
  { key: 'j2', creator: 'joao', title: 'Variações em Ré', hours: 70, likes: 2, views: 5, completes: 3 },
  { key: 'r1', creator: 'rita', title: 'Solo de Bateria', hours: 5, likes: 3, views: 6, completes: 4 },
  { key: 'r2', creator: 'rita', title: 'Rock na Garagem', hours: 30, likes: 2, views: 5, completes: 3 },
  { key: 't1', creator: 'tiago', title: 'Riff Elétrico', hours: 15, likes: 3, views: 6, completes: 3 },
  { key: 't2', creator: 'tiago', title: 'Acabado de Publicar', hours: 0.2 },
  { key: 'i1', creator: 'ines', title: 'Sax ao Pôr do Sol', hours: 12, likes: 3, views: 6, completes: 4, likedBy: ['ouvinte17', 'ouvinte18', 'ouvinte19', 'ouvinte20'] },
  { key: 'i2', creator: 'ines', title: 'Jazz no Bairro', hours: 40, likes: 2, views: 5, completes: 3, likedBy: ['ouvinte17', 'ouvinte18', 'ouvinte19', 'ouvinte20'] },
  { key: 'i3', creator: 'ines', title: 'Improviso em Si', hours: 60, likes: 2, views: 4, completes: 2 },
  { key: 'p1', creator: 'pedro', title: 'Standards ao Piano', hours: 25, likes: 3, views: 6, completes: 4 },
  { key: 'p2', creator: 'pedro', title: 'Ninguém Viu Até ao Fim', hours: 30, likes: 0, views: 16, completes: 0 },
  { key: 's1', creator: 'sofia', title: 'Viral do Verão', hours: 48, likes: 15, views: 16, completes: 15 },
  { key: 's2', creator: 'sofia', title: 'Acústico Pop', hours: 20, likes: 2, views: 5, completes: 3 },
  { key: 'l1', creator: 'luis', title: 'Vivaldi (promovido)', hours: 100, likes: 1, views: 4, completes: 2, premium: 'active' },
  { key: 'l2', creator: 'luis', title: 'Bach (promoção acabou)', hours: 100, likes: 1, views: 4, completes: 2, premium: 'expired' },
  { key: 'b1', creator: 'bia', title: 'Samba de Nicho', hours: 36, likedBy: ['ouvinte17', 'ouvinte18', 'ouvinte19', 'ouvinte20'] },
  { key: 'n1', creator: 'nuno', title: 'Eletrónica de Nicho', hours: 36, likedBy: ['ouvinte17', 'ouvinte18', 'ouvinte19', 'ouvinte20'] },
  { key: 'o1', creator: 'oculto', title: 'Não devias ver isto', hours: 3, likes: 10, views: 10, completes: 10 },
];

// ------------------------------------------------------------------ test profiles

interface Watch {
  post: string;
  ratio: number; // part of the 8 s video watched (0.1 = skipped)
  hours: number;
}
interface Persona {
  key: string;
  name: string;
  shows: string;
  city?: string;
  artist?: { instruments: string[]; styles: string[] };
  searches?: { tags: string[]; hours: number }[];
  watches?: Watch[];
  likes?: string[];
  favourites?: string[];
  profileVisits?: string[];
}
const personas: Persona[] = [
  {
    key: 'fa.fado',
    name: 'Fã de Fado',
    shows: 'Interesses: pesquisou fado, viu fado até ao fim, saltou rock → fado no topo, rock no fundo.',
    searches: [{ tags: [style('fado')], hours: 2 }, { tags: [style('fado')], hours: 30 }],
    watches: [
      { post: 'm1', ratio: 1, hours: 3 },
      { post: 'j1', ratio: 1.6, hours: 3 },
      { post: 'r1', ratio: 0.1, hours: 4 },
      { post: 'r2', ratio: 0.1, hours: 4 },
      { post: 't1', ratio: 0.15, hours: 5 },
    ],
    likes: ['m1'],
  },
  {
    key: 'fa.rock',
    name: 'Fã de Rock',
    shows: 'O contrário: pesquisou rock, viu rock, saltou fado → rock no topo.',
    searches: [{ tags: [style('rock')], hours: 2 }],
    watches: [
      { post: 'r1', ratio: 1, hours: 3 },
      { post: 'm1', ratio: 0.1, hours: 4 },
      { post: 'm2', ratio: 0.1, hours: 4 },
      { post: 'j1', ratio: 0.1, hours: 5 },
    ],
    likes: ['r1'],
  },
  {
    key: 'novo',
    name: 'Utilizador Novo',
    shows: 'Sem histórico: decidem a qualidade, a novidade e a promoção (com um pouco de acaso); o vídeo do perfil oculto nunca aparece.',
  },
  {
    key: 'gemeo',
    name: 'Gosto Parecido',
    shows: 'Colaborativo: gostou de 2 vídeos de jazz que 4 ouvintes também gostaram; esses ouvintes gostam de samba e eletrónica de nicho → aparecem cedo.',
    likes: ['i1', 'i2'],
  },
  {
    key: 'lisboa',
    name: 'Perto de Lisboa',
    city: 'Lisboa',
    shows: 'Proximidade: sem histórico mas em Lisboa → artistas de Lisboa sobem um pouco (efeito pequeno, 5%).',
  },
  {
    key: 'guitarrista',
    name: 'Guitarrista',
    city: 'Porto',
    artist: { instruments: [inst('guitarra')], styles: [style('rock')] },
    shows: 'Perfil de artista (guitarra, rock) sem histórico → vídeos de guitarra e rock sobem.',
  },
  {
    key: 'ja.vi.fado',
    name: 'Já Vi o Fado Todo',
    shows: 'Gosta de fado mas viu todos os vídeos de fado hoje → descem (penalização de já visto); aparecem outros.',
    searches: [{ tags: [style('fado')], hours: 6 }],
    watches: ['m1', 'm2', 'm3', 'j1', 'j2'].map((post, i) => ({ post, ratio: 1, hours: 1 + i })),
  },
  {
    key: 'fa.ines',
    name: 'Fã da Inês',
    shows: 'Favorito + perfil aberto: a Inês Jazz está nos favoritos → os vídeos dela sobem, mas não aparecem seguidos (variedade).',
    favourites: ['ines'],
    profileVisits: ['i1'],
  },
];

// ------------------------------------------------------------------ helpers

const uidOf = (key: string) => `seed${key.replace(/[^A-Za-z0-9]/g, '')}`;
const postId = (key: string) => `seed-${key}`;
const listeners = Array.from({ length: 20 }, (_, i) => `ouvinte${String(i + 1).padStart(2, '0')}`);

const FONT = 'C\\:/Windows/Fonts/arialbd.ttf';
const esc = (t: string) => t.replace(/\\/g, '\\\\').replace(/:/g, '\\:').replace(/'/g, '\u2019').replace(/%/g, '\\%');

function makeVideo(file: string, color: string, lines: string[]) {
  if (existsSync(file) && statSync(file).size > 0) return;
  mkdirSync(dirname(file), { recursive: true });
  const font = existsSync('C:/Windows/Fonts/arialbd.ttf') ? `fontfile='${FONT}':` : '';
  const vf =
    lines
      .map(
        (t, i) =>
          `drawtext=${font}text='${esc(t)}':fontcolor=white:fontsize=${i ? 24 : 34}:x=(w-text_w)/2:y=h/2-90+${i * 56}`,
      )
      .join(',') + `,drawtext=${font}text='%{eif\\:t+1\\:d} s':fontcolor=white@0.8:fontsize=28:x=(w-text_w)/2:y=h-90`;
  execFileSync('ffmpeg', [
    '-hide_banner', '-loglevel', 'error', '-y',
    '-f', 'lavfi', '-i', `color=c=0x${color}:s=360x640:d=8:r=24`,
    '-vf', vf, '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', '-an', file,
  ]);
  execFileSync('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-y', '-ss', '1', '-i', file, '-frames:v', '1', file.replace(/\.mp4$/, '.png')]);
}

// ------------------------------------------------------------------ run

const db = createPool(config.databaseUrl);
await migrate(db);
const base = config.publicUrl || `http://localhost:${config.port}`;
const names = {
  inst: new Map((await db.query(`SELECT id, name FROM instruments`)).rows.map((r) => [r.id, r.name as string])),
  style: new Map((await db.query(`SELECT id, name FROM music_styles`)).rows.map((r) => [r.id, r.name as string])),
};

try {
  execFileSync('ffmpeg', ['-version'], { stdio: 'ignore' });
} catch {
  console.error('ffmpeg is needed to make the test videos (https://ffmpeg.org).');
  process.exit(1);
}

const c = await db.connect();
try {
  await c.query('BEGIN');
  // Start over: only rows this script made.
  await c.query(`DELETE FROM posts WHERE id LIKE 'seed-%'`);
  await c.query(`DELETE FROM artists WHERE parent_id LIKE 'seed%'`);
  await c.query(`DELETE FROM buyers WHERE parent_id LIKE 'seed%'`);
  await c.query(`DELETE FROM users WHERE id LIKE 'seed%'`);
  await c.query(`DELETE FROM files WHERE owner_uid LIKE 'seed%'`);
  await c.query(`DELETE FROM auth_users WHERE uid LIKE 'seed%'`); // feed_events go with them

  const hash = await hashPassword(PASSWORD);
  const addAccount = async (key: string, data: Record<string, unknown>) => {
    const uid = uidOf(key);
    await c.query(
      `INSERT INTO auth_users (uid, email, password_hash, email_verified) VALUES ($1, $2, $3, true)`,
      [uid, email(key), hash],
    );
    await upsertRow(c, parseDocPath(`User/${uid}`), {
      uid,
      email: email(key),
      visibility: true,
      created_time: iso(hoursAgo(24 * 60)),
      ...data,
    });
    return uid;
  };

  // Creators, with their videos.
  for (const cr of creators) {
    const uid = await addAccount(cr.key, {
      display_name: cr.name,
      Type: 'Artist',
      location: location(cr.city),
      visibility: !cr.hidden,
      description: `Perfil de teste (${cr.styles.map((s) => names.style.get(s)).join(', ')}).`,
    });
    await upsertRow(c, parseDocPath(`User/${uid}/Artist/${uid}`), {
      instruments: cr.instruments.map((i) => ref(inst(i))),
      musicStyles: cr.styles.map((s) => ref(style(s))),
      posts: posts.filter((p) => p.creator === cr.key).map((p) => ref(`Post/${postId(p.key)}`)),
    });
  }
  for (const key of listeners) {
    const uid = await addAccount(key, {
      display_name: `Ouvinte ${key.slice(-2)}`,
      Type: 'Buyer',
      location: location(Number(key.slice(-2)) % 2 ? 'Porto' : 'Lisboa'),
    });
    await upsertRow(c, parseDocPath(`User/${uid}/Buyer/${uid}`), { advertisements: [] });
  }
  for (const p of personas) {
    const uid = await addAccount(p.key, {
      display_name: p.name,
      Type: p.artist ? 'Artist' : 'Buyer',
      description: p.shows,
      ...(p.city ? { location: location(p.city) } : {}),
      favourites: (p.favourites ?? []).map((k) => ref(`User/${uidOf(k)}`)),
    });
    if (p.artist) {
      await upsertRow(c, parseDocPath(`User/${uid}/Artist/${uid}`), {
        instruments: p.artist.instruments.map(ref),
        musicStyles: p.artist.styles.map(ref),
        posts: [],
      });
    } else {
      await upsertRow(c, parseDocPath(`User/${uid}/Buyer/${uid}`), { advertisements: [] });
    }
  }

  // Posts, likes and the listeners' watches.
  const generic = listeners.slice(0, 16);
  const events: unknown[][] = [];
  for (const [n, p] of posts.entries()) {
    const cr = creators.find((x) => x.key === p.creator)!;
    const uid = uidOf(cr.key);
    const instruments = p.instruments ?? cr.instruments;
    const path = `users/${uid}/uploads/${p.key}.mp4`;
    const file = resolve(config.filesDir, path);
    makeVideo(file, cr.color, [
      p.title,
      `${cr.name} · ${cr.city}`,
      [cr.styles.map((s) => names.style.get(s) ?? s).join(', '), instruments.map((i) => names.inst.get(i) ?? i).join(', ')]
        .filter(Boolean)
        .join(' · '),
    ]);
    for (const f of [path, path.replace(/\.mp4$/, '.png')]) {
      await c.query(
        `INSERT INTO files (path, owner_uid, content_type, size) VALUES ($1, $2, $3, $4)`,
        [f, uid, f.endsWith('.mp4') ? 'video/mp4' : 'image/png', statSync(resolve(config.filesDir, f)).size],
      );
    }

    // Rotate the generic listeners so each post has different fans.
    const rotated = [...generic.slice(n % 16), ...generic.slice(0, n % 16)];
    const viewers = rotated.slice(0, p.views ?? 0);
    const likers = new Set([
      ...rotated.slice(0, p.likes ?? 0),
      ...(p.likedBy ?? []),
      ...personas.filter((x) => x.likes?.includes(p.key)).map((x) => x.key),
    ]);
    for (const [i, v] of viewers.entries()) {
      const full = i < (p.completes ?? 0);
      events.push([uidOf(v), 'watch', postId(p.key), full ? 8200 : 900, 8000, hoursAgo(Math.min(p.hours, 6 + i))]);
    }

    const premiumEnd =
      p.premium === 'active' ? hoursAgo(-24 * 10) : p.premium === 'expired' ? hoursAgo(24 * 2) : null;
    await upsertRow(
      c,
      parseDocPath(`Post/${postId(p.key)}`),
      {
        title: p.title,
        songName: p.title,
        user: ref(`User/${uid}`),
        uid,
        instruments: instruments.map((i) => ref(inst(i))),
        styles: cr.styles.map((s) => ref(style(s))),
        likes: [...likers].map((k) => ref(`User/${uidOf(k)}`)),
        comments: [],
        createdAt: iso(hoursAgo(p.hours)),
        isPremium: p.premium !== undefined,
        ...(premiumEnd ? { premiumDateEnd: iso(premiumEnd) } : {}),
        mediaContent: {
          images: [],
          sounds: [],
          videos: [
            {
              order: 0,
              videoUrl: fileUrlFor(base, config.jwtSecret, path),
              thumbnail: fileUrlFor(base, config.jwtSecret, path.replace(/\.mp4$/, '.png')),
            },
          ],
        },
      },
      { createTime: hoursAgo(p.hours) },
    );
  }

  // What each test profile did.
  for (const p of personas) {
    const uid = uidOf(p.key);
    for (const s of p.searches ?? []) {
      await c.query(`INSERT INTO feed_events (uid, kind, tags, created_at) VALUES ($1, 'search', $2, $3)`, [
        uid,
        s.tags,
        hoursAgo(s.hours),
      ]);
    }
    for (const w of p.watches ?? []) {
      events.push([uid, 'watch', postId(w.post), Math.round(8000 * w.ratio), 8000, hoursAgo(w.hours)]);
    }
    for (const v of p.profileVisits ?? []) events.push([uid, 'profile', postId(v), null, null, hoursAgo(2)]);
  }
  for (const e of events) {
    await c.query(
      `INSERT INTO feed_events (uid, kind, post_id, watch_ms, duration_ms, created_at) VALUES ($1, $2, $3, $4, $5, $6)`,
      e,
    );
  }
  await c.query('COMMIT');
} catch (e) {
  await c.query('ROLLBACK');
  throw e;
} finally {
  c.release();
}
await db.end();

console.log(`Created ${creators.length} artists, ${posts.length} videos and ${listeners.length} listeners.\n`);
console.log(`Test profiles (password ${PASSWORD}):`);
for (const p of personas) console.log(`  ${email(p.key).padEnd(28)} ${p.shows}`);
console.log('\nSee how each one is ranked: npm run feed:explain [-- email]');
