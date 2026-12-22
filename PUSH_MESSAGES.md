# Messages and Android push delivery

## Deployed architecture

- `messages/{messageId}` is the shared message history. Documents contain `clientId`, `username`, `clientName`, `title`, `message`, `type`, `createdAt`, and `pushRequested`.
- Admin recent messages: one global ordered listener limited to 5 records. History: 25-record cursor pages, optionally filtered by `clientId`.
- Customer recent messages: its own `clientId` query limited to 7 records. History: 25-record cursor pages.
- `pushDevices/{installationId}` records each signed-in Android installation's `clientId`, FCM `token`, `enabled`, and `updatedAt`. Logout disables registration and attempts to revoke the token. Token refresh and app resume refresh registration.
- `sendClientMessage` runs when a global message is created. It sends a notification payload with the client and message IDs, using the `rental_messages` Android channel. `pushDelivery` records FCM acceptance/errors; `sent` does not mean the user read the message or that the phone displayed it.
- `bridgeLegacyMessages` copies newly created `clients/{clientId}/notifications/{id}` records into the global collection. This supports older admin APKs during the transition.
- Functions use Node.js 22 in `europe-west1`, with zero minimum instances and a maximum of 2 instances per function.
- Security rules were NOT deployed. Local development rules include the new collections; authentication/rules hardening remains separate work.

## Migration

28 legacy messages were copied without deleting their originals. Deterministic destination IDs make the script safe to rerun. Imports set `pushRequested: false`, so historical messages are not replayed as phone alerts.

`legacyNotificationId` preserves the old local read-receipt key. Customer read/unread state remains device-local and is not changed by merely receiving a push.

Update both apps to the new APKs. Older customer APKs still read the old subcollections and will not see new globally-created messages.

## Phone verification

Server verification completed: all 28 migrated messages match their originals, the customer-filter query/index is ready, and both live triggers passed a smoke test with a nonexistent recipient (`no_devices`). Test documents were removed. No real user push was sent. At verification there were no registered devices, so actual phone delivery still requires the steps below.

1. Install the new Admin and Customer APKs.
2. Open Customer, log in, and allow notifications. This creates/enables a `pushDevices` record.
3. Put Customer in the background using Home. Do not use Android Settings → Force stop.
4. From Admin, open that client and use Send Message. Check the phone tray, then tap the alert to open the full message.
5. Repeat while Customer is open. The foreground alert is displayed through the local notifications plugin.
6. Log out and confirm that this device no longer receives new messages for the signed-out account.

If no alert appears, check Android's app notification permission/channel, connectivity, `pushDevices.enabled`, the message's `pushDelivery`, and Cloud Functions logs. Android force-stop blocks reception until the app is opened again. Already queued OS notifications may arrive around logout; revocation cannot recall a message already handed to Android.

## Operations

Functions source is in `functions/`. Run `npm ci` and `npm test` there. Deploy only the `messages` functions codebase and Firestore indexes, not all rules:

```
firebase deploy --only functions:messages --project zoomo-bike-rental --force
firebase deploy --only firestore:indexes --project zoomo-bike-rental
```

Use a Firebase CLI running on a current Node runtime. An older standalone CLI's embedded Node may fail to load modern dependencies. On this workstation the successful command used system Node to run the cached Firebase CLI JavaScript entry point.

Local operator scripts in `functions/scripts/` use the existing Firebase CLI login without writing credentials into the repository:

- `node scripts/migrate_messages.js` audits, `--apply` copies missing legacy records.
- `node scripts/verify_messages.js` checks copied contents and the client-filter index.
- `node scripts/smoke_test.js` exercises both live triggers with a nonexistent recipient and removes its test documents. It sends no real user push.

Refresh the Firebase CLI login before running operator scripts if the cached access token has expired. Cloud Functions itself uses its managed service identity.

Retries are enabled. Per-device receipts and a processing lease suppress ordinary duplicate events; a process failure between FCM acceptance and saving its receipt can still cause a repeated send. The Android notification tag uses the message ID so an outstanding alert is replaced instead of stacked. Messages older than 24 hours stop retrying. Historical records never trigger pushes.
