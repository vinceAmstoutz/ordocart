import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/recorded_speaker.dart';
import '../support/scripted_speech.dart';

void main() {
  group('Reading out', () {
    testWidgets('says aloud what is left to find', (tester) async {
      final speaker = RecordedSpeaker();
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk',
        speaker: speaker,
      );
      await tapMicrophone(tester);

      await tester.tapAndSettle(find.byTooltip('Read out what is left'));

      expect(speaker.said, [('Still to find: Milk.', SpokenLocale.englishUs)]);
    });

    testWidgets('leaves out what is already in the basket', (tester) async {
      final speaker = RecordedSpeaker();
      await pumpShoppingApp(tester, speaker: speaker);
      await tester.tapAndSettle(find.text('Type items'));
      await tester.enterText(find.byType(TextField), 'milk, bread');
      await tester.pump();
      await tester.tapAndSettle(find.text('Add'));
      await tester.tapAndSettle(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Bread'),
          matching: find.byType(Checkbox),
        ),
      );

      await tester.tapAndSettle(find.byTooltip('Read out what is left'));

      expect(speaker.said.single.$1, 'Still to find: Milk.');
    });

    testWidgets('has nothing to read out before anything is listed', (
      tester,
    ) async {
      await pumpShoppingApp(tester);

      final readOut = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.record_voice_over),
      );

      expect(readOut.onPressed, isNull);
    });
  });
}
