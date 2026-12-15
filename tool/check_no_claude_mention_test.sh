#!/usr/bin/env bash
#
# Tests tool/check_no_claude_mention.sh, which reads a pull request description
# on stdin.

set -Eeuo pipefail

readonly CHECK="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check_no_claude_mention.sh"

fail() { echo "FAIL: $1" >&2; exit 1; }

printf '## What changes\n\nDaily dependency updates.\n' | bash "$CHECK" >/dev/null 2>&1 \
  || fail 'a description that mentions no assistant is accepted'

for body in 'Generated with [Claude Code](https://claude.com/claude-code)' 'Co-Authored-By: CLAUDE <noreply@example.com>' 'https://claude.ai/code/session_1'; do
  if printf '%s\n' "$body" | bash "$CHECK" >/dev/null 2>&1; then
    fail "a description that says '$body' is rejected"
  fi
done

echo 'check_no_claude_mention_test: ok'
