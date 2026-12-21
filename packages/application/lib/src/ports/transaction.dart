/// Makes several changes to what is stored count as one: all of them are
/// kept, or none if one fails.
abstract interface class Transaction {
  /// Runs [work]; when it throws, every change it made is undone and the
  /// failure is passed on.
  Future<T> run<T>(Future<T> Function() work);
}
