# Research: Debit Book MVP

**Date**: 2026-06-16

## Storage: sqflite

**Decision**: Use `sqflite` (^2.4.0)

**Why**:
- Mature, battle-tested SQLite wrapper for Flutter (official Flutter cookbook recommendation)
- Perfect fit: our data is relational (loans with queryable fields like status, borrower name, due date)
- SQL queries make statistics aggregation (GROUP BY borrower) trivial
- Active maintenance, 99% pub.dev score
- No code generation required (unlike Drift/Floor)

**Rejected alternatives**:
- **Hive**: In maintenance mode, not recommended for new projects. NoSQL makes GROUP BY aggregation awkward.
- **Isar**: More powerful but heavier; overkill for a single-table app with simple queries.
- **Drift**: Type-safe SQL wrapper, but adds code generation complexity. Unnecessary for MVP with one table.

## Notifications: flutter_local_notifications

**Decision**: Use `flutter_local_notifications` (^18.0.0)

**Why**:
- De facto standard for local notifications in Flutter
- Supports iOS `UNUserNotificationCenter` scheduling
- `zonedSchedule()` handles time-zone-aware due-date notifications
- Well-documented iOS setup (add capability in Xcode, request permission at runtime)

**iOS Setup Notes**:
- Requires `UserNotifications` framework capability in Xcode
- Must request permission via `requestPermissions(alert: true, badge: true, sound: true)`
- Uses `UILocalNotificationDateInterpretation.absoluteTime` for date-based scheduling
- Requires `timezone` package for `TZDateTime` conversion

**Supporting package**: `timezone` (^0.10.0) — for TZDateTime used by zonedSchedule

## State Management: setState + ChangeNotifier

**Decision**: Simple `ChangeNotifier` with `ListenableBuilder` (or provider if needed)

**Why**:
- Constitution mandates simplicity — no BLoC/Riverpod/Redux
- App has 3-4 screens with straightforward state (loan list, form, stats)
- `ChangeNotifier` is built into Flutter SDK, no extra dependency
- Can upgrade later if complexity grows

## Navigation: Navigator 2.0 (declarative) — NO

**Decision**: Use basic `Navigator.push` / `MaterialPageRoute`

**Why**: 3 screens, no deep linking needed. Keep it simple.

## Package Summary

| Package | Version | Purpose |
|---------|---------|---------|
| `sqflite` | ^2.4.0 | Local SQLite database |
| `path` | (SDK) | Database file path |
| `flutter_local_notifications` | ^18.0.0 | Scheduled notifications |
| `timezone` | ^0.10.0 | TZDateTime for scheduling |
| `intl` | ^0.19.0 | Date/currency formatting |
