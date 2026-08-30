/// Parsing of the LCOV traces emitted by `flutter test --coverage`.
///
/// Only the two record types that matter for a line-coverage threshold are
/// read: `SF` (source file) and `DA` (line, hit count).
library;

/// Aggregate line coverage for one trace.
class LcovSummary {
  /// Creates a summary from raw line counts.
  const LcovSummary({required this.coveredLines, required this.totalLines});

  /// Lines executed at least once.
  final int coveredLines;

  /// Instrumented lines considered by the gate.
  final int totalLines;

  /// Covered lines as a percentage, or 100 when there is nothing to cover.
  double get percentage =>
      totalLines == 0 ? 100 : (coveredLines / totalLines) * 100;
}

/// Summarises [trace], skipping any source file for which [isExcluded] is true.
LcovSummary summariseLcov(
  String trace, {
  required bool Function(String path) isExcluded,
}) {
  var covered = 0;
  var total = 0;
  var skipping = false;

  for (final String line in trace.split('\n')) {
    final String record = line.trim();
    if (record.startsWith('SF:')) {
      skipping = isExcluded(record.substring(3));
      continue;
    }
    if (record == 'end_of_record') {
      skipping = false;
      continue;
    }
    if (skipping || !record.startsWith('DA:')) {
      continue;
    }

    final List<String> parts = record.substring(3).split(',');
    if (parts.length < 2) {
      continue;
    }
    final int? hits = int.tryParse(parts[1]);
    if (hits == null) {
      continue;
    }

    total += 1;
    if (hits > 0) {
      covered += 1;
    }
  }

  return LcovSummary(coveredLines: covered, totalLines: total);
}
