# AGENTS.md — ratekeep

## Overview
- **Purpose:** Deterministic token-bucket rate limiter library and CLI
- **Stack:** TypeScript 5.x + Biome + Vitest + dependency-cruiser (`pnpm`)
- **Repo Map:**
  - `src/` — pure domain core (`src/domain/`) and CLI adapter (`src/cli/`)
  - `tests/` — unit and CLI contract tests mapped to `AC-*`
  - `docs/SPEC.md` — living system spec, invariants, contracts & `REQ-*` index
  - `docs/specs/` — per-feature specs (`NNNN-<slug>.md`) & `_template.md`
  - `docs/ARCHITECTURE.md` — module boundaries & dependency rules
  - `docs/STATE.md` — local session scratchpad (gitignored; `<= 40` lines)
  - `scripts/spec-check.sh` — deterministic SDD spec/line-cap validator

## Commands
Run via `make` (never invent ad-hoc commands):
- Format: `pnpm exec biome format --write .` | Lint: `pnpm exec biome lint . && pnpm exec depcruise src --config .dependency-cruiser.cjs`
- Typecheck: `pnpm exec tsc --noEmit` | Test: `pnpm exec vitest run` | Build: `pnpm run build` | Spec Check: `./scripts/spec-check.sh`
- **Full Gate (required before commit):** `make check`

## Architecture & Boundaries
- **Allowed Dependencies:** `src/cli/` -> `src/domain/`; `src/domain/` -> stdlib only
- **Forbidden Imports:** `src/domain/` MUST NOT import `node:fs`, `node:process`, or `src/cli/`
- **Key Invariants:**
  - All time inputs use monotonic integer milliseconds (`NonNegativeMs` branded type)
  - Never mutate caller-passed configuration or silently clamp invalid rates

## Conventions & Hard Rules
- **English-only repo (everything):** Write all code, comments, tests, docs, skills, and commits in English.
- **Spec-First Truth (SDD):** Never write feature code without an approved spec (`docs/specs/NNNN-<slug>.md` or `docs/SPEC.md`).
- **Senior Craft & Strict Typing:** Strict TS (`noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`), pure core isolated from I/O, top-down flow, `<= 3` nesting, zero `any`/`@ts-ignore` or swallowed errors.
- **Circuit Breaker:** Max **3** fix-verify attempts per failing slice/check; if still failing, stop, log the blocker in `docs/STATE.md`, and escalate.

## Change Routing & SDD Workflow
- **New feature / API or CLI change:** `spec-feature` -> `Approved` -> `implement-feature` -> `verify-and-commit`.
- **Small bugfix / minor tweak:** Add regression `AC-*` in `docs/SPEC.md` -> failing test -> fix -> `verify-and-commit`.
- **Pure refactor / chore / docs:** Preserve `AC-*` coverage -> `make check` -> `verify-and-commit`.

## Project Skills
- `spec-feature` — drafting/clarifying a feature spec & slice plan before coding
- `implement-feature` — executing approved spec slices with `AC-*` tests (3-attempt circuit breaker)
- `verify-and-commit` — `make check`, spec/diff audit, `SPEC.md` sync, commit

## Definition of Done
- [ ] Approved spec exists and every `AC-*` has matching code + passing test
- [ ] Boundaries respected (`depcruise` green); zero unspec'd scope creep
- [ ] `make check` (including `./scripts/spec-check.sh`) exits `0`
- [ ] Feature spec marked `Implemented`, durable contracts synced to `docs/SPEC.md`
