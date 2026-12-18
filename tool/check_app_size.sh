#!/usr/bin/env bash
#
# Keeps a built app under a size budget, so it stays light to download and
# install. Fails, naming both sizes, when the app is over the budget.
#
# Usage:  bash tool/check_app_size.sh <app> <budget in MiB>

set -Eeuo pipefail

readonly APP="$1"
readonly BUDGET_MIB="$2"

size="$(wc -c < "$APP")"
mebibytes="$(awk -v bytes="$size" 'BEGIN { printf "%.1f", bytes / 1048576 }')"
echo "$(basename "$APP"): ${mebibytes} MiB, budget ${BUDGET_MIB} MiB"

if ((size > BUDGET_MIB * 1024 * 1024)); then
  echo "$(basename "$APP") is over its ${BUDGET_MIB} MiB budget." >&2
  exit 1
fi
