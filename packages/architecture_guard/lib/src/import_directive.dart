/// Reads the target of an `import` or `export` directive from a source line.
///
/// Line-anchored on purpose: `dart format` runs as a gate before this one and
/// guarantees one canonical directive per line, so no parser is needed.
abstract final class ImportDirective {
  static final RegExp _directive = RegExp(r"^(?:import|export)\s+'([^']+)'");

  /// The imported uri, or null when [line] is not a directive.
  static String? parse(String line) => _directive.firstMatch(line)?.group(1);
}
