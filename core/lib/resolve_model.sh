#!/usr/bin/env bash
# resolve_model.sh - print the model a provider should use for a tier or agent (empty = CLI default).
#
# Usage: resolve_model.sh <claude|gemini|codex> <fast|balanced|deep|model-id> [agent-name]
#   - an agent-name line in models.conf wins over the tier line;
#   - a value that is not a tier name is treated as an explicit model id and printed as is.
# Files read in order (later wins): <this dir>/../models.conf, ~/.agents/models.conf,
#   ./.agents/models.conf, $AGENT_MODELS_FILE.
set -u
prov="${1:?provider}"; want="${2:?tier or model}"; agent="${3:-}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
case "$want" in fast|balanced|deep) ;; *) printf '%s\n' "$want"; exit 0;; esac
files=("$here/../models.conf" "$HOME/.agents/models.conf" "./.agents/models.conf" "${AGENT_MODELS_FILE:-}")
model=""; amodel=""
for f in "${files[@]}"; do
  [ -n "$f" ] && [ -f "$f" ] || continue
  while read -r p k m _; do
    case "$p" in ''|'#'*) continue;; esac
    [ "$p" = "$prov" ] || continue
    [ "$k" = "$want" ] && model="$m"
    [ -n "$agent" ] && [ "$k" = "$agent" ] && amodel="$m"
  done < "$f"
done
[ -n "$amodel" ] && model="$amodel"
[ "$model" = inherit ] && model=""
printf '%s\n' "$model"
