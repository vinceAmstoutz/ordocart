#!/usr/bin/env bash
#
# Tests tool/check_app_size.sh, which keeps a built app under a size budget.

set -Eeuo pipefail

readonly CHECK="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check_app_size.sh"
readonly WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

fail() { echo "FAIL: $1" >&2; exit 1; }

# Writes a file of the given number of mebibytes.
app_of() {
  local megabytes="$1"
  head -c "$((megabytes * 1024 * 1024))" /dev/zero > "$WORK/app-$megabytes.apk"
  echo "$WORK/app-$megabytes.apk"
}

bash "$CHECK" "$(app_of 2)" 2 >/dev/null 2>&1 \
  || fail 'an app within its budget is accepted'

if bash "$CHECK" "$(app_of 3)" 2 >/dev/null 2>&1; then
  fail 'an app over its budget is rejected'
fi

echo 'check_app_size_test: ok'
