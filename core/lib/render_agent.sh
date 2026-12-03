#!/usr/bin/env bash
# render_agent.sh - turn a provider-neutral agent (tier/access) into a CLI-native subagent file.
#
# Usage: render_agent.sh <claude|gemini|neutral> <src.md> <dest.md>
#   claude : name, description, tools (Claude tool names by access), model (models.conf, omitted if inherit)
#   gemini : name, description, kind: local, tools (Gemini tool names by access), model only if a full
#            "gemini-*" id is configured (aliases are for -m only; otherwise the session model is inherited)
#   neutral: copy as is (used by agent.sh --agent for any provider, incl. codex)
# Model lookup = resolve_model.sh rules (same files, agent-name lines override tier lines), in one awk pass.
set -euo pipefail
prov="$1"; src="$2"; dest="$3"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$(dirname "$dest")"
[ "$prov" = neutral ] && { cp "$src" "$dest"; exit 0; }
case "$prov" in claude|gemini) ;; *) echo "render_agent: unknown provider $prov" >&2; exit 64;; esac

models=()
for f in "$here/../models.conf" "$HOME/.agents/models.conf" "./.agents/models.conf" "${AGENT_MODELS_FILE:-}"; do
  [ -n "$f" ] && [ -f "$f" ] && models+=("$f")
done

awk -v prov="$prov" -v nm="${#models[@]}" -v src="$src" '
  BEGIN {
    for (i = 1; i <= nm; i++) {
      f = ARGV[i]
      while ((getline line < f) > 0) {
        if (line ~ /^[ \t]*(#|$)/) continue
        n = split(line, w, /[ \t]+/); if (w[1] == "") { for (j = 1; j < n; j++) w[j] = w[j+1] }
        if (w[1] == prov) m[w[2]] = w[3]
      }
      close(f); ARGV[i] = ""
    }
    ARGV[nm + 1] = src; ARGC = nm + 2
  }
  NR == FNR && FNR == 1 && /^---/ { fm = 1; next }
  fm == 1 && /^---/ {
    fm = 2
    if (name == "" || desc == "") { print "render_agent: missing name/description in " src > "/dev/stderr"; exit 65 }
    if (tier == "") tier = "balanced"; if (access == "") access = "write"
    model = (name in m) ? m[name] : m[tier]; if (model == "inherit") model = ""
    print "---"; print "name: " name; print "description: " desc
    if (prov == "claude") {
      t = "Read, Grep, Glob, Bash, WebFetch, WebSearch"
      if (access == "write") t = "Read, Write, Edit, Grep, Glob, Bash, WebFetch, WebSearch"
      print "tools: " t
      if (model != "") print "model: " model
    } else {
      print "kind: local"; print "tools:"
      split("read_file read_many_files list_directory glob grep_search run_shell_command web_fetch web_search", g, " ")
      for (k = 1; k <= 8; k++) print "  - " g[k]
      if (access == "write") { print "  - write_file"; print "  - edit" }
      if (model ~ /^gemini-/) print "model: " model
    }
    print "---"; next
  }
  fm == 1 {
    if (index($0, "name: ") == 1) name = substr($0, 7)
    else if (index($0, "description: ") == 1) desc = substr($0, 14)
    else if (index($0, "tier: ") == 1) tier = substr($0, 7)
    else if (index($0, "access: ") == 1) access = substr($0, 9)
    next
  }
  fm == 2 { print }
' "${models[@]+"${models[@]}"}" > "$dest"
