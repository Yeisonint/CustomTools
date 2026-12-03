---
name: setup-repo
description: Install the CustomTools agent toolkit into another repository and generate that repository's language/framework definitions. Use when the user asks to set up, install, bootstrap or update the agents/skills/rules in a repo, or to add AI providers (Claude, Gemini, Codex) to it.
---
# Setup a target repository (run from the CustomTools checkout)

CustomTools is only the engine: everything ends up in the **target** repo. Nothing language- or
framework-specific ships with it; the stacks are researched and generated for the target.
You (the CLI the user is talking to) are the **main agent**: you ask, research, generate and verify.
All commands use Git Bash/POSIX sh (on Windows: `scripts/install.ps1` wraps Git Bash).

## 1. Ask (one message, then wait)
1. Target repo path (must exist; note if it is a git repo and if it has uncommitted changes).
2. Providers: run `command -v claude gemini codex` and show which CLIs are installed. Ask which ones to use
   with this repo and their roles: **orchestrator** (usually you), **coder** (writes code from briefs),
   **reviewers** (read-only, may be several), **helpers** (research and verify the stacks with you, read-only;
   default: every other installed provider, e.g. gemini). One provider alone is fine (helpers `none`).
3. Chat language for the target's agents (files are always English).
4. Optional extras: other catalog agent categories (`scripts/install.sh --list`), optional tools
   (`scripts/install-deps.sh --list`: graphify, caveman, MCO...). Install nothing global without a yes.

## 2. Install the engine and general content
```
scripts/install.sh --project <target> --dry-run --providers <p,q> --orchestrator <p> --coder <q> --reviewers <p,q> --helpers <q> --chat-lang <lang>
```
Show the plan; on confirmation run the same command without `--dry-run`. It writes `.agents/` (toolkit, rules,
skills, agents, team.conf, models.conf), native files per provider and the context blocks in
AGENTS.md / CLAUDE.md / GEMINI.md (only between `customtools` markers; the rest of each file is kept).
Re-running is safe (updates in place). `--uninstall` removes it and keeps stacks, state, team.conf, models.conf.

## 3. Generate the stacks (inside the target)
First check each helper answers (ask before: it spends a few tokens): write "Reply with OK." to
`.agents/state/tasks/ping.md` and run `.agents/toolkit/orchestration/bin/agent.sh <p> read .agents/state/tasks/ping.md --model fast`.
A helper that fails (not signed in, no quota) is left out for this run; tell the user.
Follow the target's `.agents/skills/stack-builder/SKILL.md` exactly, with the target as working dir:
scan -> propose stack list -> **user confirms** -> research online with your web tools (current versions,
official guidance, recent community practice, security; cited) -> write `.agents/stacks/<id>/` from the
templates -> verify every command with the quiet runner -> independent verification by the helpers.
The helpers research every stack in parallel with you (`stack-assist.sh research <id>`) and verify the result
(`stack-assist.sh verify <id>`); you merge, decide and write. No stack is published with an open blocker.
Never upgrade dependencies or change the target's code in this step; recommendations go to Advisories.

## 4. Publish and check
1. `<target>/.agents/toolkit/lib/sync.sh` (renders stack agents per provider, installs dev skills and hints,
   refreshes the index in the context files).
2. Check: `git -C <target> status --short` shows only toolkit files; the index in `<target>/AGENTS.md` lists
   the stacks; for each provider in team.conf, a one-line smoke test is optional and only with the user's OK
   (`.agents/toolkit/orchestration/bin/agent.sh <p> read <file> --model fast`) because it spends tokens.

## 5. Report (chat language)
Providers and roles, what was installed (counts), stacks created with verified/unverified commands,
each helper's verdict and what changed because of it, advisories, review_after dates, files the user may want to commit or add to `.gitignore`
(`.agents/state/`, `.agents/toolkit/` if they prefer reinstalling over versioning it).
Never commit, push or delete anything in the target without an explicit request.

## Update / refresh later
- Toolkit update: pull CustomTools, re-run step 2 with the same options (team.conf is rewritten from flags; read
  the current one first and pass the same roles).
- Stack refresh: in the target, the `stack-builder` skill (Refresh section), then `sync.sh`.
- Team change: edit `<target>/.agents/team.conf`, then `sync.sh`.
