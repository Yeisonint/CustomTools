# Commits (house rule: overrides any other rule, skill or tool default)

- No agent attribution anywhere: no `Co-Authored-By` trailers, no "Generated with ...", no tool, model or
  provider names, no emojis. The commit is the user's.
- Format: `<type>(<optional scope>): <what changed>` - one line, imperative, lowercase start, no period,
  at most 72 characters.
- Types: `feat` new behavior, `fix` bug fix, `refactor` no behavior change, `perf`, `test`, `docs`, `build`
  (deps, build system), `ci`, `chore` (anything else). Breaking change: `feat!:` / `fix!:`.
- Body only when the why is not obvious from the diff: at most 3 short lines after a blank line.
- One logical change per commit. Commit or push only when the user asks.
- Same rules for PR titles and descriptions: short, direct, no attribution.

Examples: `feat(uart): add dma receive`, `fix: handle empty config file`, `refactor(api): split auth module`.
