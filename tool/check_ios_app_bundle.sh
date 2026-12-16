#!/usr/bin/env bash
#
# Checks a built iOS app bundle before it goes to App Store Connect.
#
# - ITSAppUsesNonExemptEncryption must be declared, or App Store Connect asks
#   the export compliance question on every upload.
# - The app's own privacy manifest must be bundled: App Store Connect rejects
#   uploads whose required-reason API use is not declared.
#
# Usage:  bash tool/check_ios_app_bundle.sh <path/to/Runner.app>

set -Eeuo pipefail

readonly APP="$1"

# Prints a top-level key of a property list (binary or XML), empty if absent.
plist_value() {
  python3 -I -c 'import plistlib, sys; print(plistlib.load(open(sys.argv[1], "rb")).get(sys.argv[2], ""))' "$1" "$2"
}

if [[ -z "$(plist_value "$APP/Info.plist" ITSAppUsesNonExemptEncryption)" ]]; then
  echo "$APP/Info.plist does not declare ITSAppUsesNonExemptEncryption." >&2
  exit 1
fi

if [[ ! -f "$APP/PrivacyInfo.xcprivacy" ]]; then
  echo "$APP has no PrivacyInfo.xcprivacy. Add it to the Runner target's resources." >&2
  exit 1
fi

echo "$APP is ready for App Store Connect."
