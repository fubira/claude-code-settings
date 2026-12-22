---
name: git-commit-assistant
description: Stages and commits changes safely in any repository — classifies untracked files, keeps out sensitive files (credentials, MCP configs, personal settings) and changes from other work. Use when the user asks to commit. Writes Conventional Commits messages with a Japanese explanation. Do not use to merely inspect git status or a diff.
allowed-tools: [Bash, Read, Write, Edit, AskUserQuestion, Grep, Glob]
---

# Git Commit Assistant Skill

Safe, high-quality Git commits. Sensitive file exclusion, .gitignore management, Conventional Commits message generation.

## Workflow

### Phase 1: Repository Analysis

1. `git status --porcelain` + `git branch --show-current` to check state
2. `git diff --cached --name-only` — if files outside the requested change are already staged, stop and ask. Staging more files does not remove them from the commit
3. Read `.gitignore`, suggest missing required patterns

### Phase 2: File Classification

**AUTO_EXCLUDE (never commit)**:
- Secrets: `*.key`, `*.pem`, `*credentials*`, `*secret*`, `*password*`, `.env*`
- MCP config: `.claude.json`, `.mcp.json*`
- Personal settings: `settings.json`, `settings.local.json`, IDE configs
- Build artifacts: `node_modules/`, `dist/`, `build/`, `vendor/`, `*.log`, `*.cache` — unless the project already tracks them (e.g. a committed `vendor/`); then changes to them are committed like source
- OS: `.DS_Store`, `Thumbs.db`

**AUTO_COMMIT (generally safe)**:
- Source code (`src/**`, `internal/**`, `lib/**`), tests, docs (`*.md`)
- Shared config (`.gitignore`, `package.json`, `tsconfig.json`, `go.mod`, `.github/workflows/*`)
- Skills (`~/.claude/skills/**`)

**CONFIRM (user decision)**: Files > 1MB, new directories, executables, unclassified config files

### Phase 3: Commit Message Generation

1. Analyze changes from `git diff --cached` and `git status`
2. Generate Conventional Commits message:
   ```
   <type>(<scope>): <subject>  ← English, imperative, one line

   - <description (Japanese OK)>
   ```
   - Bullets explaining why the change is needed, as many as it takes. The subject already says what changed. No file lists, no unmeasured claims of improvement
   - Attribution trailer comes from `attribution.commit` in settings.json — do not write it manually
3. Confirm with the user only when Phase 2 turned up a CONFIRM-class file, a file that
   should be excluded, or an ambiguous commit scope. The user's commit request is the
   approval, so an unambiguous commit proceeds without a separate approval step.

### Phase 4: Commit & Push

1. Stage with `git add` / `git rm`
2. Read `git diff --cached`: every staged change, not just every file name, must belong to the requested change. If a file also holds edits from other work, stop and ask — do not split hunks unless the user asks. Run the Sensitive Content Scan on the same diff (this covers the contents of newly added files)
3. Commit using heredoc, verify success
4. Push when the request includes it. Otherwise ask before pushing

## Sensitive Content Scan

Scan the added lines of the staged diff before commit:
- Known key formats: `\bsk-[A-Za-z0-9_-]{20,}`, `ghp_`, `github_pat_`, `xox[bap]-`, `AKIA[0-9A-Z]{16}`, `-----BEGIN .*PRIVATE KEY-----`
- Secret-named assignments, quoted keys included: `["']?(api[_-]?key|token|secret|password)["']?\s*[:=]\s*\S{8,}` (case-insensitive)
- URLs with credentials: `://[^/\s:@]+:[^/\s@]+@`

A hit is a trigger to read the value, not a verdict. A variable or field reference (`response.token`), an env lookup, or an obvious placeholder is not a secret. A literal credential — or a value you cannot tell apart from one, wherever the file lives — aborts the commit with the file and line reported.

## Error Handling

| Error | Action |
|-------|--------|
| Merge conflict | Prompt resolution, show conflict files |
| Detached HEAD | Suggest `git switch -c <branch>` |
| Nothing to commit | Report clearly |

## Supporting Files

- `templates/commit-message.md`: Message template and examples
