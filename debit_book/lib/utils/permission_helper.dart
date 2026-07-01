import 'package:permission_handler/permission_handler.dart';

/// Outcome of a permission request, platform-neutral.
enum PermissionOutcome { granted, denied, permanentlyDenied }

/// Unified, platform-neutral permission/exact-alarm UX wrapper.
///
/// Centralizes runtime permission requests so the UI can present a friendly
/// rationale and a recovery path (open settings) when reminders are denied.
class PermissionHelper {
  PermissionOutcome _map(PermissionStatus status) {
    if (status.isGranted || status.isLimited) return PermissionOutcome.granted;
    if (status.isPermanentlyDenied || status.isRestricted) {
      return PermissionOutcome.permanentlyDenied;
    }
    return PermissionOutcome.denied;
  }

  /// Ensure notification permission. Prompts if not yet determined.
  /// On Android < 13 the OS grants this implicitly.
  Future<PermissionOutcome> ensureNotificationPermission() async {
    final status = await Permission.notification.status;
    if (status.isGranted) return PermissionOutcome.granted;
    if (status.isPermanentlyDenied) {
      return PermissionOutcome.permanentlyDenied;
    }
    final result = await Permission.notification.request();
    return _map(result);
  }

  /// Ensure exact-alarm capability. Returns [PermissionOutcome.granted] on
  /// iOS (no exact-alarm concept) and on Android versions that don't gate it.
  Future<PermissionOutcome> ensureExactAlarmCapability() async {
    final status = await Permission.scheduleExactAlarm.status;
    // On platforms where the permission isn't applicable it reports granted.
    if (status.isGranted) return PermissionOutcome.granted;
    if (status.isPermanentlyDenied) {
      return PermissionOutcome.permanentlyDenied;
    }
    final result = await Permission.scheduleExactAlarm.request();
    return _map(result);
  }

  /// Open the OS app settings so the user can enable reminders later (FR-008).
  Future<void> openSettings() async {
    await openAppSettings();
  }

  /// Read-only check (does not prompt) used to decide whether to surface a
  /// non-blocking "enable reminders" hint.
  Future<bool> isNotificationGranted() async {
    return Permission.notification.isGranted;
  }
}
