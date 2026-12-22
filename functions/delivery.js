const {buildPayload} = require('./message_payload');
module.exports.createDeliveryHandler = ({db, messaging, logger, FieldValue, Timestamp}) => async event => {
  if (!event.data) return;
  const ref = event.data.ref;
  const message = event.data.data();
  if (message.pushRequested !== true || typeof message.clientId !== 'string' || !message.clientId || message.clientId.includes('/')) return;
  // Old history is never replayed, and abandoned retries expire after one day.
  const created = message.createdAt?.toMillis?.() || Date.parse(event.time);
  if (Date.now() - created > 86400000) {
    await ref.update({'pushDelivery.status': 'expired'}); return;
  }
  const claimed = await db.runTransaction(async tx => {
    const current = (await tx.get(ref)).data();
    if (!current || ['sent', 'no_devices', 'expired', 'failed'].includes(current.pushDelivery?.status)) return false;
    if ((current.pushDelivery?.leaseUntil?.toMillis?.() || 0) > Date.now()) throw new Error('Delivery already in progress');
    tx.update(ref, {'pushDelivery.status': 'sending', 'pushDelivery.leaseUntil': Timestamp.fromMillis(Date.now() + 150000)});
    return true;
  });
  if (!claimed) return;
  try {
    const client = await db.doc(`clients/${message.clientId}`).get();
    const snapshots = await db.collection('pushDevices').where('clientId', '==', message.clientId).get();
    const devices = client.exists ? snapshots.docs.filter(doc => doc.data().enabled === true && typeof doc.data().token === 'string') : [];
    const done = (await ref.get()).data()?.pushDelivery?.devices || {};
    let transient = false;
    let sent = Object.values(done).filter(value => value === 'sent').length;
    for (const device of devices) {
      if (done[device.id]) continue;
      // Re-read before sending to avoid using a device reassigned after the query.
      const current = (await device.ref.get()).data();
      if (!current || current.clientId !== message.clientId || current.enabled !== true) continue;
      if (!(await db.doc(`clients/${message.clientId}`).get()).exists) break;
      try {
        await messaging.send({...buildPayload(event.params.messageId, message), token: current.token});
        done[device.id] = 'sent'; sent++;
      } catch (error) {
        if (['messaging/registration-token-not-registered', 'messaging/invalid-registration-token'].includes(error.code)) {
          done[device.id] = 'invalid';
          await db.runTransaction(async tx => {
            const latest = (await tx.get(device.ref)).data();
            if (latest?.token === current.token) tx.update(device.ref, {enabled: false, token: FieldValue.delete()});
          });
        } else if (['messaging/invalid-argument', 'messaging/mismatched-credential', 'messaging/third-party-auth-error'].includes(error.code)) {
          done[device.id] = 'failed';
          logger.error('Permanent push failure', {messageId: ref.id, code: error.code});
        } else {
          transient = true;
          logger.warn('Retryable push failure', {messageId: ref.id, code: error.code || 'unknown'});
        }
      }
      await ref.update({'pushDelivery.devices': done});
    }
    await ref.update({'pushDelivery.status': transient ? 'retry' : sent ? 'sent' : devices.length ? 'failed' : 'no_devices',
      'pushDelivery.leaseUntil': FieldValue.delete(), 'pushDelivery.updatedAt': FieldValue.serverTimestamp()});
    if (transient) throw new Error('Retry pending push devices');
  } catch (error) {
    await ref.update({'pushDelivery.leaseUntil': FieldValue.delete()});
    throw error;
  }
};
