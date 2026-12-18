#!/usr/bin/env bash
#
# Turns what a quality gate printed (on stdin) into the JSON a shields.io
# endpoint badge reads, so the README shows the figures CI measured on main.
#
# Usage:  bash tool/badge.sh coverage|mutation < gate.log

set -Eeuo pipefail

case "${1:-}" in
  coverage)
    # The share of lines covered across every package of the gate's table.
    label=coverage
    percent="$(awk '$NF == "ok" { covered += $2; total += $3 }
      END { if (total) printf "%.1f", 100 * covered / total }')"
    ;;
  mutation)
    # The share of mutants the tests caught, across every package mutated.
    label='mutation score'
    percent="$(awk '/^Total tests:/ { total += $3 }
      /^Undetected Mutations:/ { undetected += $3 }
      END { if (total) printf "%.1f", 100 * (1 - undetected / total) }')"
    ;;
esac

if [ -z "${percent:-}" ]; then
  echo "badge: no ${1:-} figure in what the gate printed" >&2
  exit 1
fi

# Full marks read "100%", not "100.0%", and stand out in bright green.
percent="${percent%.0}"
if [ "$percent" = 100 ]; then
  color=brightgreen
elif awk -v p="$percent" 'BEGIN { exit !(p >= 90) }'; then
  color=green
else
  color=red
fi

printf '{"schemaVersion":1,"label":"%s","message":"%s%%","color":"%s"}\n' \
  "$label" "$percent" "$color"
