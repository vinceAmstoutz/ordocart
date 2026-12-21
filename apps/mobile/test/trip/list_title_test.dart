import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/scripted_speech.dart';

void main() {
  group('A new list named after the month', () {
    testWidgets('still belongs to December in the last minute of the year', (
      tester,
    ) async {
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk',
        today: DateTime(2026, 12, 31, 23, 59, 59),
      );

      await tapMicrophone(tester);

      expect(find.text('Dec 2026'), findsOneWidget);
    });

    testWidgets('belongs to January of the next year from midnight', (
      tester,
    ) async {
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk',
        today: DateTime(2027),
      );

      await tapMicrophone(tester);

      expect(find.text('Jan 2027'), findsOneWidget);
    });

    testWidgets('reads in the language of the app', (tester) async {
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'lait',
        deviceLocale: const Locale('fr', 'FR'),
        today: DateTime(2026, 12, 31),
      );

      await tapMicrophone(tester);

      expect(find.text('déc. 2026'), findsOneWidget);
    });
  });
}
