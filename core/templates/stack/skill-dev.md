---
name: <stack-id>-dev
description: Build, test, lint and check <stack name> code in this repository (<applies_to>). Use when asked to build, compile, test, lint, format or verify <stack name> code here.
---
# <Stack name>: build / test / lint (this repository)

Commands below were verified in this repo on <YYYY-MM-DD> (status per line). Run each through the quiet runner:
`@@LIB@@/run_quiet.sh <stack-id>-<step> <dir> sh -c '<command>'`

| Step | Command | Dir | Status |
|---|---|---|---|
| build | `<command>` | `<dir>` | verified |
| test | `<command>` | `<dir>` | verified |
| single test | `<command with placeholder>` | `<dir>` | verified |
| lint | `<command>` | `<dir>` | unverified: <reason> |
| format check | `<command>` | `<dir>` | verified |
| type check | `<command or n/a>` | `<dir>` | - |

## Conventions to follow here
- <short, repo-specific rules derived from stack.md; link to `.agents/stacks/<stack-id>/stack.md` for the why>

## Token rules
- Do not read READMEs or explore before building; run the command for the step.
- On OK: 1-2 lines. On FAIL: only the runner's "errors" and "probable cause" lines (max ~5 bullets).
- Do not fix code, upgrade tools or change versions unless asked.
