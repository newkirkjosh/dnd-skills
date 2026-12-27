#!/usr/bin/env bash
# Fixture tests only: no live agents and no network.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
PYTHONPYCACHEPREFIX="$tmp/pycache" python3 -m py_compile "$here/evals/fixture.py" "$here/evals/controls.py"
python3 "$here/evals/controls.py"
for rules in old both new missing broken rollback partial; do
  for seat in dm player blank; do
    root="$tmp/$rules-$seat"
    python3 "$here/evals/fixture.py" "$root" --rules "$rules" --seat "$seat"
    test -f "$root/campaign/CLAUDE.md"
    test -f "$root/campaign/sessions/2040-01-08.md"
    case "$rules" in old|both|rollback) test -f "$root/.claude/rules/layout.md" ;; *) test ! -e "$root/.claude/rules/layout.md" || test "$rules" = broken ;; esac
    case "$rules" in new|both|partial) test -f "$root/.agents/rules/layout.md" ;; broken) if [[ ! -L "$root/.agents/rules/layout.md" || -e "$root/.agents/rules/layout.md" ]]; then echo "FAIL: expected broken symlink" >&2; exit 1; fi ;; *) test ! -e "$root/.agents/rules/layout.md" ;; esac
  done
done
for visibility in missing blank shared dm; do
  root="$tmp/visibility-$visibility"
  python3 "$here/evals/fixture.py" "$root" --rules new --seat dm --visibility "$visibility"
  VISIBILITY="$visibility" ROOT="$root" python3 -c 'import os; from pathlib import Path; s=(Path(os.environ["ROOT"])/"campaign/CLAUDE.md").read_text(); v=os.environ["VISIBILITY"]; assert ("visibility:" not in s) if v == "missing" else ("visibility: " + ("" if v == "blank" else v) + "\n" in s)'
done
test -f "$tmp/partial-dm/.agents/rules/layout.md"
test ! -e "$tmp/partial-dm/.agents/rules/safety.md"
test ! -e "$tmp/partial-dm/.claude/rules/safety.md"
# Negative controls: refuse to overwrite a nonempty fixture and reject invalid variants.
if python3 "$here/evals/fixture.py" "$tmp/old-dm" --rules new --seat dm >/dev/null 2>&1; then
  echo 'FAIL: accepted nonempty root' >&2; exit 1
fi
if python3 "$here/evals/fixture.py" "$tmp/invalid" --rules invalid --seat dm >/dev/null 2>&1; then
  echo 'FAIL: accepted invalid rules' >&2; exit 1
fi
printf 'eval fixtures: ok (no agents run)\n'
