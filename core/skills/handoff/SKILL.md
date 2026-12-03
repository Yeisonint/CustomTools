---
name: handoff
description: Keep shared, provider-neutral memory for long tasks - task briefs, progress, decisions and session handoff notes in .agents/state/ that Claude, Gemini and other agents all read. Use at the start/end of a session, before context gets compacted, when switching agents/providers, or when the user asks to save progress, remember a decision or resume work.
---
# Handoff and shared memory (.agents/state/)

Files (create on first use; plain Markdown, committed only if the user wants):
| File | Content | Write when |
|---|---|---|
| `.agents/state/NOW.md` | current goal, status, next 3 steps, blockers (max 25 lines) | end of session, before compaction, before switching provider |
| `.agents/state/DECISIONS.md` | append-only: `YYYY-MM-DD - decision - why - alternatives rejected` | a design/tooling decision is made |
| `.agents/state/tasks/<id>.md` | task briefs (see `orchestrate`) + `<id>.report.md` from the coder | delegating |
| `.agents/state/GLOSSARY.md` | project terms, acronyms, hardware names | a term is explained to you |

## Start of session
1. Read `.agents/state/NOW.md` if it exists (only that file).
2. For structure use the graph (`GRAPH_REPORT.md` / `graphify query`), not memory notes.
3. Read DECISIONS.md only when a task touches a past decision (`grep -n -i "<topic>" .agents/state/DECISIONS.md`).

## End of session / handoff
Rewrite `NOW.md` (do not append) in this shape:
```
goal: <one line>
status: <done | in progress | blocked>
done: - <bullets, max 5>
next: 1. ... 2. ... 3. ...
blockers: - <or none>
touched: <files>
```

## Rules
- Facts only: no secrets, tokens, keys, personal data or full logs.
- Short: NOW.md <= 25 lines; prune DECISIONS.md into a summary section when it passes ~150 lines.
- Durable, cross-project facts go to the agent's own memory (Claude auto-memory, `/memory` in Gemini), not here.
- `.agents/state/` is plain files on purpose: every CLI (claude -p, gemini -p, codex exec) reads it with no
  MCP server or plugin in between.
