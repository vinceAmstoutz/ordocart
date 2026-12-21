#!/usr/bin/env bash
#
# Tests tool/verify_tdd_history.sh against a throwaway history, with stand-ins
# for dart and flutter that resolve and test as told: a cycle whose test fails
# without its code passes the replay, one whose test passes fails it, and a
# replay that cannot resolve dependencies or find the toolchain fails too
# rather than counting as red.

set -Eeuo pipefail

readonly SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/verify_tdd_history.sh"
readonly WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

fail() { echo "FAIL: $1" >&2; exit 1; }

readonly REPO="$WORK/repo" TOOLCHAIN="$WORK/toolchain" DART_ONLY="$WORK/dart-only"
mkdir -p "$REPO/tool" "$TOOLCHAIN" "$DART_ONLY"

# dart exits with FAKE_PUB for `pub get` and FAKE_TEST for `test`.
cat > "$TOOLCHAIN/dart" <<'SH'
#!/usr/bin/env bash
case "$1" in
  pub) exit "${FAKE_PUB:-0}" ;;
  test) exit "${FAKE_TEST:-0}" ;;
esac
SH
printf '#!/usr/bin/env bash\n' > "$TOOLCHAIN/flutter"
chmod +x "$TOOLCHAIN/dart" "$TOOLCHAIN/flutter"
cp "$TOOLCHAIN/dart" "$DART_ONLY/dart"

commit() {
  git -C "$REPO" add -A
  git -C "$REPO" -c user.name=test -c user.email=test@example.com \
    -c commit.gpgsign=false commit -q -m "$1"
}

git -C "$REPO" init -q
cp "$SCRIPT" "$REPO/tool/"
printf 'name: workspace\n' > "$REPO/pubspec.yaml"
commit 'chore(repo): start'
readonly BASE="$(git -C "$REPO" rev-parse HEAD)"

mkdir -p "$REPO/packages/domain/lib" "$REPO/packages/domain/test"
printf 'name: domain\n' > "$REPO/packages/domain/pubspec.yaml"
printf 'int count() => 1;\n' > "$REPO/packages/domain/lib/count.dart"
printf 'void main() {}\n' > "$REPO/packages/domain/test/count_test.dart"
commit 'feat(domain): count the items'

# Replays the history with the given toolchain directory first on PATH.
replay() {
  PATH="$1:/usr/bin:/bin" bash "$REPO/tool/verify_tdd_history.sh" "$BASE"
}

status=0
FAKE_TEST=1 replay "$TOOLCHAIN" >/dev/null 2>&1 || status=$?
[[ "$status" -eq 0 ]] || fail "a cycle red without its code passes (exit $status)"

status=0
FAKE_TEST=0 replay "$TOOLCHAIN" >/dev/null 2>&1 || status=$?
[[ "$status" -eq 1 ]] || fail "a cycle green without its code fails (exit $status)"

status=0
output="$(FAKE_PUB=1 FAKE_TEST=1 replay "$TOOLCHAIN" 2>&1)" || status=$?
[[ "$status" -eq 2 ]] || fail "a replay that cannot resolve dependencies fails (exit $status)"
grep -q 'resolve' <<< "$output" || fail 'a resolution failure is named'

status=0
output="$(FAKE_TEST=1 replay "$DART_ONLY" 2>&1)" || status=$?
[[ "$status" -eq 2 ]] || fail "a replay without flutter fails (exit $status)"
grep -q 'flutter' <<< "$output" || fail 'a missing toolchain is named'

echo 'verify_tdd_history_test: ok'
