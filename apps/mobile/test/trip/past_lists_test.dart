import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/scripted_speech.dart';

void main() {
  group('Past lists', () {
    testWidgets('says so before any trip is finished', (tester) async {
      await pumpShoppingApp(tester);

      await tester.tapAndSettle(find.byTooltip('Past lists'));

      expect(find.text('No finished trips yet'), findsOneWidget);
    });

    testWidgets('shows what a finished trip held', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);
      await finishTrip(tester);

      await tester.tapAndSettle(find.byTooltip('Past lists'));

      expect(find.textContaining('Milk'), findsOneWidget);
    });

    testWidgets('puts a past list back on the one being shopped', (
      tester,
    ) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);
      await finishTrip(tester);
      await tester.tapAndSettle(find.byTooltip('Past lists'));

      await tester.tapAndSettle(find.byTooltip('Shop again'));

      expect(find.widgetWithText(ListTile, 'Milk'), findsOneWidget);
    });
  });
}

/// Finishes the trip, dropping whatever is not in the basket.
Future<void> finishTrip(WidgetTester tester) async {
  await tester.tapAndSettle(find.byTooltip('Finish shopping'));
  await tester.tapAndSettle(find.widgetWithText(TextButton, 'Finish shopping'));
}
