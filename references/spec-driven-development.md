# Spec-Driven Development (SDD) Protocol

Concise autonomous SDD rules loaded on demand (`<= 70` lines).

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

## 2. Autonomy vs Escalation (Never Nag on Routine Choices)
- **Self-Governed Spec Flow:** For features and tasks, the agent writes `docs/specs/NNNN-<slug>.md`, documents sensible engineering defaults in `Assumptions`, runs read-only `analyze` vs `SPEC.md` & `ARCHITECTURE.md`, sets `Status: Approved`, and executes `implement-feature` -> `verify-and-commit` in one flow.
- **Escalate ONLY when:**
  1. Irreversible data loss, destructive migration, or `REMOVED` breaking public contract.
  2. Security, auth, privacy, or billing policy cannot be inferred safely from existing code.
  3. Explicit user requirements directly contradict each other.
  4. **Circuit Breaker:** **3** failed fix attempts on the same slice/check -> log blocker in `.agents/STATE.md`, run Compound check, and ask.

## 3. Routing, TDD & Circuit Breaker
- **New feature / delta:** `spec-feature` (delta + `Assumptions` + `analyze` -> `Approved`) -> `implement-feature` on dedicated branch/worktree (`feat/<slug>`).
- **Small bugfix:** Add regression `AC-*` in `docs/SPEC.md` -> Red test -> fix -> `verify-and-commit`.
- **Pure refactor / chore / docs:** Zero behavior change -> `check` -> `verify-and-commit`.
- **Strict TDD (`Red -> Green -> Refactor`):** Write each `AC-*` test first and run it to confirm failure (**Red**) before implementing minimal typed code (**Green**). Never weaken specs or types to mask a bug; if implementation discovers a missing detail, update the spec's `Assumptions`/`AC-*` cleanly before coding it.

## 4. Two-Stage Review, Compound Loop & Safe Git
- **Pass 1 (Spec Compliance — fresh context/subagent if available):** Compare `git diff` strictly vs `REQ-*`/`AC-*` and deltas; reject missing items or unspec'd scope creep.
- **Pass 2 (Code Quality):** Check boundaries, strict typing, top-down flow, edge-case tests, and `AC-*` references in test files.
- **Compound Step:** Always ask internally *"Did a non-obvious env/domain/tooling trap emerge?"* -> if yes, append 3–5 lines to `docs/knowledge/gotchas.md` or add a lint rule.
- **Archive & Safe Commit:** Sync durable delta to `docs/SPEC.md`, move spec to `docs/specs/archive/`, check `git status`, stage explicit paths (ban `git add -A`), respect hooks & signing.

## 5. Brownfield Ratcheting & `upgrade` Mode
- **Brownfield:** Reverse-spec observed contracts (`[GAP]` in `docs/SPEC.md`), merge existing `AGENTS.md`/`Makefile`/`CHANGELOG.md` additively (zero clobber), ratchet strictness on new/touched modules (`[RATCHET]` in `ARCHITECTURE.md`).
- **Upgrade (`# agent-init: v*`):** Refresh `scripts/spec-check.sh`, `_template.md`, `.gitignore`, and non-custom `.agents/skills/*` without re-running discovery or overwriting project specs/rules.
