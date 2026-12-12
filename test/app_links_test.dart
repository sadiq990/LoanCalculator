import 'package:flutter_test/flutter_test.dart';

import 'package:loan_calculator/core/constants/app_links.dart';

void main() {
  test('Legal and support links are real https pages, not placeholders', () {
    for (final url in [
      AppLinks.privacyPolicyUrl,
      AppLinks.termsUrl,
      AppLinks.supportUrl,
    ]) {
      final uri = Uri.parse(url);
      expect(uri.scheme, 'https', reason: url);
      expect(uri.host, isNot(contains('example')), reason: url);
    }
  });
}
