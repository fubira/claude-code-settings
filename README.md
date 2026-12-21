# Claude Code グローバル設定

`~/.claude/` に置く個人用の Claude Code 設定。Skills と共有 Knowledge の参照ルールを Git 管理している。

## 構成

```text
~/.claude/
├── CLAUDE.md              # グローバルシステムプロンプト（docs/agent-instructions.src.md から生成）
├── rules/                 # CLAUDE.md と一緒に毎セッション読み込まれる指示
├── skills/                # Personal Skills
├── skills-disabled/       # Git 管理のみ。必要なプロジェクトへコピーして使う
├── agents/                # サブエージェント定義
├── docs/                  # CLAUDE.md から参照する補足ドキュメント
├── hooks/                 # settings.json の hooks から呼ぶスクリプト
├── scripts/               # 生成スクリプトとユーティリティ
├── .githooks/             # このリポジトリの pre-commit（生成物のずれを止める）
├── settings.example.json  # permissions / hooks / statusLine テンプレート
└── .gitignore
```

## セットアップ

Claude Code を使っているマシンでは `~/.claude` に既存のランタイムデータがあり `git clone` できない。既存ディレクトリに履歴を後付けする。

```bash
cd ~/.claude
git init -b main
git remote add origin <repository-url>
git fetch origin
git reset --hard origin/main   # 既存の CLAUDE.md・skills/ は上書きされる
cp settings.example.json settings.json  # 任意。既存の settings.json がある場合は手でマージする
git config core.hooksPath .githooks
```

生成物（`CLAUDE.md`・README の Skill 表・`settings.example.json`）は直接編集しない。生成元を変えたら `scripts/` の該当スクリプトを実行する。ずれていると pre-commit が `scripts/check-generated.sh` で止める。

## Personal Skills

開発ワークフローを補助する。「起動」列が「自動」のものは条件に合えば自動起動し、「手動」のものはスラッシュコマンドで呼び出す。

以下の表は `scripts/generate-readme-skills.sh` が各 `SKILL.md` の frontmatter から生成する（手で編集しない）。

<!-- BEGIN GENERATED: personal-skills -->
| Skill | Description | 起動 |
|-------|-------------|------|
| [`code-reviewer`](skills/code-reviewer/SKILL.md) | Reviews a diff against this user's standards, above all whether a fix addresses the violated invariant or only silences its symptom. | 自動 |
| [`context-compactor`](skills/context-compactor/SKILL.md) | Analyzes and compacts context-affecting documents (project memory, CLAUDE.md, skill files) to reduce token usage and compaction frequency. | 手動 |
| [`doc-rules`](skills/doc-rules/SKILL.md) | Documentation rules — what earns a place on the page, plus structure, length, style, and how-to writing. | 自動 |
| [`git-commit-assistant`](skills/git-commit-assistant/SKILL.md) | Stages and commits changes safely in any repository — classifies untracked files, keeps out sensitive files (credentials, MCP configs, personal settings) and changes from other work. | 自動 |
| [`handoff`](skills/handoff/SKILL.md) | Session migration for context corruption recovery. | 手動 |
| [`journal-manager`](skills/journal-manager/SKILL.md) | Writes and maintains work journals under WORK/ in the Obsidian vault. | 自動 |
| [`knowledge-manager`](skills/knowledge-manager/SKILL.md) | Records and retrieves the AI_KNOWLEDGE base in the Obsidian vault (patterns, troubleshooting, best practices). | 自動 |
| [`release-assistant`](skills/release-assistant/SKILL.md) | Runs the release workflow for Node/Bun, Go and Rust projects — version bump from commit history, mandatory lint/build/test, then tag creation and push. | 自動 |
| [`test-executor`](skills/test-executor/SKILL.md) | Runs tests for Go, Node/Bun and Rust projects, interprets failures, and reports coverage against this user's targets. | 自動 |
<!-- END GENERATED: personal-skills -->

## 読み込まない Skill（skills-disabled）

Claude Code には読み込まれない。使うプロジェクトの `.claude/skills/` へコピーする。

<!-- BEGIN GENERATED: disabled-skills -->
| Skill | Description |
|-------|-------------|
| [`workers-best-practices`](skills-disabled/workers-best-practices/SKILL.md) | Reviews and authors Cloudflare Workers code against production best practices. |
| [`wrangler`](skills-disabled/wrangler/SKILL.md) | Cloudflare Workers CLI for deploying, developing, and managing Workers, KV, R2, D1, Vectorize, Hyperdrive, Workers AI, Containers, Queues, Workflows, Pipelines, and Secrets Store. |
<!-- END GENERATED: disabled-skills -->

## Knowledge

開発中に見つけた汎用的なパターンや解決策は Obsidian Vault の `RESOURCES/AI_KNOWLEDGE/` に蓄積する。CLAUDE.md には含めず、必要なときだけ INDEX.md 経由で参照する。

## 共有時の注意

Git 管理対象は `.gitignore` が正（全除外＋許可リスト方式）。認証情報・個人 permissions・セッション履歴などのランタイムデータは既定で除外される。許可リストを広げるときは、機微情報（認証情報・ローカルパス・個人設定）が混入しないか確認する。
