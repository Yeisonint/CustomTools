#!/usr/bin/env bash
# install-deps.sh - install the third-party tools the toolkit builds on (user scope).
# Commands are the ones documented in each project's README (checked 2026-12). No MCP servers are
# registered by this script: agents are connected through their headless CLIs.
#
# Usage: scripts/install-deps.sh [--recommended] [--caveman] [--graphify] [--ponytail]
#                                [--gemini-cli] [--codex-cli] [--mco] [--ecc] [--claude-mem] [--dry-run]
#   --recommended = --caveman --graphify   (ponytail is already vendored by install.sh as skills + a rule;
#                   --ponytail installs the upstream global skill/plugin instead, e.g. for its hooks)
#   --mco         optional backend for delegate/review --via mco (debate, chain, side-by-side)
#   --ecc         Everything Claude Code, minimal profile, no hooks (its general rules/skills are already vendored)
#   --list        show this help
#
# Requires: node/npx (22.13+ for caveman), uv (graphify). Steps whose prerequisite is missing are skipped.
set -uo pipefail
dry=0; want=()
for a in "$@"; do
  case "$a" in
    --recommended) want+=(caveman graphify);;
    --caveman|--graphify|--ponytail|--gemini-cli|--codex-cli|--mco|--ecc|--claude-mem) want+=("${a#--}");;
    --dry-run) dry=1;;
    -h|--help|--list) sed -n '2,15p' "$0"; exit 0;;
    *) echo "unknown option: $a" >&2; exit 64;;
  esac
done
[ ${#want[@]} -gt 0 ] || { sed -n '2,15p' "$0"; exit 64; }

has() { command -v "$1" >/dev/null 2>&1; }
run() { echo "+ $*"; [ $dry -eq 1 ] || "$@" || echo "  !! failed: $*"; }
need() { has "$1" || { echo "  skip: '$1' not found ($2)"; return 1; }; }
step() { echo; echo "== $1"; }

for t in "${want[@]}"; do
  case "$t" in
  gemini-cli)
    step "Gemini CLI (headless: gemini -p)"
    need npm "install Node.js LTS" && run npm install -g @google/gemini-cli
    echo "  then run 'gemini' once to sign in" ;;
  codex-cli)
    step "Codex CLI (headless: codex exec)"
    need npm "install Node.js LTS" && run npm install -g @openai/codex
    echo "  then: codex login" ;;
  caveman)
    step "caveman (terse output + /caveman-compress for memory files)"
    export DO_NOT_TRACK=1   # skill-only install: no proxy, no Caveman Cloud routing
    need npx "Node.js 22.13+" && run npx -y skills add JuliusBrussee/caveman -g
    has gemini && run gemini extensions install https://github.com/JuliusBrussee/caveman
    echo "  full CLI/proxy (optional, sends usage stats unless 'caveman telemetry off'): npx @caveman-ai/cli@latest" ;;
  graphify)
    step "graphify (knowledge graph of the codebase, used through its CLI; PyPI name: graphifyy)"
    if need uv "https://docs.astral.sh/uv/"; then
      run uv tool install graphifyy
      run graphify install
      has gemini && run graphify install --platform gemini
      has codex && run graphify install --platform codex
    fi
    echo "  per project: 'graphify .' then 'graphify hook install' (rebuild on commit/checkout)"
    echo "  privacy: queries are logged to ~/.cache/graphify-queries.log unless GRAPHIFY_QUERY_LOG_DISABLE=1" ;;
  ponytail)
    step "ponytail (minimal-code skill)"
    need npx "Node.js" && run npx -y skills add DietrichGebert/ponytail --skill ponytail -g -y
    echo "  alternative (Claude Code plugin with hooks): /plugin marketplace add DietrichGebert/ponytail ; /plugin install ponytail@ponytail" ;;
  mco)
    step "MCO (optional orchestration backend; drives the same CLIs, no MCP needed)"
    if need npx "Node.js"; then
      run npx -y @tt-a1i/mco@latest install --agent claude-code --yes
      has mco && run mco doctor --json
    fi ;;
  ecc)
    step "Everything Claude Code (ECC) - minimal profile, no hooks"
    need npx "Node.js" && run npx -y ecc-universal@2.2.3 install --profile minimal --target claude --no-hooks
    echo "  then add only the rule/skill packs you need (rules are always loaded: common + 1 language)."
    echo "  see docs/RESEARCH.md 'ECC' for the packs that complement this toolkit." ;;
  claude-mem)
    step "claude-mem (automatic session memory) - optional"
    echo "  Interactive installer; may open a sign-in / trial checkout; analytics on by default; exposes MCP search tools."
    echo "  Run it yourself when ready:   npx claude-mem install      (then: npx claude-mem telemetry disable)" ;;
  esac
done
echo; echo "done."
