# Debit Book Constitution

## Core Principles

### I. Offline-First
All data lives on-device using local storage. No backend, no network calls, no cloud sync. The app must function entirely without internet connectivity.

### II. Simplicity
Keep architecture minimal for MVP. No over-engineering — avoid complex state management patterns, unnecessary abstractions, or premature optimization. Flat file structure until complexity demands otherwise.

### III. Cross-Platform (iOS + Android)
Build for both iOS and Android from a single shared Flutter codebase. Maintain full feature parity across platforms — any feature shipped on one platform must work equivalently on the other. Target iOS 15+ and Android 8.0+ (API 26+) minimum deployments. Platform differences are handled via Flutter's plugin layer and platform configuration (e.g., Android manifest), not by forking Dart logic.

### IV. Test Coverage
Widget tests and unit tests for core logic (loan CRUD, notification scheduling). Integration tests for critical flows (create loan → notification scheduled).

### V. Single Responsibility
Each Dart file has one clear purpose. Screens, models, services, and utilities stay in separate directories.

## Technical Constraints

- **Language**: Dart (Flutter SDK)
- **Platform**: iOS 15+ and Android 8.0+ (API 26+)
- **Storage**: Local persistence (sqflite)
- **Notifications**: Local notifications via flutter_local_notifications (iOS Darwin + Android channels, reboot-persistent, exact→inexact fallback)
- **Currency**: THB default, no multi-currency
- **Architecture**: Simple service layer — no BLoC, no Riverpod, no Redux for MVP unless complexity demands it

## Development Workflow

- Feature specs live in `specs/` with sequential numbering
- One feature branch per spec
- Run `flutter analyze` and `flutter test` before marking tasks complete
- No force pushes to main

## Governance

Constitution supersedes stylistic preferences. Amendments require updating this file and noting the change.

**Version**: 2.0.0 | **Ratified**: 2026-06-15 | **Last Amended**: 2026-06-29

### Amendment History
- **2.0.0 (2026-06-29)**: Principle III changed from "iOS-Only Target" to "Cross-Platform (iOS + Android)"; Technical Constraints updated for Android 8.0+ target and cross-platform notifications. Driven by feature `002-cross-platform-support`.
- **1.0.0 (2026-06-15)**: Initial ratification (iOS-only MVP).
