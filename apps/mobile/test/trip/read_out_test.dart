import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/recorded_speaker.dart';
import '../support/scripted_speech.dart';

void main() {
  group('Reading out', () {
    testWidgets('says aloud what is left when asked into the microphone', (
      tester,
    ) async {
      final speech = ScriptedSpeech()..heard = 'milk';
      final speaker = RecordedSpeaker();
      await pumpShoppingApp(tester, speech: speech, speaker: speaker);
      await tapMicrophone(tester);

      speech.heard = "What's left?";
      await tapMicrophone(tester);

      expect(speaker.said, [('Still to find: Milk.', SpokenLocale.englishUs)]);
      expect(find.byType(Checkbox), findsOneWidget);
    });

    testWidgets('shows what is left too, for a phone without a voice', (
      tester,
    ) async {
      final speech = ScriptedSpeech()..heard = 'milk';
      await pumpShoppingApp(tester, speech: speech);
      await tapMicrophone(tester);

      speech.heard = "What's left?";
      await tapMicrophone(tester);

      expect(find.text('Still to find: Milk.'), findsOneWidget);
    });

    testWidgets('leaves out what is already in the basket', (tester) async {
      final speech = ScriptedSpeech()..heard = 'milk and bread';
      final speaker = RecordedSpeaker();
      await pumpShoppingApp(tester, speech: speech, speaker: speaker);
      await tapMicrophone(tester);
      await tester.tapAndSettle(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Bread'),
          matching: find.byType(Checkbox),
        ),
      );

      speech.heard = "what's left";
      await tapMicrophone(tester);

      expect(speaker.said.single.$1, 'Still to find: Milk.');
    });

    testWidgets('says when nothing is left', (tester) async {
      final speaker = RecordedSpeaker();
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = "what's left",
        speaker: speaker,
      );

      await tapMicrophone(tester);

      expect(speaker.said.single.$1, 'Nothing left to find');
    });

    testWidgets('answers in the language of the app', (tester) async {
      final speech = ScriptedSpeech()..heard = 'lait';
      final speaker = RecordedSpeaker();
      await pumpShoppingApp(
        tester,
        deviceLocale: const Locale('fr', 'FR'),
        speech: speech,
        speaker: speaker,
      );
      await tapMicrophone(tester);

      speech.heard = "qu'est-ce qu'il reste";
      await tapMicrophone(tester);

      expect(speaker.said.single.$1, 'Encore à trouver : Lait.');
    });

    testWidgets('has no button of its own in the toolbar', (tester) async {
      await pumpShoppingApp(tester);

      expect(find.byIcon(Icons.record_voice_over), findsNothing);
    });
  });
}
