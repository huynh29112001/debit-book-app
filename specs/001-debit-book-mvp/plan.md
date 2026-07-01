# Implementation Plan: Debit Book MVP

**Branch**: `001-debit-book-mvp` | **Date**: 2026-06-16 | **Spec**: `specs/001-debit-book-mvp/spec.md`

**Input**: Feature specification from `specs/001-debit-book-mvp/spec.md`

## Summary

A Flutter iOS app for tracking personal loans with due-date notification reminders. Users record loans (borrower, amount, due date), view them in a list, receive local notifications on due dates, mark loans as returned, and view statistics grouped by borrower. All data stored locally via SQLite.

## Technical Context

**Language/Version**: Dart 3.x (Flutter SDK ≥3.22, stable)

**Primary Dependencies**: sqflite, flutter_local_notifications, timezone, intl

**Storage**: SQLite via sqflite (single `loans` table)

**Testing**: `flutter test` (unit + widget tests)

**Target Platform**: iOS 15+

**Project Type**: Mobile app (single platform)

**Performance Goals**: App launch < 2s, all CRUD operations < 1s

**Constraints**: Offline-only, no network, < 50MB storage footprint

**Scale/Scope**: Single user, ~100s of loans max, 4 screens

## Constitution Check

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Offline-First | ✅ Pass | SQLite local storage, no network |
| II. Simplicity | ✅ Pass | No BLoC/Riverpod, simple service layer, ChangeNotifier |
| III. iOS-Only | ✅ Pass | `flutter create --platforms=ios` |
| IV. Test Coverage | ✅ Plan | Unit tests for services, widget tests for screens |
| V. Single Responsibility | ✅ Plan | One file per model/service/screen |

## Project Structure

### Documentation (this feature)

```text
specs/001-debit-book-mvp/
├── plan.md              # This file
├── research.md          # Package decisions
├── data-model.md        # SQLite schema
├── quickstart.md        # Dev setup guide
├── contracts/
│   └── services.md      # Service interfaces
└── tasks.md             # Task breakdown (speckit.tasks output)
```

### Source Code (repository root)

```text
lib/
├── main.dart
├── models/
│   └── loan.dart
├── services/
│   ├── database_service.dart
│   └── notification_service.dart
├── screens/
│   ├── loan_list_screen.dart
│   ├── loan_form_screen.dart
│   └── stats_screen.dart
└── widgets/
    └── loan_card.dart

test/
├── models/
│   └── loan_test.dart
└── services/
    ├── database_service_test.dart
    └── notification_service_test.dart
```

**Structure Decision**: Single Flutter project with flat `lib/` layout. 4 directories (models, services, screens, widgets) following Single Responsibility principle. No nested feature modules — app is too small to warrant them.

## Implementation Phases

### Phase 1: Foundation (Loan Model + Database)

1. Create Flutter project with iOS-only platform
2. Add dependencies (sqflite, path, flutter_local_notifications, timezone, intl)
3. Implement `Loan` model with `fromMap()` / `toMap()`
4. Implement `DatabaseService` (init DB, create table, CRUD methods, stats query)
5. Write unit tests for model + database service

### Phase 2: Core UI (List + Form)

6. Implement `LoanListScreen` — displays active loans sorted by due date
7. Implement `LoanCard` widget — shows borrower, amount, due date, overdue indicator
8. Implement `LoanFormScreen` — add/edit form with validation
9. Wire up navigation (list → form → back to list)
10. Write widget tests for list and form screens

### Phase 3: Notifications

11. Implement `NotificationService` (init, schedule, cancel, permissions)
12. iOS configuration (Info.plist, AppDelegate)
13. Integrate notifications with loan create/edit/delete/return flows
14. Test notification scheduling logic (unit test with mocked plugin)

### Phase 4: Status + Stats

15. Add "Mark as Returned" action (swipe or button)
16. Implement `StatsScreen` — total amounts grouped by borrower
17. Add bottom navigation or tab to access stats
18. Write tests for stats query and screen

### Phase 5: Polish

19. Empty states (no loans, no stats)
20. Overdue visual indicators (red highlight, "Overdue" badge)
21. Date/currency formatting (Thai locale, THB symbol)
22. Error handling (DB failures, permission denied)

## Complexity Tracking

No constitution violations. Architecture stays minimal as mandated.
