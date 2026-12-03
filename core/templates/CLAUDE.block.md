@AGENTS.md

## Claude Code specifics
- Subagents in `.claude/agents/` (rendered from `.agents/toolkit/agents/`; models from `.agents/models.conf`).
- Other providers are reached through their headless CLIs (`orchestrate` skill), never through MCP.
- Keep replies short; caveman mode is fine for chat, never for files.
