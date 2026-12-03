#!/usr/bin/env bash
# scan_repo.sh - stack-agnostic inventory of a repository, for the agent that decides which stacks to
# generate. It only collects facts (files, manifests, pins, CI, tool configs); it does not decide anything.
#
# Usage: scan_repo.sh [dir]        Output: Markdown sections, bounded (safe to read whole).
set -u
d="${1:-.}"; cd "$d" || { echo "no such dir: $d" >&2; exit 2; }
max=40
files() {  # tracked files if git, else a pruned find
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then git ls-files
  else find . -type d \( -name .git -o -name node_modules -o -name target -o -name build -o -name dist \
       -o -name .venv -o -name venv -o -name __pycache__ -o -name vendor -o -name .gradle \) -prune -o -type f -print \
       | sed 's#^\./##'; fi
}
all="$(files)"
section() { echo; echo "## $1"; }
match() { printf '%s\n' "$all" | grep -E "$1" | head -n "${2:-$max}"; }

echo "# Repository scan: $(pwd)"
echo "files: $(printf '%s\n' "$all" | grep -c .)   date: $(date +%F)"
git rev-parse --is-inside-work-tree >/dev/null 2>&1 && echo "git: branch $(git branch --show-current 2>/dev/null), last commit $(git log -1 --format=%cs 2>/dev/null)"

section "Files by extension (top 25)"
printf '%s\n' "$all" | sed -nE 's#.*/##; s#^[^.]+$#(no ext)#; s#.*\.([A-Za-z0-9_+-]+)$#\1#p' | sort | uniq -c | sort -rn | head -25

section "Top-level directories (file counts)"
printf '%s\n' "$all" | awk -F/ 'NF>1{print $1}' | sort | uniq -c | sort -rn | head -20

section "Build / package manifests"
match '(^|/)(package\.json|tsconfig[^/]*\.json|deno\.jsonc?|pyproject\.toml|setup\.(py|cfg)|requirements[^/]*\.txt|Pipfile|environment\.ya?ml|Cargo\.toml|go\.mod|pom\.xml|build\.gradle(\.kts)?|settings\.gradle(\.kts)?|CMakeLists\.txt|CMakePresets\.json|[^/]*\.cmake|Makefile|GNUmakefile|[^/]*\.mk|meson\.build|SConstruct|BUILD(\.bazel)?|WORKSPACE|MODULE\.bazel|platformio\.ini|west\.yml|sdkconfig|[^/]*\.ioc|[^/]*\.touchgfx|Gemfile|composer\.json|[^/]*\.(csproj|fsproj|vcxproj|sln)|mix\.exs|pubspec\.yaml|Package\.swift|[^/]*\.xcodeproj/[^/]+|build\.sbt|project\.clj|deps\.edn|stack\.yaml|[^/]*\.cabal|Dockerfile[^/]*|docker-compose[^/]*\.ya?ml|compose\.ya?ml|[^/]*\.tf|Chart\.yaml|kustomization\.ya?ml|flake\.nix|default\.nix)$'

section "Lockfiles"
match '(^|/)(package-lock\.json|pnpm-lock\.yaml|yarn\.lock|bun\.lockb?|uv\.lock|poetry\.lock|Pipfile\.lock|Cargo\.lock|go\.sum|Gemfile\.lock|composer\.lock|gradle\.lockfile|packages\.lock\.json|pubspec\.lock|mix\.lock|flake\.lock)$' 20

section "Toolchain / version pins"
for f in $(match '(^|/)(\.nvmrc|\.node-version|\.python-version|\.ruby-version|\.java-version|\.sdkmanrc|\.tool-versions|mise\.toml|\.mise\.toml|rust-toolchain(\.toml)?|global\.json|\.terraform-version|go\.work)$' 15); do
  printf '%s: %s\n' "$f" "$(head -c 160 "$f" | tr '\n' ' ')"; done

section "Lint / format / test tool configs"
match '(^|/)(\.editorconfig|\.clang-format|\.clang-tidy|\.cppcheck|\.eslintrc[^/]*|eslint\.config\.[a-z]+|\.prettierrc[^/]*|prettier\.config\.[a-z]+|biome\.jsonc?|ruff\.toml|\.ruff\.toml|\.flake8|mypy\.ini|\.pylintrc|pytest\.ini|tox\.ini|noxfile\.py|conftest\.py|jest\.config\.[a-z]+|vitest\.config\.[a-z]+|playwright\.config\.[a-z]+|cypress\.config\.[a-z]+|checkstyle[^/]*\.xml|pmd[^/]*\.xml|spotbugs[^/]*\.xml|\.scalafmt\.conf|rustfmt\.toml|\.rustfmt\.toml|clippy\.toml|deny\.toml|\.golangci\.ya?ml|\.rubocop\.yml|phpstan\.neon|\.swiftlint\.yml|\.pre-commit-config\.yaml|sonar-project\.properties|codecov\.ya?ml)$' 30

section "CI / automation"
match '(^|/)(\.github/workflows/[^/]+|\.gitlab-ci\.yml|Jenkinsfile|azure-pipelines\.ya?ml|\.circleci/config\.yml|bitbucket-pipelines\.yml|\.drone\.yml|\.buildkite/[^/]+|Taskfile\.ya?ml|justfile|Justfile)$' 20
echo "(CI steps are the best evidence of the real build/test/lint commands: read them before writing any command.)"

section "Scripts that look like build/test entry points"
match '(^|/)(scripts?|tools|ci|bin)/[^/]*(build|test|lint|check|format|release|ci)[^/]*$' 20

section "Existing agent / AI configuration"
match '(^|/)(CLAUDE\.md|AGENTS\.md|GEMINI\.md|\.claude/.+|\.gemini/.+|\.agents/.+|\.cursor/.+|\.cursorrules|\.github/copilot-instructions\.md|\.windsurf/.+|\.clinerules.*)$' 25

section "Submodules / vendored code"
[ -f .gitmodules ] && grep -E 'path|url' .gitmodules | head -20
match '(^|/)(vendor|third_party|thirdparty|external|extern|deps|Drivers|Middlewares)/' 1 | sed 's#/.*##' | sort -u

section "Docs entry points"
match '(^|/)(README[^/]*|CONTRIBUTING[^/]*|docs/[^/]+\.md)$' 15
