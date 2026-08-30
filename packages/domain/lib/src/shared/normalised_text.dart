/// Whitespace normalisation shared by the text value objects.
library;

final RegExp _whitespaceRun = RegExp(r'\s+');

/// Returns [raw] trimmed with internal whitespace runs collapsed, or null when
/// nothing readable remains.
String? normaliseText(String raw) {
  final String normalised = raw.trim().replaceAll(_whitespaceRun, ' ');
  return normalised.isEmpty ? null : normalised;
}
