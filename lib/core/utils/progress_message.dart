import 'package:intl/intl.dart';

/// One line under the loan ring, built from the user's own numbers:
/// payments made, milestones (25/50/75%) and the projected debt-free month.
String progressMessage({
  required int paymentCount,
  required double progress,
  required String remaining,
  required int monthsLeft,
  required bool isPaidOff,
  required DateTime now,
}) {
  if (isPaidOff) return 'Paid off. Every payment got you here.';

  final debtFree = DateFormat('MMMM yyyy', 'en_US').format(DateTime(now.year, now.month + monthsLeft));
  if (paymentCount == 0) return 'Your first payment starts the countdown. Debt-free by $debtFree.';
  if (progress >= 0.75) return 'Final stretch: $remaining to go.';
  if (progress >= 0.5) return 'Past halfway. $remaining left.';
  if (progress >= 0.25) return 'A quarter of the way. Debt-free by $debtFree.';
  final payments = paymentCount == 1 ? '1 payment' : '$paymentCount payments';
  return '$payments in. At this pace you are debt-free by $debtFree.';
}
