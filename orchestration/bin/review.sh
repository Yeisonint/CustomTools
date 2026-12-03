#!/usr/bin/env bash
# review.sh - read-only cross review of a delegated task by one or more providers, in parallel.
#
# Usage: review.sh <brief.md> [--providers claude,gemini,codex] [--via cli|mco] [--dry-run]
#                  [-- <extra mco args>]
#
# Backends (no MCP): cli (default, agent.sh in read mode, providers run in parallel) or mco review.
# Reviewers: --providers > $ORCH_REVIEWERS > "reviewers" in .agents/team.conf. ORCH_VIA (cli).
# Outputs: <id>.review.<provider>.out next to the brief; a one-line verdict per provider is printed.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ $# -ge 1 ] || { sed -n '2,10p' "$0"; exit 64; }
brief="$1"; shift
[ -f "$brief" ] || { echo "brief not found: $brief" >&2; exit 66; }
team_rev="$(awk '$1=="reviewers"{print $2; exit}' .agents/team.conf 2>/dev/null || true)"
providers="${ORCH_REVIEWERS:-${team_rev:-claude}}"; via="${ORCH_VIA:-cli}"; dry=0; extra=()
while [ $# -gt 0 ]; do
  case "$1" in
    --providers) providers="$2"; shift 2;;
    --via) via="$2"; shift 2;;
    --dry-run) dry=1; shift;;
    --) shift; extra=("$@"); break;;
    *) echo "unknown arg: $1" >&2; exit 64;;
  esac
done
field() { sed -nE "1,20s/^$1:[[:space:]]*(.*[^[:space:]])[[:space:]]*\$/\1/p" "$brief" | head -n1; }
id="$(field id)"; scope="$(field scope)"
[ -n "$id" ] && [ -n "$scope" ] || { echo "brief header needs id: and scope:" >&2; exit 65; }

dir="$(dirname "$brief")"
prompt="$dir/$id.review-prompt.md"
{
  echo "# Role: reviewer (read-only: do not modify any file)"
  echo "Review the uncommitted changes in: ${scope//,/ }"
  echo "Use: git diff -- ${scope//,/ }   (and git status for new files)."
  echo "Check them against the acceptance criteria of the brief below."
  echo "Report ONLY real problems, most severe first, max 10, each as:"
  echo "  - [severity: blocker|major|minor] file:line - problem - concrete fix"
  echo "Last line exactly: VERDICT: approve   or   VERDICT: changes-requested"
  echo "No style nitpicks a formatter would fix. No rewrites of working code."
  echo
  cat "$brief"
} > "$prompt"

case "$via" in
  cli)
    IFS=, read -r -a plist <<< "$providers"
    if [ $dry -eq 1 ]; then for p in "${plist[@]}"; do echo "[dry] $here/agent.sh $p read $prompt --agent reviewer"; done; exit 0; fi
    pids=()
    for p in "${plist[@]}"; do
      # the "reviewer" agent supplies the checklist and its tier (model resolved per provider)
      "$here/agent.sh" "$p" read "$prompt" --agent reviewer --out "$dir/$id.review.$p.out" > "$dir/$id.review.$p.status" 2>&1 &
      pids+=($!)
    done
    rc=0; for pid in "${pids[@]}"; do wait "$pid" || rc=1; done
    for p in "${plist[@]}"; do
      v="$(grep -Eo 'VERDICT: *(approve|changes-requested)' "$dir/$id.review.$p.out" 2>/dev/null | tail -n1 || true)"
      echo "$p: ${v:-no verdict (see $dir/$id.review.$p.out)}"
    done
    exit $rc ;;
  mco)
    command -v mco >/dev/null || { echo "mco not installed: npx @tt-a1i/mco@latest install" >&2; exit 69; }
    args=(review --repo . --file "$prompt" --providers "$providers" --target-paths "$scope")
    [ $dry -eq 1 ] && args+=(--dry-run --json)
    echo ">> mco ${args[*]} ${extra[*]+"${extra[*]}"}" >&2
    exec mco "${args[@]}" "${extra[@]+"${extra[@]}"}" ;;
  *) echo "--via must be cli or mco" >&2; exit 64;;
esac
