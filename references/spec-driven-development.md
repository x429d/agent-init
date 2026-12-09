# Spec-Driven Development (SDD) Protocol

Concise SDD rules loaded on demand (`<= 70` lines).

## 1. Layout & `lean` vs `full` Profiles
- **`docs/SPEC.md` (git-tracked):** Living system spec, invariants, boundary contracts, baseline `REQ-*`/`AC-*`, and Feature Specs Index (shard into `docs/specs/` if `> 250` lines).
- **`docs/specs/NNNN-<slug>.md` (git-tracked, `<= 120` lines):** Delta spec (`ADDED` / `MODIFIED` / `REMOVED`) from `_template.md`. Lifecycle: `Draft` -> `Approved` -> `In Progress` -> `Implemented` -> moved to `docs/specs/archive/`.
- **`.agents/STATE.md` (gitignored, `<= 40` lines):** Local session scratchpad (zero merge conflicts); shared progress lives in `docs/SPEC.md` & `CHANGELOG.md`.

| Artifact | `lean` | `full` |
| :--- | :--- | :--- |
| `AGENTS.md`, `docs/SPEC.md`, `docs/ARCHITECTURE.md`, `docs/specs/_template.md`, `scripts/spec-check.sh` | Required | Required |
| `.agents/STATE.md` (gitignored) | Local only | Local only |
| `docs/adr/`, `docs/knowledge/`, `CHANGELOG.md`, `.github/workflows/ci.yml`, `.githooks/pre-commit` | On demand | Recommended |
| `.agents/skills/` | 3 core (`spec-feature`, `implement-feature`, `verify-and-commit`) | 3 core + `reconcile-drift` (+ optional domain skill) |

## 2. Routing, `analyze` Gate, TDD & Circuit Breaker
- **New feature / delta:** `spec-feature` (draft `ADDED`/`MODIFIED`/`REMOVED`, resolve `[NEEDS CLARIFICATION: ...]`, run read-only `analyze` cross-check against `SPEC.md` & `ARCHITECTURE.md`) -> `Approved` -> `implement-feature` on dedicated branch/worktree (`feat/<slug>`).
- **Small bugfix:** Add regression `AC-*` in `docs/SPEC.md` -> Red test -> fix -> `verify-and-commit`.
- **Pure refactor / chore / docs:** Zero behavior change -> `check` -> `verify-and-commit`.
- **Strict TDD (`Red -> Green -> Refactor`):** Write each `AC-*` test first and run it to confirm failure (**Red**) before implementing minimal typed code (**Green**). Never adjust specs silently or skip tests.
- **Circuit Breaker:** Max **3** fix attempts per failing slice/check -> **stop**, log blocker in `.agents/STATE.md`, run Compound check (was it a non-obvious trap?), and escalate.

## 3. Two-Stage Review, Compound Loop & Safe Git
- **Pass 1 (Spec Compliance — fresh context/subagent if available):** Compare `git diff` strictly vs `REQ-*`/`AC-*` and deltas; reject missing items or scope creep.
- **Pass 2 (Code Quality):** Check boundaries, strict typing, top-down flow, edge-case tests, and `AC-*` references in test files.
- **Compound Step:** Always ask *"Did a non-obvious env/domain/tooling trap emerge?"* -> if yes, append 3–5 lines to `docs/knowledge/gotchas.md` or propose a lint rule.
- **Archive & Safe Commit:** Sync durable delta to `docs/SPEC.md`, move spec to `docs/specs/archive/`, check `git status`, stage explicit paths (ban `git add -A`), respect hooks & signing.

## 4. Brownfield Ratcheting & `upgrade` Mode
- **Brownfield:** Reverse-spec observed contracts (`[GAP]`/`[NEEDS CLARIFICATION: ...]`), merge existing `AGENTS.md`/`Makefile`/`CHANGELOG.md` additively (zero clobber), ratchet strictness on new/touched modules (`[RATCHET]` in `ARCHITECTURE.md`).
- **Upgrade (`# agent-init: v*`):** Refresh `scripts/spec-check.sh`, `_template.md`, `.gitignore`, and non-custom `.agents/skills/*` without re-running the 6 phases or overwriting project specs/rules.
