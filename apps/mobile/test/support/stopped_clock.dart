import 'package:application/application.dart';

/// A clock that always reads the same moment.
class StoppedClock implements Clock {
  /// Stops the clock at [_moment].
  const new(this._moment);

  final DateTime _moment;

  @override
  DateTime now() => _moment;
}
