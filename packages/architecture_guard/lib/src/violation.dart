import 'package:meta/meta.dart';

/// One breach of the ruleset, located precisely enough to fix.
@immutable
final class Violation {
  /// Creates a violation found at [line] of [path].
  const new({required this.path, required this.line, required this.message});

  /// The offending file, relative to the workspace root.
  final String path;

  /// The one-based line the breach is on.
  final int line;

  /// What rule was broken, in a sentence.
  final String message;

  @override
  bool operator ==(Object other) =>
      other is Violation &&
      other.path == path &&
      other.line == line &&
      other.message == message;

  @override
  int get hashCode => Object.hash(path, line, message);

  @override
  String toString() => '$path:$line  $message';
}
