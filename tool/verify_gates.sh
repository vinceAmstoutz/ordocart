#!/usr/bin/env bash
#
# Proves that each gate rejects a violation.
#
# A gate nobody has watched fail is a gate nobody knows works. A misconfigured
# analyzer, an exclusion glob that swallows the whole tree, a threshold read
# from a key that does not exist — all of these produce a green build and a
# false sense of safety. This script injects a deliberate violation of each
# rule, asserts the gate rejects it, and restores the tree.
#
# It is the test suite for the quality harness itself.

set -Eeuo pipefail

readonly ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

FAILURES=0
CREATED_FILES=()

cleanup() {
  for file in "${CREATED_FILES[@]:-}"; do
    [[ -n "$file" && -f "$file" ]] && rm -f "$file"
  done
  return 0
}
trap cleanup EXIT

# Asserts that running <command> exits zero on the untouched tree. Without it a
# gate that fails for any reason, such as a missing input, would pass as
# "rejected".
expect_acceptance() {
  local description="$1"
  local command="$2"

  printf '  %-52s' "$description"

  if eval "$command" >/dev/null 2>&1; then
    printf 'accepted\n'
  else
    printf 'NOT ACCEPTED\n'
    FAILURES=$((FAILURES + 1))
  fi
}

# Asserts that running <command> exits non-zero while <file> exists.
expect_rejection() {
  local description="$1"
  local command="$2"

  printf '  %-52s' "$description"

  if eval "$command" >/dev/null 2>&1; then
    printf 'NOT REJECTED\n'
    FAILURES=$((FAILURES + 1))
  else
    printf 'rejected\n'
  fi
}

echo
echo "Verifying that each gate rejects a deliberate violation:"
echo

# ---------------------------------------------------------------- formatting
VIOLATION="packages/domain/lib/src/_gate_probe_format.dart"
CREATED_FILES+=("$VIOLATION")
printf '/// Probe.\nclass   GateProbe{final int   x;GateProbe(this.x);}\n' > "$VIOLATION"
expect_rejection "format rejects non-canonical source" \
  "dart format --set-exit-if-changed --output=none $VIOLATION"
rm -f "$VIOLATION"

# ------------------------------------------------------------------ analysis
VIOLATION="packages/domain/lib/src/_gate_probe_analyze.dart"
CREATED_FILES+=("$VIOLATION")
cat > "$VIOLATION" <<'DART'
/// Probe: an implicit dynamic downcast that strict-casts must reject.
int probe(dynamic value) => value;
DART
expect_rejection "analyze rejects an implicit dynamic downcast" \
  "dart analyze --fatal-infos --fatal-warnings $VIOLATION"
rm -f "$VIOLATION"

# -------------------------------------------------------------- architecture
VIOLATION="packages/domain/lib/src/_gate_probe_layer.dart"
CREATED_FILES+=("$VIOLATION")
cat > "$VIOLATION" <<'DART'
/// Probe: the domain reaching for Flutter, which architecture.yaml forbids.
import 'package:flutter/material.dart';

/// Probe.
const Object probe = Colors;
DART
expect_rejection "architecture rejects a forbidden import in domain" \
  "dart run architecture_guard:verify"
rm -f "$VIOLATION"

VIOLATION="packages/domain/lib/src/_gate_probe_locator.dart"
CREATED_FILES+=("$VIOLATION")
cat > "$VIOLATION" <<'DART'
/// Probe: service-locator access outside the composition root.
Object probe() => getIt<Object>();
DART
expect_rejection "architecture rejects getIt outside the composition root" \
  "dart run architecture_guard:verify"
rm -f "$VIOLATION"

# --------------------------------------------------------------------- tests
VIOLATION="packages/domain/test/_gate_probe_failing_test.dart"
CREATED_FILES+=("$VIOLATION")
cat > "$VIOLATION" <<'DART'
import 'package:test/test.dart';

/// Probe: a failing test that must fail the run, wherever it sits.
void main() => test('gate probe', () => fail('gate probe'));
DART
expect_rejection "tests reject a failing test in a pure Dart package" \
  "MELOS_PACKAGES=domain melos run test"
rm -f "$VIOLATION"

# ------------------------------------------------------------------ coverage
expect_acceptance "coverage accepts the untouched tree" \
  "dart run tool/check_coverage.dart"
VIOLATION="packages/domain/lib/src/_gate_probe_uncovered.dart"
CREATED_FILES+=("$VIOLATION")
cat > "$VIOLATION" <<'DART'
/// Probe: production code no test exercises, which must sink the threshold.
class GateProbeUncovered {
  /// Probe.
  int uncovered(int a, int b) {
    if (a > b) {
      return a - b;
    }
    return b - a;
  }
}
DART
expect_rejection "coverage rejects unexercised production code" \
  "dart run tool/check_coverage.dart"
rm -f "$VIOLATION"

echo
if [[ "$FAILURES" -gt 0 ]]; then
  echo "$FAILURES gate(s) failed to reject their violation. The harness is not"
  echo "protecting this repository. Fix the gate before merging anything."
  exit 1
fi

echo "Every gate rejected its violation."
