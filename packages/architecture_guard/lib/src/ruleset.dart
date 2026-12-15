import 'package:architecture_guard/src/layer.dart';
import 'package:architecture_guard/src/symbol_boundary.dart';
import 'package:glob/glob.dart';
import 'package:yaml/yaml.dart';

/// The layering rules, as declared in `architecture.yaml`.
final class Ruleset {
  new _(
    this.layers,
    this._forbiddenImports,
    this.symbolBoundaries,
    this._excluded,
  );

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
    return Ruleset._(
      layers,
      <String, List<String>>{
        for (final entry in forbidden.entries)
          entry.key as String: (entry.value as YamlList)
              .cast<String>()
              .toList(),
      },
      _symbolBoundaries(document),
      _excludedPatterns(document),
    );
  }

  /// The layers, in declaration order.
  final List<Layer> layers;
  final Map<String, List<String>> _forbiddenImports;

  final List<Glob> _excluded;

  /// Whether the file at [relativePath] is outside the guard's remit.
  bool isExcluded(String relativePath) =>
      _excluded.any((pattern) => pattern.matches(relativePath));

  static List<Glob> _excludedPatterns(YamlMap document) =>
      ((document['excludedPatterns'] as YamlList?) ?? YamlList())
          .cast<String>()
          .map(Glob.new)
          .toList(growable: false);

  /// The identifiers confined to specific files.
  final List<SymbolBoundary> symbolBoundaries;

  static List<SymbolBoundary> _symbolBoundaries(YamlMap document) =>
      ((document['symbolBoundaries'] as YamlList?) ?? YamlList())
          .cast<YamlMap>()
          .map(
            (boundary) => SymbolBoundary(
              symbol: boundary['symbol'] as String,
              allowedPaths: (boundary['allowedPaths'] as YamlList)
                  .cast<String>()
                  .toList(),
            ),
          )
          .toList(growable: false);

  /// The import prefixes the layer holding [relativePath] must not use.
  List<String> forbiddenImportsFor(String relativePath) =>
      _forbiddenImports[layerOf(relativePath)?.name] ?? const <String>[];

  /// The layer implemented by the pub package named [package], if any.
  Layer? layerOfPackage(String package) =>
      layers.where((layer) => layer.package == package).firstOrNull;

  /// The layer the file at [relativePath] belongs to, if any.
  Layer? layerOf(String relativePath) =>
      layers.where((layer) => layer.contains(relativePath)).firstOrNull;
}
