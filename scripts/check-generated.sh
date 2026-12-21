#!/bin/bash
# 生成物（CLAUDE.md・Codex AGENTS.md・README の Skill 表・settings.example.json）が
# 生成元と一致するかをまとめて見る。.githooks/pre-commit から呼ばれる。
# 不一致なら該当する生成スクリプトを引数なしで実行して書き直す。
# Usage: scripts/check-generated.sh

set -uo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"

status=0
for gen in build-agent-instructions.sh generate-readme-skills.sh generate-settings-example.sh; do
  "$DIR/$gen" --check || { echo "ABORT run scripts/$gen" >&2; status=1; }
done
exit "$status"
