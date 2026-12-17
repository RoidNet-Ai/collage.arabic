#!/usr/bin/env bash
# One command that answers "is this repo shippable right now?" and says why not.
#
#   bash tool/qa.sh
#
# It does four things, in order, and stops at the first failure:
#   1. kills orphaned flutter_tester processes left by a killed run
#   2. flutter analyze
#   3. the whole test suite in one process
#   4. the store listing guard
#
# Step 1 is not decoration. This box has 2 GB, and a test run killed by a
# timeout leaves its flutter_tester processes holding hundreds of megabytes.
# The next compile then dies with "The Dart compiler exited unexpectedly",
# which reads like a codegen bug and is not one: it is the orphaned testers.
# That is why the suite is run in one process here rather than in parallel
# workers, and why the orphans are cleared first.
#
# The GitHub Actions workflow (.github/workflows/qa.yml) runs the same steps
# for the day the org's private-repo Actions start working. Until then this
# script is the gate, and it is what a Codemagic lane should call.
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1

FLUTTER="${FLUTTER:-flutter}"

fail() {
  printf '\nQA FAILED: %s\n' "$1" >&2
  exit 1
}

command -v "$FLUTTER" >/dev/null 2>&1 ||
  fail "flutter is not on PATH. Set FLUTTER=/path/to/flutter and run again."

printf '== 1. orphaned test processes\n'
# A tester that a killed run left behind is alive and holds memory. A tester in
# state Z is already dead and only waiting to be reaped: it holds nothing, and
# this container's PID 1 never reaps it, so it must not fail the gate.
live_testers() {
  for pid in $(pgrep -f flutter_tester 2>/dev/null || true); do
    state=$(ps -o stat= -p "$pid" 2>/dev/null | tr -d ' ')
    case "$state" in
      Z* | '') ;;
      *) printf '%s ' "$pid" ;;
    esac
  done
}
zombies=$(pgrep -fc flutter_tester 2>/dev/null || true)
zombies=${zombies:-0}
live=$(live_testers)
live_count=$(printf '%s' "$live" | wc -w)
if [ "$live_count" -gt 0 ]; then
  printf 'killing %s live flutter_tester process(es) from an earlier run: %s\n' "$live_count" "$live"
  # shellcheck disable=SC2086
  kill $live 2>/dev/null || true
  sleep 1
  # shellcheck disable=SC2086
  kill -9 $live 2>/dev/null || true
  sleep 1
  live=$(live_testers)
  live_count=$(printf '%s' "$live" | wc -w)
  [ "$live_count" -eq 0 ] || fail "$live_count live flutter_tester process(es) would not die: $live"
  printf 'cleared\n'
else
  printf 'none alive\n'
fi
if [ "$zombies" -gt 0 ]; then
  printf 'note: %s defunct flutter_tester process(es) still listed; they hold no memory\n' "$zombies"
fi

free -m | awk 'NR==2 {printf "memory available: %s MB\n", $7}'

printf '\n== 2. flutter analyze\n'
"$FLUTTER" analyze || fail "flutter analyze reported issues"

printf '\n== 3. flutter test, whole suite in one process\n'
out=$("$FLUTTER" test 2>&1)
status=$?
printf '%s\n' "$out" | tail -5
[ "$status" -eq 0 ] || fail "flutter test exited $status"
printf '%s\n' "$out" | grep -q 'All tests passed' ||
  fail "the suite finished without reporting 'All tests passed'"
count=$(printf '%s\n' "$out" | grep -o '+[0-9][0-9]*: All tests passed' | tail -1 | tr -dc '0-9')
[ -n "${count:-}" ] || fail "could not read a test count out of the run"
[ "$count" -gt 0 ] || fail "the suite ran zero tests"
printf 'tests passed: %s\n' "$count"

printf '\n== 4. store listing guard\n'
python3 tool/listing_guard.py || fail "tool/listing_guard.py"

printf '\n== store counts the art and the listing print\n'
cat store/counts.json

printf '\nQA PASSED: analyze clean, %s tests, listing guard ok\n' "$count"
