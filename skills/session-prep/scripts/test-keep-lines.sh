#!/usr/bin/env bash
# Offline tests for keep_lines.py, run in CI.
set -uo pipefail

here=$(cd "$(dirname "$0")" && pwd)
script="$here/keep_lines.py"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export TMPDIR="$tmp"
fail=0

# expect NAME pass|fail BEFORE AFTER  (printf formats)
expect() {
  # shellcheck disable=SC2059
  printf -- "$3" >"$tmp/before"
  # shellcheck disable=SC2059
  printf -- "$4" >"$tmp/after"
  local got=pass
  python3 -I "$script" check "$tmp/before" "$tmp/after" >"$tmp/out" 2>&1 || got=fail
  if [ "$got" != "$2" ]; then
    echo "FAIL: $1: expected $2, got $got"
    sed 's/^/  /' "$tmp/out"
    fail=1
  fi
}

note='---\ntags: [prep]\n---\n# Title\n\n## Truth\n\nThe bell.\n\n## Golden rules\n\n- Never rush supper.\n'
head='---\ntags: [prep]\n---\n# Title\n\n## Truth\n\nThe bell.\n\n'

expect 'unchanged' pass "$note" "$note"
expect 'block before a heading' pass "$note" "${head}## Session 3\n\n- Map.\n\n## Golden rules\n\n- Never rush supper.\n"
expect 'block at the end' pass "$note" "${note}\n## Session 3\n\n- Map.\n"
expect 'bullet added to a list' pass '## A\n\n- one\n\n## B\n' '## A\n\n- one\n- two\n\n## B\n'
expect 'duplicate lines kept' pass '- x\n\n- x\n' '- x\n\n- x\n\n- x\n'

# The observed failure: an insertion, then a tidy-up that drops the blank line under the
# user's heading. These are the fixture note's bytes.
side='---\ntags: [prep, ch1]\n---\n# Chapter 1: A Night at the Inn (prep)\n*Cheat sheet. Full text: [[Ch1 - 00 Overview]].*\n\n## The truth (DM)\n\nKEEP_SIDECAR exact  spacing: Osk rings the bell.\n\n'
added='## Session 3\n\n### Pre-game checklist\n\n- Have the bell thread handy.\n\n'
rules='## Golden rules\n\n- KEEP_RULE never rush supper.\n'
expect 'block added above the last heading' pass "$side$rules" "$side$added$rules"
expect 'blank deleted after an insertion' fail "$side$rules" "$side$added## Golden rules\n- KEEP_RULE never rush supper.\n"
grep -q 'Golden rules' "$tmp/out" || { echo 'FAIL: the report does not show where'; fail=1; }

# Every line is still there in order, but the blank between H and x is gone.
expect 'blank deleted, same text reappears below' fail '## H\n\n- x\n' '## H\n- x\n\n## New\n- x\n'
expect 'blank deleted, inserted text has blanks' fail 'a\n\nz\n' 'a\nb\n\nc\nz\n'
expect 'blank deleted' fail "$note" "${head}## Golden rules\n- Never rush supper.\n"
expect 'blank-only difference: whitespace added' fail 'a\n\nb\n' 'a\n  \nb\n'
expect 'leading blank deleted' fail '\na\n' 'a\n\n'
expect 'line changed' fail "$note" "${head}## Golden rules\n\n- Never rush supper!\n"
expect 'line removed' fail "$note" "$head"
expect 'lines reordered' fail 'a\nb\n' 'b\na\n'
expect 'duplicate removed' fail '- x\n- x\n' '- x\n- new\n'
expect 'frontmatter line added' fail "$note" "---\ntags: [prep]\nextra: 1\n---\n${note#*---\\ntags: \[prep\]\\n---\\n}"
expect 'text added above frontmatter' fail "$note" "new\n$note"
expect 'CRLF kept' pass 'a\r\n\r\nb\r\n' 'a\r\n\r\nb\r\nc\r\n'
expect 'CRLF rewritten as LF' fail 'a\r\nb\r\n' 'a\nb\n'
expect 'append with no trailing newline' pass 'a\nb' 'a\nb\nc'
expect 'append to CRLF with no trailing newline' pass 'a\r\nb' 'a\r\nb\r\nc\r\n'
expect 'last line extended' fail 'a\nb' 'a\nbc'
expect 'trailing newline removed' fail 'a\nb\n' 'a\nb'
expect 'trailing blank removed' fail 'a\n\n' 'a\n'

# save, check and restore round trip.
printf 'a\r\n\r\nb' >"$tmp/note"
cp "$tmp/note" "$tmp/original"
copy=$(python3 -I "$script" save "$tmp/note")
[ -f "$copy" ] && cmp -s "$copy" "$tmp/original" || { echo 'FAIL: save'; fail=1; }
printf 'changed\n' >"$tmp/note"
python3 -I "$script" check "$copy" "$tmp/note" >/dev/null && { echo 'FAIL: check after damage'; fail=1; }
python3 -I "$script" restore "$copy" "$tmp/note" >/dev/null || { echo 'FAIL: restore exit'; fail=1; }
cmp -s "$tmp/note" "$tmp/original" || { echo 'FAIL: restore bytes'; fail=1; }
python3 -I "$script" check "$tmp/missing" "$tmp/note" >/dev/null 2>&1 && { echo 'FAIL: missing copy passed'; fail=1; }

[ "$fail" = 0 ] && echo 'keep_lines tests passed'
exit "$fail"
