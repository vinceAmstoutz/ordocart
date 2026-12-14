import 'package:application/application.dart';

/// The device clock.
final class SystemClock implements Clock {
  /// Creates the clock.
  const new();

  @override
  DateTime now() => DateTime.now();
}
