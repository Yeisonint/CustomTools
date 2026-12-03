# Code comments (house rule: overrides any other rule, skill or stack guidance)

- No documentation in code: no docstring blocks, no Javadoc/Doxygen/JSDoc/rustdoc parameter or return
  sections, no file or module headers, no banners, no commented-out code, no changelog or author notes.
- Each function/method gets at most one very short line saying what it does (e.g. `// Parses the frame header.`),
  in the language's normal comment or one-line docstring form. Skip it when the name already says it.
- Inside a function, comment only a non-obvious why, in one line (ponytail rule).
- Documentation belongs in docs/ or README, and only when the user asks for it.
- If a linter in the repo requires doc comments, write the one-line form that satisfies it, nothing more.
- Do not rewrite existing comments in code you are not otherwise changing.
