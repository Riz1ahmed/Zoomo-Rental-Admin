// A durable deletion job survives the admin app closing or losing its network.
module.exports.createCleanupHandler = ({db, bucket, FieldValue}) => async event => {
  const clientId = event.params.clientId;
  const job = db.doc(`deletedClients/${clientId}`);
  try {
    if ((await db.doc(`clients/${clientId}`).get()).exists) {
      throw new Error('Client ID was recreated; refusing to delete its documents');
    }
    // Delete only this client's namespace; never trust arbitrary download URLs.
    await bucket.deleteFiles({prefix: `clients/${clientId}/`});
    await db.recursiveDelete(db.collection(`clients/${clientId}/notifications`));
    // Page cleanup to support arbitrarily many devices without oversized batches.
    while (true) {
      const page = await db.collection('pushDevices').where('clientId', '==', clientId).limit(200).get();
      if (page.empty) break;
      for (const device of page.docs) {
        // A shared phone may have logged into another account since the query.
        await db.runTransaction(async tx => {
          const current = await tx.get(device.ref);
          if (current.data()?.clientId === clientId) tx.delete(device.ref);
        });
      }
    }
    await job.update({cleanupStatus: 'complete', cleanedAt: FieldValue.serverTimestamp()});
  } catch (error) {
    await job.update({cleanupStatus: 'retrying'});
    throw error;
  }
};

// Handles an upload that finishes after the account cleanup already ran.
module.exports.createLateUploadHandler = ({db, storage}) => async event => {
  const object = event.data;
  const match = /^clients\/([^/]+)\/.+/.exec(object.name || '');
  if (!match) return;
  if (!(await db.doc(`deletedClients/${match[1]}`).get()).exists) return;
  if ((await db.doc(`clients/${match[1]}`).get()).exists) return;
  try {
    await storage.bucket(object.bucket).file(object.name, {generation: object.generation}).delete({ignoreNotFound: true});
  } catch (error) { if (Number(error.code) !== 404) throw error; }
};
