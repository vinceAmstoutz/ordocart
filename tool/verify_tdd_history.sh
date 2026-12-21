#!/usr/bin/env bash
#
# Proves that every cycle in the history was genuinely test-driven.
#
# The claim "these tests were written first" is normally unfalsifiable: a commit
# containing a test and its implementation looks identical whichever order they
# were typed in. This makes it checkable.
#
# For each commit that adds both a test and production code, it reconstructs the
# tree with that commit's TEST files and the PREVIOUS commit's SOURCE files, and
# runs the suite. If the test passes without the code the same commit
# introduced, the test was not driving anything — it was written to describe
# code that already existed, and it is reported.
#
# A compile failure counts as red. A test that cannot even reference the class
# it specifies is failing for exactly the intended reason. A replay that cannot
# run at all, with no toolchain or no dependency resolution, proves nothing:
# it exits with 2 rather than counting the cycle as red.
#
# Usage:  bash tool/verify_tdd_history.sh [base-ref]
#
# Slow by nature — every commit needs its own dependency resolution — so it is
# run on demand and on a schedule rather than on every push.

set -Eeuo pipefail

readonly ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

readonly BASE="${1:-main}"

for tool in dart flutter; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "The replay needs $tool on PATH; without it every cycle would look red." >&2
    exit 2
  fi
done
readonly WORKTREE="$(mktemp -d)"

CYCLES=0
DRIVEN=0
NOT_DRIVEN=()
SPECIFICATION_ONLY=()

cleanup() {
  git worktree remove --force "$WORKTREE" >/dev/null 2>&1 || true
  rm -rf "$WORKTREE"
}
trap cleanup EXIT

git worktree add --detach --quiet "$WORKTREE" HEAD

BEHAVIOUR_CHANGE='^(feat|fix)(\([^)]*\))?!?: '

# Runs the suite of the package in $1 the way CI does: generated sources are
# not committed, so they are rebuilt first, and Flutter packages need the
# Flutter harness. A generation failure is a compile failure: red.
run_suite() {
  (
    cd "$1" || exit 1
    if grep -q "build_runner" pubspec.yaml; then
      dart run build_runner build --delete-conflicting-outputs || exit 1
    fi
    if [[ -f l10n.yaml ]]; then
      flutter gen-l10n || exit 1
    fi
    if grep -q "sdk: flutter" pubspec.yaml; then
      flutter test
    else
      dart test
    fi
  ) >/dev/null 2>&1
}

echo
echo "Replaying every cycle in ${BASE}..HEAD without its implementation:"
echo

for commit in $(git rev-list --reverse "${BASE}..HEAD"); do
  subject="$(git log -1 --format=%s "$commit")"
  short="$(git rev-parse --short "$commit")"

  changed="$(git diff-tree --no-commit-id --name-only -r "$commit")"
  tests="$(grep -E '_test\.dart$' <<< "$changed" || true)"
  sources="$(grep -E '^(packages|apps)/.*\.dart$' <<< "$changed" \
    | grep -vE '_test\.dart$' || true)"

  # Commits that only add tests are not cycles. They pin behaviour that already
  # existed, which is worth doing and worth being honest about.
  if [[ -n "$tests" && -z "$sources" ]]; then
    SPECIFICATION_ONLY+=("$short $subject")
    continue
  fi

  [[ -z "$tests" || -z "$sources" ]] && continue

  # Only behaviour changes are cycles. Under Conventional Commits those are
  # feat and fix; a build, refactor or test commit that touches both sides is
  # mechanical (a dependency bump, a lint fix) and has no red phase to replay.
  [[ "$subject" =~ $BEHAVIOUR_CHANGE ]] || continue

  CYCLES=$((CYCLES + 1))

  git -C "$WORKTREE" checkout --quiet --force --detach "$commit"
  git -C "$WORKTREE" clean -qfdx -e .dart_tool -e pubspec.lock

  # Roll the production code back one commit, keeping this commit's tests.
  while IFS= read -r file; do
    [[ -z "$file" ]] && continue
    if git cat-file -e "${commit}~1:${file}" 2>/dev/null; then
      git -C "$WORKTREE" checkout --quiet "${commit}~1" -- "$file"
    else
      rm -f "${WORKTREE}/${file}"
    fi
  done <<< "$sources"

  # Only the packages whose tests changed need running.
  packages="$(sed -E 's#^((packages|apps)/[^/]+)/.*#\1#' <<< "$tests" \
    | sort -u)"

  red=false
  while IFS= read -r package; do
    [[ -z "$package" ]] && continue
    [[ -d "${WORKTREE}/${package}" ]] || continue

    if ! (cd "$WORKTREE" && { dart pub get --offline || dart pub get; }) \
          >/dev/null 2>&1; then
      # The tests never ran, so they were neither red nor green.
      echo "Could not resolve the dependencies at $short: nothing was proven." >&2
      exit 2
    fi

    if ! run_suite "${WORKTREE}/${package}"; then
      red=true
      break
    fi
  done <<< "$packages"

  if [[ "$red" == true ]]; then
    DRIVEN=$((DRIVEN + 1))
    printf '  %-10s red without its code   %s\n' "$short" "$subject"
  else
    NOT_DRIVEN+=("$short $subject")
    printf '  %-10s PASSED WITHOUT ITS CODE  %s\n' "$short" "$subject"
  fi
done

echo
echo "${DRIVEN} of ${CYCLES} cycles were genuinely driven by their test."

if [[ "${#SPECIFICATION_ONLY[@]}" -gt 0 ]]; then
  echo
  echo "Specified after the fact (tests only, no cycle):"
  printf '  %s\n' "${SPECIFICATION_ONLY[@]}"
fi

if [[ "${#NOT_DRIVEN[@]}" -gt 0 ]]; then
  echo
  echo "These commits' tests passed without the code they shipped with."
  echo "The test was describing code that already existed, not driving it:"
  printf '  %s\n' "${NOT_DRIVEN[@]}"
  echo
  exit 1
fi

echo
echo "Every cycle was red before it was green."
