id: T-000
stack: <stack-id>
scope: src/pkg/module.py,tests/test_module.py
coder:
model:

# Goal
One or two sentences: what must be true when this is done.

# Context
- Relevant symbols/files (from graphify, not guesses): `module.func` in `src/pkg/module.py`
- Constraints: e.g. no new dependencies, keep public API, embedded target without heap.

# Acceptance criteria
- [ ] Concrete, checkable statement 1
- [ ] Tests cover: case A, case B, error case

# Verify
```bash
<lib>/run_quiet.sh T-000-test . sh -c 'uv run pytest -q tests/test_module.py'
```

# Out of scope
- Things the coder must NOT do (refactors, renames, formatting other files).
