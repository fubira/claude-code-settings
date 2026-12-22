---
name: release-assistant
description: Runs the release workflow for Node/Bun, Go and Rust projects — version bump from commit history, mandatory lint/build/test, then tag creation and push. Use when the user asks to release, cut a version, or publish a tag. Do not use for ordinary commits or for merging to main.
allowed-tools: [Bash, Read, Write, Edit, Glob, Grep, AskUserQuestion]
---

# Release Assistant Skill

Automate release workflows: Lint → Build → Test → Version Bump → Tag → Push.

The tag must point at exactly the commit that passed the checks, including the version bump. Pushing the tag starts the production deploy.

## Project Type Detection

| Indicator | Project type | Version source | Bump method |
|-----------|-------------|---------------|-------------|
| `package.json` present | Node/Bun | `package.json` | Edit file + tag |
| `go.mod` only (no package.json) | Go | git tag | Tag only (no file edit) |
| `Cargo.toml` | Rust | `Cargo.toml` | Edit file + tag |
| Other | Unknown | Ask user | Abort and confirm |

Git tag format is `vX.Y.Z` for all types.

## Workflow

### Phase 1: Pre-flight Checks

**Do NOT proceed until ALL checks pass.**

1. `git status` — abort if uncommitted changes
2. Run project's lint / build / test commands (check `package.json` scripts, `Makefile`, or standard defaults like `go build ./...` / `go test ./...`)
   - **lint** failure: try auto-fix (`--write` etc.), abort if not fixable. An auto-fix leaves a diff: show it, commit it as its own `style:` commit after user confirmation, then rerun all checks from step 1
   - **build** failure: abort
   - **test** failure: abort. Skip only when the project defines no test target, and say so in the summary
3. `git status` again — the tree must still be clean so the commit to be tagged equals the tree that passed

### Phase 2: Version Analysis

1. Determine current version:
   - Node: `package.json` + latest `v*` tag
   - Go: latest `v*` tag only
   - Rust: `Cargo.toml` + latest `v*` tag
2. Analyze commits: `git log <last-tag>..HEAD --format='%s%n%b'` — subject and body, since `BREAKING CHANGE:` lives in the footer
3. Determine bump type (Conventional Commits, scope optional — `feat(parser):` counts as `feat`):
   - **MAJOR**: a `BREAKING CHANGE:` or `BREAKING-CHANGE:` footer, or `type!:` / `type(scope)!:` present
   - **MINOR**: `feat` present (no breaking)
   - **PATCH**: none of the above (`fix`/`perf`/`refactor`/`docs`/`style`/`test`/`build`/`ci`/`chore`)
   - If the history does not follow Conventional Commits, do not infer: ask the user for the version
4. Group commits by type, present summary to user

### Phase 3: Version Bump & Commit

1. Propose new version, get user confirmation (override allowed)
2. Node/Rust: Edit manifest file. Go: skip file edit
3. Commit (Node/Rust only) with subject `chore(release): Bump version to X.Y.Z`
   (format and trailer per git-commit-assistant)
4. Node/Rust: confirm the commit succeeded, then rerun all Phase 1 checks (lint / build / test and the clean-tree check) on it — the version edit changes check input. Abort on failure
5. Record the verified commit: `git rev-parse HEAD`. Tag that ID explicitly: `git tag vX.Y.Z <verified-sha>`

### Phase 4: Push

1. Confirm push with user: show branch name, tag, verified commit ID, and that pushing the tag starts the production deploy
2. `git rev-parse vX.Y.Z^{commit}` must equal the verified commit ID — abort otherwise
3. `git push origin <verified-sha>:refs/heads/<branch> && git push origin vX.Y.Z` (pushing the ID, not the branch name, publishes nothing past the approved commit; the `&&` stops the tag push if the branch push fails)
4. Show release summary, prompt to check CI/CD pipeline

## Error Handling

| Error | Action |
|-------|--------|
| Lint failure | Auto-fix with `--write` → commit the fix after confirmation and rerun all checks → abort if not fixable |
| Test/Build failure | Abort, prompt to fix |
| Uncommitted changes | Suggest commit/stash, abort |
| Tag already exists | Abort, suggest delete or different version |
| Push failure | Suggest solution based on error message |
