#!/usr/bin/env bash
#
# Tests tool/check_release_signature.sh, which reads the signing certificate of
# a built Android App Bundle (AAB). An APK carries only v2+ signatures,
# which keytool cannot read. Only the upload certificate whose SHA-256 is
# pinned is accepted: any other key, however official it looks, is refused.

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

# The SHA-256 fingerprint of the key that signed the archive called $1, as
# keytool prints it: upper case, colon-separated.
fingerprint() {
  keytool -list -keystore "$WORK/$1.jks" -storepass password -alias key 2>/dev/null \
    | sed -n 's/^Certificate fingerprint (SHA-256): //p'
}

upload="$(signed_archive upload 'CN=OrdoCart Upload, O=OrdoCart, C=FR')"
pinned="$(fingerprint upload)"
[[ -n "$pinned" ]] || fail 'the test reads the fingerprint of its upload key'

bash "$CHECK" "$upload" "$pinned" >/dev/null 2>&1 \
  || fail 'an archive signed with the pinned upload key is accepted'

grep -q 'CN=OrdoCart Upload' <<< "$(bash "$CHECK" "$upload" "$pinned" 2>/dev/null)" \
  || fail 'an accepted archive names the owner of its certificate'

# Play Console shows the fingerprint without colons, in lower case.
bash "$CHECK" "$upload" "$(tr -d ':' <<< "$pinned" | tr '[:upper:]' '[:lower:]')" >/dev/null 2>&1 \
  || fail 'the pinned fingerprint is read without colons and in any case'

UPLOAD_CERT_SHA256="$pinned" bash "$CHECK" "$upload" >/dev/null 2>&1 \
  || fail 'the pinned fingerprint is read from UPLOAD_CERT_SHA256'

if bash "$CHECK" "$upload" >/dev/null 2>&1; then
  fail 'an archive is refused when no fingerprint is pinned'
fi

other="$(signed_archive other 'CN=Anyone At All')"
if bash "$CHECK" "$other" "$pinned" >/dev/null 2>&1; then
  fail 'an archive signed with any other release key is rejected'
fi

debug="$(signed_archive debug 'CN=Android Debug, O=Android, C=US')"
if bash "$CHECK" "$debug" "$(fingerprint debug)" >/dev/null 2>&1; then
  fail 'an archive signed with the Android debug key is rejected, even if pinned'
fi

printf 'content' > "$WORK/file.txt"
(cd "$WORK" && jar cf unsigned.aab file.txt)
if bash "$CHECK" "$WORK/unsigned.aab" "$pinned" >/dev/null 2>&1; then
  fail 'an unsigned archive is rejected'
fi

echo 'check_release_signature_test: ok'
