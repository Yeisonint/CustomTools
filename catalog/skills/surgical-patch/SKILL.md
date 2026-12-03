---
name: surgical-patch
description: Fix bugs and small behavior changes at the narrowest responsible layer. Use when regression proof, preserved surrounding behavior, and task-relevant tests matter.
---
<!-- source: JuliusBrussee/caveman Apache-2.0 skills/surgical-patch@41d4d9a -->
> Imported from JuliusBrussee/caveman (Apache-2.0). Steps that need tools, plugins, hooks, MCP servers, scripts or folders that are not available here (e.g. `.beads/`, plugin commands) are optional: skip them. To spawn a reviewer or helper agent, use this CLI's native subagents or `.agents/toolkit/orchestration/bin/agent.sh <provider> <read|write> <prompt.md> --agent <name>`. "Native Core" / "Core safety" mean the project's AGENTS.md rules.

# Surgical patch

Reproduce failure first when economical; otherwise capture strongest available evidence.

- Trace symptom to responsible mechanism.
- Change narrowest layer that owns incorrect behavior.
- Preserve unrelated behavior and user changes.
- Avoid cleanup, renaming, and abstraction outside fix.
- Add only regression proof relevant to task.

Run focused proof plus nearest affected gate. Stop when failure is fixed and regression proof passes.
