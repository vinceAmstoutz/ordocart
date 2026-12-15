#!/usr/bin/env bash
#
# Rejects the Flutter placeholder application identifier.
#
# `com.example.*` is what `flutter create` writes when no organisation is given.
# It is harmless during development and fatal at submission: neither store will
# accept it, and on Android the identifier is immutable once published.
#
# This runs on release tags only. The decision itself is tracked as a blocking
# issue; this is the backstop that makes forgetting it impossible rather than
# merely unlikely.

set -Eeuo pipefail

readonly ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

readonly PLACEHOLDER="com.example"

matches="$(grep -rIl --exclude-dir=.git --exclude-dir=build "$PLACEHOLDER" \
  apps/ 2>/dev/null || true)"

if [[ -n "$matches" ]]; then
  echo "Placeholder application identifier '${PLACEHOLDER}' still present in:"
  echo
  while IFS= read -r file; do
    echo "  $file"
    grep -n "$PLACEHOLDER" "$file" | sed 's/^/      /'
  done <<< "$matches"
  echo
  echo "Choose the final identifier before releasing. On Android it cannot be"
  echo "changed after the first store submission without publishing a new app."
  exit 1
fi

echo "No placeholder application identifier found."
