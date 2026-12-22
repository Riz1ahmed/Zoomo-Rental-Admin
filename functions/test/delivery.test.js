const {test} = require('node:test');
const assert = require('node:assert/strict');
const {createDeliveryHandler} = require('../delivery');
const removed = Symbol('delete');
function fixture(deviceCount = 1) {
  const docs = new Map([['clients/alice', {}], ['messages/m1', {clientId:'alice', title:'Paid', message:'Thank you', pushRequested:true}]]);
  for (let i=0; i<deviceCount; i++) docs.set(`pushDevices/d${i}`, {clientId:'alice', token:`token${i}`, enabled:true});
  const ref = path => ({path, id:path.split('/').pop(), get:async()=>snapshot(path), update:async fields=>update(path, fields)});
  const snapshot = path => ({id:path.split('/').pop(), ref:ref(path), exists:docs.has(path), data:()=>docs.get(path)});
  function update(path, fields) {
    const data = docs.get(path);
    for (const [key,value] of Object.entries(fields)) {
      const parts = key.split('.'); let node = data;
      for (const part of parts.slice(0,-1)) node = node[part] ??= {};
      if (value === removed) delete node[parts.at(-1)]; else node[parts.at(-1)] = value;
    }
  }
  const db = {doc:ref, runTransaction:async fn=>fn({get:r=>r.get(),update:(r,v)=>update(r.path,v)}),
    collection:()=>({where:()=>({get:async()=>({docs:[...docs.keys()].filter(k=>k.startsWith('pushDevices/')).map(snapshot)})})})};
  const calls = [];
  const messaging = {send:async payload=>{calls.push(payload.token); return 'sent';}};
  const handler = createDeliveryHandler({db,messaging,logger:{warn(){},error(){}},
    FieldValue:{delete:()=>removed,serverTimestamp:()=>new Date()},Timestamp:{fromMillis:n=>({toMillis:()=>n})}});
  const event = {data:snapshot('messages/m1'),params:{messageId:'m1'},time:new Date().toISOString()};
  return {docs,calls,messaging,handler,event};
}
test('Historical migration never sends a push',async()=>{
  const f=fixture();f.docs.get('messages/m1').pushRequested=false;
  await f.handler(f.event);assert.equal(f.calls.length,0);
});
test('Successful delivery is not repeated on a duplicate event',async()=>{
  const f=fixture();await f.handler(f.event);await f.handler(f.event);
  assert.deepEqual(f.calls,['token0']);assert.equal(f.docs.get('messages/m1').pushDelivery.status,'sent');
});
test('No registered device is recorded without failing',async()=>{
  const f=fixture(0);await f.handler(f.event);
  assert.equal(f.docs.get('messages/m1').pushDelivery.status,'no_devices');
});
test('Retry sends only devices that failed previously',async()=>{
  const f=fixture(2);let fail=true;
  f.messaging.send=async payload=>{f.calls.push(payload.token);if(payload.token==='token1'&&fail){fail=false;throw {code:'messaging/server-unavailable'};}};
  await assert.rejects(f.handler(f.event)); await f.handler(f.event);
  assert.deepEqual(f.calls,['token0','token1','token1']);
});
test('Invalid device token is disabled',async()=>{
  const f=fixture();f.messaging.send=async()=>{throw {code:'messaging/registration-token-not-registered'};};
  await f.handler(f.event);assert.equal(f.docs.get('pushDevices/d0').enabled,false);
});
test('Signed out devices and deleted clients receive no push',async()=>{
  const f=fixture();f.docs.get('pushDevices/d0').enabled=false;await f.handler(f.event);assert.equal(f.calls.length,0);
  const other=fixture();other.docs.delete('clients/alice');await other.handler(other.event);assert.equal(other.calls.length,0);
});
