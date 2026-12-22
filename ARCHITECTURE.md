# Admin application architecture

The Flutter admin application uses layers as the first directory level.

- `lib/presentation/`: feature screens, widgets, and Riverpod Notifiers. UI code coordinates navigation, dialogs, text controllers and feedback. Reactive view state and data streams live in providers, not in widget setState or ChangeNotifier.
- `lib/domain/entities/`: Flutter- and Firebase-independent application entities and business values.
- `lib/domain/usecases/`: reusable operations for authentication, clients, bikes, payments and messages.
- `lib/domain/repositories/`: domain contracts; they describe what use cases require, not the Firebase SDK.
- `lib/data/repositories/`: adapters implementing those contracts.
- `lib/data/datasources/`: local session persistence and remote Firebase access. Existing atomic transactions remain here; they call domain rules and apply them to fresh transaction snapshots. Freezed DTOs with generated JSON serializers model Firestore collections; data codecs convert timestamps, status values, battery markers and opaque pagination positions.
- `lib/core/`: shared identifier helpers, error types and dependency composition.

Dependencies point towards the domain; presentation obtains repository ports and session from Riverpod providers in the composition root or receives injected test fakes. A ProviderScope owns the app container. Auto-disposed Notifier families isolate concurrent routes; StreamProviders own Firestore subscriptions. Immutable state snapshots and disposal guards prevent stale asynchronous responses from updating closed or refreshed views. Firebase SDK imports remain in remote data source and mapping code. Initial architecture refactoring preserved existing UI. The later Figma redesign below preserves account statuses, validation and transaction semantics; it is not an authentication migration.

Verification: run `flutter analyze` and `flutter test`. The architecture test prevents direct SDK imports outside data and framework imports into domain. The FlutterFire configuration resides at `lib/data/datasources/remote/firebase_options.dart`; if regenerated, use the same location.

Riverpod: flutter_riverpod 3.5.0, Riverpod 3.5.0 (no legacy providers or generator dependencies). The lockfile resolves intl 0.20.3 and requires Dart >=3.13; no Flutter SDK upgrade was made. Tests mount ProviderScope and use injected fake repositories. The migration retained original Firebase business behavior; subsequent visual redesign is described below.

Bike lifecycle: domain, use cases, repositories, Riverpod state and UI use the typed BikeStatus enum. BikeDataModel and its status codec read canonical and legacy values, defaults unknown/missing values to Unavailable, and writes the same canonical Firestore strings as before.

Presentation uses feature-specific prepared view models and derived Riverpod providers for screen-ready labels, status colors, summaries, row data, date/month formatting, filter options and action availability. Widgets render these values and own only UI layout, controllers, dialogs, navigation and feedback. Domain use cases retain business rules, changes/validation and repository abstractions; Firebase client and bike status strings are translated in data mappers. AsyncValue handles request loading, data and errors for simple actions; independent concurrent actions use individual AsyncValue slots, while paginated records retain their cursor/records/count state.

### Approved Admin visual redesign

The Admin and Customer apps use the same RentalDesign palette and reusable rounded surfaces, headers, fields, and status chips. Admin main sections have a fixed four-tab navigation; client information, payment and battery editor flows remain separate presentation routes/dialogs. Create Client uses one screen with an in-place created state, locked credentials, snackbar and system Share. Currency display adds a euro symbol only to numeric values, without changing stored strings. Client batteries are a variable-length domain list of immutable Battery values. The data codec stores a flat Firestore list with a leading # marker for an explicitly selected main battery; legacy battery1/battery2 fields remain untouched and are read only if the new list is absent. A dry-run-first migration script backfills old IDs unmarked. Actual battery edits and their customer receipt are committed atomically; no-op and stale changes do not send receipts. The public bike UI uses Notes rather than a fixed battery ID. Shared dialogs preserve confirmation and typed-delete safeguards, and the native Android launcher/splash use the approved logo.
