/// When a dependency behind its newest release counts as stale.
library;

/// How long a release must have been out before the freshness gate asks for
/// it. Kept in step with the `cooldown` in .github/dependabot.yml: the gate
/// never asks for a release Dependabot has not proposed yet, and a hijacked
/// release has a week to be caught before anyone adopts it.
const cooldown = Duration(days: 7);

/// The newest stable version after [current], up to [target], published at
/// least [cooldown] before [now]; null when there is none, so [current] is
/// fresh enough.
///
/// [published] maps every released version to its publication time. A
/// prerelease is never due, nor is a release older than [current] by number,
/// such as a fix for an older line.
String? dueUpgrade({
  required String current,
  required String target,
  required Map<String, DateTime> published,
  required DateTime now,
}) {
  final candidates = [
    for (final MapEntry(key: version, value: at) in published.entries)
      if (!version.contains('-') &&
          compareVersions(version, current) > 0 &&
          compareVersions(version, target) <= 0 &&
          !at.isAfter(now.subtract(cooldown)))
        version,
  ]..sort(compareVersions);
  return candidates.isEmpty ? null : candidates.last;
}

/// Orders two semantic versions: negative when [a] comes before [b]. Build
/// metadata is ignored, and a prerelease comes before its release.
int compareVersions(String a, String b) {
  final (aRelease, aPre) = _split(a);
  final (bRelease, bPre) = _split(b);
  for (var i = 0; i < 3; i++) {
    final order = aRelease[i].compareTo(bRelease[i]);
    if (order != 0) {
      return order;
    }
  }
  if (aPre == bPre) {
    return 0;
  }
  if (aPre == null) {
    return 1;
  }
  if (bPre == null) {
    return -1;
  }
  return aPre.compareTo(bPre);
}

(List<int>, String?) _split(String version) {
  final withoutBuild = version.split('+').first;
  final dash = withoutBuild.indexOf('-');
  final release = dash < 0 ? withoutBuild : withoutBuild.substring(0, dash);
  final numbers = [
    for (final part in release.split('.')) int.tryParse(part) ?? 0,
    0,
    0,
    0,
  ];
  return (
    numbers.sublist(0, 3),
    dash < 0 ? null : withoutBuild.substring(dash + 1),
  );
}
