# Commit Message Template & Guidelines

## Standard Template

```
<type>(<scope>): <subject>

- <why the change is needed: the problem it solves>
- <further reason, only if there is one>
```

**Attribution trailer**: appended automatically per `attribution.commit` in `~/.claude/settings.json`. Do not write it manually in the message.

## Type Selection

| Type | When to Use | Example |
|------|-------------|---------|
| `feat` | New feature or capability | feat(auth): add OAuth2 login |
| `fix` | Bug fix | fix(parser): handle null values correctly |
| `docs` | Documentation only | docs: update API usage examples |
| `refactor` | Code restructuring, no behavior change | refactor(api): extract validation logic |
| `perf` | Performance improvement | perf(db): add query result caching |
| `test` | Add or update tests | test(utils): add edge case coverage |
| `style` | Formatting, whitespace | style: format with prettier |
| `build` | Build system or dependencies | build: upgrade to webpack 5 |
| `ci` | CI configuration changes | ci: add test coverage reporting |
| `chore` | Maintenance tasks | chore: update dependencies |

## Subject Guidelines

- Use imperative mood: "add" not "added" or "adds"
- No period at the end
- Be specific but concise

## Body Guidelines

Write **why** the change is needed: the problem, or the condition that causes it. The subject already says what changed.

**Avoid**:
- File lists (git tracks this)
- Line-by-line changes (use `git show`)
- Unmeasured claims of improvement ("保守性が向上")

## Examples

Illustrative. The number of bullets follows the reasons, not the examples.

### Feature Addition

```
feat(knowledge): add knowledge management system

- 知見を CLAUDE.md に書き足すと、使わない会話でも毎回読み込まれる
- 知見の多くは特定の場面でしか要らず、必要なときに読めば足りる
```

### Bug Fix

```
fix(parser): handle null values in JSON parsing

- null を含む配列を読むと例外になり、後続の処理が止まる
```

### Refactoring

```
refactor(api): extract validation logic into separate module

- 同じ検証を各エンドポイントが別々に持ち、規則を変えるたびに全箇所の修正が要る
```

## Anti-Patterns

| Pattern | Problem |
|---------|---------|
| `chore: update files` | Too vague |
| File lists in body | Redundant (git tracks this) |
| Past tense ("added") | Use imperative mood |
| Emojis in subject | May break CI/CD parsing |
