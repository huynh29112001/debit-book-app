# Quickstart: Debit Book MVP

**Date**: 2026-06-16

## Prerequisites

- Flutter SDK (stable channel, ≥3.22)
- Xcode 15+ with iOS 15+ simulator
- CocoaPods (`sudo gem install cocoapods`)

## Setup

```bash
# Create Flutter project (iOS only)
flutter create --platforms=ios --org com.debitbook debit_book
cd debit_book

# Add dependencies
flutter pub add sqflite path flutter_local_notifications timezone intl

# Install iOS pods
cd ios && pod install && cd ..

# Verify
flutter analyze
flutter test
flutter run --device-id=<ios-simulator-id>
```

## iOS Configuration

### Info.plist additions (ios/Runner/Info.plist)

```xml
<!-- Notification permission description -->
<key>UIBackgroundModes</key>
<array>
  <string>fetch</string>
  <string>remote-notification</string>
</array>
```

### AppDelegate.swift — register notification categories

```swift
import flutter_local_notifications

// Inside didFinishLaunchingWithOptions:
FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { (registry) in
    GeneratedPluginRegistrant.register(with: registry)
}
```

## Project Structure

```
lib/
├── main.dart                  # App entry, init services
├── models/
│   └── loan.dart              # Loan data class + fromMap/toMap
├── services/
│   ├── database_service.dart  # sqflite CRUD implementation
│   └── notification_service.dart  # flutter_local_notifications wrapper
├── screens/
│   ├── loan_list_screen.dart  # Home: list of loans
│   ├── loan_form_screen.dart  # Add/edit loan form
│   └── stats_screen.dart      # Statistics by borrower
└── widgets/
    └── loan_card.dart         # Reusable loan list item

test/
├── services/
│   ├── database_service_test.dart
│   └── notification_service_test.dart
└── models/
    └── loan_test.dart
```

## Run Tests

```bash
flutter test
```

## Build for Device

```bash
flutter build ios --release
```
