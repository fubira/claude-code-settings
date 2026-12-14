# Journal Review and Organization

Procedure for journal review and cleanup, on request or when active files exceed 20.

## Phase 1: Review (analysis only, no changes)

1. Read the files and classify by theme. Read them yourself; delegate to an Explore agent only when there are many files
2. Determine status for each file:
   - **Archive**: Conclusion already reflected elsewhere / superseded by later work / completed TODOs / approach replaced
   - **Consolidate**: 3+ consecutive files on same theme / problem-identification + solution pairs
   - **Defer**: Explicitly marked "future work" research topics (with start conditions)
   - **Keep**: Sole source of information / latest analysis on active theme / incident response records
3. Present organization proposal as a table, wait for user approval

## Phase 2: Organize (after approval)

- **Archive**: Move the file to `archives/`. Never delete a journal
- **Consolidate**: Read source files → create merged file (oldest date + theme name, list sources at top, preserve numeric tables faithfully) → move originals to `archives/`
- **Defer**: Merge related files into one in `deferred/` (state resume conditions at top) → move originals to `archives/`

## Phase 3: Promotion Check

| Detected Pattern | Promote To |
|-----------------|------------|
| Operational state / pending decisions carried across sessions | MEMORY.md |
| Methodology, rules, and the measurements behind them | Knowledge page in the parent directory of `journal/` |
| Numeric results, segment analyses | Same as above |
| Project convention changes | CLAUDE.md |
| General-purpose solutions | `AI_KNOWLEDGE/` (via knowledge-manager skill) |

Once content is promoted, add "昇格済み (date) → destination" at the top of the journal and keep the file. The destination is the source of truth; the note shows which way it points.
