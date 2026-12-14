import 'package:flutter_test/flutter_test.dart';
import 'package:loan_calculator/core/utils/progress_message.dart';

void main() {
  final now = DateTime(2026, 12, 14);
  String msg({int payments = 3, double progress = 0.1, int monthsLeft = 15, bool paidOff = false}) =>
      progressMessage(
        paymentCount: payments,
        progress: progress,
        remaining: r'$6,000.00',
        monthsLeft: monthsLeft,
        isPaidOff: paidOff,
        now: now,
      );

  test('before the first payment it names the debt-free month', () {
    expect(msg(payments: 0, progress: 0), 'Your first payment starts the countdown. Debt-free by March 2028.');
  });

  test('counts payments and projects the debt-free month', () {
    expect(msg(), '3 payments in. At this pace you are debt-free by March 2028.');
    expect(msg(payments: 1), '1 payment in. At this pace you are debt-free by March 2028.');
  });

  test('marks the quarter, half and final stretch', () {
    expect(msg(progress: 0.25), 'A quarter of the way. Debt-free by March 2028.');
    expect(msg(progress: 0.5), r'Past halfway. $6,000.00 left.');
    expect(msg(progress: 0.8), r'Final stretch: $6,000.00 to go.');
  });

  test('celebrates a paid-off loan', () {
    expect(msg(paidOff: true, progress: 1), 'Paid off. Every payment got you here.');
  });
}
