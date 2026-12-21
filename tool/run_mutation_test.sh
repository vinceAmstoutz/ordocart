#!/usr/bin/env bash
#
# Tests which sources tool/run_mutation.dart mutates when given --since: the
# hand-written lib/ files changed since that commit, and those whose tests
# changed; given --package, only that package.

set -Eeuo pipefail

readonly ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

fail() { echo "FAIL: $1" >&2; exit 1; }

repo="$(mktemp -d)"
trap 'rm -rf "$repo"' EXIT

# Lists what a run would mutate in $repo, without mutating anything.
list() {
  (cd "$repo" && dart --packages="$ROOT/.dart_tool/package_config.json" \
    "$ROOT/tool/run_mutation.dart" "$@" --list)
}

cd "$repo"
git init -q
git config user.email test@example.com
git config user.name test
git config commit.gpgsign false
cat > quality_gates.yaml <<'YAML'
mutation:
  packages:
    domain:
      minMsi: 100
    application:
      minMsi: 100
YAML
mkdir -p packages/domain/lib packages/domain/test/support \
  packages/application/lib/src/usecases packages/application/test/usecases
touch packages/domain/lib/{kept,changed,gone}.dart \
  packages/domain/lib/changed.g.dart packages/application/lib/kept.dart \
  packages/domain/test/{kept_test,unmatched_test}.dart \
  packages/domain/test/support/fakes.dart \
  packages/application/lib/src/usecases/close.dart \
  packages/application/test/usecases/close_test.dart
git add -A && git commit -qm base

echo '// changed' | tee -a packages/domain/lib/changed.dart \
  packages/domain/lib/changed.g.dart > /dev/null
touch packages/domain/test/changed_test.dart
git rm -q packages/domain/lib/gone.dart
git add -A && git commit -qm change

[ "$(list --since HEAD~1)" = 'packages/domain/lib/changed.dart' ] \
  || fail 'only the hand-written sources changed since the commit are mutated'

[ "$(list --package application)" = 'packages/application/lib' ] \
  || fail 'a CI shard mutates only the package it is given'

# A shard naming a package the gate does not list would mutate nothing and
# pass, so a matrix drifting from quality_gates.yaml would go unnoticed.
if list --package nope > /dev/null 2>&1; then
  fail 'a package the gate does not list is refused'
fi

# A pull request that only weakens a test changes no source, yet lowers what
# the suite would catch: the sources that test covers are mutated too.
change() { echo '// weaker' >> "$1"; git add -A && git commit -qm "$1"; }

change packages/domain/test/kept_test.dart
[ "$(list --since HEAD~1)" = 'packages/domain/lib/kept.dart' ] \
  || fail 'a changed test has the source it covers mutated'

change packages/application/test/usecases/close_test.dart
[ "$(list --since HEAD~1)" = 'packages/application/lib/src/usecases/close.dart' ] \
  || fail 'the source a test covers is found under lib/src too'

git rm -q packages/domain/test/kept_test.dart && git commit -qm 'drop a test'
[ "$(list --since HEAD~1)" = 'packages/domain/lib/kept.dart' ] \
  || fail 'a deleted test has the source it covered mutated'

# A shared fake, or a test named after no source, can weaken any test of the
# package: all of it is mutated.
change packages/domain/test/support/fakes.dart
[ "$(list --since HEAD~1)" = 'packages/domain/lib' ] \
  || fail 'a test change that maps to no source has the whole package mutated'

change packages/domain/test/unmatched_test.dart
[ "$(list --since HEAD~1)" = 'packages/domain/lib' ] \
  || fail 'a test named after no source has the whole package mutated'

echo 'run_mutation_test: all good'
