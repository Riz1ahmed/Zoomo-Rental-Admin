// Exercises live triggers using a nonexistent recipient. Sends no user push.
const {db} = require('./operator_db');
const {FieldValue} = require('firebase-admin/firestore');
const {legacyMessageId} = require('../message_payload');
(async () => {
  const clientId = `__push_smoke_${Date.now()}`;
  const legacy = db.collection('clients').doc(clientId).collection('notifications').doc();
  const direct = db.collection('messages').doc();
  const global = db.doc(`messages/${legacyMessageId(clientId, legacy.id)}`);
  try {
    await direct.create({clientId, title:'Direct deployment check', message:'No user recipient', createdAt:FieldValue.serverTimestamp(), pushRequested:true});
    await legacy.create({title:'Deployment check',message:'No user recipient',createdAt:FieldValue.serverTimestamp()});
    const deadline=Date.now()+180000;
    while (Date.now()<deadline) {
      const message=(await global.get()).data();
      const directMessage=(await direct.get()).data();
      if (message?.pushDelivery?.status==='no_devices' && directMessage?.pushDelivery?.status==='no_devices') {
        console.log(JSON.stringify({legacyBridge:'passed',pushTrigger:'passed',deliveryStatus:'no_devices',userPushSent:false}));return;
      }
      await new Promise(resolve=>setTimeout(resolve,3000));
    }
    console.log(JSON.stringify({bridgeExists:(await global.get()).exists,directStatus:(await direct.get()).data()?.pushDelivery?.status || 'not_triggered'}));
    throw new Error('Cloud trigger did not finish in 180 seconds');
  } finally { await direct.delete(); await global.delete(); await legacy.delete(); }
})().catch(error=>{console.error('Smoke test failed:',error.code||error.message);process.exitCode=1;});
