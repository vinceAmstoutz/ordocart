import 'package:application/application.dart';

/// A screen that keeps whether it was asked to stay on.
class RecordedScreen implements ScreenWake {
  /// Whether the screen is kept on.
  bool awake = false;

  @override
  Future<void> keepAwake({required bool awake}) async => this.awake = awake;
}
