import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'currency_formatter.dart';

({String group, String decimal}) _separators(String locale) {
  final symbols = NumberFormat.decimalPattern(locale).symbols;
  return (group: symbols.GROUP_SEP, decimal: symbols.DECIMAL_SEP);
}

/// Writes [amount] the way [AmountInputFormatter] shows it, e.g. 12,000 or 12.000.
String formatAmountText(double amount, {String? locale}) {
  final loc = locale ?? numberLocale();
  final whole = amount == amount.roundToDouble();
  return NumberFormat.decimalPatternDigits(locale: loc, decimalDigits: whole ? 0 : 2).format(amount);
}

/// Groups thousands while typing (12000 -> 12,000 or 12.000, by locale) and
/// allows up to 2 decimals. Read the value back with AddLoanScreen.parseAmount.
class AmountInputFormatter extends TextInputFormatter {
  AmountInputFormatter({String? locale}) : locale = locale ?? numberLocale();

  final String locale;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final sep = _separators(locale);
    final raw = newValue.text.replaceAll(sep.group, '');

    // Keep digits and the first decimal separator only.
    final buf = StringBuffer();
    var seenDecimal = false;
    var decimals = 0;
    var keptBeforeCursor = 0;
    final cursor = newValue.selection.baseOffset < 0 ? newValue.text.length : newValue.selection.baseOffset;
    final rawCursor = newValue.text.substring(0, cursor.clamp(0, newValue.text.length)).replaceAll(sep.group, '').length;
    for (var i = 0; i < raw.length; i++) {
      final c = raw[i];
      final isDigit = c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;
      final keep = isDigit ? (!seenDecimal || decimals < 2) : (c == sep.decimal && !seenDecimal);
      if (!keep) continue;
      if (c == sep.decimal) {
        seenDecimal = true;
      } else if (seenDecimal) {
        decimals++;
      }
      buf.write(c);
      if (i < rawCursor) keptBeforeCursor++;
    }

    final clean = buf.toString();
    if (clean.isEmpty) return const TextEditingValue();

    final parts = clean.split(sep.decimal);
    final intPart = parts[0].replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final grouped = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) grouped.write(sep.group);
      grouped.write(intPart[i]);
    }
    final text = seenDecimal ? '${grouped.isEmpty ? '0' : grouped}${sep.decimal}${parts.length > 1 ? parts[1] : ''}' : grouped.toString();

    // Put the cursor after the same number of kept characters.
    var offset = 0;
    var counted = 0;
    while (offset < text.length && counted < keptBeforeCursor) {
      if (text[offset] != sep.group) counted++;
      offset++;
    }
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: offset));
  }
}
