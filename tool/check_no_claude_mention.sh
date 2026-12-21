#!/usr/bin/env bash
#
# Fails when the pull request description read on stdin mentions Claude: no
# attribution line, no session link, no "generated with" footer.
#
# Given the two ends of a range, it reads the messages of the commits in
# <base>..<head> instead, so an attribution trailer cannot reach main through
# a commit that a merge keeps.
#
# Usage:  bash tool/check_no_claude_mention.sh < description
#         bash tool/check_no_claude_mention.sh <base> <head>

set -Eeuo pipefail

if [[ $# -eq 2 ]]; then
  offenders=''
  for commit in $(git rev-list --reverse "$1..$2"); do
    if mentions=$(git log -1 --format=%B "$commit" | grep -in 'claude'); then
      offenders+="$(git log -1 --format='%h %s' "$commit")"$'\n'
      offenders+="$(sed 's/^/    /' <<< "$mentions")"$'\n'
    fi
  done
  if [[ -n "$offenders" ]]; then
    echo 'These commit messages mention Claude. Reword them:' >&2
    printf '%s' "$offenders" >&2
    exit 1
  fi
  exit 0
fi

if mentions=$(grep -in 'claude'); then
  echo 'The pull request description mentions Claude. Remove these lines:' >&2
  printf '%s\n' "$mentions" >&2
  exit 1
fi
