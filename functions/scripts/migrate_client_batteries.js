// Backfill clients.batteries only. Dry run by default; the legacy fields are
// intentionally retained as the rollback/reference source. Never logs IDs,
// field values, credentials or other client information.
const PROJECT = 'zoomo-bike-rental';
const SCOPE = 'clients';
const PAGE_SIZE = 250;

function parseArgs(argv) {
  let apply = false, project = null, scope = null;
  const seen = new Set();
  for (const arg of argv) {
    const name = arg.split('=', 1)[0];
    if (seen.has(name)) throw new Error('Duplicate migration flag.');
    seen.add(name);
    if (arg === '--apply') apply = true;
    else if (arg.startsWith('--project=')) project = arg.slice('--project='.length);
    else if (arg.startsWith('--scope=')) scope = arg.slice('--scope='.length);
    else throw new Error('Unknown migration flag.');
  }
  if (project !== null && project !== PROJECT) throw new Error('Unexpected project.');
  if (scope !== null && scope !== SCOPE) throw new Error('Unexpected scope.');
  if (apply && (project !== PROJECT || scope !== SCOPE)) {
    throw new Error('Apply requires --project=zoomo-bike-rental --scope=clients; run dry-run first.');
  }
  return {apply, project, scope};
}

function isClientPath(path) {
  if (typeof path !== 'string') return false;
  const parts = path.split('/');
  return parts.length === 2 && parts[0] === SCOPE && parts[1] !== '';
}

function validExistingList(values) {
  if (!Array.isArray(values)) return false;
  const ids = new Set();
  for (const value of values) {
    if (typeof value !== 'string' || value.trim() !== value || value === '') return false;
    const hasMarker = value.startsWith('#');
    const id = hasMarker ? value.slice(1) : value;
    if (id === '' || id.trim() !== id || id.startsWith('#') || ids.has(id)) return false;
    ids.add(id);
  }
  return true;
}

function classify(data) {
  // Field presence, not truthiness: [] and every malformed existing value are
  // explicit evidence that this document was touched. Never fill over them.
  if (Object.hasOwn(data, 'batteries')) {
    return {kind: validExistingList(data.batteries) ? 'existing' : 'malformedExisting'};
  }
  const slots = ['battery1', 'battery2'];
  if (slots.some(key => Object.hasOwn(data, key) && typeof data[key] !== 'string')) {
    return {kind: 'nonStringLegacy'};
  }
  const ids = slots.map(key => (data[key] ?? '').trim()).filter(Boolean);
  if (ids.some(id => id.startsWith('#'))) return {kind: 'markedLegacy'};
  if (new Set(ids).size !== ids.length) return {kind: 'duplicateLegacy'};
  // Preserve order of nonblank legacy IDs, never infer a primary battery.
  return {kind: 'eligible', batteries: ids};
}

class MigrationStopped extends Error {
  constructor(counts) {
    super('Migration stopped before completing the scan.');
    this.counts = counts;
  }
}

async function migrateClientBatteries({db, fieldPath, apply = false, project = null, scope = null}) {
  if (project !== null && project !== PROJECT) throw new Error('Unexpected project.');
  if (scope !== null && scope !== SCOPE) throw new Error('Unexpected scope.');
  if (apply && (project !== PROJECT || scope !== SCOPE)) {
    throw new Error('Explicit project and scope required for apply.');
  }
  // The operator adapter pins projectId at construction, before any database
  // request. Check the actual client too, not only the CLI flags.
  if (db.projectId !== PROJECT || db.databaseId !== '(default)') {
    throw new Error('Unexpected database.');
  }
  const counts = {
    mode: apply ? 'apply' : 'dry-run', project: PROJECT, scope: SCOPE,
    scanned: 0, eligible: 0, eligibleEmpty: 0, existing: 0,
    malformedExisting: 0, duplicateLegacy: 0, markedLegacy: 0,
    nonStringLegacy: 0, skippedOtherPaths: 0, updated: 0,
  };
  const query = db.collection(SCOPE).select('battery1', 'battery2', 'batteries')
    .orderBy(fieldPath.documentId()).limit(PAGE_SIZE);
  let last = null;
  try {
    while (true) {
      const page = await (last === null ? query : query.startAfter(last)).get();
      if (page.docs.length === 0) break;
      let batch = null, pending = 0;
      for (const doc of page.docs) {
        if (!isClientPath(doc.ref.path)) {
          counts.skippedOtherPaths++;
          continue;
        }
        counts.scanned++;
        const candidate = classify(doc.data());
        counts[candidate.kind]++;
        if (candidate.kind !== 'eligible') continue;
        if (candidate.batteries.length === 0) counts.eligibleEmpty++;
        if (apply) {
          if (!doc.updateTime) throw new Error('Missing version precondition.');
          batch ??= db.batch();
          // Field-only update. Never create missing documents, modify legacy
          // fields, or overwrite anything changed since the observed snapshot.
          batch.update(doc.ref, {batteries: candidate.batteries}, {lastUpdateTime: doc.updateTime});
          pending++;
        }
      }
      if (batch !== null) {
        await batch.commit();
        counts.updated += pending;
      }
      last = page.docs.at(-1);
      if (page.docs.length < PAGE_SIZE) break;
    }
  } catch (_) {
    // A race or other failure aborts immediately. Prior committed pages may
    // have succeeded; only aggregate counts are reported. Do not retry writes
    // automatically, because the next operator review needs fresh snapshots.
    throw new MigrationStopped({...counts});
  }
  return counts;
}

async function main() {
  const options = parseArgs(process.argv.slice(2));
  // Delay credential loading until all argument checks pass.
  const {db} = require('./operator_db');
  const {FieldPath} = require('@google-cloud/firestore');
  const counts = await migrateClientBatteries({db, fieldPath: FieldPath, ...options});
  console.log(JSON.stringify(counts));
}

if (require.main === module) {
  main().catch(error => {
    if (error instanceof MigrationStopped) console.error(JSON.stringify(error.counts));
    // Never print SDK error messages: they may contain document identifiers.
    console.error('Battery migration stopped. Verify arguments/login and rerun dry-run before applying remaining fields.');
    process.exitCode = 1;
  });
}
module.exports = {parseArgs, classify, validExistingList, isClientPath, migrateClientBatteries, MigrationStopped};
