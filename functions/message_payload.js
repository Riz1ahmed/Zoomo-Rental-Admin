function legacyMessageId(clientId, notificationId) {
  return `legacy_${Buffer.from(clientId).toString('base64url')}_${Buffer.from(notificationId).toString('base64url')}`;
}
function buildPayload(id, message) {
  return {
    notification: {title: String(message.title || 'New message').slice(0, 100), body: String(message.message || '').slice(0, 300)},
    data: {messageId: id, clientId: String(message.clientId), type: 'message'},
    android: {priority: 'high', ttl: 86400000, notification: {channelId: 'rental_messages', tag: id, icon: 'ic_notification', sound: 'default'}},
    apns: {headers: {'apns-collapse-id': id.slice(0, 64)}, payload: {aps: {sound: 'default'}}},
  };
}
module.exports = {legacyMessageId, buildPayload};
