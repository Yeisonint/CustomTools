---
name: lean-build
description: Build feature work with high overbuilding risk. Use for new behavior, product slices, or integrations where repository reuse, strict scope, and an explicit stop condition matter.
---
<!-- source: JuliusBrussee/caveman Apache-2.0 skills/lean-build@41d4d9a -->
> Imported from JuliusBrussee/caveman (Apache-2.0). Steps that need tools, plugins, hooks, MCP servers, scripts or folders that are not available here (e.g. `.beads/`, plugin commands) are optional: skip them. To spawn a reviewer or helper agent, use this CLI's native subagents or `.agents/toolkit/orchestration/bin/agent.sh <provider> <read|write> <prompt.md> --agent <name>`. "Native Core" / "Core safety" mean the project's AGENTS.md rules.

# Lean build

Native Core's architecture-first simplicity remains mandatory. Turn feature into complete narrow outcome fitting system.

- Derive observable acceptance and explicit non-goals from request and repository.
- Trace entry point through layers owning invariants.
- Deliver coherent end-to-end path across responsible layers; never force work into one file, direct expression, or local patch.
- Reuse fitting seam. Refactor when patching duplicates behavior, weakens ownership, or hides root cause.
- Omit modes, providers, config, extensibility, and polish unless acceptance needs them.
- Add surface, dependency, service, config, or migration only for lifecycle design or acceptance; state material tradeoff.
- Keep work runnable; preserve Core safety.

Exercise path. Run focused proof. Stop when acceptance passes. Report only material omissions and trigger.
