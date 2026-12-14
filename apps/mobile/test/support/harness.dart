import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:mobile/app.dart';
import 'package:mobile/bootstrap/composition_root.dart';

import 'scripted_speech.dart';

/// Starts the whole app over an in-memory store and a scripted microphone.
Future<CompositionRoot> pumpShoppingApp(
  WidgetTester tester, {
  ScriptedSpeech? speech,
  String deviceLanguageCode = 'en',
}) async {
  final root = CompositionRoot(
    database: AppDatabase.inMemory(),
    speech: speech ?? ScriptedSpeech(),
  );
  addTearDown(root.dispose);
  await tester.pumpWidget(
    ShoppingApp(root: root, deviceLanguageCode: deviceLanguageCode),
  );
  await tester.pumpAndSettle();
  return root;
}
