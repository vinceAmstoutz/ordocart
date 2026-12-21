import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/scripted_speech.dart';

/// Taps [finder] twice in a row, as a hurried thumb does, before the app
/// has had time to act on the first tap.
Future<void> doubleTap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

void main() {
  group('A hurried double tap', () {
    testWidgets('finishes the trip once', (tester) async {
      final speech = ScriptedSpeech()..heard = 'milk and bread';
      await pumpShoppingApp(tester, speech: speech);
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byType(Checkbox).first);
      await tester.tapAndSettle(find.byIcon(Icons.more_vert).last);
      await tester.tapAndSettle(find.text('Not in the shop today'));

      await doubleTap(tester, find.text('Start a new list'));
      await tester.tapAndSettle(find.byTooltip('Past lists'));

      expect(
        find.descendant(
          of: find.byType(ListView),
          matching: find.byType(ListTile),
        ),
        findsOneWidget,
      );
    });

    testWidgets('shops a past list again once', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byType(Checkbox));
      await tester.tapAndSettle(find.text('Start a new list'));
      await tester.tapAndSettle(find.byTooltip('Past lists'));

      await doubleTap(tester, find.byTooltip('Shop again'));

      expect(find.widgetWithText(ListTile, 'Milk'), findsOneWidget);
    });

    testWidgets('lists a suggestion once', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byType(Checkbox));
      await tester.tapAndSettle(find.text('Start a new list'));

      await doubleTap(tester, find.widgetWithText(ActionChip, 'Milk'));

      expect(find.widgetWithText(ListTile, 'Milk'), findsOneWidget);
    });
  });
}
