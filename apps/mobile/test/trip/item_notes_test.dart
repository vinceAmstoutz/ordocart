import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/scripted_speech.dart';

void main() {
  group('Item notes', () {
    testWidgets('shows a note under its item', (tester) async {
      await pumpShoppingApp(tester, speech: ScriptedSpeech()..heard = 'milk');
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byIcon(Icons.more_vert));
      await tester.tapAndSettle(find.text('Add a note'));
      await tester.enterText(find.byType(TextField), 'lactose-free');
      await tester.pump();
      await tester.tapAndSettle(find.text('Save'));

      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Milk'),
          matching: find.text('lactose-free'),
        ),
        findsOneWidget,
      );
    });
  });
}
