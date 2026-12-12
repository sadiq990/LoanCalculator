import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:loan_calculator/core/database/database_helper.dart';
import 'package:loan_calculator/models/loan.dart';
import 'package:loan_calculator/models/payment.dart';

Loan _loan() => Loan(
      id: 'enc-1',
      name: 'Plaintext Marker Loan',
      totalAmount: 12000,
      interestRate: 8.9,
      termMonths: 36,
      paymentDay: 1,
      createdAt: DateTime(2025, 1, 1),
    );

bool _fileContains(Directory dir, String text) {
  final bytes = File('${dir.path}/loans.hive').readAsBytesSync();
  return String.fromCharCodes(bytes).contains(text);
}

void main() {
  late Directory dir;
  final key = Hive.generateSecureKey();

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('hive_enc_test_');
    Hive.init(dir.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(LoanAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(PaymentAdapter());
  });

  tearDown(() async {
    await Hive.close();
    try {
      dir.deleteSync(recursive: true);
    } catch (_) {}
  });

  test('New loans box is encrypted on disk', () async {
    final box = await DatabaseHelper.openEncryptedLoansBox(key,
        alreadyEncrypted: false);
    await box.put('enc-1', _loan());
    await box.close();

    expect(_fileContains(dir, 'Plaintext Marker Loan'), isFalse);
  });

  test('Existing unencrypted box is migrated without losing loans', () async {
    final plain = await Hive.openBox<Loan>('loans');
    await plain.put('enc-1', _loan());
    await plain.close();
    expect(_fileContains(dir, 'Plaintext Marker Loan'), isTrue);

    final box = await DatabaseHelper.openEncryptedLoansBox(key,
        alreadyEncrypted: false);
    expect(box.get('enc-1')?.name, 'Plaintext Marker Loan');
    await box.close();
    expect(_fileContains(dir, 'Plaintext Marker Loan'), isFalse);

    final reopened = await DatabaseHelper.openEncryptedLoansBox(key,
        alreadyEncrypted: true);
    expect(reopened.get('enc-1')?.totalAmount, 12000);
  });
}
