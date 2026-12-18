/// Runs pieces of work one at a time, in the order they were asked for.
///
/// Each change reads the list, changes it and saves it whole. Two changes
/// running together read the same list and the last save wins, losing the
/// other: two items ticked off in a quick succession kept only one.
final class SerialQueue {
  Future<void> _last = Future<void>.value();

  /// Runs [work] once every piece asked for before it has ended, failed or
  /// not, and completes as [work] does.
  Future<T> run<T>(Future<T> Function() work) {
    final result = _last.then((_) => work());
    _last = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}
