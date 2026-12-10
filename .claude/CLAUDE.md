# claude-code-settings（`~/.claude`）

Claude Code のユーザー設定リポジトリ。ここでの作業にだけ必要な運用ルールを置く。全プロジェクト共通のルールは `~/.claude/CLAUDE.md`（ユーザー設定）にある。

## Plugins

有効な Plugin は `settings.json` の `enabledPlugins` で管理する。LSP（TypeScript / Go / Rust）と `frontend-design` が常用。PR レビューはビルトイン `/code-review`。

## MCP サーバー

利用しない方針のため、誤って追加されたときは次の 4 箇所を掃除する（`claude mcp remove <name>` が処理するのは 1. のみ）。

1. `~/.claude.json` の `mcpServers`（サーバー定義）
2. `~/.claude.json` の `disabledMcpServers`（残骸）
3. `~/.claude/.claude/settings.local.json` の `enabledMcpjsonServers`
4. `~/.claude/settings.json` および `settings.local.json` の `permissions.allow` に残る `mcp__<server>__*` パターン

## Codex 設定との同期

`CLAUDE.md` と `~/.codex/AGENTS.md`（リポジトリ `fubira/codex-agent-settings`）は `docs/agent-instructions.src.md` から `scripts/build-agent-instructions.sh` で生成する。生成物は直接編集しない。手順と固有差分の対応表は `docs/codex-sync.md`。

Skill も両者で対になっている（`~/.claude/skills/` と `~/.codex/skills/`）。片方の運用ルールを変えたら、対応する Skill も同じターンで揃える。
