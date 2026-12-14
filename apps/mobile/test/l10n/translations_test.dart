import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Translations', () {
    final template = _messageKeys('en');

    for (final locale in ['fr', 'es', 'de']) {
      test('$locale translates every English message', () {
        expect(_messageKeys(locale), equals(template));
      });
    }
  });
}

/// The message keys of the [locale] translation file, metadata left out.
Set<String> _messageKeys(String locale) {
  final file = File('lib/l10n/app_$locale.arb');
  final messages = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  return messages.keys.where((key) => !key.startsWith('@')).toSet();
}
