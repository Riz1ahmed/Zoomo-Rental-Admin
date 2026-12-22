# Bike and client deletion

## Admin flow

- Bike list actions / bike details → Delete Bike. Type the exact displayed bike ID.
- Client details → Delete Client at the bottom. Type the exact username (case and whitespace must match).
- Delete remains disabled until it matches. Cancel is available before starting; repeated taps, Back and outside dismissal cannot interrupt a pending operation. A failed/uncertain request keeps the dialog open for retry.
- The dialog describes retained data and side effects before confirmation.

## Data effects

Bike deletion atomically removes the bike and clears matching client bikeNumber fields (including legacy casing/spacing). It retains payment/message history. The reviewed bike version is checked before deletion, then checked again with linked-client reads inside the transaction. Concurrent assignment/edits cause rejection and require review. More than 450 legacy references is rejected before writes.

Client deletion atomically removes the login/profile document, creates a durable `deletedClients/{clientId}` cleanup job, reserves the username in `deletedUsernames/{username}`, and marks a linked rented bike Unavailable for physical inspection. A changed bike assignment or username rejects stale confirmation. Missing legacy bikes are tolerated. Available/sold/unavailable bikes are not changed.

The server retries cleanup of files under `clients/{clientId}/`, legacy notification subcollection documents and linked push registrations. Reassigned devices are checked transactionally and retained. Cleanup status is `pending`, `retrying`, or `complete` on the deletion job. A Storage finalize trigger deletes uploads that finish after deletion, scoped to the precise object generation. Storage recovery/retention policies still apply to deleted objects. No arbitrary download URLs are followed for deletion.

Payment and top-level message history is intentionally retained, including the identity snapshots already stored on those records. Message history labels removed recipients as deleted clients. This is account deletion, not erasure of all historical personal data. Minimal deletion/username reservation records remain to prevent a new account inheriting old history, sessions or payment IDs. Updated admin apps reject reuse of either a retired document ID or username.

Customer app handles a server-confirmed missing account by clearing the session, attempting push revocation and returning to login. A missing cache entry alone does not log the user out. Offline phones learn of deletion at their next server connection. In-flight payment/assignment/profile transactions read the client and cannot recreate a deleted document. Push registration reads the client transactionally; delivery rechecks client existence before sending. Notifications already accepted by FCM cannot be recalled.

## Deployment and operations

`cleanupDeletedClient` runs in europe-west1; `removeDeletedClientUpload` runs in us-east1 to match the existing Storage bucket. Both belong to the existing messages functions codebase. Deploy updated apps together. No live security rules are changed by this feature; existing public development rules are not an authorization boundary. Legacy admin builds or direct console edits can bypass app-level username reservations. Cleanup refuses to erase a recreated client’s files rather than risking the wrong account.

Do not manually remove reservation documents or recreate deleted client IDs. Use a new username for a new account. No existing business clients are deleted during implementation/testing.

## Verification

Admin tests (53), Customer tests (20), and backend tests (12) passed. Both analyzers passed. Live isolated verification passed for client document/device cleanup and an upload completed after deletion; no business accounts were deleted. Both release APKs were built. Actual phone interactions still require installing the updated APKs.
