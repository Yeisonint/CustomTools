---
name: safe-refactor
description: Restructure code while preserving behavior. Use for extraction, consolidation, ownership moves, or cleanup where verification must bracket structural edits.
---
<!-- source: JuliusBrussee/caveman Apache-2.0 skills/safe-refactor@41d4d9a -->
> Imported from JuliusBrussee/caveman (Apache-2.0). Steps that need tools, plugins, hooks, MCP servers, scripts or folders that are not available here (e.g. `.beads/`, plugin commands) are optional: skip them. To spawn a reviewer or helper agent, use this CLI's native subagents or `.agents/toolkit/orchestration/bin/agent.sh <provider> <read|write> <prompt.md> --agent <name>`. "Native Core" / "Core safety" mean the project's AGENTS.md rules.

# Safe refactor

Define behavior-preservation boundary and establish verification before structural edits.

- Keep feature changes outside refactor.
- Move one ownership boundary at a time.
- Preserve public interfaces, failure behavior, ordering, and compatibility unless explicitly scoped.
- Keep intermediate states buildable and testable.
- Avoid dependency or configuration growth without correctness need.

Run same proof after change. Stop when behavior matches and requested structure is achieved.
