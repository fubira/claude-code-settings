#!/bin/bash
# README.md の Skill 表を各 SKILL.md の frontmatter から生成する。
# 表の内容:
#   - Skill 名: ディレクトリ名（SKILL.md へのリンク）
#   - Description: frontmatter description の先頭文（英語のまま抽出）
#   - 起動: disable-model-invocation: true があれば「手動」、なければ「自動」（skills/ のみ）
# skills/ のうち git 管理外のもの（他所から symlink で入れた Skill）は載せない。
# Usage: scripts/generate-readme-skills.sh [--check]
#   --check: 書き込まず、生成結果と README が一致するかだけを見る（不一致で exit 1）

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
README="$ROOT/README.md"

mode="write"
case "${1:-}" in
  "") ;;
  --check) mode="check" ;;
  *) echo "ABORT unknown option: $1" >&2; exit 2 ;;
esac

# frontmatter の description 先頭文
skill_desc() {
  awk '
    NR == 1 && /^---$/ { infm = 1; next }
    infm && /^---$/ { exit }
    infm && /^description:/ {
      sub(/^description:[ ]*/, "")
      sub(/^["'"'"']/, ""); sub(/["'"'"']$/, "")
      if (match($0, /\. /)) print substr($0, 1, RSTART)
      else print $0
      exit
    }
  ' "$1"
}

is_manual() {
  awk 'NR == 1 && /^---$/ { infm = 1; next } infm && /^---$/ { exit }
       infm && /^disable-model-invocation:[ ]*true/ { found = 1 } END { exit !found }' "$1"
}

gen_loaded_table() {
  local skill_md name trigger
  echo "| Skill | Description | 起動 |"
  echo "|-------|-------------|------|"
  for skill_md in "$ROOT/skills/"*/SKILL.md; do
    [[ -f "$skill_md" ]] || continue
    name=$(basename "$(dirname "$skill_md")")
    git -C "$ROOT" check-ignore -q "skills/$name" && continue
    trigger="自動"
    is_manual "$skill_md" && trigger="手動"
    printf '| [`%s`](skills/%s/SKILL.md) | %s | %s |\n' "$name" "$name" "$(skill_desc "$skill_md")" "$trigger"
  done
}

gen_disabled_table() {
  local skill_md name
  echo "| Skill | Description |"
  echo "|-------|-------------|"
  for skill_md in "$ROOT/skills-disabled/"*/SKILL.md; do
    [[ -f "$skill_md" ]] || continue
    name=$(basename "$(dirname "$skill_md")")
    printf '| [`%s`](skills-disabled/%s/SKILL.md) | %s |\n' "$name" "$name" "$(skill_desc "$skill_md")"
  done
}

# 入力の README のマーカー区間を表で置き換えて標準出力へ書く
splice() {
  local marker="$1" table="$2" src="$3"
  awk -v begin="<!-- BEGIN GENERATED: $marker -->" \
      -v end="<!-- END GENERATED: $marker -->" \
      -v table="$table" '
    $0 == begin { print; print table; found = 1; skip = 1; next }
    $0 == end { skip = 0 }
    !skip { print }
    END { if (!found) { print "ABORT marker not found: " begin > "/dev/stderr"; exit 3 } }
  ' "$src"
}

tmp1="$(mktemp)"
tmp2="$(mktemp)"
trap 'rm -f "$tmp1" "$tmp2"' EXIT
splice "personal-skills" "$(gen_loaded_table)" "$README" > "$tmp1"
splice "disabled-skills" "$(gen_disabled_table)" "$tmp1" > "$tmp2"

if [[ "$mode" == "check" ]]; then
  cmp -s "$tmp2" "$README" || { echo "WARN out of date: $README" >&2; exit 1; }
else
  cp "$tmp2" "$README"
  echo "generated: $README"
fi
