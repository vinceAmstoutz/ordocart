import 'package:architecture_guard/src/layer.dart';
import 'package:yaml/yaml.dart';

/// The layering rules, as declared in `architecture.yaml`.
final class Ruleset {
  new _(this._layers);

  /// Reads a ruleset from the YAML document [source].
  factory fromYaml(String source) {
    final document = loadYaml(source) as YamlMap;
    final layers = (document['layers'] as YamlList)
        .cast<YamlMap>()
        .map(
          (layer) => Layer(
            name: layer['name'] as String,
            package: layer['package'] as String,
            path: layer['path'] as String,
          ),
        )
        .toList(growable: false);
    return Ruleset._(layers);
  }

  final List<Layer> _layers;

  /// The layer the file at [relativePath] belongs to, if any.
  Layer? layerOf(String relativePath) =>
      _layers.where((layer) => layer.contains(relativePath)).firstOrNull;
}
