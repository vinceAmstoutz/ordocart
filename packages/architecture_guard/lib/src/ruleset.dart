import 'package:architecture_guard/src/layer.dart';
import 'package:yaml/yaml.dart';

/// The layering rules, as declared in `architecture.yaml`.
final class Ruleset {
  new _(this._layers, this._forbiddenImports);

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
            mayDependOn: ((layer['mayDependOn'] as YamlList?) ?? YamlList())
                .cast<String>()
                .toSet(),
          ),
        )
        .toList(growable: false);
    final forbidden = (document['forbiddenImports'] as YamlMap?) ?? YamlMap();
    return Ruleset._(layers, <String, List<String>>{
      for (final entry in forbidden.entries)
        entry.key as String: (entry.value as YamlList).cast<String>().toList(),
    });
  }

  final List<Layer> _layers;
  final Map<String, List<String>> _forbiddenImports;

  /// The import prefixes the layer holding [relativePath] must not use.
  List<String> forbiddenImportsFor(String relativePath) =>
      _forbiddenImports[layerOf(relativePath)?.name] ?? const <String>[];

  /// The layer implemented by the pub package named [package], if any.
  Layer? layerOfPackage(String package) =>
      _layers.where((layer) => layer.package == package).firstOrNull;

  /// The layer the file at [relativePath] belongs to, if any.
  Layer? layerOf(String relativePath) =>
      _layers.where((layer) => layer.contains(relativePath)).firstOrNull;
}
