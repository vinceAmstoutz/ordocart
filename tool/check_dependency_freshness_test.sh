#!/usr/bin/env bash
#
# Tests the rule tool/check_dependency_freshness.dart applies to a dependency
# behind its newest release: it is stale only once a newer stable release has
# been out for the cooldown Dependabot waits too, so the gate never asks for
# a release Dependabot has not proposed yet.

set -Eeuo pipefail

readonly ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

cat > "$WORK/freshness_test.dart" <<DART
import 'dart:io';

import '$ROOT/tool/src/freshness.dart';

final now = DateTime.utc(2026, 12, 21);
DateTime daysAgo(int days) => now.subtract(Duration(days: days));

void expect(String behaviour, Object? actual, Object? expected) {
  if (actual != expected) {
    stderr.writeln('FAIL: \$behaviour (got \$actual, expected \$expected)');
    exit(1);
  }
}

void main() {
  String? due(String current, String target, Map<String, int> ages) =>
      dueUpgrade(
        current: current,
        target: target,
        published: {
          for (final MapEntry(:key, :value) in ages.entries)
            key: daysAgo(value),
        },
        now: now,
      );

  expect('the cooldown is the one Dependabot waits', cooldown.inDays, 7);

  expect('a release out for longer than the cooldown is due',
      due('1.0.0', '1.1.0', {'1.0.0': 90, '1.1.0': 30}), '1.1.0');

  expect('a release younger than the cooldown is not due yet',
      due('1.0.0', '1.1.0', {'1.0.0': 90, '1.1.0': 2}), null);

  expect('an older release past the cooldown is due when the newest is not',
      due('1.0.0', '1.2.0', {'1.0.0': 90, '1.1.0': 30, '1.2.0': 2}),
      '1.1.0');

  expect('a fix published for an older line is not an upgrade',
      due('2.0.0', '2.1.0', {'1.0.5': 30, '2.0.0': 90, '2.1.0': 2}), null);

  expect('a prerelease is not an upgrade',
      due('1.0.0', '1.1.0', {'1.1.0-dev.1': 30, '1.1.0': 2}), null);

  expect('versions are compared by number, not as text',
      due('1.9.0', '1.10.0', {'1.9.0': 90, '1.10.0': 30}), '1.10.0');

  expect('nothing is due past the version the workspace can resolve',
      due('1.0.0', '1.1.0', {'1.1.0': 2, '2.0.0': 30}), null);

  stdout.writeln('check_dependency_freshness_test: ok');
}
DART

dart --packages="$ROOT/.dart_tool/package_config.json" "$WORK/freshness_test.dart"
