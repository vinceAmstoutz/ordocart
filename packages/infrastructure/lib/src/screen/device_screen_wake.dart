import 'package:application/application.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the screen on through the wakelock_plus plugin, which only holds it
/// while the app is in sight.
class DeviceScreenWake implements ScreenWake {
  @override
  Future<void> keepAwake({required bool awake}) =>
      WakelockPlus.toggle(enable: awake);
}
