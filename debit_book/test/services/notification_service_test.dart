import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:debit_book/services/notification_service.dart';
import 'package:debit_book/models/loan.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NotificationService service;

  setUp(() {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Bangkok'));
    service = NotificationService();
  });

  test('can be instantiated', () {
    expect(service, isA<NotificationService>());
  });

  test('scheduleDueDateNotification completes without error for past due date',
      () async {
    final loan = Loan(
      id: 1,
      borrowerName: 'Alice',
      amount: 500.0,
      dueDate: DateTime(2020, 1, 1),
      createdAt: DateTime(2020, 1, 1),
    );
    // Past date triggers early return before plugin interaction.
    await service.scheduleDueDateNotification(loan);
  });

  test('scheduleDueDateNotification is a no-op when loan has no id', () async {
    final loan = Loan(
      borrowerName: 'NoId',
      amount: 100.0,
      dueDate: DateTime(2999, 1, 1),
      createdAt: DateTime(2020, 1, 1),
    );
    // No id => cannot key a notification; must return without throwing.
    await service.scheduleDueDateNotification(loan);
  });

  test('reminder fires at 09:00 the day AFTER the due date (first overdue)',
      () {
    final t = NotificationService.reminderTime(DateTime(2030, 5, 20));
    expect(t.year, 2030);
    expect(t.month, 5);
    expect(t.day, 21); // day after due date
    expect(t.hour, 9);
    expect(t.minute, 0);
  });

  test('reminder rolls over month/year boundary correctly', () {
    final t = NotificationService.reminderTime(DateTime(2030, 12, 31));
    expect(t.year, 2031);
    expect(t.month, 1);
    expect(t.day, 1);
    expect(t.hour, 9);
  });

  test('reminder hour/minute constants are 9:00', () {
    expect(NotificationService.reminderHour, 9);
    expect(NotificationService.reminderMinute, 0);
  });
}
