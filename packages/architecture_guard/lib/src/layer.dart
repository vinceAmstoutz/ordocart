import 'package:meta/meta.dart';

/// One architectural layer: a workspace package with a place in the graph.
@immutable
final class Layer {
  /// Creates a layer rooted at [path].
  const new({
    required this.name,
    required this.package,
    required this.path,
    this.mayDependOn = const <String>{},
  });

  /// The name the ruleset refers to this layer by.
  final String name;

  /// The pub package that implements the layer.
  final String package;

  /// The package directory, relative to the workspace root.
  final String path;

  /// The names of the layers this one is allowed to depend on.
  final Set<String> mayDependOn;

  /// Whether this layer may depend on [other].
  bool mayDependOnLayer(Layer other) => mayDependOn.contains(other.name);

  /// Whether the file at [relativePath] lives inside this layer.
  bool contains(String relativePath) => relativePath.startsWith('$path/');
}
