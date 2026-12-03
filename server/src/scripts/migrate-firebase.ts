/**
 * Copies the Firebase project into the local database and file storage.
 *
 *   npm run migrate:firebase -- --service-account ./firebase-key.json \
 *       [--hash-config ./hash-config.txt] [--bucket name] [--public-url url] \
 *       [--dry-run] [--skip-files]
 *
 * Read-only on the Firebase side. Safe to run again (upserts).
 * See README.md, "Migrating the data from Firebase".
 */
import { readFileSync, writeFileSync } from 'node:fs';
import { parseArgs } from 'node:util';
import { loadConfig } from '../config.ts';
import { createPool, migrate } from '../db/pool.ts';
import { openFirebase } from '../migration/firebase-source.ts';
import { parseHashConfig } from '../migration/hash-config.ts';
import { importFirebase } from '../migration/import.ts';

const { values } = parseArgs({
  options: {
    'service-account': { type: 'string' },
    'hash-config': { type: 'string' },
    bucket: { type: 'string' },
    'public-url': { type: 'string' },
    'dry-run': { type: 'boolean', default: false },
    'skip-files': { type: 'boolean', default: false },
    report: { type: 'string', default: 'migration-report.json' },
  },
});

if (!values['service-account']) {
  console.error('Missing --service-account <path to the Firebase service account JSON>.');
  process.exit(1);
}

const config = loadConfig();
const publicUrl = values['public-url'] ?? (config.publicUrl || `http://localhost:${config.port}`);
const hashConfig = values['hash-config']
  ? parseHashConfig(readFileSync(values['hash-config'], 'utf8'))
  : undefined;

const source = openFirebase(values['service-account'], values.bucket);
const db = createPool(config.databaseUrl);
try {
  await migrate(db);
  console.log(
    `${values['dry-run'] ? '[dry run] ' : ''}Importing project ${source.projectId} ` +
      `(bucket ${source.bucket}); file links will use ${publicUrl}`,
  );
  const report = await importFirebase(source, db, {
    publicUrl,
    filesDir: config.filesDir,
    fileSecret: config.jwtSecret,
    hashConfig,
    dryRun: values['dry-run'],
    skipFiles: values['skip-files'],
    log: (m) => console.log(m),
  });
  writeFileSync(values.report!, JSON.stringify(report, null, 2));
  console.log('\nDocuments:', report.documents);
  console.log('Users:', report.users);
  console.log('Files:', { ...report.files, missing: report.files.missing.length });
  console.log(`Warnings: ${report.warnings.length} (full report in ${values.report})`);
  for (const w of report.warnings.slice(0, 20)) console.log(`  - ${w}`);
  if (report.dryRun) console.log('\nDry run: nothing was written.');
} finally {
  await db.end();
  await source.close();
}
