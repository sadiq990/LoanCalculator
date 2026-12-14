import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/utils/currency_formatter.dart';
import '../models/loan.dart';

/// Reminders scheduled ahead per loan. Rescheduled on every app start and
/// change, so a few months is enough and stays far below iOS's limit of
/// 64 pending notifications.
const int _remindersPerLoan = 3;

/// Next [count] reminder times for a payment on [paymentDay] of each month,
/// [daysBefore] days early, at [hour]:[minute]. A day past the end of a
/// month (e.g. 31 in February) falls on that month's last day.
List<DateTime> upcomingReminderDates({
  required int paymentDay,
  required int daysBefore,
  required DateTime now,
  required int hour,
  required int minute,
  int count = _remindersPerLoan,
}) {
  final dates = <DateTime>[];
  for (var i = 0; dates.length < count && i < count + 2; i++) {
    final lastDay = DateTime(now.year, now.month + i + 1, 0).day;
    final dueDay = paymentDay > lastDay ? lastDay : paymentDay;
    final remindOn = DateTime(now.year, now.month + i, dueDay - daysBefore, hour, minute);
    if (remindOn.isAfter(now)) dates.add(remindOn);
  }
  return dates;
}

String reminderBody({required String loanName, required String amount, required int daysBefore}) {
  final when = switch (daysBefore) {
    0 => 'today',
    1 => 'tomorrow',
    _ => 'in $daysBefore days',
  };
  return '$loanName: $amount is due $when.';
}

/// Local payment reminders. Everything stays on the device; nothing is sent.
class ReminderService {
  ReminderService._();
  static final ReminderService instance = ReminderService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  bool get isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> init() async {
    if (!isSupported || _ready) return;
    try {
      tzdata.initializeTimeZones();
      final local = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(local.identifier));
      // Permission is asked later, when the user turns a reminder on.
      await _plugin.initialize(
        settings: const InitializationSettings(
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('ReminderService: init failed: $e');
    }
  }

  /// Asks iOS for permission. Returns false if the user declined.
  Future<bool> requestPermission() async {
    await init();
    if (!_ready) return false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  /// Replaces all scheduled reminders with the ones [reminderDays] asks for.
  Future<void> sync({
    required List<Loan> loans,
    required Map<String, int> reminderDays,
    required TimeOfDay time,
    required String currencySymbol,
  }) async {
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
      var id = 0;
      final now = DateTime.now();
      for (final loan in loans) {
        final daysBefore = reminderDays[loan.id];
        if (daysBefore == null || loan.isPaidOff) continue;
        final body = reminderBody(
          loanName: loan.name,
          amount: formatCurrency(loan.monthlyRequired, symbol: currencySymbol),
          daysBefore: daysBefore,
        );
        for (final date in upcomingReminderDates(
          paymentDay: loan.paymentDay,
          daysBefore: daysBefore,
          now: now,
          hour: time.hour,
          minute: time.minute,
        )) {
          await _plugin.zonedSchedule(
            id: id++,
            title: 'Payment reminder',
            body: body,
            scheduledDate: tz.TZDateTime.from(date, tz.local),
            notificationDetails: const NotificationDetails(iOS: DarwinNotificationDetails()),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
    } catch (e) {
      debugPrint('ReminderService: sync failed: $e');
    }
  }
}
