#!/bin/bash
# docs/agent-instructions.src.md から Claude 用 CLAUDE.md と Codex 用 AGENTS.md を生成する。
# 正本は src 1 つ。`<!-- @claude -->` / `<!-- @codex -->` から `<!-- @end -->` までは
# その出力だけに入り、印の外は両方に入る。生成物は直接編集しない。
# Usage: scripts/build-agent-instructions.sh [--check]
#   --check: 書き込まず、生成結果と現在のファイルが一致するかだけを見る（不一致で exit 1）

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/docs/agent-instructions.src.md"
CLAUDE_OUT="$ROOT/CLAUDE.md"
CODEX_OUT="${CODEX_HOME:-$HOME/.codex}/AGENTS.md"

mode="write"
case "${1:-}" in
  "") ;;
  --check) mode="check" ;;
  *) echo "ABORT unknown option: $1" >&2; exit 2 ;;
esac

[[ -f "$SRC" ]] || { echo "ABORT source not found: $SRC" >&2; exit 2; }
[[ -d "$(dirname "$CODEX_OUT")" ]] || { echo "ABORT codex home not found: $(dirname "$CODEX_OUT")" >&2; exit 2; }

# 印の入れ子・閉じ忘れ・未知の印は生成物に紛れ込むので失敗させる
render() {
  local target="$1"
  awk -v target="$target" '
    /^<!-- @(claude|codex) -->$/ {
      if (block != "") { printf "ABORT nested marker at line %d\n", NR > "/dev/stderr"; failed = 1; exit 3 }
      block = $0; sub(/^<!-- @/, "", block); sub(/ -->$/, "", block); next
    }
    /^<!-- @end -->$/ {
      if (block == "") { printf "ABORT unmatched end at line %d\n", NR > "/dev/stderr"; exit 3 }
      block = ""; next
    }
    /^<!-- @/ { printf "ABORT unknown marker at line %d\n", NR > "/dev/stderr"; exit 3 }
    block == "" || block == target { print }
    END { if (!failed && block != "") { print "ABORT unclosed marker at EOF" > "/dev/stderr"; exit 3 } }
  ' "$SRC"
}

status=0
for pair in "claude:$CLAUDE_OUT" "codex:$CODEX_OUT"; do
  target="${pair%%:*}"
  out="${pair#*:}"
  tmp="$(mktemp)"
  render "$target" > "$tmp"
  if [[ "$mode" == "check" ]]; then
    if ! cmp -s "$tmp" "$out"; then
      echo "WARN out of date: $out" >&2
      status=1
    fi
    rm -f "$tmp"
  else
    mv "$tmp" "$out"
    chmod 644 "$out"
    echo "generated: $out"
  fi
done
exit "$status"
