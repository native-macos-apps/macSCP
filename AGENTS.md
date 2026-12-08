<!-- gitnexus:start -->
# GitNexus — Code Intelligence

This project is indexed by GitNexus as **macSCP** (3073 symbols, 16084 relationships, 269 execution flows).

> Index stale? Run `node .gitnexus/run.cjs analyze --index-only` from the project root — it auto-selects an available runner. No `.gitnexus/run.cjs` yet? Bootstrap with `npx`, `bunx`, or `pnpm dlx` — e.g. `bunx gitnexus@latest analyze` (npm 11 npx crash; #1939).

## Always Do

- **MUST run impact before editing.** Use `impact({target: "symbolName", direction: "upstream"})` or `node .gitnexus/run.cjs impact "symbolName" --direction upstream --repo .`; report callers, processes, and risk. Never substitute grep for graph analysis.
- **MUST analyze graph changes before committing.** Use `detect_changes({scope: "all"})` (MCP) or `node .gitnexus/run.cjs detect-changes --scope all --repo .` (CLI fallback). `partial: true` or `truncated: true` is not a clean check — a zero means unseen, not unaffected; re-run it. For regression review: `detect_changes({scope: "compare", base_ref: "main"})` or `node .gitnexus/run.cjs detect-changes --scope compare --base-ref "main" --repo .`.
- MUST warn on HIGH/CRITICAL `risk` pre-edit; never use `riskSharedAxes` to waive a HIGH/CRITICAL `risk` warning. Compare File/symbol: MCP File omits axes; Graph-RAG expands File.
- **MUST treat `risk: UNKNOWN` as unresolved, not as low.** An empty caller set is not evidence the symbol is unused — it can also mean the callers are not resolvable by the index (plain-object property access, dynamic dispatch, cross-language calls). `impact` pairs `UNKNOWN` with a `riskNote` saying so. Confirm with a text search before treating the symbol as safe to change or delete; do not proceed on the strength of a zero.
- **MUST use `query({search_query: "concept"})` for concepts/flows, `context({name: "symbolName"})` for a named symbol, or `impact` for blast radius, on read-only callers, dependencies, imports, or execution flow.** Graph first; text search only for empty/`UNKNOWN`/literals.
- For security review, `explain({target: "fileOrSymbol"})` lists taint findings (source→sink flows; needs `analyze --pdg`).

## Never Do

- NEVER edit a function, class, or method before MCP/CLI impact analysis.
- NEVER ignore HIGH or CRITICAL risk warnings from impact analysis, and never read `UNKNOWN` as an all-clear — it means the walk could not answer, which is the one verdict that requires confirming by other means.
- NEVER rename symbols with find-and-replace — use `rename` which understands the call graph.
- NEVER commit before MCP/CLI graph change analysis.

## Resources

| Resource | Use for |
| --- | --- |
| `gitnexus://repo/macSCP/context` | Codebase overview, check index freshness |
| `gitnexus://repo/macSCP/clusters` | All functional areas |
| `gitnexus://repo/macSCP/processes` | All execution flows |
| `gitnexus://repo/macSCP/process/{name}` | Step-by-step execution trace |

## CLI

| Task | Read this skill file |
| --- | --- |
| Understand architecture / "How does X work?" | `.agents/skills/gitnexus-exploring/SKILL.md` |
| Blast radius / "What breaks if I change X?" | `.agents/skills/gitnexus-impact-analysis/SKILL.md` |
| Trace bugs / "Why is X failing?" | `.agents/skills/gitnexus-debugging/SKILL.md` |
| Rename / extract / split / refactor | `.agents/skills/gitnexus-refactoring/SKILL.md` |
| Tools, resources, schema reference | `.agents/skills/gitnexus-guide/SKILL.md` |
| Index, status, clean, wiki CLI commands | `.agents/skills/gitnexus-cli/SKILL.md` |

<!-- gitnexus:end -->

# Agent Rules & Guidelines

## Feature Specifications (Spec-Driven AI Workflow)
- **Single Source of Truth**: All feature specifications live in `docs/specs/` (indexed in `docs/specs/README.md`).
- **Read Before Editing**: Before planning or implementing changes to a feature, ALWAYS read its corresponding spec in `docs/specs/` to review its user flows, data contracts, invariants, and known technical debt.
- **New Features**: For any new feature, draft a spec from `docs/specs/_template.md` (`status: draft`) before writing an implementation plan in `docs/plans/`.
- **Keep Specs Synchronized**: Whenever feature behavior, data models, constraints, or acceptance criteria change, update the corresponding `docs/specs/XX-*.md` file (and `docs/specs/README.md` if adding/retiring a spec) in the same change.

## Plan Documentation
- **Plan Storage**: All plan files MUST be saved in the `docs/plans/` directory.
- **Naming Convention**: Plan files MUST adhere to the format `YYYYMMDDSeq-<artifact-name>.md`:
  - `YYYYMMDD`: 8-digit date string for the current date (e.g., `20261105`).
  - `Seq`: 2-digit sequential number of the plan created within the day, from `01` to `99` (e.g., `01`, `02`, ...).
  - `<artifact-name>`: Brief kebab-case description of the plan/artifact.
  - Example: `docs/plans/2026110501-batch-upload-refactor.md`

## Technical Debt Tracking
- **Log debt in `docs/technical-debt.md`.** Record any technical debt, code smell, workaround, or deferred refactoring that remains at the end of a task. Search the register first and update the existing item when it covers the same issue.
- **Assign a permanent ID.** For a new item, use the next sequential `TD-NNN` after the highest assigned number, including resolved items. Use `### TD-NNN` as the Markdown heading and put the title on a separate line below it. Link to the heading with `#td-nnn` in the index, specs, and plans. Keep the ID through title, priority, and status changes.
- **Record priority and status separately.** Set priority to `P0`, `P1`, or `P2`. Use `Đang mở` for outstanding work, `Đang xử lý` for work underway, `Tạm hoãn` for explicitly deferred work, or `Đã xử lý` once the fix is verified. Include the affected files and line numbers, impact, evidence, and proposed resolution. For deferred work, record the reason or condition for revisiting it.
- **Keep one index table.** In `Mục lục`, keep one row per item across all statuses. Update the row and the detail together when adding an item or changing its title, priority, or status. When closing an item, record the resolution, verification, and completion date in the same change. If the issue returns, reopen the original ID and preserve its history.


