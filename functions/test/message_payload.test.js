const {test} = require('node:test');
const assert = require('node:assert/strict');
const {legacyMessageId, buildPayload} = require('../message_payload');
test('Legacy IDs are stable and isolated across clients', () => {
  assert.equal(legacyMessageId('alice', 'a'), legacyMessageId('alice', 'a'));
  assert.notEqual(legacyMessageId('a_b', 'c'), legacyMessageId('a', 'b_c'));
  assert(!legacyMessageId('বাংলা', 'a/b').includes('/'));
});
test('Push includes recipient and message identity, bounded preview, channel and collapse tag', () => {
  const payload = buildPayload('m1', {clientId:'alice', title:'T'.repeat(500), message:'M'.repeat(10000)});
  assert.equal(payload.data.clientId, 'alice');
  assert.equal(payload.data.messageId, 'm1');
  assert.equal(payload.notification.title.length, 100);
  assert.equal(payload.notification.body.length, 300);
  assert.equal(payload.android.notification.channelId, 'rental_messages');
  assert.equal(payload.android.notification.tag, 'm1');
  assert.equal(payload.android.ttl, 86400000);
});
