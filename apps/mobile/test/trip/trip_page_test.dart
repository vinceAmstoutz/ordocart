import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/scripted_speech.dart';

void main() {
  group('Trip page', () {
    testWidgets('invites the shopper to speak when nothing is listed', (
      tester,
    ) async {
      await pumpShoppingApp(tester);

      expect(
        find.text('Tap the microphone and say what you need.'),
        findsOneWidget,
      );
    });

    testWidgets('lists what the shopper says into the microphone', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');

      await tester.tap(find.byIcon(Icons.mic));
      await tester.pumpAndSettle();

      expect(find.text('milk'), findsOneWidget);
    });

    testWidgets('names a new list after the month it was opened in', (
      tester,
    ) async {
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk',
        today: DateTime(2026, 12, 14),
      );

      await tester.tap(find.byIcon(Icons.mic));
      await tester.pumpAndSettle();

      expect(find.text('List - December - 2026'), findsOneWidget);
    });

    testWidgets('ticks an item off once it is in the basket', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tester.tap(find.byIcon(Icons.mic));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    });

    testWidgets('puts an item back on the list when unticked', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tester.tap(find.byIcon(Icons.mic));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    });
  });
}
