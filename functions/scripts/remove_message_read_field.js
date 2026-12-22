// Dry-run first. Audits only a top-level "read" field, never message bodies,
// recipient details or tokens. The optional apply path requires explicit
// project and scope flags; it removes fields, never documents.
const PROJECT = 'zoomo-bike-rental';
const PAGE_SIZE = 250;
const SCOPES = new Set(['messages', 'legacy', 'both']);

function parseArgs(argv) {
  let apply = false, scope = 'both', explicitScope = false, project = null;
  for (const arg of argv) {
    if (arg === '--apply') apply = true;
    else if (arg.startsWith('--scope=')) {
      scope = arg.slice('--scope='.length);
      explicitScope = true;
    } else if (arg.startsWith('--project=')) project = arg.slice('--project='.length);
    else throw new Error('Unknown flag. Use --scope=messages|legacy|both; apply also needs --apply --project=zoomo-bike-rental.');
  }
  if (!SCOPES.has(scope)) throw new Error('Invalid message scope.');
  if (project !== null && project !== PROJECT) throw new Error('Unexpected project.');
  if (apply && (!explicitScope || project !== PROJECT)) {
    throw new Error('Apply requires explicit scope and --project=zoomo-bike-rental. Run a dry-run first.');
  }
  return {apply, scope};
}

function isMessagePath(path, scope) {
  if (typeof path !== 'string') return false;
  const parts = path.split('/');
  return scope === 'messages'
    ? parts.length === 2 && parts[0] === 'messages'
    : scope === 'legacy' && parts.length === 4 && parts[0] === 'clients' && parts[2] === 'notifications';
}

async function cleanMessageReadField({db, fieldPath, deleteField, apply = false, scope = 'both'}) {
  if (!SCOPES.has(scope)) throw new Error('Invalid message scope.');
  const result = {mode: apply ? 'apply' : 'dry-run', project: PROJECT, scopes: {}};
  const selected = scope === 'both' ? ['messages', 'legacy'] : [scope];
  for (const kind of selected) {
    const collection = kind === 'messages' ? db.collection('messages') : db.collectionGroup('notifications');
    const base = collection.select('read').orderBy(fieldPath.documentId()).limit(PAGE_SIZE);
    const counts = result.scopes[kind] = {scanned: 0, withRead: 0, removed: 0, skippedOtherPaths: 0};
    let last = null;
    while (true) {
      const page = await (last === null ? base : base.startAfter(last)).get();
      if (page.docs.length === 0) break;
      let batch = null, pending = 0;
      for (const doc of page.docs) {
        if (!isMessagePath(doc.ref.path, kind)) {
          counts.skippedOtherPaths++;
          continue;
        }
        counts.scanned++;
        if (!Object.hasOwn(doc.data(), 'read')) continue;
        counts.withRead++;
        if (apply) {
          batch ??= db.batch();
          // Mask is exactly one field. Guard the observed document version:
          // a changed or deleted document aborts this batch, never overwrites
          // unrelated fields and never recreates missing records.
          batch.update(doc.ref, {read: deleteField()}, {lastUpdateTime: doc.updateTime});
          pending++;
        }
      }
      if (batch !== null) {
        await batch.commit();
        counts.removed += pending;
      }
      last = page.docs.at(-1);
      if (page.docs.length < PAGE_SIZE) break;
    }
  }
  return result;
}

async function main() {
  const options = parseArgs(process.argv.slice(2));
  const {db} = require('./operator_db');
  const {FieldPath, FieldValue} = require('@google-cloud/firestore');
  const result = await cleanMessageReadField({db, fieldPath: FieldPath, deleteField: () => FieldValue.delete(), ...options});
  console.log(JSON.stringify(result));
}

if (require.main === module) {
  main().catch(error => {
    console.error('Cleanup stopped: rerun dry-run to review remaining fields.', error.code || error.message);
    process.exitCode = 1;
  });
}
module.exports = {parseArgs, isMessagePath, cleanMessageReadField};
