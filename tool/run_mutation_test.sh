#!/usr/bin/env bash
#
# Tests which sources tool/run_mutation.dart mutates when given --since: only
# the hand-written lib/ files changed since that commit; given --package, only
# that package.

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
mkdir -p packages/domain/lib packages/domain/test packages/application/lib
touch packages/domain/lib/{kept,changed,gone}.dart \
  packages/domain/lib/changed.g.dart packages/application/lib/kept.dart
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

echo 'run_mutation_test: all good'
