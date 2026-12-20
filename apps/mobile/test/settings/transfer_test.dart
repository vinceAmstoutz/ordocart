import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';
import '../support/kept_file.dart';
import '../support/scripted_speech.dart';

void main() {
  group('Moving lists to another phone', () {
    testWidgets('saves the lists to a file', (tester) async {
      final file = KeptFile();
      await pumpShoppingApp(
        tester,
        speech: ScriptedSpeech()..heard = 'milk',
        file: file,
      );
      await tapMicrophone(tester);
      await tester.tapAndSettle(find.byTooltip('Settings'));

      await tester.tapAndSettle(find.text('Export lists and shops'));

      expect(file.saved!.lists.single.items.single.label.value, 'milk');
    });
  });
}
