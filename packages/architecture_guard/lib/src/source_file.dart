import 'package:meta/meta.dart';

/// A Dart source file, addressed relative to the workspace root.
@immutable
final class SourceFile {
  /// Creates a source file with the given [content].
  const new({required this.path, required this.content});

  /// The path relative to the workspace root, with forward slashes.
  final String path;

  /// The full text of the file.
  final String content;
}
