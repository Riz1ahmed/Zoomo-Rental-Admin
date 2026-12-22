const {db} = require('./operator_db');
(async () => {
  const messages = await db.collection('messages').get();
  const legacy = await db.collectionGroup('notifications').get();
  const {legacyMessageId} = require('../message_payload');
  let verified = 0;
  for (const old of legacy.docs) {
    const parts = old.ref.path.split('/');
    if (parts.length !== 4 || parts[0] !== 'clients' || parts[1].startsWith('__push_smoke_')) continue;
    const copy = await db.doc(`messages/${legacyMessageId(parts[1], old.id)}`).get();
    const data = copy.data();
    if (!data || data.title !== old.data().title || data.message !== old.data().message || data.clientId !== parts[1] || data.legacyNotificationId !== old.id) throw new Error('Legacy message verification failed');
    verified++;
  }
  const example = messages.docs[0]?.data().clientId;
  if (example) await db.collection('messages').where('clientId','==',example).orderBy('createdAt','desc').limit(7).get();
  const devices = await db.collection('pushDevices').count().get();
  console.log(JSON.stringify({verifiedLegacyMessages:verified, totalMessages:messages.size, filteredQuery:'ready', registeredDevices:devices.data().count}));
})().catch(error => {console.error('Verification failed:',error.code || error.message);process.exitCode=1;});
