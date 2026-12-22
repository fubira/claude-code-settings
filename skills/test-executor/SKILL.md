---
name: test-executor
description: Runs tests for Go, Node/Bun and Rust projects, interprets failures, and reports coverage against this user's targets. Use when asked to run tests or explain why they fail, or when a change needs verification before being called done. Do not use to read or write test files.
allowed-tools: [Bash, Read, Glob, Grep, AskUserQuestion]
---

# Test Executor Skill

Execute tests, analyze results, report coverage. Supports Go, Node/Bun and Rust.

## Workflow

### Phase 1: Detect project type and runner

| Indicator | Project type | Test command |
|-----------|-------------|-------------|
| `go.mod` | Go | `go test ./... -coverprofile=coverage.out -covermode=atomic` |
| `package.json` + `"test": "bun test"` | Bun | `bun test --coverage` |
| `package.json` + vitest/jest config | Node (vitest/jest) | `npm test` / `npx vitest run --coverage` |
| `Cargo.toml` | Rust | `cargo test` |
| Custom `Makefile` | Any | Prefer Makefile target over default |

Check `package.json` scripts first — respect custom commands. Coverage threshold defaults to 80% (override via project CLAUDE.md).

Scope: for a narrow change, run the focused tests first, without coverage. Run the full suite with coverage when shared behavior, a release, or a coverage check is in scope. Coverage commands write report files (e.g. `coverage.out`): do not leave them in the working tree when the project does not ignore them.

### Phase 2: Execute

Run detected command. For coverage report:

- Go: `go tool cover -func=coverage.out`
- Bun/Vitest: coverage summary in stdout

Benchmarks only on explicit request (e.g. `go test -bench=. -benchmem ./...`).

### Phase 3: Report

```markdown
## Test Results

- Tests: X passed / Y failed
- Coverage: Z% (threshold: N%, below/met) — or "not measured", with no verdict on the threshold
- Verdict: [passing / issues / failing]

### Package coverage
[per-package breakdown]

### Issues
[failures with root cause]

### Recommended actions
[specific next steps]
```

## Failure Analysis

- Identify root cause, not surface-level message
- Suggest specific fixes
- Recommend adding regression tests for the failure

## Edge Cases

- No tests found → suggest creating test files
- Coverage generation failure → troubleshoot config
- Flaky test → re-run to confirm
- Build error → distinguish compile failure from test failure
