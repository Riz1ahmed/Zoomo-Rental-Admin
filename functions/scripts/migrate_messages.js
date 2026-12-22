// Run locally after `firebase projects:list` refreshes the existing CLI login.
// Defaults to a read-only audit. --apply copies records; originals are retained.
const {db} = require('./operator_db');
const {legacyMessageId, copyLegacyMessage} = require('../message_payload');
(async () => {
  const apply = process.argv.includes('--apply');
  const legacy = await db.collectionGroup('notifications').get();
  let eligible = 0, created = 0, existing = 0, invalid = 0;
  for (const doc of legacy.docs) {
    const parts = doc.ref.path.split('/');
    if (parts.length !== 4 || parts[0] !== 'clients') { invalid++; continue; }
    eligible++;
    const clientId = parts[1];
    const destination = db.collection('messages').doc(legacyMessageId(clientId, doc.id));
    if ((await destination.get()).exists) { existing++; continue; }
    if (!apply) continue;
    const [client] = await db.getAll(db.doc(`clients/${clientId}`), {fieldMask: ['username', 'fullName']});
    const data = doc.data();
    try {
      await destination.create(copyLegacyMessage(data, {clientId, username: client.data()?.username || '', clientName: client.data()?.fullName || '',
        legacyNotificationId: doc.id, legacyPath: doc.ref.path,
        createdAt: data.createdAt || doc.createTime, pushRequested: false,
        pushDelivery: {status: 'historical'}}));
      created++;
    } catch (error) { if (error.code === 6) existing++; else throw error; }
  }
  console.log(JSON.stringify({mode: apply ? 'apply' : 'audit', eligible, created, existing, pending: eligible-created-existing, invalid}));
})().catch(error => { console.error('Migration failed:', error.code || error.message); process.exitCode = 1; });
