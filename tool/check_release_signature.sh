#!/usr/bin/env bash
#
# Rejects an Android App Bundle (AAB) that is not signed with the upload key.
#
# Flutter's template signs release builds with the debug key so that
# `flutter run --release` works out of the box. Google Play refuses such an
# upload, and the debug key is shared by every developer machine, so a build
# signed with it must never leave CI as a release. Refusing the debug key is
# not enough either: Play registers whatever key signs the first upload, so
# only the certificate whose SHA-256 is pinned is accepted.
#
# Usage:  bash tool/check_release_signature.sh <archive> [<sha-256>]
#
# The fingerprint comes from the second argument or UPLOAD_CERT_SHA256, with or
# without colons, in any case, as keytool or the Play Console prints it.

set -Eeuo pipefail

readonly ARCHIVE="$1"
readonly DEBUG_CERTIFICATE='CN=Android Debug'

# Upper case, without the colons keytool puts between the bytes.
normalise() { tr -d ':[:space:]' <<< "$1" | tr '[:lower:]' '[:upper:]'; }

PINNED="$(normalise "${2:-${UPLOAD_CERT_SHA256:-}}")"
readonly PINNED

if [[ ! "$PINNED" =~ ^[0-9A-F]{64}$ ]]; then
  echo 'No upload certificate is pinned. Pass its SHA-256 fingerprint as the second argument or in UPLOAD_CERT_SHA256.' >&2
  exit 1
fi

certificate="$(keytool -printcert -jarfile "$ARCHIVE" 2>/dev/null)"

if ! grep -q '^Owner:' <<< "$certificate"; then
  echo "$ARCHIVE is not signed. Sign it with the upload key." >&2
  exit 1
fi

if grep -q "$DEBUG_CERTIFICATE" <<< "$certificate"; then
  echo "$ARCHIVE is signed with the Android debug key. Sign it with the upload key." >&2
  exit 1
fi

# The first certificate of each signer is the one that signed; any further one
# would be its issuer.
signers="$(awk '/^Certificate #1:/ { first = 1 }
  first && /SHA256:/ { print $2; first = 0 }' <<< "$certificate")"

while IFS= read -r signer; do
  if [[ "$(normalise "$signer")" != "$PINNED" ]]; then
    echo "$ARCHIVE is signed with a certificate whose SHA-256 is $signer, not the pinned upload certificate. Sign it with the upload key." >&2
    exit 1
  fi
done <<< "$signers"

echo "$ARCHIVE is signed with the upload key, $(grep -m1 '^Owner:' <<< "$certificate")."
