# AGENTS.md — ratekeep

## Overview
- **Purpose:** Deterministic token-bucket rate limiter library and CLI
- **Stack:** TypeScript 5.x + Biome + Vitest + dependency-cruiser (`pnpm`)
- **Layout:** `src/` (`src/domain/`, `src/cli/`), `tests/`

## Commands
Run via `make` (do not invent ad-hoc commands):
- Format: `pnpm exec biome format --write .` | Lint: `pnpm exec biome lint . && pnpm exec depcruise src --config .dependency-cruiser.cjs`
- Typecheck: `pnpm exec tsc --noEmit` | Test: `pnpm exec vitest run` | Build: `pnpm run build`
- **Full Gate (run after edits):** `make check`

## Boundaries
- **Allowed:** `src/cli/` -> `src/domain/`; `src/domain/` -> stdlib only
- **Forbidden:** `src/domain/` MUST NOT import `node:fs`, `node:process`, or `src/cli/`
- **Invariants:**
  - Monotonic integer milliseconds (`NonNegativeMs` branded type) for all time inputs
  - Never mutate caller config or silently clamp invalid rates

## Engineering Rules
- **English-only repo:** Write all identifiers, comments, docstrings, errors, tests, docs, and commits in English.
- **Strict typing & clean core:** Explicit boundary signatures; strict TS (`noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`); parse raw input at edges; pure core isolated from I/O; top-down order; `<= 3` nesting.
- **Explicit errors & zero slop:** Fail loudly with context; ban `any` / `@ts-ignore` without an invariant comment; delete dead code immediately.
- **80/20 workflow:** Normal tasks go straight to code + tests. For complex subsystems or breaking changes, use `plan-spec` when requested.
- **Safe git:** Never auto-commit unless asked; stage explicit paths only (no `git add -A`); never commit secrets.
