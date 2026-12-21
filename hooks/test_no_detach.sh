#!/usr/bin/env bash
# no-detach-in-background.sh の判定表。期待と違えば行を出して非ゼロで終わる。
# 事例は python 側で JSON にするので、このファイル自身はコマンド位置に危険語を持たない。
set -uo pipefail
H="$(dirname "$0")/no-detach-in-background.sh"
D=$(mktemp -d)
trap 'rm -rf "$D"' EXIT

python3 - "$D" <<'PY'
import json, os, sys
d = sys.argv[1]
# (名前, コマンド, run_in_background, 期待 deny か)
cases = [
    ("pattern_kill",   "p" "kill -f foo",                  False, True),
    ("pattern_kill_chained", "echo hi && p" "kill -f foo",  False, True),
    ("kill_everything", "kill" "all python",                False, True),
    ("kill_by_pid",    "kill 12345",                        False, False),
    ("find_procs",     "pgrep -af python",                  False, False),
    ("word_in_string", 'echo "no p' 'killing here"',        False, False),
    ("bg_with_amp",    "./run.sh > log 2>&1 &",             True,  True),
    ("bg_clean",       "./run.sh > log 2>&1",               True,  False),
    ("bg_and_redirect", "cd x && uv run y 2>&1 | tee log",  True,  False),
    ("fg_with_amp",    "./run.sh &",                        False, False),
]
for name, cmd, bg, deny in cases:
    with open(os.path.join(d, f"{name}.json"), "w") as f:
        json.dump({"tool_name": "Bash",
                   "tool_input": {"command": cmd, "run_in_background": bg},
                   "expect_deny": deny}, f)
PY

fail=0
for f in "$D"/*.json; do
  name=$(basename "$f" .json)
  want=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['expect_deny'])" "$f")
  got_out=$("$H" < "$f")
  got=$([ -n "$got_out" ] && echo True || echo False)
  if [ "$want" != "$got" ]; then
    echo "FAIL $name: expected deny=$want got deny=$got"
    fail=1
  else
    echo "ok   $name (deny=$got)"
  fi
done
exit $fail
