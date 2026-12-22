const {initializeApp} = require('firebase-admin/app');
const {getFirestore, FieldValue, Timestamp} = require('firebase-admin/firestore');
const {getMessaging} = require('firebase-admin/messaging');
const {onDocumentCreated} = require('firebase-functions/v2/firestore');
const {logger} = require('firebase-functions');
const {legacyMessageId, copyLegacyMessage} = require('./message_payload');
initializeApp();
const db = getFirestore();
const options = {region: 'europe-west1', memory: '256MiB', maxInstances: 2, minInstances: 0, timeoutSeconds: 120, retry: true};

// Forward messages created by an older admin APK during the transition.
exports.bridgeLegacyMessages = onDocumentCreated({...options, document: 'clients/{clientId}/notifications/{notificationId}'}, async event => {
  if (!event.data) return;
  const {clientId, notificationId} = event.params;
  const source = event.data.data();
  const client = (await db.doc(`clients/${clientId}`).get()).data() || {};
  const ref = db.doc(`messages/${legacyMessageId(clientId, notificationId)}`);
  try {
    await ref.create(copyLegacyMessage(source, {clientId, username: client.username || '', clientName: client.fullName || '',
      legacyNotificationId: notificationId, legacyPath: event.data.ref.path,
      createdAt: source.createdAt || Timestamp.now(), pushRequested: true}));
  } catch (error) { if (error.code !== 6) throw error; }
});

const {createDeliveryHandler} = require('./delivery');
exports.sendClientMessage = onDocumentCreated({...options, document: 'messages/{messageId}'},
  createDeliveryHandler({db, messaging: getMessaging(), logger, FieldValue, Timestamp}));

const {getStorage} = require('firebase-admin/storage');
const {createCleanupHandler} = require('./cleanup');
exports.cleanupDeletedClient = onDocumentCreated({...options, document: 'deletedClients/{clientId}'},
  createCleanupHandler({db, bucket: getStorage().bucket('zoomo-bike-rental.firebasestorage.app'), FieldValue}));

const {onObjectFinalized} = require('firebase-functions/v2/storage');
const {createLateUploadHandler} = require('./cleanup');
exports.removeDeletedClientUpload = onObjectFinalized({
  ...options, region: 'us-east1', bucket: 'zoomo-bike-rental.firebasestorage.app',
}, createLateUploadHandler({db, storage: getStorage()}));
