---
name: token-diet
description: Combined token-saving workflow - graphify for code understanding instead of grep/reading, caveman for terse replies and compressed memory files, ponytail for minimal code, quiet runners for builds. Use when the user asks to save tokens, reduce context/cost, compress CLAUDE.md/AGENTS.md/GEMINI.md, or when a task needs exploring a large codebase.
---
# Token diet: graphify + caveman + ponytail + quiet runs

Each tool attacks a different cost; together they cover input, exploration, output and code size:
| Cost | Tool | How |
|---|---|---|
| exploring code (Read/Grep) | **graphify** | query the knowledge graph instead of opening files |
| always-loaded memory files | **caveman-compress** | compress CLAUDE.md / AGENTS.md / GEMINI.md once |
| chat output | **caveman** | terse replies (`/caveman`; off for docs/briefs others read) |
| generated code | **ponytail** | write only what the task needs |
| build/test logs | **run_quiet.sh** | only errors + probable cause reach the context |

## Order of operations for a question about the code
1. `GRAPH_REPORT.md` (overview) -> `graphify query "<question>"` / `graphify explain "<symbol>"` /
   `graphify path "A" "B"`.
2. Only then read files, bounded: `sed -n 'A,Bp' file` or Read with offset/limit.
If `graphify-out/` is missing or stale: `graphify .` (code is parsed locally with tree-sitter, no LLM cost);
`graphify hook install` keeps it fresh on commit/checkout.

## Memory files
- Keep AGENTS.md as the single source; CLAUDE.md and GEMINI.md import it instead of copying it.
- After a big edit to AGENTS.md: `/caveman-compress AGENTS.md` (keeps a backup; note it sends the file to the
  configured model provider). Never compress files that humans must read as documentation.

## Where caveman must NOT apply
Code, code comments, commit messages, task briefs for another provider, reviews, docs and anything a
human or another model must parse precisely: write those in normal, clear English.

## Builds and tests
Always `@@LIB@@/run_quiet.sh <name> <dir> sh -c '<cmd>'`; never stream full logs into the context.
