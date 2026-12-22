const {test} = require('node:test');
const assert = require('node:assert/strict');
const {parseArgs,isMessagePath,cleanMessageReadField}=require('../scripts/remove_message_read_field');
const del=Symbol('delete field');
const fieldPath={documentId:()=> '__name__'};
function fixture(){
  const records=new Map([
    ['messages/a',{read:false,title:'A',nested:{read:true}}],
    ['messages/b',{read:true,title:'B',flag:7}],
    ['messages/c',{title:'C'}],
    ['clients/alice/notifications/a',{read:null,title:'legacy'}],
    ['clients/bob/notifications/b',{title:'legacy without read'}],
    ['other/record/notifications/a',{read:false,title:'outside'}],
    ['clients/alice',{read:true,name:'outside'}],
  ]);
  const writes=[],queries=[];
  const makeQuery=paths=>{
    let limit=250,after=null;
    return {
      select(...fields){ queries.push(fields); assert.deepEqual(fields,['read']); return this; },
      orderBy(field){ assert.equal(field,'__name__');return this; },
      limit(value){ limit=value;return this; },
      startAfter(doc){ after=doc.ref.path;return this; },
      async get(){
        return {docs:paths.filter(path=>after===null||path>after).sort().slice(0,limit).map(path=>({
          ref:{path}, updateTime:'observed version',
          data:()=>Object.hasOwn(records.get(path),'read')?{read:records.get(path).read}:{},
        }))};
      },
    };
  };
  const db={
    collection(name){assert.equal(name,'messages');return makeQuery([...records.keys()].filter(path=>path.startsWith('messages/')));},
    collectionGroup(name){assert.equal(name,'notifications');return makeQuery([...records.keys()].filter(path=>path.includes('/notifications/')));},
    batch(){
      const pending=[];
      return {update(ref,fields,precondition){ pending.push([ref.path,fields,precondition]); },
        async commit(){ for(const [path,fields,precondition] of pending){
          assert.deepEqual(fields,{read:del});assert.deepEqual(precondition,{lastUpdateTime:'observed version'});
          writes.push(path);delete records.get(path).read;
        } }};
    },
  };
  return {db,records,writes,queries};
}

test('Dry-run is default and apply requires exact project and explicit scope',()=>{
  assert.deepEqual(parseArgs([]),{apply:false,scope:'both'});
  assert.throws(()=>parseArgs(['--apply']));
  assert.throws(()=>parseArgs(['--apply','--project=zoomo-bike-rental']));
  assert.throws(()=>parseArgs(['--apply','--scope=both','--project=other']));
  assert.throws(()=>parseArgs(['--delete']));
  assert.deepEqual(parseArgs(['--apply','--scope=messages','--project=zoomo-bike-rental']),{apply:true,scope:'messages'});
  assert.equal(isMessagePath('clients/a/notifications/a','legacy'),true);
  assert.equal(isMessagePath('other/a/notifications/a','legacy'),false);
  assert.equal(isMessagePath('messages/a/nested/b','messages'),false);
});

test('Audit selects only read, counts both legitimate scopes and never writes or returns values',async()=>{
  const f=fixture();
  const result=await cleanMessageReadField({db:f.db,fieldPath,deleteField:()=>del});
  assert.deepEqual(result.scopes.messages,{scanned:3,withRead:2,removed:0,skippedOtherPaths:0});
  assert.deepEqual(result.scopes.legacy,{scanned:2,withRead:1,removed:0,skippedOtherPaths:1});
  assert.deepEqual(f.writes,[]);
  assert.equal(f.records.get('messages/a').title,'A');
  assert(!JSON.stringify(result).includes('alice'));
});

test('Apply deletes only top-level read on explicitly selected message documents; rerun is a no-op',async()=>{
  const f=fixture();
  const options={db:f.db,fieldPath,deleteField:()=>del,apply:true,scope:'messages'};
  const result=await cleanMessageReadField(options);
  assert.equal(result.scopes.messages.removed,2);
  assert.deepEqual(f.writes,['messages/a','messages/b']);
  assert.deepEqual(f.records.get('messages/a'),{title:'A',nested:{read:true}});
  assert.deepEqual(f.records.get('messages/b'),{title:'B',flag:7});
  assert.equal(f.records.get('clients/alice/notifications/a').read,null);
  assert.equal(f.records.get('clients/alice').read,true);
  assert.equal(f.records.get('other/record/notifications/a').read,false);
  assert.equal((await cleanMessageReadField(options)).scopes.messages.removed,0);
});

test('Explicit legacy apply skips unrelated collection-group documents',async()=>{
  const f=fixture();
  const result=await cleanMessageReadField({db:f.db,fieldPath,deleteField:()=>del,apply:true,scope:'legacy'});
  assert.equal(result.scopes.legacy.removed,1);
  assert.deepEqual(f.writes,['clients/alice/notifications/a']);
  assert.deepEqual(f.records.get('clients/alice/notifications/a'),{title:'legacy'});
  assert.equal(f.records.get('messages/a').read,false);
  assert.equal(f.records.get('other/record/notifications/a').read,false);
});
