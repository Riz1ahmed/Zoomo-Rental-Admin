const {test} = require('node:test');
const assert = require('node:assert/strict');
const {createCleanupHandler, createLateUploadHandler} = require('../cleanup');
function fixture() {
  const docs = new Map([['deletedClients/alice', {cleanupStatus:'pending'}],
    ['pushDevices/old', {clientId:'alice'}], ['pushDevices/shared', {clientId:'alice'}],
    ['payments/p1', {clientId:'alice'}], ['messages/m1', {clientId:'alice'}]]);
  const removed=[];
  const ref = path => ({path, get:async()=>({exists:docs.has(path),data:()=>docs.get(path)}),update:async data=>docs.set(path,{...docs.get(path),...data})});
  let first = true;
  const db={doc:ref,collection:path=>({path,where:()=>({limit:()=>({get:async()=>{
    const records=[...docs.entries()].filter(([k,v])=>k.startsWith('pushDevices/')&&v.clientId==='alice').map(([k])=>({ref:ref(k)}));
    if(first){first=false;docs.set('pushDevices/shared',{clientId:'bob'});}
    return {empty:records.length===0,docs:records};
  }})})}),recursiveDelete:async r=>removed.push(r.path),
    runTransaction:async fn=>fn({get:r=>r.get(),delete:r=>docs.delete(r.path)})};
  const bucket={deleteFiles:async options=>removed.push(options.prefix)};
  const handler=createCleanupHandler({db,bucket,FieldValue:{serverTimestamp:()=>1}});
  return {docs,removed,db,bucket,handler,event:{params:{clientId:'alice'}}};
}
test('Cleanup removes only own documents/devices, retains history and a reassigned device', async()=>{
  const f=fixture(); await f.handler(f.event); await f.handler(f.event);
  assert.equal(f.docs.has('pushDevices/old'),false);
  assert.equal(f.docs.get('pushDevices/shared').clientId,'bob');
  assert.equal(f.docs.has('payments/p1'),true);assert.equal(f.docs.has('messages/m1'),true);
  assert.deepEqual(f.removed,['clients/alice/','clients/alice/notifications','clients/alice/','clients/alice/notifications']);
  assert.equal(f.docs.get('deletedClients/alice').cleanupStatus,'complete');
});
test('Cleanup failure remains retryable instead of reporting success',async()=>{
  const f=fixture();f.bucket.deleteFiles=async()=>{throw new Error('offline');};
  await assert.rejects(f.handler(f.event));
  assert.equal(f.docs.get('deletedClients/alice').cleanupStatus,'retrying');
});
test('Cleanup refuses to remove data if a legacy app recreated the account',async()=>{
  const f=fixture();f.docs.set('clients/alice',{});
  await assert.rejects(f.handler(f.event));assert.deepEqual(f.removed,[]);
});
test('Late upload cleanup matches retired accounts only and targets exact object generation',async()=>{
  const f=fixture();const deleted=[];
  const handler=createLateUploadHandler({db:f.db,storage:{bucket:b=>({file:(name,options)=>({delete:async()=>deleted.push({b,name,...options})})})}});
  for(const name of ['clients/bob/passport.jpg','other/alice/file','clients/alice/passport.jpg']) {
    await handler({data:{bucket:'bucket',name,generation:'7'}});
  }
  assert.deepEqual(deleted,[{b:'bucket',name:'clients/alice/passport.jpg',generation:'7'}]);
});
