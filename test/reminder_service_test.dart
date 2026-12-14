import 'package:flutter_test/flutter_test.dart';
import 'package:loan_calculator/services/reminder_service.dart';

void main() {
  group('upcomingReminderDates', () {
    test('reminds on the payment day at the chosen time', () {
      final dates = upcomingReminderDates(
        paymentDay: 15,
        daysBefore: 0,
        now: DateTime(2026, 3, 10, 12),
        hour: 9,
        minute: 0,
        count: 2,
      );
      expect(dates, [DateTime(2026, 3, 15, 9), DateTime(2026, 4, 15, 9)]);
    });

    test('skips a reminder whose time has already passed', () {
      final dates = upcomingReminderDates(
        paymentDay: 15,
        daysBefore: 0,
        now: DateTime(2026, 3, 15, 10),
        hour: 9,
        minute: 0,
        count: 1,
      );
      expect(dates, [DateTime(2026, 4, 15, 9)]);
    });

    test('day 31 falls on the last day of shorter months', () {
      final dates = upcomingReminderDates(
        paymentDay: 31,
        daysBefore: 0,
        now: DateTime(2027, 1, 31, 12),
        hour: 9,
        minute: 30,
        count: 2,
      );
      expect(dates, [DateTime(2027, 2, 28, 9, 30), DateTime(2027, 3, 31, 9, 30)]);
    });

    test('days before can cross into the previous month', () {
      final dates = upcomingReminderDates(
        paymentDay: 2,
        daysBefore: 3,
        now: DateTime(2026, 5, 1),
        hour: 9,
        minute: 0,
        count: 1,
      );
      expect(dates, [DateTime(2026, 5, 30, 9)]);
    });
  });

  group('reminderBody', () {
    test('says due today on the payment day', () {
      expect(reminderBody(loanName: 'Car Loan', amount: r'$420.00', daysBefore: 0),
          r'Car Loan: $420.00 is due today.');
    });

    test('says how many days are left before the payment day', () {
      expect(reminderBody(loanName: 'Car Loan', amount: r'$420.00', daysBefore: 1),
          r'Car Loan: $420.00 is due tomorrow.');
      expect(reminderBody(loanName: 'Car Loan', amount: r'$420.00', daysBefore: 5),
          r'Car Loan: $420.00 is due in 5 days.');
    });
  });
}
