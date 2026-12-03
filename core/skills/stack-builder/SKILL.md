---
name: stack-builder
description: Detect the languages, frameworks and toolchains this repository uses, research current practices online, and generate or refresh repo-specific definitions for each one (dev skill with verified commands, coder and reviewer agents, error hints, cited sources) in .agents/stacks/. Use when setting up the toolkit in a repo, when a new language/framework appears, when a stack's review_after date has passed, or when the user asks to refresh stack guidance.
---
# Stack builder (repo-specific, researched, verified)

Nothing language- or framework-specific ships with the toolkit: every stack definition is created here,
from this repo's evidence plus current online sources. Roles:
- **Main agent** (the CLI the user is talking to): asks, decides, merges, writes the files, runs the commands.
- **Helpers** (`helpers` in `.agents/team.conf`, e.g. gemini, codex): research each stack in parallel and
  verify the result independently, read-only, through `@@ORCH@@/bin/stack-assist.sh`. If `helpers` is `none`,
  the main agent works alone and says so in the report.

Output per stack, provider-neutral (templates in `@@TEMPLATES@@/stack/`):
```
.agents/stacks/<stack-id>/
  stack.md                     facts, versions, current practice, advisories, decisions (frontmatter: dates, status)
  skills/<stack-id>-dev/SKILL.md  verified build/test/lint/format commands for THIS repo
  agents/<stack-id>-coder.md   implementer rules (tier/access, no vendor model)
  agents/<stack-id>-reviewer.md   only if the stack has real failure modes worth a dedicated checklist
  hints.txt                    regex :: probable cause, for run_quiet.sh
  SOURCES.md                   every source with URL, date and what it was used for
```
Publish with `@@LIB@@/sync.sh` (renders agents for each provider, installs skills/hints, updates AGENTS.md).

## 1. Inventory (facts, no opinions)
1. `@@LIB@@/scan_repo.sh .` (bounded output; read it whole).
2. Read only what defines the stack: manifests, lockfile headers, toolchain pins, CI workflow steps, lint/format
   configs, build scripts. CI steps are the ground truth for commands.
3. Sample conventions from 3-5 representative source files per stack (naming, error handling, layout, tests).
   The `inherit-legacy-style` skill describes how to extract implicit conventions.

## 2. Propose the stack list and confirm
- One stack per language/framework/toolchain with meaningful code or config. Merge when they always go together
  (e.g. a framework and its language in one app); split when the same language has different rules in different
  places (e.g. embedded firmware vs. host tools). Give each an id and `applies_to` globs.
- Skip vendored/generated code (e.g. `vendor/`, `Drivers/`, generated GUI code) except as constraints.
- Show the list (id, evidence, versions, applies_to) and **ask the user to confirm** before researching.
  Existing `.agents/stacks/<id>` with a future `review_after` are kept unless the user asks to refresh.

## 3. Research each stack online (main agent + helpers in parallel)
1. For each stack, fill `@@TEMPLATES@@/stack/research-brief.md` into `.agents/state/tasks/stack-<id>-research.md`.
2. Start the helpers as a background command: `@@ORCH@@/bin/stack-assist.sh research <id>`
   (one `stack-<id>-research.<provider>.md` per helper). Several stacks may run at once.
3. Do your own research meanwhile (questions below), then merge with the helpers' notes:
   - a claim enters only with a source; if you and a helper disagree, open the primary source yourself;
   - a helper's claim you could not confirm goes to stack.md "Open questions", not into rules;
   - record who found each source in the `Found by` column of SOURCES.md.

Questions to answer, citing every claim in SOURCES.md (URL, publisher, date):
1. **Versions**: latest stable/LTS and end-of-life status vs. the versions in the repo; breaking changes and
   deprecations between them that affect code written today.
2. **Official guidance**: official docs, style guide, recommended compiler/linter/formatter settings, official
   testing approach for the build system the repo uses.
3. **Current community practice** (prefer sources updated in the last 18 months): widely cited guidelines,
   maintainers' recommendations, common pitfalls; public agent rule/skill collections (e.g. ECC `rules/<lang>`)
   are a secondary input only - check their date, license and fit before using an idea.
4. **Security**: OWASP/CERT/vendor guidance and known dangerous APIs or patterns for this stack.
5. **Domain constraints** visible in the repo (embedded/real-time, regulated, UI framework rules, generated code).
Rules: primary sources first; at least 3 independent sources per stack; record conflicts and resolve them as
**repo config > official docs > community**; never recommend upgrades as rules - list them under Advisories;
no invented flags or commands.

## 4. Write the definitions
- Fill the templates; keep `stack.md` <= 120 lines, the coder rules 8-15 concrete checkable bullets, the dev skill
  table limited to commands that exist for this repo.
- **Verify every command** with `@@LIB@@/run_quiet.sh <stack-id>-<step> <dir> sh -c '<cmd>'`. Mark each line
  `verified`, or `unverified: <reason>` (missing toolchain, hardware, secret). Set `status` in stack.md.
- `hints.txt`: patterns from the real error output of these tools (5-15 lines).
- Rules must respect the house rules (`.agents/rules/ponytail.md`, `code-comments.md`, `commits.md`): e.g. no
  coder rule that asks for doc comments beyond one line per function, even if a style guide recommends it.

## 4b. Independent verification by the helpers
1. Fill `@@TEMPLATES@@/stack/verify-brief.md` into `.agents/state/tasks/stack-<id>-verify.md`, including the
   run summary (command, dir, exit code, up to 3 error lines per step from the quiet runner).
2. `@@ORCH@@/bin/stack-assist.sh verify <id>` -> one `VERDICT` line per helper.
3. Fix every blocker/major finding that comes with evidence (re-run the affected commands); reject the rest with
   a one-line reason in stack.md "Decisions". If you fixed blockers, run the verification once more.
4. Write the result into stack.md frontmatter: `assisted_by`, `verified_by: {<provider>: approve|changes-requested}`.
   Do not publish a stack with an open blocker; tell the user instead.

## 5. Publish and report
1. `@@LIB@@/sync.sh` -> renders `<stack-id>-coder/-reviewer` for claude/gemini (per team.conf), installs the dev
   skill into `.agents/skills` and `.claude/skills`, the hints into the runner, and lists the stacks in AGENTS.md.
2. Report to the user: stacks created/refreshed, verified vs. unverified commands, helper verdicts and what was
   changed because of them, advisories, review_after dates.
3. Add one line per stack to `.agents/state/DECISIONS.md`.

## Refresh
Re-run steps 3-5 (with the helpers) for one stack when its `review_after` date passed, its major version changed in the repo, or the
user asks. Keep the stack id; overwrite the files; note what changed in DECISIONS.md.
