import 'package:domain/domain.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> calls;

  setUp(() {
    calls = <MethodCall>[];
    const channel = MethodChannel('flutter_tts');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return 1;
          });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  });

  test('says the text in the language of the shopper', () async {
    await DeviceSpeaker().speak(
      'Encore à trouver : Lait.',
      SpokenLocale.frenchFrance,
    );

    expect(
      [for (final call in calls) (call.method, call.arguments)],
      [('setLanguage', 'fr-FR'), ('speak', 'Encore à trouver : Lait.')],
    );
  });
}
