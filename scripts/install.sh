#!/usr/bin/env bash
# install.sh - install the general (stack-agnostic) toolkit into a repository or the user profile.
# Language/framework definitions are NOT shipped: after installing, the main agent runs the `stack-builder`
# skill inside the target repo (the `setup-repo` skill of CustomTools drives the whole flow).
#
# Usage:
#   scripts/install.sh --project <dir> [options]
#   scripts/install.sh --user [options]
# Options:
#   --providers claude,gemini,codex   CLIs used with this repo (default: those found in PATH). Native files:
#                                     claude -> .claude/{skills,agents} + CLAUDE.md; gemini -> .gemini/agents + GEMINI.md;
#                                     codex -> AGENTS.md + .agents/skills (AGENTS.md and .agents/skills are always written)
#   --orchestrator P --coder P --reviewers P,Q
#                                     roles saved in .agents/team.conf. Defaults: orchestrator = first provider,
#                                     coder = another provider if any, reviewers = all providers
#   --helpers P,Q                     providers that research and verify stacks with the main agent
#                                     (default: every provider except the orchestrator; "none" to disable)
#   --catalog auto|all|none|<cat,...> general agents (catalog/INDEX.md); auto = planning,build,testing,review,security
#   --agents <name,...>               extra catalog agents by name
#   --skills all|none|<name,...>      imported general skills (default: all)
#   --chat-lang <language>            language for chat replies (files are always English)
#   --list | --dry-run | --uninstall
#
# Written (R = project dir, or $HOME with --user):
#   R/.agents/toolkit/   lib (runner, scan, sync, render, models), orchestration, agents (neutral), templates, MANIFEST
#   R/.agents/skills/    skills (Gemini CLI, Codex)      R/.claude/skills/  same skills (Claude Code)
#   R/.agents/rules/     general rules                     R/.claude/agents, R/.gemini/agents: rendered agents
#   R/.agents/team.conf, R/.agents/models.conf (created if missing), R/.agents/state/, R/.agents/stacks/ (generated later)
#   context blocks (<!-- customtools:begin/end -->): AGENTS.md, CLAUDE.md, GEMINI.md (project) or the global files (user)
set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CAT="$SRC/catalog"
usage() { sed -n '2,29p' "$0"; }

mode=""; target=""; providers=""; orchestrator=""; coder=""; reviewers=""; helpers=""
catalog="auto"; extra_agents=""; skills_sel="all"; chat_lang="the user's language"; dry=0; uninstall=0
while [ $# -gt 0 ]; do
  case "$1" in
    --project) mode=project; target="$2"; shift 2;;
    --user) mode=user; shift;;
    --providers) providers="$2"; shift 2;;
    --orchestrator) orchestrator="$2"; shift 2;;
    --coder) coder="$2"; shift 2;;
    --reviewers) reviewers="$2"; shift 2;;
    --helpers) helpers="$2"; shift 2;;
    --catalog) catalog="$2"; shift 2;;
    --agents) extra_agents="$2"; shift 2;;
    --skills) skills_sel="$2"; shift 2;;
    --chat-lang) chat_lang="$2"; shift 2;;
    --dry-run) dry=1; shift;;
    --uninstall) uninstall=1; shift;;
    --list)
      echo -n "agent categories: "; for c in "$CAT/agents/"*/; do printf '%s(%s) ' "$(basename "$c")" "$(ls "$c" | wc -l)"; done; echo
      echo "skills: $(ls "$SRC/core/skills" "$CAT/skills" | grep -v ':$' | grep . | tr '\n' ' ')"
      echo "rules:  $(ls "$SRC/core/rules" "$CAT/rules" | grep -v ':$' | grep . | sed 's/\.md$//' | tr '\n' ' ')"; exit 0;;
    -h|--help) usage; exit 0;;
    *) echo "unknown option: $1" >&2; exit 64;;
  esac
done
[ -n "$mode" ] || { usage; exit 64; }
if [ "$mode" = project ]; then
  [ -d "$target" ] || { echo "no such dir: $target" >&2; exit 66; }
  root="$(cd "$target" && pwd)"
else root="$HOME"; fi
kit="$root/.agents/toolkit"; lib="$kit/lib"; orch="$kit/orchestration"; kagents="$kit/agents"; tpl="$kit/templates"
manifest="$kit/MANIFEST"
# Paths written into skills/context files: repo-relative in a project (portable when committed), absolute for --user.
if [ "$mode" = project ]; then tp=".agents"; else tp="$root/.agents"; fi

# ---------- uninstall ----------
ctx_all=("$root/AGENTS.md" "$root/CLAUDE.md" "$root/GEMINI.md" "$root/.claude/CLAUDE.md" "$root/.gemini/GEMINI.md" "$root/.codex/AGENTS.md")
if [ $uninstall -eq 1 ]; then
  [ -f "$manifest" ] || { echo "nothing recorded in $manifest" >&2; exit 0; }
  while IFS= read -r p; do [ -n "$p" ] || continue; case "$p" in /*) ;; *) p="$root/$p";; esac; [ -e "$p" ] && rm -rf "$p"; done < "$manifest"
  for f in "${ctx_all[@]}"; do
    [ -f "$f" ] && grep -q 'customtools:begin' "$f" || continue
    sed -i '/<!-- customtools:begin -->/,/<!-- customtools:end -->/d' "$f"
    sed -i -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$f"           # drop the trailing blank lines the block left
    if [ -s "$f" ] && grep -q '[^[:space:]]' "$f"; then echo "  block removed: $f"; else rm -f "$f"; echo "  removed (empty): $f"; fi
  done
  rm -rf "$kit"
  for d in "$root/.agents/rules" "$root/.agents/skills" "$root/.claude/agents" "$root/.claude/skills" "$root/.gemini/agents" \
           "$root/.claude" "$root/.gemini"; do [ -d "$d" ] && rmdir "$d" 2>/dev/null || true; done
  echo "uninstalled. Kept: .agents/stacks, .agents/state, .agents/team.conf, .agents/models.conf, .mcorc.json"; exit 0
fi

# ---------- providers and roles ----------
if [ -z "$providers" ]; then
  for p in claude gemini codex; do command -v "$p" >/dev/null 2>&1 && providers="${providers:+$providers,}$p"; done
fi
[ -n "$providers" ] || { echo "no AI CLI found (claude, gemini, codex): pass --providers" >&2; exit 69; }
IFS=, read -r -a plist <<< "$providers"
for p in "${plist[@]}"; do case "$p" in claude|gemini|codex) ;; *) echo "unknown provider: $p" >&2; exit 64;; esac; done
has_prov() { case ",$providers," in *",$1,"*) return 0;; esac; return 1; }
orchestrator="${orchestrator:-${plist[0]}}"
if [ -z "$coder" ]; then coder="$orchestrator"; for p in "${plist[@]}"; do [ "$p" != "$orchestrator" ] && { coder="$p"; break; }; done; fi
reviewers="${reviewers:-$providers}"
if [ -z "$helpers" ]; then helpers="$(printf '%s
' "${plist[@]}" | grep -vx "$orchestrator" | paste -sd, - || true)"; fi

# ---------- selection ----------
case "$catalog" in
  auto) cats="planning build testing review security";;
  all)  cats="$(ls "$CAT/agents" | tr '\n' ' ')";;
  none) cats="";;
  *)    cats="${catalog//,/ }";;
esac
sel_agents=("$SRC/core/agents/"*.md)
for f in "$CAT/agents/"*/*.md; do
  c="$(basename "$(dirname "$f")")"; n="$(basename "$f" .md)"
  case " $cats " in *" $c "*) sel_agents+=("$f"); continue;; esac
  case ",$extra_agents," in *",$n,"*) sel_agents+=("$f");; esac
done
sel_skills=("$SRC/core/skills/"*/)
for s in "$CAT/skills/"*/; do
  n="$(basename "$s")"
  case "$skills_sel" in all) sel_skills+=("$s");; none) ;; *) case ",$skills_sel," in *",$n,"*) sel_skills+=("$s");; esac;; esac
done

echo "CustomTools -> $root"
echo "  providers: $providers | orchestrator: $orchestrator | coder: $coder | reviewers: $reviewers | helpers: ${helpers:-none}"
echo "  agents: ${#sel_agents[@]} | skills: ${#sel_skills[@]} | rules: $(ls "$SRC/core/rules" "$CAT/rules" | grep -c '\.md$')"
[ $dry -eq 1 ] && { echo "(dry run: nothing written)"; exit 0; }

# ---------- engine ----------
mkdir -p "$lib/hints" "$orch" "$kagents" "$tpl" "$root/.agents/rules" "$root/.agents/state/tasks" "$root/.agents/stacks"
: > "$manifest"
record() { local p; for p in "$@"; do printf '%s\n' "${p#"$root/"}"; done >> "$manifest"; }
subst() { sed -i -e "s#@@LIB@@#$tp/toolkit/lib#g" -e "s#@@ORCH@@#$tp/toolkit/orchestration#g" -e "s#@@AGENTS@@#$tp/toolkit/agents#g" \
                 -e "s#@@SKILLS@@#$tp/skills#g" -e "s#@@TEMPLATES@@#$tp/toolkit/templates#g" -e "s#@@CHAT_LANG@@#$chat_lang#g" "$1"; }
cp "$SRC/core/lib/"*.sh "$lib/"; cp "$SRC/core/hints/"*.txt "$lib/hints/"
cp "$SRC/core/models.conf" "$kit/models.conf"
rm -rf "${orch:?}"/*; cp -R "$SRC/orchestration/bin" "$SRC/orchestration/templates" "$orch/"
rm -rf "${tpl:?}"/*; cp -R "$SRC/core/templates/stack" "$tpl/"
chmod +x "$lib/"*.sh "$orch/bin/"*.sh
printf '%s\n' "$SRC" > "$kit/SOURCE"
[ -f "$root/.agents/models.conf" ] || cp "$SRC/core/models.conf" "$root/.agents/models.conf"
cat > "$root/.agents/team.conf" <<EOF
# team.conf - AI providers used with this repo and their roles (written by install.sh; edit, then run
# .agents/toolkit/lib/sync.sh to re-render). delegate.sh/review.sh read coder/reviewers, stack-assist.sh reads
# helpers (providers that research and verify stacks with the main agent; "none" = main agent alone).
providers    $providers
orchestrator $orchestrator
coder        $coder
reviewers    $reviewers
helpers      ${helpers:-none}
EOF
if [ "$mode" = project ] && [ ! -f "$root/.mcorc.json" ]; then cp "$SRC/orchestration/mcorc.json" "$root/.mcorc.json"; fi

# ---------- rules ----------
# house rules (core/rules) are copied last; on conflict they override catalog rules (stated in each file)
for r in "$CAT/rules/"*.md "$SRC/core/rules/"*.md; do cp "$r" "$root/.agents/rules/"; record "$root/.agents/rules/$(basename "$r")"; done

# ---------- commit attribution off (house rule commits.md) ----------
if has_prov claude && [ "$mode" = project ]; then
  cs="$root/.claude/settings.json"
  ours='{\n  "includeCoAuthoredBy": false,\n  "attribution": { "commit": "", "pr": "" }\n}\n'
  if [ ! -f "$cs" ] || [ "$(cat "$cs")" = "$(printf "$ours")" ]; then
    mkdir -p "$root/.claude"; printf "$ours" > "$cs"; record "$cs"
  elif ! grep -q -e '"attribution"' -e '"includeCoAuthoredBy"' "$cs"; then
    echo "  note: add \"attribution\": {\"commit\": \"\", \"pr\": \"\"} to $cs to stop Claude's commit trailer (file left untouched)"
  fi
fi

# ---------- skills ----------
skill_dirs=("$root/.agents/skills"); has_prov claude && skill_dirs+=("$root/.claude/skills")
for s in "${sel_skills[@]}"; do
  n="$(basename "$s")"
  for d in "${skill_dirs[@]}"; do
    rm -rf "${d:?}/$n"; mkdir -p "$d/$n"; cp -R "${s%/}/." "$d/$n/"
    find "$d/$n" -type f -name '*.md' | while read -r f; do subst "$f"; done
    record "$d/$n"
  done
done

# ---------- agents (neutral + per provider) ----------
export AGENT_MODELS_FILE="$root/.agents/models.conf"
for a in "${sel_agents[@]}"; do
  n="$(basename "$a")"
  "$lib/render_agent.sh" neutral "$a" "$kagents/$n"; subst "$kagents/$n"
  if has_prov claude; then "$lib/render_agent.sh" claude "$kagents/$n" "$root/.claude/agents/$n"; record "$root/.claude/agents/$n"; fi
  if has_prov gemini; then "$lib/render_agent.sh" gemini "$kagents/$n" "$root/.gemini/agents/$n"; record "$root/.gemini/agents/$n"; fi
done

# ---------- context files ----------
T="$SRC/core/templates"; tmpd="$(mktemp -d)"; trap 'rm -rf "$tmpd"' EXIT
render() { cp "$1" "$2"; subst "$2"; }
upsert_block() { # file body
  local file="$1" body="$2" tmp; mkdir -p "$(dirname "$file")"; touch "$file"; tmp="$(mktemp)"
  if grep -q '<!-- customtools:begin -->' "$file"; then
    awk -v bf="$body" '/<!-- customtools:begin -->/{print; while((getline l < bf)>0) print l; skip=1; next}
                       /<!-- customtools:end -->/{skip=0} !skip{print}' "$file" > "$tmp"
  else { cat "$file"; [ -s "$file" ] && echo; echo '<!-- customtools:begin -->'; cat "$body"; echo '<!-- customtools:end -->'; } > "$tmp"; fi
  mv "$tmp" "$file"; echo "  context: $file"
}
render "$T/AGENTS.block.md" "$tmpd/agents"
if [ "$mode" = project ]; then
  upsert_block "$root/AGENTS.md" "$tmpd/agents"
  if has_prov claude; then render "$T/CLAUDE.block.md" "$tmpd/claude"; upsert_block "$root/CLAUDE.md" "$tmpd/claude"; fi
  if has_prov gemini; then render "$T/GEMINI.block.md" "$tmpd/gemini"; upsert_block "$root/GEMINI.md" "$tmpd/gemini"; fi
else
  if has_prov claude; then render "$T/CLAUDE.block.md" "$tmpd/c"; { cat "$tmpd/agents"; echo; grep -v '^@' "$tmpd/c"; } > "$tmpd/claude"; upsert_block "$HOME/.claude/CLAUDE.md" "$tmpd/claude"; fi
  if has_prov gemini; then render "$T/GEMINI.block.md" "$tmpd/g"; { cat "$tmpd/agents"; echo; grep -v '^@' "$tmpd/g"; } > "$tmpd/gemini"; upsert_block "$HOME/.gemini/GEMINI.md" "$tmpd/gemini"; fi
  if has_prov codex; then upsert_block "$HOME/.codex/AGENTS.md" "$tmpd/agents"; fi
fi

# ---------- stacks already generated in this repo + index ----------
"$lib/sync.sh"
if [ "$mode" = project ]; then
  echo "done. Next: open the main agent in $root and run the 'stack-builder' skill (or CustomTools' setup-repo skill)."
else
  echo "done (user scope: general skills/agents/rules only). Stacks are per repo: install with --project and run 'stack-builder' there."
fi
if [ "$mode" = project ]; then echo "tip: add '.agents/state/' and 'graphify-out/' to .gitignore unless the team wants them versioned."; fi
exit 0
