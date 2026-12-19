// Generates the product catalogue that files spoken products under their
// usual aisle, from the Open Food Facts taxonomies (ODbL, Open Food Facts
// contributors) at the commit pinned in tool/product_aisles.yaml.
//
// Usage:  dart run tool/generate_product_catalogue.dart
//
// The output is committed: the app makes no network request, and the
// catalogue only changes when the pin moves and this is run again.
import 'dart:collection';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

const _output =
    'packages/infrastructure/lib/src/catalogue/open_food_facts_aisles.g.dart';

/// Longer names are product descriptions rather than what a shopper says.
const _maxWords = 3;

Future<void> main() async {
  final config =
      loadYaml(File('tool/product_aisles.yaml').readAsStringSync()) as YamlMap;
  final commit = config['commit'] as String;
  final languages = (config['languages'] as YamlMap).cast<String, String>();
  final priorities = <String, (int, String)>{
    for (final (index, YamlMap rule)
        in (config['categories'] as YamlList).cast<YamlMap>().indexed)
      _key(rule['category'] as String): (index, rule['aisle'] as String),
  };

  final entries = <_Entry>[];
  for (final taxonomy in (config['taxonomies'] as YamlList).cast<String>()) {
    entries.addAll(_parse(await _download(commit, taxonomy)));
  }
  final byKey = {for (final entry in entries) entry.key: entry};

  final aisles = {
    for (final language in languages.values)
      language: SplayTreeMap<String, String>(),
  };
  final ranks = <(String, String), (int, int)>{};
  for (final entry in entries) {
    final found = _nearest(entry, byKey, priorities);
    if (found == null) {
      continue;
    }
    final (distance, priority, aisle) = found;
    for (final MapEntry(key: code, value: language) in languages.entries) {
      for (final name in entry.namesIn(code)) {
        final rank = (distance, priority);
        final previous = ranks[(language, name)];
        if (previous == null || _before(rank, previous)) {
          ranks[(language, name)] = rank;
          aisles[language]![name] = aisle;
        }
      }
    }
  }

  final extras = config['extras'] as YamlMap;
  for (final MapEntry(key: language, value: byAisle) in extras.entries) {
    for (final MapEntry(key: aisle, value: names)
        in (byAisle as YamlMap).entries) {
      for (final name in (names as YamlList).cast<String>()) {
        aisles[language as String]![name.toLowerCase()] = aisle as String;
      }
    }
  }

  // Words that qualify a product are no product of their own.
  for (final MapEntry(key: language, value: words)
      in (config['generic'] as YamlMap).entries) {
    for (final word in (words as YamlList).cast<String>()) {
      aisles[language as String]!.remove(word);
    }
  }

  // A brand that is also a word of the language stays a product there.
  final brands = {
    for (final language in languages.values) language: <String>{},
  };
  for (final MapEntry(key: aisle, value: names)
      in (config['brands'] as YamlMap).entries) {
    for (final name in (names as YamlList).cast<String>()) {
      for (final language in languages.values) {
        final brand = name.toLowerCase();
        if (aisles[language]!.containsKey(brand)) continue;
        aisles[language]![brand] = aisle as String;
        brands[language]!.add(brand);
      }
    }
  }

  File(_output)
    ..createSync(recursive: true)
    ..writeAsStringSync(_render(aisles, brands, commit));
  final total = aisles.values.fold(0, (sum, names) => sum + names.length);
  stdout.writeln('Wrote $total products to $_output');
}

bool _before((int, int) a, (int, int) b) =>
    a.$1 != b.$1 ? a.$1 < b.$1 : a.$2 < b.$2;

/// The aisle of the nearest listed category above [entry], with how far up
/// it was and its priority.
(int, int, String)? _nearest(
  _Entry entry,
  Map<String, _Entry> byKey,
  Map<String, (int, String)> priorities,
) {
  final seen = <String>{entry.key};
  var level = <_Entry>[entry];
  for (var distance = 0; level.isNotEmpty; distance++) {
    (int, String)? best;
    for (final candidate in level) {
      final rule = priorities[candidate.key];
      if (rule != null && (best == null || rule.$1 < best.$1)) {
        best = rule;
      }
    }
    if (best != null) {
      return (distance, best.$1, best.$2);
    }
    level = [
      for (final candidate in level)
        for (final parent in candidate.parents)
          if (seen.add(parent) && byKey[parent] != null) byKey[parent]!,
    ];
  }
  return null;
}

Future<String> _download(String commit, String taxonomy) async {
  final cache = File(p.join('build', 'off', commit, taxonomy));
  if (!cache.existsSync()) {
    final url = Uri.https(
      'raw.githubusercontent.com',
      '/openfoodfacts/openfoodfacts-server/$commit/taxonomies/$taxonomy',
    );
    final client = HttpClient();
    try {
      final response = await (await client.getUrl(url)).close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('${response.statusCode} for $url');
      }
      cache.createSync(recursive: true);
      await response.pipe(cache.openWrite());
    } finally {
      client.close();
    }
  }
  return cache.readAsStringSync();
}

final _nameLine = RegExp(r'^([a-z]{2}):\s*(.+)$');

List<_Entry> _parse(String taxonomy) {
  final entries = <_Entry>[];
  var parents = <String>[];
  var names = <String, List<String>>{};
  void flush() {
    if (names.containsKey('en')) {
      entries.add(_Entry(_key(names['en']!.first), parents, names));
    }
    parents = <String>[];
    names = <String, List<String>>{};
  }

  for (final line in taxonomy.split('\n')) {
    final text = line.trim();
    if (text.isEmpty) {
      flush();
    } else if (text.startsWith('<')) {
      final parent = _nameLine.firstMatch(text.substring(1).trim());
      if (parent != null && parent.group(1) == 'en') {
        parents.add(_key(parent.group(2)!));
      }
    } else if (_nameLine.firstMatch(text) case final RegExpMatch match) {
      names[match.group(1)!] = [
        for (final name in match.group(2)!.split(','))
          if (name.trim().isNotEmpty) name.trim(),
      ];
    }
  }
  flush();
  return entries;
}

String _key(String englishName) => englishName.trim().toLowerCase();

String _render(
  Map<String, Map<String, String>> aisles,
  Map<String, Set<String>> brands,
  String commit,
) {
  final out = StringBuffer()
    ..writeln(
      '// GENERATED by tool/generate_product_catalogue.dart: do not edit.',
    )
    ..writeln('//')
    ..writeln('// From the Open Food Facts taxonomies at commit $commit,')
    ..writeln('// (c) Open Food Facts contributors, under the Open Database')
    ..writeln('// License (ODbL).')
    ..writeln("import 'package:domain/domain.dart';")
    ..writeln()
    ..writeln(
      '/// For each language, lower-case product names and their aisle.',
    )
    ..writeln(
      'const Map<SpokenLanguage, Map<String, SeededSection>> '
      'openFoodFactsAisles = {',
    );
  for (final MapEntry(key: language, value: names) in aisles.entries) {
    out.writeln('  SpokenLanguage.$language: {');
    for (final MapEntry(key: name, value: aisle) in names.entries) {
      out.writeln("    '${_quoted(name)}': SeededSection.$aisle,");
    }
    out.writeln('  },');
  }
  out
    ..writeln('};')
    ..writeln()
    ..writeln('/// For each language, the product names above that are brands.')
    ..writeln('const Map<SpokenLanguage, Set<String>> openFoodFactsBrands = {');
  for (final MapEntry(key: language, value: names) in brands.entries) {
    out.writeln('  SpokenLanguage.$language: {');
    for (final name in names) {
      out.writeln("    '${_quoted(name)}',");
    }
    out.writeln('  },');
  }
  out.writeln('};');
  return out.toString();
}

String _quoted(String name) =>
    name.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll(r'$', r'\$');

class _Entry {
  new(this.key, this.parents, this.names);

  final String key;
  final List<String> parents;
  final Map<String, List<String>> names;

  /// The names in [language], and those the taxonomy gives every language
  /// at once ("xx: Croissants").
  Iterable<String> namesIn(String language) sync* {
    for (final name in [...?names[language], ...?names['xx']]) {
      if (name.split(RegExp(r'\s+')).length <= _maxWords) {
        yield name.toLowerCase();
      }
    }
  }
}
