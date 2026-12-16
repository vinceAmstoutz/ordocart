#!/usr/bin/env bash
#
# Tests tool/check_ios_app_bundle.sh, which reads a built iOS app bundle.

set -Eeuo pipefail

readonly CHECK="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check_ios_app_bundle.sh"
readonly WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

fail() { echo "FAIL: $1" >&2; exit 1; }

# Writes a property list from a Python literal, as the build would.
plist() {
  python3 -I -c 'import plistlib, sys; plistlib.dump(eval(sys.argv[2]), open(sys.argv[1], "wb"), fmt=plistlib.FMT_BINARY)' "$1" "$2"
}

# A bundle the stores accept: export compliance declared, privacy manifest
# present.
complete_bundle() {
  local app="$WORK/$1.app"
  mkdir -p "$app"
  plist "$app/Info.plist" "{'CFBundleIdentifier': 'tech.vinceamstoutz.ordocart', 'ITSAppUsesNonExemptEncryption': False}"
  plist "$app/PrivacyInfo.xcprivacy" "{'NSPrivacyTracking': False}"
  echo "$app"
}

bash "$CHECK" "$(complete_bundle complete)" >/dev/null 2>&1 \
  || fail 'a bundle with export compliance and a privacy manifest is accepted'

no_compliance="$(complete_bundle no_compliance)"
plist "$no_compliance/Info.plist" "{'CFBundleIdentifier': 'tech.vinceamstoutz.ordocart'}"
if bash "$CHECK" "$no_compliance" >/dev/null 2>&1; then
  fail 'a bundle that does not declare its use of encryption is rejected'
fi

no_manifest="$(complete_bundle no_manifest)"
rm "$no_manifest/PrivacyInfo.xcprivacy"
if bash "$CHECK" "$no_manifest" >/dev/null 2>&1; then
  fail 'a bundle without a privacy manifest is rejected'
fi

echo 'check_ios_app_bundle_test: ok'
