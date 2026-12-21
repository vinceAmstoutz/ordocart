#!/usr/bin/env bash
#
# Tests tool/check_backup_rules.sh, which reads the backup rules an Android
# source tree (src/main) declares in its manifest.

set -Eeuo pipefail

readonly CHECK="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check_backup_rules.sh"
readonly WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

fail() { echo "FAIL: $1" >&2; exit 1; }

readonly DATABASE='<include domain="root" path="app_flutter/" />'
# The same, for Android 9 to 11: only when the device encrypts it end to end.
readonly ENCRYPTED='<include domain="root" path="app_flutter/" requireFlags="clientSideEncryption" />'

# Builds a source tree whose Android 12+ cloud backup holds the given rule, and
# whose Android 11 and older backup holds the second one (the database, only
# when encrypted end to end, by default).
# The cloud backup is skipped on a device that cannot encrypt it end to end,
# unless the fourth argument says otherwise. The fifth one is the manifest's
# android:allowBackup.
app_backing_up() {
  local name="$1" rule="$2" legacy="${3:-$ENCRYPTED}"
  local cloud="${4-disableIfNoEncryptionCapabilities=\"true\"}"
  local allowed="${5:-true}"
  mkdir -p "$WORK/$name/res/xml"
  cat > "$WORK/$name/AndroidManifest.xml" <<XML
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application
        android:allowBackup="$allowed"
        android:dataExtractionRules="@xml/data_extraction_rules"
        android:fullBackupContent="@xml/backup_rules">
    </application>
</manifest>
XML
  cat > "$WORK/$name/res/xml/data_extraction_rules.xml" <<XML
<data-extraction-rules>
    <cloud-backup $cloud>
        $rule
    </cloud-backup>
</data-extraction-rules>
XML
  cat > "$WORK/$name/res/xml/backup_rules.xml" <<XML
<full-backup-content>
    $legacy
</full-backup-content>
XML
  echo "$WORK/$name"
}

backed_up="$(app_backing_up backed_up "$DATABASE")"
bash "$CHECK" "$backed_up" >/dev/null 2>&1 \
  || fail 'an app whose cloud backup holds the database is accepted'

forgotten="$(app_backing_up forgotten '<include domain="file" path="." />')"
if bash "$CHECK" "$forgotten" >/dev/null 2>&1; then
  fail 'an app whose cloud backup leaves the database out is rejected'
fi

legacy="$(app_backing_up legacy "$DATABASE" '<include domain="file" path="." />')"
if bash "$CHECK" "$legacy" >/dev/null 2>&1; then
  fail 'an app whose Android 11 backup leaves the database out is rejected'
fi

plain="$(app_backing_up plain "$DATABASE" "$ENCRYPTED" '')"
if bash "$CHECK" "$plain" >/dev/null 2>&1; then
  fail 'an app whose cloud backup may go unencrypted is rejected'
fi

off="$(app_backing_up off "$DATABASE" "$ENCRYPTED" 'disableIfNoEncryptionCapabilities="true"' false)"
if bash "$CHECK" "$off" >/dev/null 2>&1; then
  fail 'an app that turns the backup off is rejected'
fi

excluded="$(app_backing_up excluded "$DATABASE
        <exclude domain=\"root\" path=\"app_flutter/ordocart.sqlite\" />")"
if bash "$CHECK" "$excluded" >/dev/null 2>&1; then
  fail 'an app whose cloud backup excludes the database file is rejected'
fi

legacy_excluded="$(app_backing_up legacy_excluded "$DATABASE" "$ENCRYPTED
    <exclude domain=\"root\" path=\"app_flutter/\" />")"
if bash "$CHECK" "$legacy_excluded" >/dev/null 2>&1; then
  fail 'an app whose Android 11 backup excludes the database is rejected'
fi

legacy_plain="$(app_backing_up legacy_plain "$DATABASE" "$DATABASE")"
if bash "$CHECK" "$legacy_plain" >/dev/null 2>&1; then
  fail 'an app whose Android 9 to 11 backup may go unencrypted is rejected'
fi

echo 'check_backup_rules_test: ok'
