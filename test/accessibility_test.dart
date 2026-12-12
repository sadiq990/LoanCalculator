import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:loan_calculator/providers/settings_provider.dart';
import 'package:loan_calculator/models/loan.dart';
import 'package:loan_calculator/screens/analytics_screen.dart';
import 'package:loan_calculator/screens/home_screen.dart';
import 'package:loan_calculator/screens/settings_screen.dart';

import 'simple_loan_calculator_test.dart'
    show FakeStorageService, createTestApp;

Future<SettingsProvider> _settings() async {
  FlutterSecureStorage.setMockInitialValues({});
  SharedPreferences.setMockInitialValues({});
  final s = SettingsProvider();
  await s.loadSettingsAsync();
  return s;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Home add button has a VoiceOver label', (tester) async {
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(createTestApp(
      settings: await _settings(),
      storage: FakeStorageService(),
      home: const HomeScreen(),
    ));
    await tester.pump(const Duration(seconds: 1));

    expect(find.bySemanticsLabel('Add loan'), findsWidgets);
    handle.dispose();
  });

  testWidgets('Settings links to open-source licenses', (tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(createTestApp(
      settings: await _settings(),
      storage: FakeStorageService(),
      home: const SettingsScreen(),
    ));
    await tester.pump(const Duration(seconds: 1));

    final link = find.text('Open-Source Licenses');
    await tester.scrollUntilVisible(link, 300);
    expect(link, findsOneWidget);
  });

  testWidgets('Loans comparison chart has a VoiceOver summary', (tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final handle = tester.ensureSemantics();

    Loan loan(String id, String name, double amount) => Loan(
          id: id,
          name: name,
          totalAmount: amount,
          interestRate: 5,
          termMonths: 48,
          paymentDay: 15,
          createdAt: DateTime(2024, 1, 1),
        );

    await tester.pumpWidget(createTestApp(
      settings: await _settings(),
      storage: FakeStorageService([
        loan('a', 'Car Loan', 18500),
        loan('b', 'Student Loan', 24000),
      ]),
      home: const AnalyticsScreen(),
    ));
    await tester.pump(const Duration(seconds: 2));

    expect(
      find.byWidgetPredicate((w) =>
          w is Semantics &&
          RegExp(r'Loans comparison chart.*Car Loan.*Student Loan')
              .hasMatch(w.properties.label ?? '')),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    handle.dispose();
  });
}
