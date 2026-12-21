#!/usr/bin/env bash
#
# Rejects an Android source tree whose backup rules leave the database out.
#
# Android's Auto Backup copies the files the rules include to the user's Google
# account, and restores them when the app is reinstalled. Every list, shop and
# setting lives in one Drift database, under app_flutter/ (where
# getApplicationDocumentsDirectory points on Android), so a rule that forgets
# that folder silently restores an empty app.
#
# Usage:  bash tool/check_backup_rules.sh <android/app/src/main>

set -Eeuo pipefail

readonly SOURCE="$1"
readonly MANIFEST="$SOURCE/AndroidManifest.xml"

# The rules file a manifest attribute names, e.g. @xml/data_extraction_rules.
rules_named_by() {
  local attribute="$1" name
  name="$(grep -o "android:$attribute=\"@xml/[a-z_]*\"" "$MANIFEST" \
    | sed 's/.*@xml\/\([a-z_]*\)"/\1/')" || true
  if [[ -z "$name" ]]; then
    echo "$MANIFEST names no android:$attribute." >&2
    exit 1
  fi
  echo "$SOURCE/res/xml/$name.xml"
}

# Succeeds when the given part of a rules file includes the database folder and
# excludes nothing in it: an exclude wins over an include.
holds_database() {
  local rules="$1" part="$2" body
  body="$(sed -n "/<$part/,/<\/$part>/p" "$rules")"
  grep '<include' <<<"$body" | grep 'domain="root"' | grep 'path="app_flutter/"' >/dev/null \
    || return 1
  ! grep '<exclude' <<<"$body" | grep 'domain="root"' | grep 'path="app_flutter' >/dev/null
}

if ! grep -q 'android:allowBackup="true"' "$MANIFEST"; then
  echo "$MANIFEST turns the backup off (android:allowBackup is not \"true\")." >&2
  exit 1
fi

cloud="$(rules_named_by dataExtractionRules)"
if ! holds_database "$cloud" cloud-backup; then
  echo "$cloud leaves the database (app_flutter/) out of the cloud backup." >&2
  exit 1
fi
if ! grep -q '<cloud-backup[^>]*disableIfNoEncryptionCapabilities="true"' "$cloud"; then
  echo "$cloud lets the cloud backup leave the device without end-to-end encryption." >&2
  exit 1
fi

legacy="$(rules_named_by fullBackupContent)"
if ! holds_database "$legacy" full-backup-content; then
  echo "$legacy leaves the database (app_flutter/) out of the Android 11 and older backup." >&2
  exit 1
fi
# Android 9 to 11 skip an include so flagged when the device cannot encrypt the
# backup end to end (no screen lock), as disableIfNoEncryptionCapabilities does
# from Android 12.
if grep '<include' "$legacy" | grep -v 'requireFlags="clientSideEncryption"' >/dev/null; then
  echo "$legacy lets the Android 9 to 11 backup leave the device without end-to-end encryption." >&2
  exit 1
fi

echo "$SOURCE backs the database up."
