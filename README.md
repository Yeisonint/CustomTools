# CustomTools

An installer that sets up AI coding agents (Claude Code, Gemini CLI, Codex CLI) in **another** repository:
general agents, skills and rules, multi-provider orchestration, and **language/framework definitions generated
for that repository** from its own files plus current online research. Nothing language- or framework-specific
ships with CustomTools. It is the engine, and everything it produces lives in the target repo.

Ideas:
1. **Generated per repo, not prepackaged.** The `stack-builder` skill scans the target, proposes its stacks
   (e.g. `cpp-embedded`, `python-fastapi`), and you confirm them. The main agent and the **helper** providers
   (e.g. Gemini) research each stack online in parallel (versions/EOL, official guidance, recent community
   practice, security; every claim cited). The main agent merges the results and writes a dev skill with
   **verified** commands, coder/reviewer agents, error hints and sources. The helpers then verify the result
   independently, and no stack is published with an open blocker.
2. **Split roles across providers.** One provider orchestrates, another writes code, several review, and the
   helpers research and verify stacks (`.agents/team.conf`). Providers are connected **only through their headless CLIs** (`claude -p`,
   `gemini -p`, `codex exec`), never MCP. [MCO](https://github.com/mco-org/mco) is an optional backend.
3. **Any agent on any provider.** Agents declare a *tier* (`fast|balanced|deep`) and *access*
   (`read|write`), never a vendor model; `.agents/models.conf` maps tiers to models per provider.
4. **Fewer tokens.** Ponytail rule (minimal code), graphify (code graph instead of grep), caveman (terse
   output), quiet runners (only errors and the probable cause reach the context).

Research and sources: [docs/RESEARCH.md](docs/RESEARCH.md). Third-party notices: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Use it (let an agent do it)

Open Claude Code, Gemini CLI or Codex **in this repository** and ask, for example, *"set up the toolkit in
C:\path\to\repo"*. The agent follows the [`setup-repo`](.agents/skills/setup-repo/SKILL.md) skill:
1. It asks for the target path, which installed CLIs to use and their roles (orchestrator, coder,
   reviewers, helpers), and the chat language.
2. It runs `scripts/install.sh --project <target> ...` (dry run first).
3. In the target, it runs the `stack-builder` skill: scan, confirm the stacks with you, research online
   together with the helpers (`stack-assist.sh research`), generate, verify every command with the quiet
   runner, and have the helpers verify the result (`stack-assist.sh verify`).
4. It publishes with `.agents/toolkit/lib/sync.sh` and reports verified vs. unverified commands, advisories
   and review dates.

Manual equivalent:
```bash
scripts/install-deps.sh --recommended            # optional: caveman + graphify (user scope; --list for more)
scripts/install.sh --project ../repo --dry-run --providers claude,gemini,codex \
  --orchestrator claude --coder gemini --reviewers claude,codex --helpers gemini,codex --chat-lang Spanish
scripts/install.sh --project ../repo ...         # same options without --dry-run
# then, inside ../repo, ask the main agent to run the stack-builder skill
```
On Windows, run `.\scripts\install.ps1 --project C:\path\repo ...` (it uses Git Bash).

Installer options:
- `--catalog auto|all|none|<categories>`; auto = planning, build, testing, review, security.
- `--agents <names>`, `--skills all|none|<names>`.
- `--list`, `--dry-run`, `--user` (general content for every project, no stacks).
- `--uninstall` removes what was installed and keeps `.agents/stacks`, `state`, `team.conf` and `models.conf`.

Re-running the installer updates in place.

## What ends up in the target repo

| Path | What | Read by |
|---|---|---|
| `.agents/stacks/<id>/` | generated stack: `stack.md`, dev skill, coder/reviewer agents, `hints.txt`, `SOURCES.md` | source of truth (commit it) |
| `.agents/team.conf` | providers and roles | delegate/review, agents |
| `.agents/models.conf` | `<provider> <tier\|agent> <model>` | agent.sh, renderers |
| `.agents/rules/` | house rules (always on, they win) + general rules (coding style, testing, security...) | all agents via AGENTS.md |
| `.agents/skills/` | general + stack skills | Gemini CLI, Codex |
| `.claude/skills/`, `.claude/agents/` | same skills; agents rendered for Claude | Claude Code |
| `.gemini/agents/` | agents rendered for Gemini | Gemini CLI |
| `.agents/toolkit/` | runner, scanner, sync, renderers, orchestration scripts, templates, neutral agents | scripts |
| `AGENTS.md`, `CLAUDE.md` (`@AGENTS.md`), `GEMINI.md` (`@./AGENTS.md`) | rules + index of stacks/skills/agents | each CLI natively |
| `.agents/state/` | NOW.md, DECISIONS.md, task briefs and reports | handoffs between sessions/providers |

The installer edits context files only inside `<!-- customtools:begin/end -->`. Paths written into the
files are repo-relative, so the setup can be committed and used on other machines.
After editing a stack, `team.conf` or `models.conf`, run `.agents/toolkit/lib/sync.sh`.

## House rules (always on, they override everything else)

- **`ponytail.md`:** write only what the task needs; use the stdlib and existing helpers first.
- **`code-comments.md`:** no documentation in code (no docstring blocks, Javadoc/Doxygen sections, headers or
  banners), only one very short line per function saying what it does.
- **`commits.md`:** `type(scope): what` in one short line (feat, fix, refactor, perf, test, docs, build, ci,
  chore), and never any agent attribution. For Claude Code the installer also writes `.claude/settings.json`
  with `includeCoAuthoredBy: false` and an empty `attribution`. If the file already exists, it is left
  untouched and you get a note.

They live in [core/rules/](core/rules/). Edit them there and re-run the installer.

## Multi-provider workflow (headless CLIs, no MCP)

```
user ──> orchestrator (this session) ── plan ──> .agents/state/tasks/T-001.md  (id, stack, scope, criteria, verify)
            ├── delegate.sh ──> agent.sh <coder> write   (prompt = coder role + ponytail rule + <stack>-coder + brief)
            │                   scope check afterwards: files changed outside the brief are flagged
            ├── verifies itself (run_quiet.sh, git diff --stat)
            ├── review.sh ──> agent.sh <reviewer> read   (parallel, one VERDICT line each)
            └── records ──> .agents/state/NOW.md, DECISIONS.md
```
| Provider | write mode | read mode |
|---|---|---|
| claude | `claude -p --permission-mode acceptEdits --allowedTools ...` | `claude -p --allowedTools Read,Grep,Glob,Bash(git diff:*)...` |
| gemini | `gemini -p --approval-mode auto_edit` | `gemini -p --approval-mode plan` |
| codex | `codex exec --sandbox workspace-write -o <out> -` | `codex exec --sandbox read-only -o <out> -` |

To change the team for one task, use `coder:` / `model:` in the brief, or the `--coder` / `--model` flags.
For a shell session, use `ORCH_CODER`, `ORCH_REVIEWERS` and `ORCH_VIA=mco`.
Yolo/bypass modes are used only if you ask: `AGENT_GEMINI_WRITE_MODE=yolo` lets Gemini run shell commands
unattended.

Run any agent on any provider:
```bash
.agents/toolkit/orchestration/bin/agent.sh codex  read  question.md --agent security-reviewer
.agents/toolkit/orchestration/bin/agent.sh gemini write task.md     --agent cpp-embedded-coder --model deep
```

## Models per provider
```
claude  fast      haiku          gemini  fast      flash-lite
claude  balanced  sonnet         gemini  balanced  flash
claude  deep      opus           gemini  deep      pro
codex   balanced  inherit        claude  security-reviewer  opus    # per-agent override
```
- `inherit` means the CLI's own default model.
- Rendered Claude/Gemini agent files get their model at render time, so run `sync.sh` after editing.
- `agent.sh` resolves the model at run time.
- Gemini agent files only take full `gemini-*` ids; aliases such as `pro` are for `-m`.

## Repository layout

```
.agents/skills/setup-repo      the entry point for an agent opened here (also in .claude/skills)
core/lib/                      run_quiet, scan_repo, sync, render_agent, resolve_model
core/skills/                   stack-builder, orchestrate, handoff, token-diet
core/agents/                   orchestrator, reviewer, stack-researcher, stack-verifier
core/rules/                    house rules: commits, code-comments (ponytail comes from the catalog)
core/templates/                AGENTS/CLAUDE/GEMINI blocks; stack/ templates used by stack-builder
catalog/agents/<category>/     58 general agents (ECC, maestro-orchestrate, metaswarm)
catalog/skills/, catalog/rules/  37 skills and 9 rules (ponytail, ECC general, caveman work patterns, metaswarm gates)
catalog/INDEX.md, licenses/    index and upstream license texts
orchestration/                 agent.sh, delegate.sh, review.sh, stack-assist.sh, task-brief template, MCO config
scripts/                       install.sh, install.ps1, install-deps.sh
tools/                         agents_map.tsv, skills_map.tsv (selection + exclusions), import_catalog.py
```

## Refreshing the catalog
```bash
for r in affaan-m/everything-claude-code josstei/maestro-orchestrate dsifry/metaswarm \
         DietrichGebert/ponytail JuliusBrussee/caveman; do git clone --depth 1 https://github.com/$r <dir>/${r#*/}; done
python -I tools/import_catalog.py --repos <dir>
```
To add or drop an item, edit `tools/agents_map.tsv` or `tools/skills_map.tsv` (one item per function) and re-run.
Only general content belongs in the catalog: language and framework guidance is generated per repo.

## Origin

The quiet-runner pattern, per-skill token rules and the language rule (chat in the user's language, files in
English) come from the `pdu-fw-dev-env` package (a firmware dev container).
