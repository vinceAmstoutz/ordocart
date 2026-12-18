#!/usr/bin/env bash
#
# Tests tool/badge.sh, which turns what a quality gate printed into the JSON a
# shields.io endpoint badge reads.

set -Eeuo pipefail

readonly BADGE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/badge.sh"

fail() { echo "FAIL: $1" >&2; exit 1; }

coverage_log='
  Package               Covered    Total    Actual   Required
  --------------------------------------------------------------
  domain                  300      300   100.00%       100%  ok
  ordocart                 90      100    90.00%        70%  ok

Coverage gate passed.'

[ "$(printf '%s' "$coverage_log" | bash "$BADGE" coverage)" = \
  '{"schemaVersion":1,"label":"coverage","message":"97.5%","color":"green"}' ] \
  || fail 'coverage is the share of lines covered across every package'

full_log='  domain                  300      300   100.00%       100%  ok'
[ "$(printf '%s' "$full_log" | bash "$BADGE" coverage)" = \
  '{"schemaVersion":1,"label":"coverage","message":"100%","color":"brightgreen"}' ] \
  || fail 'full coverage reads 100%, in bright green'

low_log='  ordocart                 60      100    60.00%        50%  ok'
[ "$(printf '%s' "$low_log" | bash "$BADGE" coverage)" = \
  '{"schemaVersion":1,"label":"coverage","message":"60%","color":"red"}' ] \
  || fail 'a figure under 90% shows in red'

mutation_log='Total tests: 192
Undetected Mutations: 2 (1.04%)
Timeouts: 0
Success: false, Quality rating: A'
[ "$(printf '%s' "$mutation_log" | bash "$BADGE" mutation)" = \
  '{"schemaVersion":1,"label":"mutation score","message":"99%","color":"green"}' ] \
  || fail 'the mutation score is the share of mutants the tests caught'

two_packages_log='Total tests: 100
Undetected Mutations: 0 (0.00%)
Total tests: 50
Undetected Mutations: 5 (10.00%)'
[ "$(printf '%s' "$two_packages_log" | bash "$BADGE" mutation)" = \
  '{"schemaVersion":1,"label":"mutation score","message":"96.7%","color":"green"}' ] \
  || fail 'the mutation score counts the mutants of every package mutated'

if printf 'Coverage gate failed.' | bash "$BADGE" coverage >/dev/null 2>&1; then
  fail 'a log without the figure is refused'
fi

echo 'badge_test: ok'
