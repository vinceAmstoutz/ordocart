import 'package:application/application.dart';

/// The device clock.
final class SystemClock implements Clock {
  /// Creates the clock.
  new();

  @override
  DateTime now() => DateTime.now();
}
