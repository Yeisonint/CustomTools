# Catalog (general, stack-agnostic)

58 agents, 37 skills, 9 rules imported and deduplicated by function (decisions: `tools/agents_map.tsv`, `tools/skills_map.tsv`; licenses: `catalog/licenses/`).
Language/framework content is not here: it is generated per target repo by the `stack-builder` skill.
Agent models are not fixed: `tier` maps to a model per provider in `core/models.conf`.

| kind | group | name | tier/access | source | description |
|---|---|---|---|---|---|
| agent | build | `api-designer` | balanced/read | josstei/maestro-orchestrate | API design specialist for endpoint design, request/response contracts, and API versioning strategies. Use when |
| agent | build | `code-simplifier` | balanced/write | affaan-m/everything-claude-code | Simplifies and refines code for clarity, consistency, and maintainability while preserving behavior. Focus on  |
| agent | build | `coder` | balanced/write | josstei/maestro-orchestrate | Implementation specialist for writing clean, well-structured code following established patterns and SOLID pri |
| agent | build | `debugger` | balanced/read | josstei/maestro-orchestrate | Debugging specialist for root cause analysis, investigating defects, and tracing execution flow. Use when enco |
| agent | build | `integration-engineer` | balanced/write | josstei/maestro-orchestrate | Integration engineering specialist for B2B/API integration, ETL between systems, message brokers, and EDI/flat |
| agent | build | `mechanical-coder` | fast/write | dsifry/metaswarm | Small, fully specified, behaviour-preserving edits (test expectations, fixtures, generated files, citations, c |
| agent | build | `mobile-engineer` | balanced/write | josstei/maestro-orchestrate | Mobile engineering specialist for iOS, Android, React Native, and Flutter feature work. Use when the task requ |
| agent | build | `performance-optimizer` | balanced/write | affaan-m/everything-claude-code | Performance analysis and optimization specialist. Use PROACTIVELY for identifying bottlenecks, optimizing slow |
| agent | build | `prompt-engineer` | balanced/write | josstei/maestro-orchestrate | Prompt engineering specialist for LLM prompt design, few-shot and chain-of-thought structuring, eval harnesses |
| agent | build | `refactor-cleaner` | balanced/write | affaan-m/everything-claude-code | Dead code cleanup and consolidation specialist. Use PROACTIVELY for removing unused code, duplicates, and refa |
| agent | data-ml | `analytics-engineer` | balanced/write | josstei/maestro-orchestrate | Analytics engineering specialist for event tracking implementation, analytics schemas, conversion funnels, A/B |
| agent | data-ml | `data-engineer` | balanced/write | josstei/maestro-orchestrate | Data engineering specialist for schema design, query optimization, ETL pipelines, and data modeling. Use when  |
| agent | data-ml | `ml-engineer` | balanced/write | josstei/maestro-orchestrate | Machine learning engineering specialist for designing, training, evaluating, and shipping production ML models |
| agent | data-ml | `mle-reviewer` | balanced/read | affaan-m/everything-claude-code | Production machine-learning engineering reviewer for data contracts, feature pipelines, training reproducibili |
| agent | data-ml | `mlops-engineer` | balanced/write | josstei/maestro-orchestrate | MLOps specialist for model registry, CI/CD for models, deployment, monitoring, and drift detection. Use when t |
| agent | data-ml | `rag-pipeline-reviewer` | balanced/read | affaan-m/everything-claude-code | Reviews RAG (Retrieval-Augmented Generation) pipelines for retrieval quality, chunking strategy, embedding cho |
| agent | design-docs | `a11y-architect` | balanced/write | affaan-m/everything-claude-code | Accessibility Architect specializing in WCAG 2.2 compliance for Web and Native platforms. Use PROACTIVELY when |
| agent | design-docs | `design-system-engineer` | balanced/write | josstei/maestro-orchestrate | Design system engineering specialist for design tokens, component API contracts, theming architecture, CSS arc |
| agent | design-docs | `i18n-specialist` | balanced/write | josstei/maestro-orchestrate | Internationalization specialist for i18n architecture, string extraction, locale management, pluralization rul |
| agent | design-docs | `seo-specialist` | balanced/read | affaan-m/everything-claude-code | SEO specialist for technical SEO audits, on-page optimization, structured data, Core Web Vitals, and content/k |
| agent | design-docs | `technical-writer` | balanced/write | josstei/maestro-orchestrate | Technical writing specialist for documentation, API references, and architectural diagrams. Use when the task  |
| agent | design-docs | `ux-designer` | balanced/write | josstei/maestro-orchestrate | UX designer for user flow design, interaction patterns, wireframe descriptions, and usability evaluation. Use  |
| agent | ops | `cloud-architect` | balanced/read | josstei/maestro-orchestrate | Cloud architecture specialist for AWS, GCP, and Azure topology design, IaC patterns, multi-region resilience,  |
| agent | ops | `database-administrator` | balanced/read | josstei/maestro-orchestrate | Database administration specialist for RDBMS schema review, query tuning, index strategy, and migration safety |
| agent | ops | `devops-engineer` | balanced/write | josstei/maestro-orchestrate | DevOps specialist for CI/CD pipelines, containerization, deployment automation, and infrastructure configurati |
| agent | ops | `homelab-architect` | balanced/read | affaan-m/everything-claude-code | Designs home and small-lab network plans from hardware inventory, goals, and operator experience level, with s |
| agent | ops | `network-architect` | balanced/read | affaan-m/everything-claude-code | Designs enterprise or multi-site network architecture from requirements, using existing network skills for foc |
| agent | ops | `network-config-reviewer` | balanced/read | affaan-m/everything-claude-code | Reviews router and switch configurations for security, correctness, stale references, risky change-window comm |
| agent | ops | `network-troubleshooter` | balanced/read | affaan-m/everything-claude-code | Diagnoses network connectivity, routing, DNS, interface, and policy symptoms with a read-only OSI-layer workfl |
| agent | ops | `observability-engineer` | balanced/write | josstei/maestro-orchestrate | Observability engineering specialist for metrics, logs, traces, OpenTelemetry instrumentation, dashboards, and |
| agent | ops | `platform-engineer` | balanced/write | josstei/maestro-orchestrate | Platform engineering specialist for internal developer platforms, paved paths, golden templates, and self-serv |
| agent | ops | `release-manager` | balanced/write | josstei/maestro-orchestrate | Release management specialist for release notes, changelogs, version bumps, release checklists, and rollout co |
| agent | ops | `site-reliability-engineer` | balanced/read | josstei/maestro-orchestrate | Site reliability engineering specialist for SLOs, error budgets, capacity planning, runbooks, and postmortems. |
| agent | planning | `architect` | deep/read | affaan-m/everything-claude-code | Software architecture specialist for system design, scalability, and technical decision-making. Use PROACTIVEL |
| agent | planning | `citation-checker` | fast/read | dsifry/metaswarm | Mechanical check of every citation in a research report (file:line, ranges, doc section/line refs, bead ids, c |
| agent | planning | `code-architect` | balanced/read | affaan-m/everything-claude-code | Designs feature architectures by analyzing existing codebase patterns and conventions, then providing implemen |
| agent | planning | `code-explorer` | balanced/read | affaan-m/everything-claude-code | Deeply analyzes existing codebase features by tracing execution paths, mapping architecture layers, and docume |
| agent | planning | `deep-researcher` | deep/read | dsifry/metaswarm | Read-only research for brainstorming, design and planning of user-facing features, new major capabilities and  |
| agent | planning | `design-reviewer` | deep/read | dsifry/metaswarm | Design review gate reviewer. The role (PM, Architect, Designer, Security, UX or CTO) is passed in the prompt.  |
| agent | planning | `docs-lookup` | fast/read | affaan-m/everything-claude-code | When the user asks how to use a library, framework, or API or needs up-to-date code examples, use Context7 MCP |
| agent | planning | `plan-reviewer` | deep/read | dsifry/metaswarm | Plan review gate adversarial reviewer. The role (Feasibility, Completeness or Scope & Alignment) is passed in  |
| agent | planning | `planner` | deep/read | affaan-m/everything-claude-code | Expert planning specialist for complex features and refactoring. Use PROACTIVELY when users request feature im |
| agent | planning | `product-manager` | balanced/write | josstei/maestro-orchestrate | Product management specialist for requirements gathering, PRDs, user stories, feature prioritization, and comp |
| agent | planning | `spec-miner` | deep/write | affaan-m/everything-claude-code | Extracts behavioral specs from existing codebases for OpenSpec. Produces flat Requirement and Invariant blocks |
| agent | review | `agent-evaluator` | balanced/read | affaan-m/everything-claude-code | Evaluates agent output against 5-axis quality rubric (accuracy, completeness, clarity, actionability, concisen |
| agent | review | `comment-analyzer` | fast/read | affaan-m/everything-claude-code | Analyze code comments for accuracy, completeness, maintainability, and comment rot risk. |
| agent | review | `commit-reviewer` | balanced/read | affaan-m/everything-claude-code | Reviews a staged diff and drafts a Conventional Commits-compliant message matching the repository's actual his |
| agent | review | `silent-failure-hunter` | balanced/read | affaan-m/everything-claude-code | Review code for silent failures, swallowed errors, bad fallbacks, and missing error propagation. |
| agent | review | `type-design-analyzer` | balanced/read | affaan-m/everything-claude-code | Analyze type design for encapsulation, invariant expression, usefulness, and enforcement. |
| agent | security | `compliance-reviewer` | balanced/read | josstei/maestro-orchestrate | Legal and regulatory compliance specialist for privacy auditing, GDPR/CCPA compliance, cookie consent implemen |
| agent | security | `healthcare-reviewer` | deep/read | affaan-m/everything-claude-code | Reviews healthcare application code for clinical safety, CDSS accuracy, PHI compliance, and medical data integ |
| agent | security | `opensource-forker` | fast/write | affaan-m/everything-claude-code | Fork any project for open-sourcing. Copies files, strips secrets and credentials (20+ patterns), replaces inte |
| agent | security | `opensource-packager` | fast/write | affaan-m/everything-claude-code | Generate complete open-source packaging for a sanitized project. Produces CLAUDE.md, setup.sh, README.md, LICE |
| agent | security | `opensource-sanitizer` | balanced/read | affaan-m/everything-claude-code | Verify an open-source fork is fully sanitized before release. Scans for leaked secrets, PII, internal referenc |
| agent | security | `security-reviewer` | balanced/read | affaan-m/everything-claude-code | Security vulnerability detection and remediation specialist. Use PROACTIVELY after writing code that handles u |
| agent | testing | `pr-test-analyzer` | balanced/read | affaan-m/everything-claude-code | Review pull request test coverage quality and completeness, with emphasis on behavioral coverage and real bug  |
| agent | testing | `tdd-guide` | balanced/write | affaan-m/everything-claude-code | Test-Driven Development specialist enforcing write-tests-first methodology. Use PROACTIVELY when writing new f |
| agent | testing | `tester` | balanced/write | josstei/maestro-orchestrate | Testing specialist for unit tests, integration tests, test coverage analysis, and TDD workflows. Use when the  |
| rule | rules | `code-review` | - | affaan-m/everything-claude-code | Code Review Standards |
| rule | rules | `coding-style` | - | affaan-m/everything-claude-code | Coding Style |
| rule | rules | `development-workflow` | - | affaan-m/everything-claude-code | Development Workflow |
| rule | rules | `git-workflow` | - | affaan-m/everything-claude-code | Git Workflow |
| rule | rules | `patterns` | - | affaan-m/everything-claude-code | Common Patterns |
| rule | rules | `performance` | - | affaan-m/everything-claude-code | Performance Optimization |
| rule | rules | `ponytail` | - | DietrichGebert/ponytail | Ponytail, lazy senior dev mode |
| rule | rules | `security` | - | affaan-m/everything-claude-code | Security Guidelines |
| rule | rules | `testing` | - | affaan-m/everything-claude-code | Testing Requirements |
| skill | skills | `ai-regression-testing` | - | affaan-m/everything-claude-code | Regression testing strategies for AI-assisted development. Sandbox-mode API testing without database dependenc |
| skill | skills | `api-design` | - | affaan-m/everything-claude-code | REST API design patterns including resource naming, status codes, pagination, filtering, error responses, vers |
| skill | skills | `architecture-decision-records` | - | affaan-m/everything-claude-code | Capture architectural decisions as numbered ADR markdown files in docs/adr/ with context, alternatives conside |
| skill | skills | `change-impact` | - | affaan-m/everything-claude-code | Perform evidence-backed impact analysis before changing code, data, interfaces, or governance documents, then  |
| skill | skills | `codebase-onboarding` | - | affaan-m/everything-claude-code | Analyze an unfamiliar codebase and generate a structured onboarding guide with architecture map, key entry poi |
| skill | skills | `context-and-decisions` | - | affaan-m/everything-claude-code | Govern stable domain context with a narrowly scoped CONTEXT.md when needed, and route hard-to-reverse decision |
| skill | skills | `contract-first` | - | affaan-m/everything-claude-code | Coordinate frontend/backend or service-to-service work through one authoritative machine-checkable contract (O |
| skill | skills | `council` | - | affaan-m/everything-claude-code | Convene a four-voice council for ambiguous decisions, tradeoffs, and go/no-go calls. Use when multiple valid p |
| skill | skills | `database-migrations` | - | affaan-m/everything-claude-code | Safe, reversible database migration patterns: forward-only production changes, expand-contract zero-downtime r |
| skill | skills | `deployment-patterns` | - | affaan-m/everything-claude-code | Deployment workflows, CI/CD pipeline patterns, Docker containerization, health checks, rollback strategies, an |
| skill | skills | `design-review-gate` | - | dsifry/metaswarm | Automatic review gate that runs when brainstorming commits a project-sized design doc - spawns PM, Architect,  |
| skill | skills | `error-handling` | - | affaan-m/everything-claude-code | Patterns for robust error handling across TypeScript, Python, and Go. Covers typed errors, error boundaries, r |
| skill | skills | `hexagonal-architecture` | - | affaan-m/everything-claude-code | Design, implement, and refactor Ports & Adapters systems with clear domain boundaries, dependency inversion, a |
| skill | skills | `inherit-legacy-style` | - | affaan-m/everything-claude-code | Prevent AI style drift on legacy projects by scanning the codebase for implicit conventions, resolving conflic |
| skill | skills | `intent-driven-development` | - | affaan-m/everything-claude-code | Turn ambiguous or high-impact product and engineering changes into scoped, verifiable acceptance criteria befo |
| skill | skills | `investigate-first` | - | JuliusBrussee/caveman | Diagnose ambiguous failures before editing. Use for unknown causes, intermittent behavior, performance regress |
| skill | skills | `iterative-retrieval` | - | affaan-m/everything-claude-code | Pattern for progressively refining context retrieval to solve the subagent context problem. Use when a subagen |
| skill | skills | `latency-critical-systems` | - | affaan-m/everything-claude-code | Optimize and verify latency-sensitive systems — realtime dashboards, market data feeds, streaming agents, exec |
| skill | skills | `lean-build` | - | JuliusBrussee/caveman | Build feature work with high overbuilding risk. Use for new behavior, product slices, or integrations where re |
| skill | skills | `living-docs-governance` | - | affaan-m/everything-claude-code | Keep a long-lived project's documentation from rotting by assigning existing project docs clear constitution,  |
| skill | skills | `migration` | - | JuliusBrussee/caveman | Implement reversible compatibility-safe transitions. Use for schema, data, API, protocol, configuration, or de |
| skill | skills | `module-governance` | - | affaan-m/everything-claude-code | Establish or maintain a business module's local agent instructions, domain-context links, and interface owners |
| skill | skills | `plan-review-gate` | - | dsifry/metaswarm | Automatic adversarial review gate that spawns 3 independent reviewers in parallel once a plan is written - all |
| skill | skills | `ponytail` | - | DietrichGebert/ponytail | Lazy senior dev mode: the smallest change that fully solves the task, and a reply a busy human understands in  |
| skill | skills | `ponytail-audit` | - | DietrichGebert/ponytail | Quality audit of a whole repo: bugs, security holes, what breaks under real load, risky code without tests, sl |
| skill | skills | `ponytail-debt` | - | DietrichGebert/ponytail | List every `shortcut:` comment (and older `ponytail:` ones) as a debt ledger. One-shot report, changes nothing |
| skill | skills | `ponytail-gain` | - | DietrichGebert/ponytail | Show ponytail's measured savings (code, cost, speed) from the benchmark. One-shot display. Use for /ponytail-g |
| skill | skills | `ponytail-help` | - | DietrichGebert/ponytail | Quick reference for ponytail levels, skills and commands. One-shot display. Use for /ponytail-help, "ponytail  |
| skill | skills | `ponytail-review` | - | DietrichGebert/ponytail | Quality review of a change: is the logic right, is it safe, does it hold under real load, is risky code tested |
| skill | skills | `production-audit` | - | affaan-m/everything-claude-code | Local-evidence production readiness audit for shipped apps, pre-launch reviews, post-merge checks, and "what b |
| skill | skills | `safe-refactor` | - | JuliusBrussee/caveman | Restructure code while preserving behavior. Use for extraction, consolidation, ownership moves, or cleanup whe |
| skill | skills | `security-review` | - | affaan-m/everything-claude-code | Security review checklist and patterns for adding authentication, handling user input, managing secrets, creat |
| skill | skills | `self-reflect` | - | dsifry/metaswarm | Extract learnings from recent PR reviews, conversations and session patterns, then propose concrete changes to |
| skill | skills | `surgical-patch` | - | JuliusBrussee/caveman | Fix bugs and small behavior changes at the narrowest responsible layer. Use when regression proof, preserved s |
| skill | skills | `tdd-workflow` | - | affaan-m/everything-claude-code | Test-driven development workflow: write a failing test first, watch it fail, implement the smallest change to  |
| skill | skills | `verification-loop` | - | affaan-m/everything-claude-code | Run a six-phase verification of a Claude Code session's work — build, type check, lint, tests with coverage, s |
| skill | skills | `verify-and-stop` | - | JuliusBrussee/caveman | Prove existing work meets acceptance conditions without expanding scope. Use for validation-only tasks, comple |
