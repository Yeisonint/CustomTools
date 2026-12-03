#!/usr/bin/env bash
# stack-assist.sh - let helper providers research or verify a stack in parallel (headless CLIs, read-only).
#
# Usage: stack-assist.sh research|verify <stack-id> [--providers p,q] [--dry-run]
#   research: brief .agents/state/tasks/stack-<id>-research.md -> stack-<id>-research.<provider>.md (agent stack-researcher)
#   verify:   brief .agents/state/tasks/stack-<id>-verify.md   -> stack-<id>-verify.<provider>.md   (agent stack-verifier)
# Helpers: --providers > $STACK_HELPERS > "helpers" in .agents/team.conf > providers except the orchestrator.
# Briefs come from <toolkit>/templates/stack/{research,verify}-brief.md (filled in by the main agent).
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ $# -ge 2 ] || { sed -n '2,9p' "$0"; exit 64; }
phase="$1"; id="$2"; shift 2
case "$phase" in research|verify) ;; *) echo "phase must be research or verify" >&2; exit 64;; esac
team() { awk -v k="$1" '$1==k{print $2; exit}' .agents/team.conf 2>/dev/null || true; }
helpers="${STACK_HELPERS:-$(team helpers)}"; dry=0
while [ $# -gt 0 ]; do
  case "$1" in
    --providers) helpers="$2"; shift 2;;
    --dry-run) dry=1; shift;;
    *) echo "unknown arg: $1" >&2; exit 64;;
  esac
done
if [ -z "$helpers" ] && [ -z "$(team helpers)" ]; then
  orch="$(team orchestrator)"
  helpers="$(team providers | tr ',' '\n' | grep -vx "${orch:-none}" | paste -sd, - || true)"
fi
[ "$helpers" = none ] && helpers=""
[ -n "$helpers" ] || { echo "no helper providers (helpers: none, or only the orchestrator in team.conf): main agent works alone"; exit 0; }

dir=.agents/state/tasks; brief="$dir/stack-$id-$phase.md"
[ -f "$brief" ] || { echo "brief not found: $brief (copy templates/stack/$phase-brief.md and fill it)" >&2; exit 66; }
agent="stack-researcher"; [ "$phase" = verify ] && agent="stack-verifier"

IFS=, read -r -a plist <<< "$helpers"
if [ $dry -eq 1 ]; then for p in "${plist[@]}"; do echo "[dry] $here/agent.sh $p read $brief --agent $agent"; done; exit 0; fi
pids=()
for p in "${plist[@]}"; do
  "$here/agent.sh" "$p" read "$brief" --agent "$agent" --out "$dir/stack-$id-$phase.$p.md" > "$dir/stack-$id-$phase.$p.status" 2>&1 &
  pids+=($!)
done
rc=0; for pid in "${pids[@]}"; do wait "$pid" || rc=1; done
for p in "${plist[@]}"; do
  out="$dir/stack-$id-$phase.$p.md"
  if [ "$phase" = verify ]; then
    v="$(grep -Eo 'VERDICT: *(approve|changes-requested)' "$out" 2>/dev/null | tail -n1 || true)"
    echo "$p: ${v:-no verdict} ($out)"
  else
    n="$(grep -cE '^[-*]? *S[0-9]+:' "$out" 2>/dev/null || true)"
    echo "$p: ${n:-0} sources ($out)"
  fi
done
exit $rc
