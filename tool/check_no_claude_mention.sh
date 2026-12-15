#!/usr/bin/env bash
#
# Fails when the pull request description read on stdin mentions Claude: no
# attribution line, no session link, no "generated with" footer.

set -Eeuo pipefail

if mentions=$(grep -in 'claude'); then
  echo 'The pull request description mentions Claude. Remove these lines:' >&2
  printf '%s\n' "$mentions" >&2
  exit 1
fi
