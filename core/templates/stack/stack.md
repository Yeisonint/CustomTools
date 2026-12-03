---
id: <stack-id>                 # lowercase-hyphen, e.g. "cpp-embedded", "python-fastapi", "typescript-react"
kind: language | framework | toolchain | platform
applies_to: [<path globs where this stack lives, e.g. firmware/**, apps/web/**>]
versions: {<tool>: "<version found in the repo>", ...}
current: {<tool>: "<latest stable / LTS found online> (<date checked>)", ...}
researched: YYYY-MM-DD
review_after: YYYY-MM-DD       # researched + 6 months, or sooner if a major release is imminent
generated_by: <provider/model of the main agent>
assisted_by: [<helper providers that researched in parallel, or none>]
verified_by: {<provider>: approve | changes-requested | skipped, ...}
status: verified | partially-verified | unverified
---
# <Stack name> in this repository

## What the repo actually uses
- Build: <system + how it is invoked (from CI/scripts)>
- Tests: <framework, location, how CI runs them>
- Lint/format: <tools + config files present>
- Conventions observed: <naming, layout, error handling, patterns seen in the code>

## Current practice (online research, see SOURCES.md)
- <recommendation> - <why it applies here> [S1]
- ...

## Advisories (not applied automatically)
- <e.g. "toolchain X is EOL since <date>; upgrade path: ..."> [S3]

## Decisions
- <conflict between sources or between source and repo config, and the choice made: repo config wins, then official docs>
- <helper finding rejected, with a one-line reason>

## Open questions
- <claims a helper reported that could not be confirmed from a primary source; never used as rules>
