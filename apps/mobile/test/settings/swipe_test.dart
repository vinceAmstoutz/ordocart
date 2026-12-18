import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/scripted_speech.dart';

void main() {
  group('Swipes', () {
    testWidgets('delete on the side the shopper picks', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tester.tapAndSettle(find.byTooltip('Settings'));
      await tester.tapAndSettle(find.text('Swipe right'));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapMicrophone(tester);

      await tester.drag(find.text('Milk'), const Offset(600, 0));
      await tester.pumpAndSettle();

      expect(find.text('Milk'), findsNothing);
    });

    testWidgets('show deleting on the side the shopper picks', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tester.tapAndSettle(find.byTooltip('Settings'));
      await tester.tapAndSettle(find.text('Swipe right'));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapMicrophone(tester);

      final swipe = await tester.startGesture(
        tester.getCenter(find.text('Milk')),
      );
      await swipe.moveBy(const Offset(40, 0));
      await swipe.moveBy(const Offset(80, 0));
      await tester.pump();

      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
      await swipe.up();
    });
  });
}
