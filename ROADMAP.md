# Pending features

- [x] Payment history — store a separate record for each confirmed rental payment in the top-level `payments` collection and provide month-by-month history in both apps.
- [x] Push implementation — global messages collection, deployed Cloud Functions, Android foreground/background handling, token refresh/logout and tap routing. See PUSH_MESSAGES.md. Final phone delivery verification requires installing the updated Customer APK and granting notification permission.
- [x] Bike management — top-level `bikes` collection with admin-entered unique IDs, black/white color, main battery ID, notes, and one status (`available`, `rented`, `unavailable`, `sold`). Dashboard list/search/filter, clickable bike details and assigned client, add/edit, atomic assign/change/return with notifications. Returned bikes can be Available, Unavailable or Sold. Bike deletion atomically clears linked client bike numbers.

## Bike data compatibility

- Bike IDs are normalized to uppercase. A transaction prevents duplicate IDs and assignment of a bike that is no longer available.
- The client stores `bikeNumber`, matching the bike document ID. Bike documents do not store a client ID.
- Existing free-text bike numbers can be replaced or returned without creating a bike record first. Creating a bike with an existing number links it when exactly one client uses that number. Ambiguous old numbers require changing those clients first.
- Deleting an assigned client moves the bike to Unavailable so it can be inspected before being made Available.
- Customer bike numbers and in-app notifications use existing live listeners. Background push delivery remains a separate pending task.
- Local rules include the `bikes` collection under the existing development access policy. No live rules or client data are changed by these source edits. The collection is created when the first bike is saved.

- Legacy bike statuses (`free`, `busy`, `assigned`) are read as Available, Unavailable and Rented. New writes use the new values.
- Admin and customer logout retain the last successful username locally, without saving a password or retaining the active session.
