"""Count, from session logs, the problems that the long-run, scaffold and rigor-scale rules address.

Run once on the window before a rule change and once on the window after, then compare.
Usage: python3 -I scripts/rule-trial-observables.py <projects-dir> <from YYYY-MM-DD> <to YYYY-MM-DD>
  long_runs   : run_in_background Bash calls, and how many had a time estimate in the same or previous assistant text
  scaffolds   : scripts written under tmp/ or scripts/, and how many were never run afterwards in the session
  pushback    : typed user prompts that push back on excess (やりすぎ・要らない 等). Read each line: UI taste remarks also match
"""
import json
import os
import re
import sys

ESTIMATE = re.compile(r"(約|およそ|合計|見込み|目安).{0,8}\d+\s*(秒|分|時間)|\d+\s*(秒|分|時間)\s*(ほど|くらい|程度|かか)")
SCRIPT = re.compile(r"(^|/)(tmp|scripts)/.+\.(py|mjs|js|ts|sh)$")
PUSHBACK = re.compile(r"やりすぎ|大げさ|要らない|いらない|不要|過剰|そこまで(し|や)|大がかり|作らなくて")
# harness-injected user turns: compaction summaries, messages from other sessions, pasted blocks
INJECTED = ("<", "This session is being continued", "Another Claude session", "\n\n<pasted_content")


def main():
    root, since, until = sys.argv[1], sys.argv[2], sys.argv[3]
    runs = est = 0
    scripts = {}
    used = set()
    pushback = []
    for dirpath, _, files in os.walk(root):
        if "/subagents" in dirpath:
            continue
        for name in files:
            if not name.endswith(".jsonl"):
                continue
            recent_text = ["", ""]
            for line in open(os.path.join(dirpath, name), errors="replace"):
                try:
                    e = json.loads(line)
                except ValueError:
                    continue
                ts = e.get("timestamp", "")[:10]
                if not (since <= ts <= until):
                    continue
                content = (e.get("message") or {}).get("content")
                if e.get("type") == "user" and isinstance(content, str) and not content.startswith(INJECTED):
                    if PUSHBACK.search(content):
                        pushback.append(f"{ts} {content[:120]!r}")
                if not isinstance(content, list) or e.get("type") != "assistant":
                    continue
                texts = " ".join(b.get("text", "") for b in content if isinstance(b, dict) and b.get("type") == "text")
                if texts:
                    recent_text = [recent_text[1], texts]
                for b in content:
                    if not isinstance(b, dict) or b.get("type") != "tool_use":
                        continue
                    inp = b.get("input") or {}
                    if b.get("name") == "Bash":
                        cmd = inp.get("command", "")
                        if inp.get("run_in_background"):
                            runs += 1
                            if ESTIMATE.search(" ".join(recent_text)):
                                est += 1
                        for path in scripts:
                            if os.path.basename(path) in cmd:
                                used.add(path)
                    elif b.get("name") == "Write":
                        path = inp.get("file_path", "")
                        if SCRIPT.search(path):
                            scripts.setdefault(path, ts)
    unused = [p for p in scripts if p not in used]
    print(f"window\t{since}..{until}")
    print(f"long_runs\t{runs}\twith_estimate\t{est}")
    print(f"scaffolds\t{len(scripts)}\tnever_run\t{len(unused)}")
    for p in unused:
        print(f"  unused {scripts[p]} {p}")
    print(f"pushback\t{len(pushback)}")
    for p in pushback:
        print(f"  {p}")


main()
