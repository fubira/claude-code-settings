# Codex 設定との同期

`~/.claude/CLAUDE.md` と `~/.codex/AGENTS.md`（リポジトリ `fubira/codex-agent-settings`）は、`docs/agent-instructions.src.md` から生成する。生成物は直接編集しない。

## 編集手順

1. `docs/agent-instructions.src.md` を編集する
2. `scripts/build-agent-instructions.sh` を実行し、両方の生成物を書き出す
3. `~/.claude` と `~/.codex` のそれぞれでコミットする

`scripts/build-agent-instructions.sh --check` は書き込まずに生成結果と現在のファイルを比べ、ずれていれば exit 1 を返す。

## 印の書き方

印の外の行は両方に入る。片方にだけ入れる行は次の行で囲む。印は行全体で書き、入れ子にしない。

```markdown
<!-- @claude -->
Claude Code だけに入る行
<!-- @end -->
<!-- @codex -->
Codex だけに入る行
<!-- @end -->
```

Plugin の管理は `~/.claude/.claude/CLAUDE.md`（設定リポジトリのプロジェクト指示）に置き、src には載せない。

## 固有差分の対応表

| 項目 | Claude | Codex |
|------|--------|-------|
| 指示ファイル | `CLAUDE.md` | `AGENTS.md` |
| 報告と分解の形 | `~/.claude/rules/response-style.md`（起動時に無条件ロード。モデル世代が変わったら削除して評価し直す） | `AGENTS.md` の「出力スタイル」節に直接記載 |
| Skill の手動専用化 | frontmatter `disable-model-invocation: true` | `agents/openai.yaml` の `policy.allow_implicit_invocation: false` |
| サブエージェント定義 | `~/.claude/agents/*.md` | `~/.codex/agents/*.toml` |
| サブエージェント呼び出し | `Agent` ツール | `spawn_agent` |
| Herdr 操作手順 | `herdr` Skill | `AGENTS.md` の「委譲」節に直接記載 |
| Claude Code の system prompt・ツール説明と同じ内容の規則（Read 前の編集禁止、委譲の一般論、軽微な判断の自律実行、失敗の報告、指示の出所確認、Skill の能動的な起動） | 載せない | `AGENTS.md` に記載 |
| 遅い処理 | 速く終わらせる手順と、数分を超える処理の事前の見込みを `CLAUDE.md` に記載 | 処理を足すたびに総時間を見積もる規則を `AGENTS.md` に記載 |
| 足場（検証スクリプト・治具）を作る前の確認 | 載せない | `AGENTS.md` に記載 |
| 確認する場面と進める場面 | `CLAUDE.md` の「委譲」節の次に記載 | `AGENTS.md` の「報告と分解の形」「軽微な判断の自律実行」に記載 |
| リリース Skill | `release-assistant` | `release` |
| 異常時のセッション復旧 | `/rewind` または `/handoff` | 新しいセッションへ移行し、一次情報から再開 |
| メモリ | `MEMORY.md` 全行が常時プロンプトに載る（80行予算） | `memories/` + SQLite、関連時に検索注入 |
| コマンド権限 | `settings.json` の `permissions.allow` / `deny` | `rules/*.rules` の `prefix_rule`。sandbox・書込パス・ネットワークは別設定で1対1にならない |
