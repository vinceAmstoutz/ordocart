import 'package:meta/meta.dart';

/// An identifier that may only appear in specific files.
@immutable
final class SymbolBoundary {
  /// Confines [symbol] to [allowedPaths].
  new({required this.symbol, required this.allowedPaths})
    : _usage = RegExp('\\b${RegExp.escape(symbol)}\\b');

  /// The restricted identifier.
  final String symbol;

  /// The files, relative to the workspace root, allowed to use it.
  final List<String> allowedPaths;

  final RegExp _usage;

  /// Whether [line] of the file at [path] uses the symbol where it may not.
  bool isBreachedBy(String path, String line) =>
      _usage.hasMatch(line) && !allowedPaths.contains(path);

  /// The rule, in a sentence.
  String get rule => allowedPaths.isEmpty
      ? '$symbol must not be used anywhere'
      : '$symbol is only allowed in ${allowedPaths.join(', ')}';
}
