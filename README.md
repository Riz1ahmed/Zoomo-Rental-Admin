# Cycle Admin

Android administration app for an e-bike rental business. Cycle Admin is the companion to [Cycle Rider](https://github.com/Riz1ahmed/Zoomo-Rental-Customer); the two applications share a Firebase backend for managing rental activity and keeping riders informed.

## Features

- **Dashboard:** fleet and rider summaries, account status, payment information and recent activity.
- **Riders:** create and manage rider accounts, search and filter the roster, review onboarding details and documents, and confirm, block or reactivate accounts.
- **Bikes:** manage inventory, availability and bike notes; assign, change and return rented bikes with confirmation and rider notifications.
- **Batteries:** manage each rider's battery list, designate main batteries, and record changes in notification history.
- **Payments:** review monthly rent and next payment date, confirm payments, and browse payment history.
- **Messages:** send notifications and review message history with categorized icons.
- **Interface:** responsive sign-in, consistent shared dialogs, light visual design and a floating bottom navigation bar.

## Technology

Flutter and Dart, Riverpod, Clean Architecture, Freezed and JSON serialization, Firebase (Cloud Firestore, Cloud Storage and Cloud Functions), and Android native launcher resources. See [ARCHITECTURE.md](ARCHITECTURE.md) for the application layers and [PUSH_MESSAGES.md](PUSH_MESSAGES.md) for message delivery.

## Download the Android APK

Open [GitHub Releases](https://github.com/Riz1ahmed/Zoomo-Rental-Admin/releases) and download the latest `Cycle-Admin-v<version>.apk` asset. Install only on authorized Android test devices. These APKs are for testing and evaluation, not a production-ready distribution; authentication, data access, document protection and production signing must be reviewed before handling real customer data or releasing publicly.

## Local development

Use a compatible Flutter/Dart SDK (see the SDK constraint in `pubspec.yaml`), Android SDK, and a Firebase test project. Configure the Android app (`com.tricodelab.ebike_admin`) with your own isolated test Firebase project. Set the corresponding Android configuration (`android/app/google-services.json`) and generated Firebase options in `lib/data/datasources/remote/firebase_options.dart`; do not commit private credentials or service-account keys. Prepare a test administrator using the backend's authorized setup process. Do not connect test builds to production customer data.

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

To build the Android release-mode APK locally:

```sh
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`. Use a dedicated production signing key for production distribution.

Backend-related documentation: [PUSH_MESSAGES.md](PUSH_MESSAGES.md), [DELETION.md](DELETION.md), [INACTIVE_CLIENTS.md](INACTIVE_CLIENTS.md).
