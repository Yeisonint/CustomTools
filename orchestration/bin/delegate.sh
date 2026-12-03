#!/usr/bin/env bash
# delegate.sh - send a task brief to the coder provider (write mode).
#
# Usage: delegate.sh <brief.md> [--coder claude|gemini|codex] [--model M] [--via cli|mco] [--dry-run]
#                    [-- <extra mco args>]
#
# Backends (no MCP in either):
#   cli (default) : agent.sh -> the provider's own headless CLI (claude -p / gemini -p / codex exec)
#   mco           : mco run --providers <coder> --execution-mode write --target-paths <scope>
# Coder default: brief "coder:" > --coder > $ORCH_CODER > "coder" in .agents/team.conf. ORCH_VIA (cli).
#
# The brief header (first lines, "key: value") must contain:
#   id:    T-001
#   stack: <stack-id>      (a generated stack in .agents/stacks/; selects <stack-id>-coder, else generic "coder")
#   scope: src/a.rs,src/b  (comma-separated paths the coder may touch)
# Optional: coder: gemini   model: <fast|balanced|deep or a model id> (default: the coder agent's tier)
#
# Prompt = coder role + house rules (.agents/rules/{ponytail,code-comments}.md) + coder agent body + brief, saved as <id>.prompt.md.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
kit="$(cd "$here/../.." && pwd)"
AGENTS_DIR="${TOOLKIT_AGENTS_DIR:-$kit/agents}"
LIB_DIR="${TOOLKIT_LIB_DIR:-$kit/lib}"

[ $# -ge 1 ] || { sed -n '2,19p' "$0"; exit 64; }
team() { awk -v k="$1" '$1==k{print $2; exit}' .agents/team.conf 2>/dev/null || true; }
brief="$1"; shift
[ -f "$brief" ] || { echo "brief not found: $brief" >&2; exit 66; }
coder=""; model=""; via="${ORCH_VIA:-cli}"; dry=0; extra=()
while [ $# -gt 0 ]; do
  case "$1" in
    --coder) coder="$2"; shift 2;;
    --model) model="$2"; shift 2;;
    --via) via="$2"; shift 2;;
    --dry-run) dry=1; shift;;
    --) shift; extra=("$@"); break;;
    *) echo "unknown arg: $1" >&2; exit 64;;
  esac
done

field() { sed -nE "1,20s/^$1:[[:space:]]*(.*[^[:space:]])[[:space:]]*\$/\1/p" "$brief" | head -n1; }
id="$(field id)"; stack="$(field stack)"; scope="$(field scope)"
[ -n "$(field coder)" ] && coder="$(field coder)"
[ -n "$coder" ] || coder="${ORCH_CODER:-$(team coder)}"; [ -n "$coder" ] || coder=claude
[ -n "$model" ] || model="$(field model)"
[ -n "$id" ] && [ -n "$scope" ] || { echo "brief header needs id: and scope: lines (and stack: when one exists)" >&2; exit 65; }

coder_agent="coder"; [ -n "$stack" ] && [ -f "$AGENTS_DIR/$stack-coder.md" ] && coder_agent="$stack-coder"
[ -n "$stack" ] && [ "$coder_agent" = coder ] && echo "note: no '$stack-coder' agent (run the stack-builder skill); using generic coder" >&2
agent_file="$AGENTS_DIR/$coder_agent.md"
[ -f "$agent_file" ] || { echo "coder agent not installed: $agent_file" >&2; exit 66; }

dir="$(dirname "$brief")"
prompt="$dir/$id.prompt.md"
report="$dir/$id.report.md"
{
  echo "# Role: coder (provider: $coder)"
  echo "You are the implementer in a multi-agent team. The orchestrator planned this task;"
  echo "implement it exactly, then verify. Do not commit or push."
  echo "You may ONLY modify these paths: ${scope//,/ }"
  echo "Quiet runner for builds/tests: $LIB_DIR/run_quiet.sh <name> <dir> sh -c '<cmd>'"
  [ -n "$stack" ] && echo "Stack definition and verified commands: .agents/stacks/$stack/ (skill $stack-dev)"
  echo "When done, write your report (format below) to: $report"
  echo
  for r in ponytail code-comments; do [ -f .agents/rules/$r.md ] && { sed '/^<!-- source:/d' .agents/rules/$r.md; echo; }; done
  awk 'BEGIN{f=0} /^---[[:space:]]*$/ && f<2 {f++; next} f>=2' "$agent_file"   # body without frontmatter
  echo
  echo "# Task brief"
  cat "$brief"
} > "$prompt"

case "$via" in
  cli)
    if [ $dry -eq 1 ]; then echo "[dry] $here/agent.sh $coder write $prompt ${model:+--model $model}"; exit 0; fi
    before="$(git status --porcelain 2>/dev/null || true)"
    # model: brief/flag value (tier or id), else the coder agent's tier, resolved per provider by agent.sh
    if [ -z "$model" ]; then model="$(awk 'NR==1&&/^---/{f=1;next} f&&/^---/{exit} f&&/^tier: /{print $2; exit}' "$agent_file")"; fi
    rc=0; "$here/agent.sh" "$coder" write "$prompt" ${model:+--model "$model"} --out "$dir/$id.$coder.out" || rc=$?
    # scope check (the CLI sandbox is per provider; this catches writes outside the brief)
    after="$(git status --porcelain 2>/dev/null || true)"
    outside="$(comm -13 <(printf '%s\n' "$before" | sort) <(printf '%s\n' "$after" | sort) | sed -E 's/^.. //' \
      | while read -r f; do ok=0; IFS=, ; for s in $scope; do case "$f" in "$s"|"$s"/*) ok=1;; esac; done; unset IFS
                            [ $ok -eq 0 ] && [ "${f#.agents/state/}" = "$f" ] && echo "$f"; done || true)"
    [ -n "$outside" ] && { echo "!! changed outside scope:"; echo "$outside" | sed 's/^/   /'; }
    exit $rc ;;
  mco)
    command -v mco >/dev/null || { echo "mco not installed: npx @tt-a1i/mco@latest install" >&2; exit 69; }
    args=(run --repo . --file "$prompt" --providers "$coder" --execution-mode write --target-paths "$scope")
    if [ -n "$model" ]; then m="$("$LIB_DIR/resolve_model.sh" "$coder" "$model" "$coder_agent")"; [ -n "$m" ] && args+=(--agent "coder=$coder:$m"); fi
    [ $dry -eq 1 ] && args+=(--dry-run --json)
    echo ">> mco ${args[*]} ${extra[*]+"${extra[*]}"}" >&2
    exec mco "${args[@]}" "${extra[@]+"${extra[@]}"}" ;;
  *) echo "--via must be cli or mco" >&2; exit 64;;
esac
