# AGENTS.md — ratekeep

## Overview
- **Purpose:** Deterministic token-bucket rate limiter library and CLI
- **Stack:** TypeScript 5.x + Biome + Vitest + dependency-cruiser (`pnpm`)
- **Repo Map:**
  - `src/` — pure domain core (`src/domain/`) and CLI adapter (`src/cli/`)
  - `tests/` — unit and CLI contract tests (reference `AC-*` IDs)
  - `docs/SPEC.md` — living system spec, invariants, contracts & `REQ-*` index
  - `docs/specs/` — active specs (`NNNN-<slug>.md`), `_template.md` & `archive/`
  - `docs/ARCHITECTURE.md` — module boundaries, dependency rules & `[RATCHET]` log
  - `.agents/STATE.md` — local session scratchpad (gitignored; `<= 40` lines)
  - `scripts/spec-check.sh` — deterministic SDD spec/line-cap/AC-test validator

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
- **Autonomous Spec-First (SDD):** Author and self-approve `docs/specs/NNNN-<slug>.md` (incl. `Assumptions` and `analyze`) *before* coding, then proceed directly to `implement-feature` and `verify-and-commit` without stopping to ask on routine design choices. Interrupt **only** for destructive/breaking changes, security ambiguity, contradictions, or after 3 failed fix attempts.
- **Strict TDD (Red -> Green):** Write each `AC-*` test first and observe it fail (Red) before implementing (Green).
- **Anti-Rationalization & Circuit Breaker:** Never skip tests ("too small"), suppress checks (`any`/`@ts-ignore`), or alter specs silently. Max **3** fix attempts -> stop, log blocker in `.agents/STATE.md`, and escalate.
- **Isolation & Safe Git:** Build features on `feat/<slug>` branch or `git worktree`; stage explicit paths only (ban `git add -A`); respect hooks/signing.

## Change Routing & SDD Workflow
- **New feature / delta:** `spec-feature` (incl. `analyze`) -> `Approved` -> `implement-feature` -> `verify-and-commit`.
- **Small bugfix:** Regression `AC-*` in `docs/SPEC.md` -> Red test -> fix -> `verify-and-commit`.
- **Pure refactor / chore:** Preserve `AC-*` coverage -> `make check` -> `verify-and-commit`.
- In `verify-and-commit`, run **Two-Stage Review** (Spec Compliance -> Code Quality) and **Compound Step** (`docs/knowledge/gotchas.md`).

## Project Skills
- `spec-feature` — draft delta spec + slices + `analyze` check before coding
- `implement-feature` — execute approved slices on branch/worktree with Red->Green TDD + 3-try circuit breaker
- `verify-and-commit` — `make check`, two-stage review, compound gotcha check, `SPEC.md` sync & archive, safe commit

## Definition of Done
- [ ] Approved spec exists, `AC-*` tests observed Red -> Green and referenced in `tests/`
- [ ] Two-stage review & `make check` (incl. `./scripts/spec-check.sh`) pass
- [ ] Durable delta synced to `docs/SPEC.md`, feature spec archived to `docs/specs/archive/`
