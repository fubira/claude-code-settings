#!/bin/bash
# settings.json から共有可能な部分だけを抽出して settings.example.json を生成する。
# 抽出は許可リスト方式。下の jq に書いたキーだけが example に載り、それ以外
# （model / tui / effortLevel など個人設定を含む）はすべて落ちる。
# 共有したいキーを settings.json に足したときは、jq 側にも追加すること。
# attribution は個人設定に見えるが共有対象。キーが無いマシンでは帰属ありが既定になり、
# 値が空文字なので検証エラーも出ない（型は string で、空文字が非表示を意味する）。
# hooks は hooks/ のスクリプトを指すので、hooks/ と一緒に共有する。
# permissions のうち特定ホスト・特定プロジェクト向けの項目は EXCLUDE_PATTERN で除く。
# Usage: scripts/generate-settings-example.sh [--check]
#   --check: 書き込まず、生成結果と settings.example.json が一致するかだけを見る（不一致で exit 1）

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/settings.example.json"

mode="write"
case "${1:-}" in
  "") ;;
  --check) mode="check" ;;
  *) echo "ABORT unknown option: $1" >&2; exit 2 ;;
esac

[[ -f "$ROOT/settings.json" ]] || { echo "ABORT settings not found: $ROOT/settings.json" >&2; exit 2; }

# 共有すべきでない permissions のパターン（正規表現、| 区切りで追記する）
EXCLUDE_PATTERN='server-tune|ssh one'

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
jq --arg exclude "$EXCLUDE_PATTERN" '{
  attribution: .attribution,
  permissions: {
    allow: [ .permissions.allow[] | select(test($exclude) | not) ],
    deny: (.permissions.deny // [])
  },
  hooks: .hooks,
  statusLine: .statusLine,
  enabledPlugins: (.enabledPlugins // {})
} | with_entries(select(.value != null))' "$ROOT/settings.json" > "$tmp"

if [[ "$mode" == "check" ]]; then
  cmp -s "$tmp" "$OUT" || { echo "WARN out of date: $OUT" >&2; exit 1; }
else
  cp "$tmp" "$OUT"
  echo "generated: $OUT"
fi
