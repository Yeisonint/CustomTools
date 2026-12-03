#!/usr/bin/env bash
# run_quiet.sh - run a build/test/lint command with minimal console output.
#
# Usage: run_quiet.sh <name> <workdir> <cmd> [args...]
#
#   OK   -> 1 status line + last 3 log lines.
#   FAIL -> exit code, unique error lines (max 15), last lines, probable causes.
#
# Full log: ${RUN_LOG_DIR:-$HOME/.cache/run-logs}/<name>.log
#
# Probable causes come from hint files: every *.txt in ./hints next to this script.
# Hint format, one per line:   <extended regex> :: <message>      (# = comment)
#
# Secrets: if RUN_ENV_FILE (default: <workdir>/.env, then $PWD/.env) exists it is
# sourced, and every value of 6+ chars it defines is masked in the log as <NAME>.
# The env file is never printed.
set -u
if [ $# -lt 3 ]; then
  echo "usage: run_quiet.sh <name> <workdir> <cmd> [args...]" >&2; exit 64
fi
name="$1"; dir="$2"; shift 2
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
hintdir="${RUN_HINT_DIR:-$here/hints}"

envfile="${RUN_ENV_FILE:-}"
if [ -z "$envfile" ]; then
  for f in "$dir/.env" "$PWD/.env"; do [ -f "$f" ] && { envfile="$f"; break; }; done
fi
secret_names=()
if [ -n "$envfile" ] && [ -f "$envfile" ]; then
  set -a; . "$envfile"; set +a
  while IFS= read -r n; do secret_names+=("$n"); done < <(
    sed -nE 's/^[[:space:]]*(export[[:space:]]+)?([A-Za-z_][A-Za-z0-9_]*)=.*/\2/p' "$envfile")
fi

redact() {
  local n v esc
  for n in "${secret_names[@]+"${secret_names[@]}"}"; do
    v="${!n:-}"; [ ${#v} -ge 6 ] || continue
    esc=$(printf '%s' "$v" | sed 's/[][\\.*^$|/&]/\\&/g')
    sed -i "s/$esc/<$n>/g" "$1"
  done
}

logdir="${RUN_LOG_DIR:-$HOME/.cache/run-logs}"; mkdir -p "$logdir"
log="$logdir/$name.log"
start=$(date +%s)
( cd "$dir" && "$@" ) >"$log" 2>&1; rc=$?
secs=$(( $(date +%s) - start ))
redact "$log"

if [ $rc -eq 0 ]; then
  echo "OK [$name] ${secs}s  log: $log"; tail -n 3 "$log" | cut -c1-220; exit 0
fi

echo "FAIL [$name] exit=$rc ${secs}s  log: $log"
echo "--- errors:"
grep -nE '[A-Z][A-Za-z]*(Error|Exception)\b|(^|[^a-z])(error|fatal|FAILED|FAIL|ERROR|undefined reference|No such file|not found|cannot find|Traceback|Exception|BUILD FAILURE|panicked|AssertionError|error\[E[0-9]+\]|error TS[0-9]+)' "$log" \
  | grep -vE 'warning:|-Werror|errors? = 0|0 errors|0 failed' \
  | sed -E "s#$(printf '%s' "$dir" | sed 's/[][\\.*^$|#]/\\&/g')/##g" \
  | cut -c1-220 | awk '!seen[substr($0,index($0,":")+1)]++' | head -n 15
[ -s "$log" ] && { echo "--- last lines:"; tail -n 4 "$log" | cut -c1-220; }

echo "--- probable cause:"
found=0
if [ -d "$hintdir" ]; then
  while IFS= read -r line; do
    case "$line" in ''|'#'*) continue;; esac
    re="${line%% :: *}"; msg="${line#* :: }"
    [ "$re" = "$line" ] && continue
    if grep -qE -- "$re" "$log"; then echo "* $msg"; found=$((found+1)); fi
    [ $found -ge 5 ] && break
  done < <(cat "$hintdir"/*.txt 2>/dev/null)
fi
[ $found -eq 0 ] && echo "* No known pattern: read only the error lines above; open the full log only if they are not enough."
exit $rc
