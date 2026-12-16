#!/usr/bin/env bash
#
# Rejects an Android App Bundle (AAB) that is unsigned or signed with the
# debug key.
#
# Flutter's template signs release builds with the debug key so that
# `flutter run --release` works out of the box. Google Play refuses such an
# upload, and the debug key is shared by every developer machine, so a build
# signed with it must never leave CI as a release.
#
# Usage:  bash tool/check_release_signature.sh <archive>

set -Eeuo pipefail

readonly ARCHIVE="$1"
readonly DEBUG_CERTIFICATE='CN=Android Debug'

certificate="$(keytool -printcert -jarfile "$ARCHIVE" 2>/dev/null)"

if ! grep -q '^Owner:' <<< "$certificate"; then
  echo "$ARCHIVE is not signed. Sign it with the upload key." >&2
  exit 1
fi

if grep -q "$DEBUG_CERTIFICATE" <<< "$certificate"; then
  echo "$ARCHIVE is signed with the Android debug key. Sign it with the upload key." >&2
  exit 1
fi

echo "$ARCHIVE is signed with a release key, $(grep -m1 '^Owner:' <<< "$certificate")."
