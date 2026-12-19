import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('hands the text to the share sheet of the device', () async {
    const channel = MethodChannel('tech.vinceamstoutz.ordocart/share');
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    await PlatformTextSharing().share('Dec 2026\n- Milk');

    expect(calls.single.method, 'share');
    expect(calls.single.arguments, 'Dec 2026\n- Milk');
  });
}
