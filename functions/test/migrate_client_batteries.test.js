const {test} = require('node:test');
const assert = require('node:assert/strict');
const {
  parseArgs, classify, validExistingList, isClientPath, migrateClientBatteries,
  MigrationStopped,
} = require('../scripts/migrate_client_batteries');

const PROJECT = 'zoomo-bike-rental';
const fieldPath = {documentId: () => '__name__'};
const scope = 'clients';

function fixture(entries, {conflictPath, projectId = PROJECT, databaseId = '(default)'} = {}) {
  const records = new Map(entries.map(([path, data]) => [path, {data: structuredClone(data), version: 1}]));
  const writes = [], reads = [];
  let commits = 0;
  function makeQuery(after = null, pageSize = 250) {
    return {
      select(...fields) {
        assert.deepEqual(fields, ['battery1', 'battery2', 'batteries']);
        reads.push(fields);
        return this;
      },
      orderBy(field) { assert.equal(field, '__name__'); return this; },
      limit(size) { pageSize = size; return this; },
      startAfter(doc) { return makeQuery(doc.ref.path, pageSize); },
      async get() {
        const paths = [...records.keys()].filter(path =>
          path.startsWith('clients/') && (after === null || path > after)).sort().slice(0, pageSize);
        return {docs: paths.map(path => {
          const {data, version} = records.get(path);
          const projected = Object.fromEntries(
            ['battery1','battery2','batteries'].filter(key => Object.hasOwn(data,key)).map(key => [key,structuredClone(data[key])]),
          );
          return {ref: {path}, updateTime: version, data: () => projected};
        })};
      },
    };
  }
  const db = {
    projectId, databaseId,
    collection(name) { assert.equal(name, 'clients'); return makeQuery(); },
    batch() {
      const pending=[];
      return {
        update(ref, patch, precondition) {
          assert.deepEqual(Object.keys(patch), ['batteries']);
          assert.deepEqual(Object.keys(precondition), ['lastUpdateTime']);
          pending.push([ref.path, patch, precondition]);
        },
        async commit() {
          commits++;
          if (conflictPath && pending.some(([path]) => path === conflictPath)) {
            const record = records.get(conflictPath);
            record.data.batteries = ['NEWER'];
            record.version++;
          }
          // Simulate Firestore commit atomically validating all preconditions.
          for (const [path, , condition] of pending) {
            assert.equal(records.get(path).version, condition.lastUpdateTime);
          }
          for (const [path, patch] of pending) {
            Object.assign(records.get(path).data, structuredClone(patch));
            records.get(path).version++;
            writes.push(path);
          }
        },
      };
    },
  };
  return {db, records, writes, reads, get commits() { return commits; }};
}

const contents = [
  ['clients/a-secret',{battery1:' B1 ', battery2:'B2', profile:'unselected'}],
  ['clients/b-secret',{battery1:'', battery2:'B2-only'}],
  ['clients/c-secret',{battery1:'   ', battery2:''}],
  ['clients/d-secret',{}],
  ['clients/e-secret',{battery1:'B1', batteries:[]}],
  ['clients/f-secret',{battery2:'B2', batteries:['#M','L']}],
  ['clients/g-secret',{battery1:'D',battery2:'D'}],
  ['clients/h-secret',{battery1:'#ambiguous'}],
  ['clients/i-secret',{battery1:9}],
  ['clients/j-secret',{battery1:null}],
  ['clients/k-secret',{batteries:null}],
  ['clients/l-secret',{batteries:['#A','A']}],
  ['clients/a-secret/notifications/foo',{battery1:'OUTSIDE'}],
  ['bikes/outside',{battery1:'OUTSIDE'}],
];

test('Default dry run and explicit project/scope guard on both argument and database boundaries', async () => {
  assert.deepEqual(parseArgs([]), {apply:false, project:null, scope:null});
  assert.deepEqual(parseArgs(['--apply','--scope=clients','--project=zoomo-bike-rental']),
    {apply:true, project:PROJECT, scope});
  for (const argv of [
    ['--apply'], ['--apply','--project=zoomo-bike-rental'], ['--project=other'],
    ['--scope=messages'], ['--apply','--apply'], ['--delete'],
  ]) assert.throws(() => parseArgs(argv));
  const options={db: fixture(contents).db, fieldPath};
  await assert.rejects(migrateClientBatteries({...options, apply:true}), /Explicit project/);
  await assert.rejects(migrateClientBatteries({
    ...options, db:fixture(contents,{projectId:'other'}).db,
  }), /Unexpected database/);
  await assert.rejects(migrateClientBatteries({
    ...options, db:fixture(contents,{databaseId:'named'}).db,
  }), /Unexpected database/);
  assert.equal(isClientPath('clients/a'),true);
  assert.equal(isClientPath('clients/a/notifications/b'),false);
});

test('Stable legacy ordering without inventing a primary and strict existing field protection', () => {
  assert.deepEqual(classify({battery1:'B2',battery2:'B1'}),{kind:'eligible',batteries:['B2','B1']});
  assert.deepEqual(classify({battery2:'ONLY'}),{kind:'eligible',batteries:['ONLY']});
  assert.deepEqual(classify({battery1:' ' }),{kind:'eligible',batteries:[]});
  assert.deepEqual(classify({battery1:'A',battery2:' A '}),{kind:'duplicateLegacy'});
  assert.deepEqual(classify({battery1:' #A'}),{kind:'markedLegacy'});
  assert.deepEqual(classify({battery2:false}),{kind:'nonStringLegacy'});
  assert.deepEqual(classify({batteries:[],battery1:'LEGACY'}),{kind:'existing'});
  assert.deepEqual(classify({batteries:null,battery1:'LEGACY'}),{kind:'malformedExisting'});
  for (const values of [[], ['A','B'], ['#A','B'], ['#A','#B']]) assert.equal(validExistingList(values),true);
  for (const values of [[null],[''],['#'],['##A'],['A','#A'],'B',[' A ']]) {
    assert.equal(validExistingList(values),false);
  }
});

test('Audit projects only three fields, returns aggregate counts, no IDs and no writes', async () => {
  const f=fixture(contents);
  const counts=await migrateClientBatteries({db:f.db,fieldPath});
  assert.deepEqual(counts,{
    mode:'dry-run',project:PROJECT,scope,scanned:12,eligible:4,eligibleEmpty:2,existing:2,
    malformedExisting:2,duplicateLegacy:1,markedLegacy:1,nonStringLegacy:2,
    skippedOtherPaths:1,updated:0,
  });
  assert.equal(f.commits,0);
  assert.deepEqual(f.writes,[]);
  assert.equal(f.records.get('clients/a-secret').data.profile,'unselected');
  assert(!JSON.stringify(counts).includes('secret'));
  assert(!JSON.stringify(counts).includes('B2-only'));
});

test('Apply writes only batteries on eligible records, legacy source retained; reruns are no-op', async () => {
  const f=fixture(contents);
  const options={db:f.db,fieldPath,apply:true,project:PROJECT,scope};
  const counts=await migrateClientBatteries(options);
  assert.equal(counts.updated,4);
  assert.deepEqual(f.writes,['clients/a-secret','clients/b-secret','clients/c-secret','clients/d-secret']);
  assert.deepEqual(f.records.get('clients/a-secret').data,
    {battery1:' B1 ',battery2:'B2',profile:'unselected',batteries:['B1','B2']});
  assert.deepEqual(f.records.get('clients/b-secret').data,{battery1:'',battery2:'B2-only',batteries:['B2-only']});
  assert.deepEqual(f.records.get('clients/c-secret').data,{battery1:'   ',battery2:'',batteries:[]});
  assert.deepEqual(f.records.get('clients/d-secret').data,{batteries:[]});
  for (const [path,data] of contents.slice(4)) assert.deepEqual(f.records.get(path).data,data);
  assert.equal((await migrateClientBatteries(options)).updated,0);
});

test('Stale snapshot precondition aborts atomically and never overwrites newer list', async () => {
  const f=fixture(contents,{conflictPath:'clients/b-secret'});
  await assert.rejects(
    migrateClientBatteries({db:f.db,fieldPath,apply:true,project:PROJECT,scope}),
    error => error instanceof MigrationStopped && error.counts.updated === 0,
  );
  assert.deepEqual(f.writes,[]);
  assert.deepEqual(f.records.get('clients/b-secret').data.batteries,['NEWER']);
  assert.equal(Object.hasOwn(f.records.get('clients/a-secret').data,'batteries'),false);
});

test('More than one page still processes each eligible record exactly once', async () => {
  const entries = Array.from({length: 251}, (_,i) => [
    'clients/page-'+String(i).padStart(3,'0'),{battery1:'B'+i},
  ]);
  const f=fixture(entries);
  const counts=await migrateClientBatteries({db:f.db,fieldPath,apply:true,project:PROJECT,scope});
  assert.equal(counts.updated,251);
  assert.equal(f.commits,2);
  assert.equal(new Set(f.writes).size,251);
});
