import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

/// The screen, keeping whether it was asked to stay on.
class _RecordingScreen extends WakelockPlusPlatformInterface
    with MockPlatformInterfaceMixin {
  bool? on;

  @override
  Future<void> toggle({required bool enable}) async => on = enable;
}

void main() {
  late _RecordingScreen screen;

  setUp(() => wakelockPlusPlatformInstance = screen = _RecordingScreen());

  test('keeps the screen on when asked to', () async {
    await DeviceScreenWake().keepAwake(awake: true);

    expect(screen.on, isTrue);
  });

  test('lets the screen sleep again when asked to', () async {
    await DeviceScreenWake().keepAwake(awake: false);

    expect(screen.on, isFalse);
  });
}
