#!/usr/bin/env python3
"""Import general (stack-agnostic) agents, skills and rules into catalog/.

Usage:
    python -I tools/import_catalog.py --repos <dir with cloned repos> [--out catalog]

<dir> must contain shallow clones of: everything-claude-code, maestro-orchestrate, metaswarm,
claude-code-subagents, ponytail, caveman (see README "Refreshing the catalog").
Selections and dedup decisions: tools/agents_map.tsv (agents) and tools/skills_map.tsv (skills, rules).

Agents are rewritten to the provider-neutral format (rendered per CLI by scripts/install.sh):
    name, description, tier (fast|balanced|deep), access (read|write), category, source
Skills keep their SKILL.md frontmatter (name, description); a source comment and an adaptation note are
inserted after it. Rules are plain Markdown with the same header.
"""
from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

SOURCES = {  # key: (folder, agents subdir, repo, license)
    "ecc": ("everything-claude-code", "agents", "affaan-m/everything-claude-code", "MIT"),
    "maestro": ("maestro-orchestrate", "src/agents", "josstei/maestro-orchestrate", "Apache-2.0"),
    "meta": ("metaswarm", "agents", "dsifry/metaswarm", "MIT"),
    "furai": ("claude-code-subagents", "agents", "0xfurai/claude-code-subagents", "MIT"),
    "ponytail": ("ponytail", "", "DietrichGebert/ponytail", "MIT"),
    "caveman": ("caveman", "", "JuliusBrussee/caveman", "Apache-2.0"),
}
TIER_BY_MODEL = {"haiku": "fast", "sonnet": "balanced", "inherit": "balanced", "": "balanced",
                 "opus": "deep", "fable": "deep"}
WRITE_TOOLS = re.compile(r"\b(Edit|Write|MultiEdit|NotebookEdit|write_file|edit|replace)\b")
FEATURE_BLOCK = re.compile(r"<!-- @feature [^>]*-->.*?<!-- @end-feature -->\s*", re.S)
NOTE_AGENT = ("> Imported from {repo} ({lic}). If this text mentions tools, skills, commands or files that are not "
              "available in this project, skip that step and continue; the project's AGENTS.md rules take precedence.\n\n")
NOTE_SKILL = ("> Imported from {repo} ({lic}). Steps that need tools, plugins, hooks, MCP servers, scripts or folders "
              "that are not available here (e.g. `.beads/`, plugin commands) are optional: skip them. To spawn a "
              "reviewer or helper agent, use this CLI's native subagents or "
              "`.agents/toolkit/orchestration/bin/agent.sh <provider> <read|write> <prompt.md> --agent <name>`."
              "{extra}\n\n")
EXTRA = {"caveman": " \"Native Core\" / \"Core safety\" mean the project's AGENTS.md rules."}


def split_frontmatter(text: str) -> tuple[list[str], str]:
    lines = text.lstrip("﻿").splitlines()
    while lines and not lines[0].strip():
        lines.pop(0)
    indent = len(lines[0]) - len(lines[0].lstrip()) if lines else 0
    if indent:
        lines = [l[indent:] if l.startswith(" " * indent) else l for l in lines]
    if not lines or lines[0].strip() != "---":
        return [], "\n".join(lines)
    end = next(i for i in range(1, len(lines)) if lines[i].strip() == "---")
    return lines[1:end], "\n".join(lines[end + 1:])


def field(fm: list[str], key: str) -> str:
    for i, line in enumerate(fm):
        m = re.match(rf"^{re.escape(key)}:\s*(.*)$", line)
        if not m:
            continue
        val = m.group(1).strip()
        if val in ("|", ">", "|-", ">-", ""):
            block = []
            for nxt in fm[i + 1:]:
                if nxt and not nxt.startswith((" ", "\t")):
                    break
                block.append(nxt.strip())
            return "\n".join(block).strip()
        return val.strip().strip('"').strip("'")
    return ""


def clean_description(desc: str) -> str:
    desc = re.split(r"<example>|\n\s*\n", desc)[0]
    return re.sub(r"\s+", " ", desc).strip()


def rows(tsv: Path) -> list[list[str]]:
    return [l.split("\t") for l in tsv.read_text(encoding="utf-8").splitlines() if l.strip() and not l.startswith("#")]


def header(src: str, path: str, commits: dict) -> str:
    _, _, repo, lic = SOURCES[src]
    return f"<!-- source: {repo} {lic} {path}@{commits[src]} -->\n"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--repos", required=True, type=Path)
    ap.add_argument("--out", default=Path(__file__).resolve().parent.parent / "catalog", type=Path)
    args = ap.parse_args()
    tools = Path(__file__).resolve().parent
    commits = {}
    for key, (folder, *_rest) in SOURCES.items():
        repo = args.repos / folder
        if not repo.is_dir():
            sys.exit(f"missing clone: {repo}")
        commits[key] = subprocess.run(["git", "-C", str(repo), "rev-parse", "--short", "HEAD"],
                                      capture_output=True, text=True, check=True).stdout.strip()
    if args.out.exists():
        shutil.rmtree(args.out)
    index = []

    # ---------- agents ----------
    seen = set()
    for name, src, srcname, category, tier, access, _auto in rows(tools / "agents_map.tsv"):
        if name in seen:
            sys.exit(f"duplicate agent: {name}")
        seen.add(name)
        folder, sub, repo, lic = SOURCES[src]
        path = args.repos / folder / sub / f"{srcname}.md"
        fm, body = split_frontmatter(path.read_text(encoding="utf-8"))
        desc = clean_description(field(fm, "description"))
        model = field(fm, "model").lower()
        if tier == "-":
            tier = "balanced" if model.startswith("claude-") else TIER_BY_MODEL.get(model, "balanced")
        if access == "-":
            tl = field(fm, "tools.claude") or field(fm, "tools")
            access = "write" if (not tl or WRITE_TOOLS.search(tl)) else "read"
        body = FEATURE_BLOCK.sub("", body).strip() + "\n"
        out = args.out / "agents" / category / f"{name}.md"
        out.parent.mkdir(parents=True, exist_ok=True)
        meta = ["---", f"name: {name}", f"description: {json.dumps(desc, ensure_ascii=False)}", f"tier: {tier}",
                f"access: {access}", f"category: {category}",
                f'source: "{repo} {lic} {sub}/{srcname}.md@{commits[src]}"', "---", ""]
        out.write_text("\n".join(meta) + NOTE_AGENT.format(repo=repo, lic=lic) + body, encoding="utf-8", newline="\n")
        index.append(("agent", category, name, f"{tier}/{access}", repo, desc))

    # ---------- skills and rules ----------
    for name, kind, src, path, desc in rows(tools / "skills_map.tsv"):
        folder, _, repo, lic = SOURCES[src]
        note = NOTE_SKILL.format(repo=repo, lic=lic, extra=EXTRA.get(src, ""))
        srcp = args.repos / folder / path
        if kind == "rule":
            _, body = split_frontmatter(srcp.read_text(encoding="utf-8"))
            out = args.out / "rules" / f"{name}.md"
            out.parent.mkdir(parents=True, exist_ok=True)
            out.write_text(header(src, path, commits) + body.strip() + "\n", encoding="utf-8", newline="\n")
            first = next((l.strip("# ").strip() for l in body.splitlines() if l.strip()), name)
            index.append(("rule", "rules", name, "-", repo, first))
            continue
        dest = args.out / "skills" / name
        if kind == "skill":
            shutil.copytree(srcp, dest)
            skill = dest / "SKILL.md"
            fm, body = split_frontmatter(skill.read_text(encoding="utf-8"))
        elif kind == "skill-from-file":
            dest.mkdir(parents=True)
            skill = dest / "SKILL.md"
            _, body = split_frontmatter(srcp.read_text(encoding="utf-8"))
            fm = [f"name: {name}", f"description: {json.dumps(desc, ensure_ascii=False)}"]
        else:
            sys.exit(f"unknown kind {kind}")
        if field(fm, "name") != name:
            fm = [l for l in fm if not l.startswith("name:")]
            fm.insert(0, f"name: {name}")
        skill.write_text("---\n" + "\n".join(fm) + "\n---\n" + header(src, path, commits) + note + body.strip() + "\n",
                         encoding="utf-8", newline="\n")
        index.append(("skill", "skills", name, "-", repo, clean_description(field(fm, "description"))))

    # ---------- licenses ----------
    lic_dir = args.out / "licenses"
    if lic_dir.exists():
        shutil.rmtree(lic_dir)
    lic_dir.mkdir(parents=True)
    used = {r[4] for r in index}
    for folder, _, repo, _ in SOURCES.values():
        if repo not in used:
            continue
        for f in ("LICENSE", "LICENSE-MIT", "NOTICE"):
            p = args.repos / folder / f
            if p.is_file():
                shutil.copy(p, lic_dir / f"{repo.replace('/', '__')}.{f}")

    index.sort()
    n = {k: sum(1 for r in index if r[0] == k) for k in ("agent", "skill", "rule")}
    lines = ["# Catalog (general, stack-agnostic)", "",
             f"{n['agent']} agents, {n['skill']} skills, {n['rule']} rules imported and deduplicated by function "
             "(decisions: `tools/agents_map.tsv`, `tools/skills_map.tsv`; licenses: `catalog/licenses/`).",
             "Language/framework content is not here: it is generated per target repo by the `stack-builder` skill.",
             "Agent models are not fixed: `tier` maps to a model per provider in `core/models.conf`.", "",
             "| kind | group | name | tier/access | source | description |", "|---|---|---|---|---|---|"]
    for k, g, nm, ta, r, d in index:
        lines.append(f"| {k} | {g} | `{nm}` | {ta} | {r} | {d[:110].replace('|', '/')} |")
    (args.out / "INDEX.md").write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    print(f"catalog: {n['agent']} agents, {n['skill']} skills, {n['rule']} rules -> {args.out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
