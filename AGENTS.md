<!-- SPECKIT START -->
# Debit Book — Agent Context

## Project Overview
A Flutter app (iOS + Android) for tracking personal loans (money lent to others) with due date notification reminders.

## Tech Stack
- **Language**: Dart (Flutter)
- **Platform**: iOS 15+ and Android 8.0+ (API 26+)
- **Storage**: Local (offline-first, no backend)
- **Notifications**: Local notifications (flutter_local_notifications) — iOS Darwin + Android channels, reboot-persistent, exact→inexact fallback
- **Permissions**: permission_handler for unified runtime permission/exact-alarm UX
- **Currency**: THB (Thai Baht) default

## Key Principles
1. Offline-First — all data on-device, no network
2. Simplicity — minimal architecture, no over-engineering
3. Cross-Platform — single shared codebase, full iOS + Android parity
4. Test Coverage — unit + widget tests for core logic
5. Single Responsibility — one purpose per file

## Current Spec
- `specs/001-debit-book-mvp/` — MVP feature spec (loan CRUD + notifications + stats), iOS
- `specs/002-cross-platform-support/spec.md` — Cross-platform (iOS + Android) + friendly UI spec
- `specs/002-cross-platform-support/plan.md` — Implementation plan (active)
- `specs/002-cross-platform-support/research.md` — Android notification/permission decisions
- `specs/002-cross-platform-support/data-model.md` — Loan schema (unchanged) + Reminder behavior
- `specs/002-cross-platform-support/contracts/services.md` — Updated NotificationService + PermissionHelper
- `specs/002-cross-platform-support/quickstart.md` — Cross-platform run & validation guide
- `specs/003-loan-filter-borrower-detail/` — Loans default-active filter + Active/All toggle; borrower loan history from Stats (plan active)

## Commands
- `flutter analyze` — lint check
- `flutter test` — run tests
- `flutter build ios` — build for iOS
- `flutter build apk` — build for Android

## Constitution
See `.specify/memory/constitution.md` for full project constraints and governance.
<!-- SPECKIT END -->
