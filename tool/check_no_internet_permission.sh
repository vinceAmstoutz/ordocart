#!/usr/bin/env bash
#
# Rejects an Android App Bundle (AAB) that asks for internet access.
#
# The privacy policy promises that the app never asks for it, and a plugin can
# merge the permission into the manifest without anyone noticing, so the
# promise is checked on the bundle that ships rather than on the source.
#
# Usage:  bash tool/check_no_internet_permission.sh <archive>

set -Eeuo pipefail

readonly ARCHIVE="$1"
readonly MANIFEST='base/manifest/AndroidManifest.xml'
readonly INTERNET='android.permission.INTERNET'

manifest="$(unzip -p "$ARCHIVE" "$MANIFEST" | tr -d '\0')"

if grep -q "$INTERNET" <<< "$manifest"; then
  echo "$ARCHIVE asks for internet access ($INTERNET), which the privacy policy rules out." >&2
  exit 1
fi

echo "$ARCHIVE never asks for internet access."
