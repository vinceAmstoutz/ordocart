import 'package:meta/meta.dart';

/// One architectural layer: a workspace package with a place in the graph.
@immutable
final class Layer {
  /// Creates a layer rooted at [path].
  const new({required this.name, required this.package, required this.path});

  /// The name the ruleset refers to this layer by.
  final String name;

  /// The pub package that implements the layer.
  final String package;

  /// The package directory, relative to the workspace root.
  final String path;

  /// Whether the file at [relativePath] lives inside this layer.
  bool contains(String relativePath) => relativePath.startsWith('$path/');
}
