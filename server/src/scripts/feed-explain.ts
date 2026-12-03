/**
 * Shows how the feed is ranked for the test profiles made by seed:feed
 * (or for one email):   npm run feed:explain [-- fa.fado@melodio.test]
 *
 * Runs the real POST /v1/feed in-process (no server needed) with
 * explain: true, so each line shows the parts of the score.
 */
import { buildApp } from '../app.ts';
import { signAccessToken } from '../auth/tokens.ts';
import { loadConfig } from '../config.ts';
import { createPool } from '../db/pool.ts';

const config = loadConfig();
const db = createPool(config.databaseUrl);
const only = process.argv[2]?.toLowerCase();

const { rows: people } = await db.query<{ uid: string; email: string; name: string; shows: string }>(
  `SELECT a.uid, a.email, u.display_name AS name, u.description AS shows
   FROM auth_users a JOIN users u ON u.id = a.uid
   WHERE ${only ? 'lower(a.email) = $1' : `a.uid LIKE 'seed%' AND a.email NOT LIKE 'ouvinte%'
     AND COALESCE(u.description, '') NOT LIKE 'Perfil de teste%'`}
   ORDER BY a.created_at, a.email`,
  only ? [only] : [],
);
if (people.length === 0) {
  console.log(only ? `No account ${only}.` : 'No test profiles: run npm run seed:feed first.');
  process.exit(1);
}

const { app } = await buildApp({ db, config, logger: false });
const cols = ['relevance', 'collaborative', 'quality', 'freshness', 'proximity', 'premium', 'searchMatch', 'exploration', 'penalty'];
const short = ['interesse', 'colab', 'qualid', 'novid', 'perto', 'premium', 'pesquisa', 'acaso', 'penaliz'];
const pad = (s: string, n: number) => (s.length > n ? s.slice(0, n - 1) + '…' : s.padEnd(n));

for (const p of people) {
  const token = signAccessToken(config, { uid: p.uid, email: p.email });
  const res = await app.inject({
    method: 'POST',
    url: '/v1/feed',
    headers: { authorization: `Bearer ${token}` },
    payload: { limit: 20, explain: true },
  });
  const body = res.json() as { ranking?: { title: string; score: number; parts: Record<string, number> }[] };
  console.log(`\n=== ${p.name} <${p.email}>`);
  if (p.shows) console.log(`    ${p.shows}`);
  if (!body.ranking) {
    console.log(`    error ${res.statusCode}: ${res.body}`);
    continue;
  }
  console.log(`    ${'#'.padStart(2)}  ${pad('vídeo', 30)} ${'total'.padStart(6)}  ${short.map((s) => s.padStart(8)).join('')}`);
  body.ranking.forEach((r, i) => {
    const parts = cols.map((k) => (r.parts[k] ?? 0).toFixed(2).padStart(8)).join('');
    console.log(`    ${String(i + 1).padStart(2)}  ${pad(r.title ?? '', 30)} ${r.score.toFixed(3).padStart(6)}  ${parts}`);
  });
}
console.log(`
interesse 0-1 (0,5 = neutro) · colab = gostos parecidos · qualid = gostos e vistos até ao fim
novid = metade a cada 3 dias · penaliz = multiplicador (já visto, já gostou, próprio)
"acaso" muda a cada pedido, por isso a ordem varia um pouco entre execuções.`);
await app.close();
await db.end();
