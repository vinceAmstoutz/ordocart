import 'package:application/application.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';
import '../support/scripted_speech.dart';

void main() {
  group('A microphone that cannot listen', () {
    for (final (trouble, message) in [
      (
        MicrophoneTrouble.denied,
        'The microphone is not allowed. Allow it in Settings > Apps > '
            'OrdoCart > Permissions.',
      ),
      (
        MicrophoneTrouble.unavailable,
        'This phone cannot recognise speech in this language by itself. '
            "Add the language in the phone's voice settings, or type the "
            'items.',
      ),
      (
        MicrophoneTrouble.failed,
        'The microphone did not work. Tap it and try again.',
      ),
    ]) {
      testWidgets('says why when it is ${trouble.name}', (tester) async {
        await pumpShoppingApp(
          tester,
          speech: ScriptedSpeech()..trouble = trouble,
        );

        await tapMicrophone(tester);

        expect(find.text(message), findsOneWidget);
        expect(
          find.text('Nothing heard. Tap the microphone and try again.'),
          findsNothing,
        );
      });
    }
  });
}
