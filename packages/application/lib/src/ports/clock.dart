/// Reads the current time.
///
/// A port rather than a direct call to DateTime.now, so that a use case which
/// names a list after the current month can be tested in March and in December
/// and give the same answer.
abstract interface class Clock {
  /// The current moment.
  DateTime now();
}
