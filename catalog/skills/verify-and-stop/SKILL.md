---
name: verify-and-stop
description: Prove existing work meets acceptance conditions without expanding scope. Use for validation-only tasks, completion checks, focused gate runs, and last-mile proof.
---
<!-- source: JuliusBrussee/caveman Apache-2.0 skills/verify-and-stop@41d4d9a -->
> Imported from JuliusBrussee/caveman (Apache-2.0). Steps that need tools, plugins, hooks, MCP servers, scripts or folders that are not available here (e.g. `.beads/`, plugin commands) are optional: skip them. To spawn a reviewer or helper agent, use this CLI's native subagents or `.agents/toolkit/orchestration/bin/agent.sh <provider> <read|write> <prompt.md> --agent <name>`. "Native Core" / "Core safety" mean the project's AGENTS.md rules.

# Verify and stop

Translate acceptance conditions into smallest sufficient proof set.

- Reuse still-current results with matching repository state.
- Run focused checks before wider gates.
- Distinguish pass, fail, unavailable, and blocked exactly.
- Do not edit product code unless verification request includes fixes.
- Do not add polish, cleanup, or unrelated tests after criteria pass.

Stop immediately when acceptance proof is complete. Report commands, results, and unresolved risk only.
