#!/usr/bin/env bash
#
# Tests tool/check_release_signature.sh, which reads the signing certificate of
# a built Android App Bundle (AAB). An APK carries only v2+ signatures,
# which keytool cannot read.

set -Eeuo pipefail

readonly CHECK="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check_release_signature.sh"
readonly WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

fail() { echo "FAIL: $1" >&2; exit 1; }

# Signs a one-file archive with a throwaway key whose certificate has the given
# distinguished name.
signed_archive() {
  local name="$1" dname="$2"
  keytool -genkeypair -keystore "$WORK/$name.jks" -storepass password \
    -alias key -keyalg RSA -keysize 2048 -validity 1 -dname "$dname" >/dev/null 2>&1
  printf 'content' > "$WORK/file.txt"
  (cd "$WORK" && jar cf "$name.aab" file.txt)
  jarsigner -keystore "$WORK/$name.jks" -storepass password \
    "$WORK/$name.aab" key >/dev/null 2>&1
  echo "$WORK/$name.aab"
}

upload="$(signed_archive upload 'CN=OrdoCart Upload, O=OrdoCart, C=FR')"
bash "$CHECK" "$upload" >/dev/null 2>&1 \
  || fail 'an archive signed with an upload key is accepted'

bash "$CHECK" "$upload" 2>/dev/null | grep -q 'CN=OrdoCart Upload' \
  || fail 'an accepted archive names the owner of its certificate'

debug="$(signed_archive debug 'CN=Android Debug, O=Android, C=US')"
if bash "$CHECK" "$debug" >/dev/null 2>&1; then
  fail 'an archive signed with the Android debug key is rejected'
fi

printf 'content' > "$WORK/file.txt"
(cd "$WORK" && jar cf unsigned.aab file.txt)
if bash "$CHECK" "$WORK/unsigned.aab" >/dev/null 2>&1; then
  fail 'an unsigned archive is rejected'
fi

echo 'check_release_signature_test: ok'
