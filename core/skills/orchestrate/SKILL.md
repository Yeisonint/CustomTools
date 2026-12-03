---
name: orchestrate
description: Plan a coding task and split it between AI providers through their headless CLIs (claude -p, gemini -p, codex exec) - one provider orchestrates, another writes the code, several cross-review, as set in .agents/team.conf. Use when the user asks to delegate, orchestrate, use Gemini/Codex as coder, run a multi-agent workflow or get a second opinion / multi-provider review.
---
# Orchestrate: orchestrator -> coder -> reviewers (headless CLIs, no MCP)

Roles come from `.agents/team.conf` (`providers`, `orchestrator`, `coder`, `reviewers`); override per task
in the brief, with flags, or with `$ORCH_CODER` / `$ORCH_REVIEWERS`:
| Role | Who |
|---|---|
| orchestrator | this session: plans, writes briefs, verifies, decides |
| coder | implements one brief, inside its scope |
| reviewers | read-only review of the diff, in parallel |

Transport: `@@ORCH@@/bin/agent.sh <claude|gemini|codex> <read|write> <prompt-file>` runs the provider's
own CLI in headless mode (prompt on stdin, output to a file). Each CLI uses its own login, sandbox,
context files (AGENTS.md / GEMINI.md) and skills (`.agents/skills`). No MCP bridge is involved.
Optional backend `--via mco` (MCO, also CLI-based) adds `--debate`, `--chain` and side-by-side output.

**Confirm the team with the user the first time in a session** (read team.conf, e.g. "coder: gemini, reviewers: claude+codex - ok?").
If team.conf lists only this provider, do the work yourself and use `agent.sh` only for specialists.

## Workflow
1. **Understand cheaply**: `graphify query "<question>"` / `GRAPH_REPORT.md`. Do not read whole directories.
2. **Plan**: split the work into briefs that do not overlap in files.
   Copy `@@ORCH@@/templates/task-brief.md` to `.agents/state/tasks/<id>.md` and fill the header
   (`id`, `stack` from the index in AGENTS.md, `scope`, optional `coder`/`model`), goal, acceptance criteria and verify commands.
3. **Delegate**: `@@ORCH@@/bin/delegate.sh .agents/state/tasks/<id>.md` (`--dry-run` to preview,
   `--coder codex`, `--model <id>`). The prompt = coder role + ponytail rule + `<stack>-coder` agent
   (generic `coder` if the stack has none) + brief. Run it as a
   background command; disjoint briefs may run in parallel. The script flags files changed outside the scope.
4. **Verify yourself**: never trust the coder's "done". Run the brief's verify commands with the quiet runner
   and check `git diff --stat`. Read `<id>.report.md` (max 10 lines) - not the raw `.out` file.
5. **Review** (non-trivial changes): `@@ORCH@@/bin/review.sh .agents/state/tasks/<id>.md`
   -> one verdict line per provider; open a `.review.<provider>.out` only when it requests changes.
   Apply blocker/major findings yourself or with a follow-up brief (`<id>b`).
6. **Record**: append decisions to `.agents/state/DECISIONS.md` (see the `handoff` skill).

## Quick second opinion / specialist (no brief)
Write the question to `.agents/state/tasks/q-<topic>.md`, then
`@@ORCH@@/bin/agent.sh gemini read .agents/state/tasks/q-<topic>.md --agent <specialist>` (or `codex`/`claude`).
Specialists: every agent in `@@AGENTS@@/` (e.g. `security-reviewer`, `debugger`, `planner`,
`<stack>-reviewer`); list them with `ls @@AGENTS@@`.

## Models
Agents declare a tier, not a model. `.agents/models.conf` maps `<provider> <tier|agent> <model>`
(e.g. `gemini deep pro`, `claude security-reviewer opus`, `codex balanced <id>`). `--model fast|balanced|deep`
or a model id overrides per call; `model:` in a brief overrides per task.

## Write permissions per provider (agent.sh)
- claude: `--permission-mode acceptEdits` + allowed tools; read mode allows only Read/Grep/Glob/git diff/status/log.
- gemini: `--approval-mode auto_edit` (edits approved, shell commands not); read mode `--approval-mode plan`.
  Set `AGENT_GEMINI_WRITE_MODE=yolo` only if the user explicitly allows Gemini to run commands unattended.
- codex: `--sandbox workspace-write`; read mode `--sandbox read-only`.

## Safety
- Never yolo/bypass modes unless the user explicitly asks.
- No commits or pushes by any provider unless the user asks.

## Token rules
- Never paste provider outputs back in full: summarize verdict + findings (max ~8 lines).
- Briefs short and precise: references to symbols/files, not pasted code.
