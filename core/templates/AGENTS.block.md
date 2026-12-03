# Agent rules (CustomTools)

Shared by every AI agent: Codex reads this file natively; CLAUDE.md and GEMINI.md import it.

## Language
- Chat replies to the user: @@CHAT_LANG@@.
- Everything written to files (code, comments, commits, docs, skills, briefs): English.

## Before reading code
1. `.agents/state/NOW.md` (current task state) if present.
2. The stack definition for the area you touch: `.agents/stacks/<id>/stack.md` (see index below).
3. Knowledge graph: `graphify-out/GRAPH_REPORT.md`, `graphify query "<q>"` (CLI).
4. Only then bounded file reads. Never dump whole directories or logs into the context.

## Rules (`.agents/rules/`)
- Always (house rules; they win over every other rule, skill, stack guidance or tool default):
  - `ponytail.md`: write only what the task needs; stdlib and existing helpers first.
  - `code-comments.md`: no documentation in code; at most one very short line per function saying what it does.
  - `commits.md`: `type(scope): what` in one short line (feat, fix, refactor, ...); never any agent attribution.
- Read when relevant: `coding-style.md`, `testing.md`, `security.md`, `code-review.md`, `git-workflow.md`,
  `performance.md`, `patterns.md`, `development-workflow.md`.
- Stack rules in `.agents/stacks/<id>/` and the repo's own config/conventions win over generic rules.

## Builds, tests, lint
Use the stack's `<id>-dev` skill. Every command goes through
`@@LIB@@/run_quiet.sh <name> <dir> sh -c '<cmd>'` (full log on disk, only errors + probable cause on screen).
New language/framework, or a stack past its `review_after` date: run the `stack-builder` skill.

## Multi-agent
- Team (providers and roles): `.agents/team.conf`. Models per provider and tier: `.agents/models.conf`.
- Orchestration (plan -> delegate -> verify -> review): `orchestrate` skill. Providers talk only through their
  headless CLIs via `@@ORCH@@/bin/agent.sh <claude|gemini|codex> <read|write> <prompt.md> [--agent <name>]`;
  no MCP bridges between agents.
- Shared state for handoffs: `.agents/state/` (`handoff` skill).

## Safety
- Never read, print or commit secrets (`.env`, keys, tokens). If one is missing, just report it.
- Never commit, push, flash hardware or delete data without an explicit request.

<!-- customtools:index:begin -->
<!-- customtools:index:end -->
