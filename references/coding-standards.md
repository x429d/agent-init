# Senior Craft, Strict Typing & Anti-Rationalization

Bake these standards into the walking skeleton, `AGENTS.md`, and local skills by default (`<= 70` lines).

## 1. Visual Rhythm & Top-Down Narrative
- **Stepdown Rule:** Public entry points and high-level orchestration at the top; private helpers below in call order.
- **One abstraction level per function:** Separate domain orchestration from low-level parsing, SQL, or formatting.
- **Left-margin happy path:** Flatten nesting (`<= 3` levels) with early returns / guard clauses.

## 2. Strict Typing & Data Design ("Parse, Don't Validate")
- Always enable the ecosystem's strictest compiler/typechecker mode; ban untyped bags (`any`, raw `dict`, `interface{}`, `mixed`) in domain code.
- Make invalid states unrepresentable via domain types, enums, newtypes, or discriminated unions; prefer explicit options over boolean flag traps.
- Default to immutable values and pure core logic isolated from thin I/O shells; keep signatures crisp (0–2 params, or group into a typed struct).

## 3. Clarity, Boundaries & Signal-Only Comments
- **English everywhere:** Identifiers, comments, docstrings, errors, logs, tests, docs, skills, and commits in clear English.
- **Boring & obvious beats clever:** Replace duplicated blocks or branch chains with lookup tables or shared helpers; ban vague names (`utils`, `manager`, `data`, `temp`).
- **Fail loudly with context:** Never swallow errors or use silent fallbacks; close resources deterministically with explicit I/O timeouts.
- **Comments explain *why*, never *what*:** Reserve comments for non-obvious invariants; delete dead code and debug prints immediately.

## 4. Anti-Rationalization (Banned LLM Excuses)
| Rationalization | Hard Rule |
| :--- | :--- |
| "Change is too small for a test" | Every `AC-*` and bugfix starts with a failing **Red** test first. |
| "Test passed right away without Red" | Confirm the test actually fails when behavior is missing before trusting Green. |
| "Temporary `any` / `@ts-ignore` / `# type: ignore`" | Forbidden without a documented invariant comment; fix the boundary type. |
| "I'll tweak the spec to fit what I coded" | Forbidden; stop, surface the conflict, and get spec approval before changing code. |
| "I'll run `git add -A` to be fast" | Forbidden; stage only explicit paths and never bypass pre-commit hooks. |
