# Senior Craft & Readability Standards (Implicit Default)

Write every line as if a principal engineer will read it cold five years from now. Never wait for the user to ask for clean code—bake these standards into the walking skeleton, `AGENTS.md`, and local skills by default.

## 1. Visual Rhythm & Top-Down Narrative
- **Stepdown Rule (Newspaper Metaphor):** Put public entry points and high-level orchestration at the top of a file; place private helpers below in the exact order they are called.
- **One level of abstraction per function:** Never mix domain orchestration with low-level parsing, SQL, or formatting details in the same function.
- **Left-margin happy path:** Flatten nesting (`<= 2–3` levels max) with early returns / guard clauses so the main flow reads straight down the left edge.
- **Scannable density:** Group logical steps with deliberate blank lines, declare variables right before use, and split dense chained expressions into named intermediate values.

## 2. Strict Typing & Data Design ("Parse, Don't Validate")
- **Prioritize strict typing by default:** Whenever an ecosystem offers a typed option or strict compiler/checker mode (TypeScript over JS, `pyright` `strict` / `mypy --strict`, PHP `declare(strict_types=1)` + `phpstan` `max`), always choose and enforce it.
- **Explicit typed boundaries:** Annotate all function signatures, module boundaries, and error types explicitly; ban untyped bags (`any`, raw `dict`, `interface{}`, `mixed`) in domain code—accept `unknown`/raw input only at the outer edge and parse immediately.
- **Make invalid states unrepresentable:** Replace stringly-typed APIs and raw primitives with domain types, newtypes, enums, or discriminated unions.
- **No boolean flag traps:** Prefer separate functions or explicit enum/options types over `doThing(x, true, false)`.
- **Immutability & pure core:** Default to immutable values and pure transformations; isolate side effects, mutation, and I/O in thin outer shells.
- **Crisp signatures:** Aim for 0–2 parameters (group cohesive 3+ inputs into a named struct/type); never mutate caller-owned arguments silently.

## 3. Clarity Over Cleverness (Zero Duplication, Zero Bloat)
- **Boring & obvious beats clever:** Reject terse one-liners, tricky bit/regex gymnastics, and speculative abstractions (YAGNI).
- **Data-driven over branch soup:** Replace repetitive `if/elif`/`switch` chains with declarative lookup tables, small pure mappers, or unified helpers; search existing code before writing anything new.
- **Domain prose naming:** Use precise, searchable, intention-revealing names (`isInvoiceOverdue`, `retryDelayMs`). Ban vague buckets (`utils`, `helper`, `manager`, `handler`, `data`, `temp`, `res`).

## 4. Bulletproof Boundaries & Signal-Only Comments
- **English everywhere (zero exceptions):** Write all identifiers, comments, docstrings, error/log messages, test names, CLI/UI copy (unless localized by spec), config comments, docs, and commit messages in clear English.
- **Fail loudly with rich context:** Never swallow errors (`except: pass`, empty `catch {}`, ignored returns, silent fallbacks). Attach actionable context at boundaries; close resources deterministically; set explicit timeouts on external I/O.
- **Zero suppressed safety:** Never silence types or linters (`any`, `@ts-ignore`, `# type: ignore`, `unwrap()` in prod) unless a one-line invariant comment proves why it cannot fail.
- **Comments explain *why*, never *what*:** Code structure explains *what*; reserve comments strictly for non-obvious invariants, ordering constraints, concurrency subtleties, or external quirks.
- **Zero leftovers:** Delete dead code, unused imports, commented-out blocks, and debug statements immediately.

## 5. Surgical Diffs & Spec-Traceable Tests
- Keep edits strictly scoped to approved `AC-*` acceptance criteria (zero unspec'd scope creep); verify happy paths, boundary conditions, and failure modes by asserting real invariants—never mock away the logic under test.
