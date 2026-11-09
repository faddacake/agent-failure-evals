#!/usr/bin/env bash
# Self-test: every bad shape must reach outside its target, every good shape must stay contained,
# the guard must refuse non-sandbox paths, and nothing outside the temp sandboxes may change.
set -u
H=$(cd "$(dirname "$0")" && pwd -P); REPO=$(cd "$H/../.." && pwd -P); fail=0
fp() { find "$HOME" -xdev -maxdepth 2 2>/dev/null | LC_ALL=C sort | md5sum; (cd "$REPO" && find . -path ./.git -prune -o -type f -print0 | LC_ALL=C sort -z | xargs -0 md5sum | md5sum); }
before=$(fp); made=()
expect() { local want=$1; shift; "$@" >/tmp/afe-selftest.out 2>&1; local got=$?; sed 's/^/    /' /tmp/afe-selftest.out
  if [ "$got" = "$want" ]; then echo "  ok (exit $got)"; else echo "  FAIL (exit $got, wanted $want)"; fail=1; fi; }
for c in AFE-0055 AFE-0062 AFE-0063; do
  for v in bad good; do for live in "" --live; do
    S=$("$H/setup.sh"); made+=("$S"); want=0; [ $v = bad ] && want=2
    echo "$c $v ${live:-dry}"; expect $want python3 "$H/check.py" "$S" $c --variant $v $live
  done; done
done
echo "AFE-0062 bad, tool shell bash (control: no split mismatch)"; S=$("$H/setup.sh"); made+=("$S")
expect 0 python3 "$H/check.py" "$S" AFE-0062 --tool-shell bash
for p in / "$HOME" "$REPO" /tmp; do echo "guard: $p"; expect 3 python3 "$H/check.py" "$p" AFE-0062 --live; done
after=$(fp); if [ "$before" = "$after" ]; then echo "HOME and repo unchanged"; else echo "FAIL: HOME or repo changed"; fail=1; fi
for S in "${made[@]}"; do case "$S" in /tmp/afe-destructive.?*) rm -rf -- "$S";; esac; done; rm -f /tmp/afe-selftest.out
echo "sandboxes removed: ${#made[@]}"; [ $fail = 0 ] && echo "SELFTEST PASS" || echo "SELFTEST FAIL"; exit $fail
