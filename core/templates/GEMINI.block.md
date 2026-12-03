@./AGENTS.md

## Gemini CLI specifics
- Skills: `.agents/skills/<name>/SKILL.md` (discovered natively). Subagents: `.gemini/agents/`.
- When called headless as coder (`gemini -p`, prompt on stdin): follow the task brief and the stack coder
  rules it contains, modify only the listed paths, and write the report file it names.
