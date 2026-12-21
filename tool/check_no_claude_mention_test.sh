#!/usr/bin/env bash
#
# Tests tool/check_no_claude_mention.sh, which reads a pull request description
# on stdin, or the commit messages of a range when given its two ends.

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

repo="$(mktemp -d)"
trap 'rm -rf "$repo"' EXIT
commit() {
  git -C "$repo" -c user.name=test -c user.email=test@example.com \
    -c commit.gpgsign=false commit -q --allow-empty -m "$1"
}
git -C "$repo" init -q
commit 'chore(repo): start'
base="$(git -C "$repo" rev-parse HEAD)"
commit 'fix(domain): keep the count'

(cd "$repo" && bash "$CHECK" "$base" HEAD < /dev/null >/dev/null 2>&1) \
  || fail 'commits that mention no assistant are accepted'

commit $'feat(domain): add a list\n\nCo-Authored-By: Claude <noreply@example.com>'
commit 'fix(domain): keep the order'
if (cd "$repo" && bash "$CHECK" "$base" HEAD < /dev/null >/dev/null 2>&1); then
  fail 'a commit whose message mentions Claude is rejected'
fi

grep -q 'feat(domain): add a list' \
  <<< "$(cd "$repo" && bash "$CHECK" "$base" HEAD < /dev/null 2>&1 >/dev/null)" \
  || fail 'a rejected commit is named'

(cd "$repo" && bash "$CHECK" HEAD~1 HEAD < /dev/null >/dev/null 2>&1) \
  || fail 'only the commits of the range are read'

echo 'check_no_claude_mention_test: ok'
