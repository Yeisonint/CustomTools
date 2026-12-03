---
name: migration
description: Implement reversible compatibility-safe transitions. Use for schema, data, API, protocol, configuration, or dependency migrations requiring rollback and preservation proof.
---
<!-- source: JuliusBrussee/caveman Apache-2.0 skills/migration@41d4d9a -->
> Imported from JuliusBrussee/caveman (Apache-2.0). Steps that need tools, plugins, hooks, MCP servers, scripts or folders that are not available here (e.g. `.beads/`, plugin commands) are optional: skip them. To spawn a reviewer or helper agent, use this CLI's native subagents or `.agents/toolkit/orchestration/bin/agent.sh <provider> <read|write> <prompt.md> --agent <name>`. "Native Core" / "Core safety" mean the project's AGENTS.md rules.

# Migration

Map current readers, writers, data shape, compatibility window, and ownership before editing.

- Define forward path and rollback path.
- Preserve existing data; make destructive steps explicit and separately authorized.
- Keep mixed-version operation safe where rollout can overlap.
- Sequence expand, migrate, verify, then contract when applicable.
- Make retries idempotent and partial failure observable.
- Verify old and new paths at required transition stages.

Stop after requested stage passes; do not perform later destructive contraction implicitly.
