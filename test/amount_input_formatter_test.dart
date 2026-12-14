import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_calculator/core/utils/amount_input_formatter.dart';
import 'package:loan_calculator/screens/add_loan_screen.dart';

TextEditingValue _type(AmountInputFormatter f, String old, String typed) => f.formatEditUpdate(
      TextEditingValue(text: old, selection: TextSelection.collapsed(offset: old.length)),
      TextEditingValue(text: typed, selection: TextSelection.collapsed(offset: typed.length)),
    );

void main() {
  group('AmountInputFormatter en_US', () {
    final f = AmountInputFormatter(locale: 'en_US');

    test('groups thousands while typing', () {
      expect(_type(f, '1,200', '1,2000').text, '12,000');
      expect(_type(f, '100,000', '100,0000').text, '1,000,000');
    });

    test('keeps a decimal part, max 2 digits', () {
      expect(_type(f, '12,000', '12,000.').text, '12,000.');
      expect(_type(f, '12,000.5', '12,000.55').text, '12,000.55');
      expect(_type(f, '12,000.55', '12,000.555').text, '12,000.55');
    });

    test('cursor stays at the end after grouping', () {
      final v = _type(f, '1,200', '1,2000');
      expect(v.selection.baseOffset, v.text.length);
    });

    test('drops letters and empty input stays empty', () {
      expect(_type(f, '12', '12a').text, '12');
      expect(_type(f, '1', '').text, '');
    });
  });

  group('AmountInputFormatter az (dot groups, comma decimals)', () {
    final f = AmountInputFormatter(locale: 'az');

    test('12000 shows as 12.000', () {
      expect(_type(f, '1.200', '1.2000').text, '12.000');
    });

    test('comma starts the decimal part', () {
      expect(_type(f, '12.000', '12.000,5').text, '12.000,5');
    });
  });

  group('formatted text parses back', () {
    test('en_US and az give the same number', () {
      expect(AddLoanScreen.parseAmount('12,000.55'), 12000.55);
      expect(AddLoanScreen.parseAmount('12.000,55'), 12000.55);
      expect(AddLoanScreen.parseAmount('1,000,000'), 1000000);
      expect(AddLoanScreen.parseAmount('12.000'), 12000);
    });

    test('formatAmountText writes a number in the input format', () {
      expect(formatAmountText(12000, locale: 'en_US'), '12,000');
      expect(formatAmountText(12000.5, locale: 'en_US'), '12,000.50');
      expect(formatAmountText(12000, locale: 'az'), '12.000');
    });
  });
}
