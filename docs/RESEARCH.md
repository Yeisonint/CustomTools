# Research: tools this toolkit builds on (checked 2026-12)

Commands below were taken from each project's README/docs, not from memory. Star counts and benchmark
numbers are self-reported by the projects or third-party directories: treat them as indicative.

## How agents are connected: headless CLIs, not MCP

Every coding CLI has a non-interactive mode that reads the prompt from stdin/flags, uses its own login,
sandbox, context files and skills, and exits with a status code. That is a simpler and more faithful
bridge than an MCP server wrapping another agent: no extra server, no tool-schema tokens, and each agent
runs with its full native setup. `orchestration/bin/agent.sh` uses these flags:

| CLI | Docs | Flags used |
|---|---|---|
| Claude Code | [headless](https://code.claude.com/docs/en/headless) | `-p`, `--output-format text`, `--permission-mode acceptEdits`, `--allowedTools` (read mode: Read/Grep/Glob/git diff), `--model`. Also available: `--append-system-prompt-file`, `--resume`, `--json-schema`, `--bare` (skips hooks/skills/MCP/CLAUDE.md, needs `ANTHROPIC_API_KEY`). |
| Gemini CLI | [headless](https://github.com/google-gemini/gemini-cli/blob/main/docs/cli/headless.md), [cli-reference](https://github.com/google-gemini/gemini-cli/blob/main/docs/cli/cli-reference.md) | `-p` (appended to stdin), `-o text\|json\|stream-json`, `--approval-mode default\|auto_edit\|yolo\|plan` (`--yolo` deprecated), `-m`. Exit codes 0/1/42/53. |
| Codex | [non-interactive](https://learn.chatgpt.com/docs/non-interactive-mode) | `codex exec --sandbox read-only\|workspace-write`, `-o/--output-last-message`, `-m`, `-` (stdin). `--full-auto` is no longer supported. |

Native locations used by the installer instead of MCP/plugins:
- Gemini CLI: skills in `.gemini/skills/` or `.agents/skills/` ([skills](https://github.com/google-gemini/gemini-cli/blob/main/docs/cli/skills.md)); subagents in `.gemini/agents/*.md` with frontmatter `name`, `description` (+ optional `tools`, `model`=inherit by default) ([subagents](https://github.com/google-gemini/gemini-cli/blob/main/docs/core/subagents.md)); `GEMINI.md` with `@file` imports.
- Codex: reads `AGENTS.md` natively (repo root down to cwd; `~/.codex/AGENTS.md` global; 32 KiB default limit) ([AGENTS.md](https://learn.chatgpt.com/codex/agent-configuration/agents-md)); skills in `.agents/skills` up to the repo root and `~/.agents/skills` ([skills](https://learn.chatgpt.com/codex/build-skills)).
- Claude Code: `.claude/skills`, `.claude/agents`, `CLAUDE.md` with `@` imports.

## ECC - Everything Claude Code ([affaan-m/everything-claude-code](https://github.com/affaan-m/everything-claude-code), MIT)

Large harness configuration (72 agents, 328 skills, 99 commands, rules, hooks) for Claude Code with native
Codex plugin and capability-limited adapters for Gemini, Cursor, OpenCode and others.
- Install: `npx ecc-universal@2.2.3 setup` (recommended), plugin `/plugin marketplace add https://github.com/affaan-m/ECC` + `/plugin install ecc@ecc`,
  or minimal: `npx ecc-universal@2.2.3 install --profile minimal --target claude` (`--no-hooks`); Gemini: `./install.sh --profile minimal --target gemini`.
- Multi-model: `/multi-plan`, `/multi-execute`, `/multi-backend`, `/multi-frontend`, `/multi-workflow` require the external
  [ccg-workflow](https://github.com/fengshao1227/ccg-workflow) runtime (MIT), whose `codeagent-wrapper` (Go binary in
  `~/.claude/bin/`) bridges Claude to Codex/Gemini: Claude leads, Codex + Gemini do parallel analysis and cross-review.
  Install `npx ccg-workflow`. `/astra-review` runs the local Codex CLI. MCP is optional in ECC (no bundled MCP enabled by default).
- Caveats: rules are always loaded (start with `common` + one language); loading everything costs tokens; do not stack install methods.

What was taken from ECC: its **general** rules (`rules/common/*`: coding style, code review, development
workflow, git workflow, patterns, performance, security, testing) and stack-agnostic skills (TDD, verification
loop, security review, API design, ADRs, onboarding, migrations, change impact, legacy-style inheritance...),
listed in `tools/skills_map.tsv`. Its per-language rules/reviewers/build-resolvers were **not** imported:
language and framework guidance is generated per target repo (see below), and ECC's language folders are only
a secondary, dated input to that research.

## Language and framework definitions: generated per repo

Prepackaged language packs age quickly and rarely match a repo's real toolchain (pinned versions, vendor
SDKs, CI-only commands, embedded constraints). So CustomTools ships none. The `stack-builder` skill makes the
**main agent** of the session (whichever CLI the user runs) do the following:
1. Inventory the target with `scan_repo.sh`. Manifests, pins, lint configs and CI steps are the ground truth.
2. Propose stacks and have the user confirm them.
3. Research each stack online: current/LTS versions and EOL, official style and tooling guidance, community
   practice from the last 18 months, and security (OWASP/CERT/vendor). It needs at least 3 sources, and conflicts
   are resolved as repo config > official docs > community. Upgrades are listed as advisories, never as rules.
4. Write `.agents/stacks/<id>/`, verify every command with the quiet runner, and mark the rest `unverified: <reason>`.
5. The helper providers from `team.conf` (e.g. Gemini) research the same stack in parallel
   (`stack-assist.sh research`, agent `stack-researcher`). Afterwards they verify the generated files and run
   results independently (`stack-assist.sh verify`, agent `stack-verifier`). Two models with their own search
   tools catch more stale or invented claims than one.
6. Publish with `sync.sh` and set `review_after` (about 6 months) for refreshes.

## General content imported (catalog/)

| Source | Taken | Left out |
|---|---|---|
| [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) (MIT) | complete: rule `.agents/rules/ponytail.md` (always on), skills ponytail, -review, -audit, -debt, -gain, -help | plugin hooks (install upstream with `install-deps.sh --ponytail` if wanted) |
| ECC (MIT) | general rules + 22 general skills, general agents | language/framework rules, skills and agents; hooks; commands |
| [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) (Apache-2.0) | work-pattern skills: investigate-first, lean-build, surgical-patch, safe-refactor, migration, verify-and-stop | the compression engine and hooks (install upstream with `install-deps.sh --caveman`) |
| [dsifry/metaswarm](https://github.com/dsifry/metaswarm) (MIT) | plan-review-gate, design-review-gate, self-reflect; general agents | beads/MCP-dependent tooling |
| [josstei/maestro-orchestrate](https://github.com/josstei/maestro-orchestrate) (Apache-2.0) | general specialist agents (e.g. coder, debugger, architect) | its MCP-based agent loading |

Duplicates were resolved by function (one agent or skill per job); every decision is recorded in `tools/*_map.tsv`.

## Orchestration of several AI providers

| Project | What it is | Why / why not |
|---|---|---|
| **headless CLIs via `agent.sh`** (this toolkit) | `claude -p` / `gemini -p` / `codex exec` with per-role permissions | **Default.** No extra dependency, no MCP. |
| [fengshao1227/ccg-workflow](https://github.com/fengshao1227/ccg-workflow) (MIT) | Claude leads; Codex + Gemini via `codeagent-wrapper`; `/multi-*` commands used by ECC | Alternative if you want ready-made slash commands inside Claude Code. |
| **[mco-org/mco](https://github.com/mco-org/mco)** (MIT) | CLI that runs selected agent CLIs (claude, gemini, codex, opencode, qwen, copilot, cursor, ...) in parallel or in a chain; `mco run` (write) / `mco review` (read-only); `--chain`, `--debate --synthesize`, `--agent alias=provider:model`; config `.mcorc.json` / `~/.mco/config.json`; installs an `mco-cli` skill into Claude Code | **Optional backend** (`--via mco`): also drives CLIs (not MCP); adds debate/chain/side-by-side. It has no built-in "role" concept, so roles (orchestrator/coder/reviewer) are implemented here by `orchestration/bin/delegate.sh` and `review.sh`. It does not isolate parallel writers: briefs must have disjoint `--target-paths`. |
| [josstei/maestro-orchestrate](https://github.com/josstei/maestro-orchestrate) | 39 specialist agents for Gemini CLI/Claude/Codex/Qwen | Heavier, opinionated; alternative if you want a ready-made specialist roster. |
| [dsifry/metaswarm](https://github.com/dsifry/metaswarm) | Self-improving multi-agent framework, TDD gates | Alternative; more process than needed to start. |
| [Luxuzhou/agent-fleet](https://github.com/Luxuzhou/agent-fleet) | Claude architects, Gemini designs, Codex codes | Same idea as our roles, less mature. |
| [zetbrush/multiagents](https://github.com/zetbrush/multiagents) | Agent teams over MCP | Rejected: MCP bridge between agents. |

## Token saving and code quality

| Project | Install (used by `scripts/install-deps.sh`) | Role here | Caveats |
|---|---|---|---|
| **[JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman)** | `npx skills add JuliusBrussee/caveman -g`; Gemini: `gemini extensions install https://github.com/JuliusBrussee/caveman` | terse chat output (`/caveman`, `/ultracave`, `/megacave`), `/caveman-compress` for CLAUDE.md/AGENTS.md, `/caveman-stats` | Usage stats on by default (`DO_NOT_TRACK=1`); full CLI/proxy auto mode can route to Caveman Cloud - we install the skill only. Real savings on full sessions are much lower than the headline (prose only; [one review](https://dev.to/andrew-ooo/caveman-review-the-claude-code-skill-that-cuts-65-of-tokens-2boe)). |
| **[Graphify-Labs/graphify](https://github.com/Graphify-Labs/graphify)** (PyPI `graphifyy`) | `uv tool install graphifyy`, `graphify install`, `graphify install --platform gemini` | knowledge graph of the codebase (tree-sitter, ~40 languages, offline for code): `graphify query/explain/path`, `GRAPH_REPORT.md`, `graphify hook install` | Queries logged to `~/.cache/graphify-queries.log`; docs/PDFs/images use an LLM; `.h` ambiguity needs `.graphifyrc`. Beware look-alike packages (only `graphifyy` is official). |
| **[DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail)** (MIT) | `npx skills add DietrichGebert/ponytail --skill ponytail -g -y` or plugin `/plugin marketplace add DietrichGebert/ponytail` | minimal code: YAGNI, stdlib before custom, native before deps; `/ponytail-review`, `/ponytail-audit` | Can under-build when a bespoke component is really needed; install only from the official repo/npm (no `.exe`/`.dll` copies). |

How they combine: graphify reduces **exploration** input, caveman reduces **output** and always-loaded
**memory files**, ponytail reduces **generated code**, and `core/lib/run_quiet.sh` (pattern taken from the
`pdu-fw-dev-env` package) keeps **build logs** out of the context. See `core/skills/token-diet`.

## Memory and context

| Project | Role | Notes |
|---|---|---|
| [oraios/serena](https://github.com/oraios/serena) | MCP server with LSP symbol tools (find/replace symbol, references) for 40+ languages plus cross-session memories | **Not installed by default** (it is an MCP server). Useful as a code tool, not as an agent bridge; add it by hand if wanted. `uv tool install -p 3.13 serena-agent`; Claude: `claude mcp add --scope user serena -- serena start-mcp-server --context claude-code --project-from-cwd`. GPL-3.0 app (fine for local use). |
| [thedotmack/claude-mem](https://github.com/thedotmack/claude-mem) | automatic capture of sessions into SQLite + Chroma, injects context at session start | Optional. Installer can open sign-in/trial checkout; analytics on by default; Gemini support unclear. |
| `.agents/state/` (this toolkit) | provider-neutral NOW.md / DECISIONS.md / task briefs | **Default.** Plain files every CLI reads (`core/skills/handoff`). |
| graphify (CLI) | structural context: `GRAPH_REPORT.md`, `graphify query/explain/path` | **Default.** Used through its CLI/skill, not its optional MCP server. |
| ECC `continuous-learning-v2`, `strategic-compact` | learned "instincts", compaction hints | Optional via ECC. |

## Skill/agent collections consulted

- [hesreallyhim/awesome-claude-code](https://github.com/hesreallyhim/awesome-claude-code) - curated list (skills, hooks, subagents, MCP).
- [0xfurai/claude-code-subagents](https://vibed-lab-agents.pages.dev/agent/0xfurai-claude-code-subagents) - per-language expert subagents; consulted, not imported (stacks are generated per repo).
- [Everything Claude Code](https://github.com/Struis112/everything-claude-code) - per-language rule folders.
- [kodustech/awesome-agent-skills](https://github.com/kodustech/awesome-agent-skills) - software-engineering skills.

## Gemini CLI context

`GEMINI.md` supports `@file.md` imports (relative/absolute), and `.gemini/settings.json` accepts
`"context": {"fileName": ["GEMINI.md", "AGENTS.md"]}` ([docs](https://github.com/google-gemini/gemini-cli/blob/main/docs/cli/gemini-md.md)).
Skills are installed natively (`.agents/skills`, see above) and also listed in AGENTS.md.
