#!/usr/bin/env bash
# agent.sh - call one AI coding CLI in headless mode (no MCP): claude -p, gemini -p, codex exec.
#
# Usage: agent.sh <claude|gemini|codex> <read|write> <prompt-file> [--agent NAME] [--model M|TIER]
#                 [--out FILE] [--dir DIR]
#
#   --agent NAME : prepend that agent's instructions (any catalog/toolkit agent) to the prompt and use
#                  its tier when --model is not given. Works the same for every provider.
#   --model      : a tier (fast|balanced|deep) resolved per provider via models.conf, or a model id.
#                  Default: the agent's tier, else "balanced". "inherit" in models.conf = CLI default.
#
#   read  : may read the repo, run git diff/status and use web search/fetch; must not edit files.
#   write : may edit files in the working tree (no commits are requested by our prompts).
# Prompt is sent on stdin. Output goes to --out (default <prompt-file>.<provider>.out); the last 20 lines
# are printed. Exit code = the CLI's exit code.
#
# Per-provider flags (from each CLI's headless docs, 2026-12):
#   claude : -p --output-format text --permission-mode acceptEdits --allowedTools ...    (read: no Edit/Write)
#   gemini : -p --output-format text --approval-mode auto_edit | plan                    (read: plan = read-only)
#   codex  : exec --sandbox workspace-write | read-only -o <out> -
# Override/extend with env: AGENT_CLAUDE_ARGS, AGENT_GEMINI_ARGS, AGENT_CODEX_ARGS (appended), and
# AGENT_GEMINI_WRITE_MODE (default auto_edit; "yolo" also auto-approves shell commands - opt-in only).
set -uo pipefail
kit="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"   # <toolkit>/orchestration/bin -> <toolkit>
LIB_DIR="${TOOLKIT_LIB_DIR:-$kit/lib}"
AGENTS_DIR="${TOOLKIT_AGENTS_DIR:-$kit/agents}"
[ $# -ge 3 ] || { sed -n '2,26p' "$0"; exit 64; }
prov="$1"; mode="$2"; prompt="$3"; shift 3
model=""; out=""; dir="."; agent=""
while [ $# -gt 0 ]; do
  case "$1" in
    --model) model="$2"; shift 2;;
    --agent) agent="$2"; shift 2;;
    --out) out="$2"; shift 2;;
    --dir) dir="$2"; shift 2;;
    *) echo "unknown arg: $1" >&2; exit 64;;
  esac
done
[ -f "$prompt" ] || { echo "prompt not found: $prompt" >&2; exit 66; }
case "$mode" in read|write) ;; *) echo "mode must be read|write" >&2; exit 64;; esac
command -v "$prov" >/dev/null || { echo "$prov CLI not installed / not in PATH" >&2; exit 69; }
prompt="$(cd "$(dirname "$prompt")" && pwd)/$(basename "$prompt")"
[ -n "$out" ] || out="${prompt%.md}.$prov.out"
case "$out" in /*) ;; *) out="$(pwd)/$out";; esac

# agent instructions + tier -> model for this provider
if [ -n "$agent" ]; then
  af="$AGENTS_DIR/$agent.md"
  [ -f "$af" ] || { echo "agent not found: $af (installed agents: ls $AGENTS_DIR)" >&2; exit 66; }
  atier="$(awk 'NR==1&&/^---/{f=1;next} f&&/^---/{exit} f&&/^tier: /{print $2; exit}' "$af")"
  [ -n "$model" ] || model="${atier:-balanced}"
  combined="${prompt%.md}.$agent.prompt.md"
  { echo "# Agent: $agent"; awk 'NR==1&&/^---/{f=1;next} f==1&&/^---/{f=2;next} f==2' "$af"
    echo; echo "# Task"; cat "$prompt"; } > "$combined"
  prompt="$combined"
fi
[ -n "$model" ] || model=balanced
model="$("$LIB_DIR/resolve_model.sh" "$prov" "$model" "$agent")"

read_tools='Read,Grep,Glob,WebFetch,WebSearch,Bash(git diff:*),Bash(git status:*),Bash(git log:*)'
write_tools='Read,Grep,Glob,Edit,Write,Bash'
args=()
case "$prov" in
  claude)
    args=(-p --output-format text)
    if [ "$mode" = write ]; then args+=(--permission-mode acceptEdits --allowedTools "$write_tools")
    else args+=(--allowedTools "$read_tools"); fi
    [ -n "$model" ] && args+=(--model "$model")
    # shellcheck disable=SC2206
    args+=(${AGENT_CLAUDE_ARGS:-})
    run() { claude "${args[@]}" < "$prompt" > "$out" 2>&1; } ;;
  gemini)
    am=plan; [ "$mode" = write ] && am="${AGENT_GEMINI_WRITE_MODE:-auto_edit}"
    args=(-p "Follow the instructions given on stdin." --output-format text --approval-mode "$am")
    [ -n "$model" ] && args+=(-m "$model")
    # shellcheck disable=SC2206
    args+=(${AGENT_GEMINI_ARGS:-})
    run() { gemini "${args[@]}" < "$prompt" > "$out" 2>&1; } ;;
  codex)
    sb=read-only; [ "$mode" = write ] && sb=workspace-write
    args=(exec --sandbox "$sb" -o "$out")
    [ -n "$model" ] && args+=(-m "$model")
    # shellcheck disable=SC2206
    args+=(${AGENT_CODEX_ARGS:-})
    args+=(-)
    # codex writes the final message to -o; progress goes to a side log
    run() { codex "${args[@]}" < "$prompt" > "$out.log" 2>&1; } ;;
  *) echo "unknown provider: $prov (claude|gemini|codex)" >&2; exit 64;;
esac

echo ">> [$prov/$mode] $prov ${args[*]} < $(basename "$prompt")" >&2
start=$(date +%s)
( cd "$dir" && run ); rc=$?
# codex writes its final message with -o; if it did not (old version, early failure), keep its console log as output
[ "$prov" = codex ] && [ ! -s "$out" ] && [ -f "$out.log" ] && cp "$out.log" "$out"
echo "== $prov $mode exit=$rc $(( $(date +%s) - start ))s  output: $out"
tail -n 20 "$out" 2>/dev/null | cut -c1-240
exit $rc
