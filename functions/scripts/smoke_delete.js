// Creates only isolated test records; never deletes an existing business client.
const {db, authClient} = require('./operator_db');
const {Storage} = require('@google-cloud/storage');
const {FieldValue} = require('firebase-admin/firestore');
const storage = new Storage({projectId:'zoomo-bike-rental', authClient});
const bucket=storage.bucket('zoomo-bike-rental.firebasestorage.app');
const id=`__delete_smoke_${Date.now()}`;
const job=db.doc(`deletedClients/${id}`);
const device=db.doc(`pushDevices/${id}`);
const file=bucket.file(`clients/${id}/test.txt`);
const late=bucket.file(`clients/${id}/late.txt`);
async function waitFor(check) {
  const deadline=Date.now()+180000;
  while(Date.now()<deadline) {if(await check()) return; await new Promise(r=>setTimeout(r,3000));}
  throw new Error('Timed out waiting for deletion trigger');
}
(async()=>{
  try {
    await file.save('Synthetic deletion verification only');
    await device.create({clientId:id,enabled:false});
    await job.create({deletedAt:FieldValue.serverTimestamp(),cleanupStatus:'pending'});
    await waitFor(async()=> (await job.get()).data()?.cleanupStatus==='complete');
    if((await file.exists())[0] || (await device.get()).exists) throw new Error('Cleanup incomplete');
    await late.save('Synthetic upload after account deletion');
    await waitFor(async()=>!(await late.exists())[0]);
    console.log(JSON.stringify({cleanup:'passed',lateUpload:'passed',realClientsDeleted:0}));
  } finally {
    await file.delete({ignoreNotFound:true});await late.delete({ignoreNotFound:true});
    await device.delete();await job.delete();
  }
})().catch(error=>{console.error('Deletion smoke check failed:',error.code||error.message);process.exitCode=1;});
