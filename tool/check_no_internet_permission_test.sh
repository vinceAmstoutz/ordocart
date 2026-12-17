#!/usr/bin/env bash
#
# Tests tool/check_no_internet_permission.sh, which reads the manifest of a
# built Android App Bundle (AAB). Its manifest is protocol buffers, which keep
# permission names as plain text.

set -Eeuo pipefail

readonly CHECK="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check_no_internet_permission.sh"
readonly WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

fail() { echo "FAIL: $1" >&2; exit 1; }

# Builds an archive whose base manifest asks for the given permission.
archive_asking_for() {
  local name="$1" permission="$2"
  mkdir -p "$WORK/$name/base/manifest"
  printf 'uses-permission %s' "$permission" \
    > "$WORK/$name/base/manifest/AndroidManifest.xml"
  (cd "$WORK/$name" && jar cf "../$name.aab" base)
  echo "$WORK/$name.aab"
}

offline="$(archive_asking_for offline android.permission.RECORD_AUDIO)"
bash "$CHECK" "$offline" >/dev/null 2>&1 \
  || fail 'an archive that never asks for internet access is accepted'

online="$(archive_asking_for online android.permission.INTERNET)"
if bash "$CHECK" "$online" >/dev/null 2>&1; then
  fail 'an archive asking for internet access is rejected'
fi

printf 'content' > "$WORK/file.txt"
(cd "$WORK" && jar cf unreadable.aab file.txt)
if bash "$CHECK" "$WORK/unreadable.aab" >/dev/null 2>&1; then
  fail 'an archive without a manifest to read is rejected'
fi

echo 'check_no_internet_permission_test: ok'
