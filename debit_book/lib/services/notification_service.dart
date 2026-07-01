import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;
import '../models/loan.dart';

/// Handles scheduling and cancelling local notifications tied to loans.
///
/// Cross-platform: configures an Android notification channel and iOS Darwin
/// settings. On Android it attempts exact scheduling and transparently falls
/// back to inexact scheduling when exact alarms are restricted, so a reminder
/// always fires on the correct day (FR-005, FR-006).
class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static const _channelId = 'loan_due_channel';
  static const _channelName = 'Loan Due Reminders';
  static const _channelDescription = 'Reminders for loans that are due';

  /// Hour/minute of day the overdue reminder fires (local time): 09:00 AM.
  static const reminderHour = 9;
  static const reminderMinute = 0;

  /// The exact local time the "loan overdue" reminder fires: 09:00 on the day
  /// AFTER the due date — i.e. the first morning the loan is actually overdue
  /// (not the due date itself). Single source of truth used by
  /// [scheduleDueDateNotification].
  static tz.TZDateTime reminderTime(DateTime dueDate) {
    final firstOverdueDay = DateTime(dueDate.year, dueDate.month, dueDate.day)
        .add(const Duration(days: 1));
    return tz.TZDateTime(
      tz.local,
      firstOverdueDay.year,
      firstOverdueDay.month,
      firstOverdueDay.day,
      reminderHour,
      reminderMinute,
    );
  }

  Future<void> init() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _plugin.initialize(settings);

    // Initialize timezone database so zonedSchedule can resolve tz.local.
    tzdata.initializeTimeZones();

    // Explicitly create the Android channel (required on Android 8.0+/API 26).
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await android.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.high,
        ),
      );
    }
  }

  Future<bool> requestPermissions() async {
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      final result = await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return result ?? false;
    }

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final result = await android.requestNotificationsPermission();
      return result ?? false;
    }

    return false;
  }

  /// Whether exact alarms can currently be scheduled.
  /// Always true on iOS (no exact-alarm concept); on Android reflects the
  /// SCHEDULE_EXACT_ALARM capability (API 31+ may deny/revoke it).
  Future<bool> canScheduleExactAlarms() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true; // iOS or non-Android platform
    final result = await android.canScheduleExactNotifications();
    return result ?? false;
  }

  Future<void> scheduleDueDateNotification(Loan loan) async {
    if (loan.id == null) return;

    final now = tz.TZDateTime.now(tz.local);
    final scheduledDate = reminderTime(loan.dueDate);
    if (scheduledDate.isBefore(now)) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _zonedScheduleWithFallback(
      loan.id!,
      'Loan Overdue',
      '${loan.borrowerName} still owes you ₫${loan.amount}',
      scheduledDate,
      details,
    );
  }

  /// Attempts exact scheduling; on failure (exact-alarm restricted) retries
  /// with inexact mode so the reminder still fires the same day.
  Future<void> _zonedScheduleWithFallback(
    int id,
    String title,
    String body,
    tz.TZDateTime scheduledDate,
    NotificationDetails details,
  ) async {
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        details,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } on PlatformException {
      // Exact alarms not permitted — degrade gracefully to inexact (FR-006).
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        details,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> cancelNotification(int loanId) async {
    await _plugin.cancel(loanId);
  }

  // --- Debug helpers (used only by the in-app debug test button) ---

  static const _testDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  /// Show a notification immediately (verifies permission + channel + display).
  Future<void> showTestNotificationNow() async {
    await _plugin.show(
      999999,
      'Test notification',
      'If you can see this, notifications work \u2705',
      _testDetails,
    );
  }

  /// Schedule a test notification [seconds] from now (verifies scheduling).
  Future<void> scheduleTestInSeconds(int seconds) async {
    final when = tz.TZDateTime.now(tz.local).add(Duration(seconds: seconds));
    await _zonedScheduleWithFallback(
      999998,
      'Scheduled test',
      'This fired ~$seconds seconds after you tapped the test button.',
      when,
      _testDetails,
    );
  }
}
