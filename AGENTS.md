# CustomTools (engine repo)

This repository is an installer, not a project to develop in place. Agents opened here normally do one thing:
install the toolkit into another repository and generate its stack definitions. Use the `setup-repo` skill
(`.agents/skills/setup-repo/SKILL.md`).

- Chat replies: the user's language. Everything written to files: English.
- Layout: `core/` (lib, templates, own skills/agents), `catalog/` (imported general agents/skills/rules with
  licenses), `orchestration/` (headless-CLI delegation), `scripts/` (install), `tools/` (catalog importer).
- Agents talk to other providers only through their headless CLIs (`claude -p`, `gemini -p`, `codex exec`); no MCP.
- Shell scripts must stay POSIX/Git Bash compatible with LF endings; check with `bash -n`.
- Changing the catalog: edit `tools/agents_map.tsv` / `tools/skills_map.tsv` and re-run `tools/import_catalog.py`
  (`python -I`, upstream repos cloned in a scratch dir); keep THIRD_PARTY_NOTICES.md in sync.
- Commits follow `core/rules/commits.md`: `type(scope): what`, one short line, no agent attribution.
- Never read or print secrets; never commit or push without an explicit request.
