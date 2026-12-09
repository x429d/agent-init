# Spec-Driven Development (SDD) Protocol

High-signal, minimal-bloat SDD rules loaded on demand during discovery, spec gates, scaffolding, and local-skill generation.

## 1. Core Principle: Spec Before Code
- **Specs are the source of truth:** Behavioral requirements, domain contracts, and acceptance criteria are written, clarified, and approved *before* implementation starts.
- **Zero silent improvisation:** Never invent unstated business rules, fallback behavior, or scope. Surface uncertainty explicitly and update the spec before coding.
- **Zero spec-code drift:** Code conforms to the spec; when a feature completes, durable contracts are reconciled back into `docs/SPEC.md` and verified by `./scripts/spec-check.sh`.

## 2. Control-Plane Profiles (`lean` vs `full`)
Choose the smallest profile matching repo complexity at Phase 1:

| Artifact | `lean` (CLI, lib, small service) | `full` (app, team, monorepo, long-lived) |
| :--- | :--- | :--- |
| `AGENTS.md`, `docs/SPEC.md`, `docs/ARCHITECTURE.md` | Required | Required |
| `docs/specs/_template.md` & `scripts/spec-check.sh` | Required | Required |
| `docs/STATE.md` (gitignored session scratchpad) | Local only (`.gitignore`) | Local only (`.gitignore`) |
| `docs/adr/0001-initial-architecture.md` | Optional (create only when needed) | Required |
| `docs/knowledge/{INDEX,domain,environment,gotchas}.md` | Optional (create only when real traps exist) | Required (`INDEX.md` + seeded topics) |
| `CHANGELOG.md` & harness adapters (`.cursor/rules`, `.claude/skills`) | Optional | Required if requested / multi-harness |
| Local SDD skills (`.agents/skills/`) | 3 core (`spec-feature`, `implement-feature`, `verify-and-commit`) | 3 core + 1–2 (`reconcile-drift` and/or domain skill) |

## 3. Two-Layer Spec Layout & `STATE.md` Split
1. **`docs/SPEC.md` (git-tracked):** Living system spec—invariants, scope & non-goals, durable domain/boundary contracts, baseline `REQ-*` / `AC-*`, and the shared Feature Specs Index.
2. **`docs/specs/NNNN-<slug>.md` (git-tracked, `<= 120` lines):** Per-feature/change spec instantiated from `docs/specs/_template.md` (`Draft` -> `Approved` -> `In Progress` -> `Implemented` | `Superseded`).
3. **`docs/STATE.md` (gitignored, `<= 40` lines):** Local per-session/per-worktree scratchpad for active task, next step, and blockers—eliminates merge conflicts across branches and teammates.

## 4. Change Routing Matrix & Circuit Breaker
| Change Type | Required Path | Gate |
| :--- | :--- | :--- |
| **Bootstrap / MVP** | Author `docs/SPEC.md` (`REQ-01`, `AC-01.*`) | Approve at Phase 3 before Phase 4 scaffold |
| **New feature / API, CLI, or DB contract change** | Run `spec-feature` (`docs/specs/NNNN-<slug>.md`) | Resolve `[NEEDS CLARIFICATION: ...]` & get `Approved` |
| **Small bugfix / minor tweak (clear expected behavior)** | Add/update regression `AC-*` in `docs/SPEC.md` | Failing test -> fix -> `verify-and-commit` |
| **Pure internal refactor / chore / docs** | Zero external behavior change | Existing `AC-*` suite + `check` stay green |

- **Circuit Breaker (`implement-feature`):** Maximum **3** fix-verify iterations per failing slice or check. If still failing, or if a spec contract contradicts reality, **stop coding**, log the blocker in `docs/STATE.md` (or add `[NEEDS CLARIFICATION: ...]` to the spec), and escalate to the user.

## 5. Ambiguity, Traceability & Reconciliation
- Limit `[NEEDS CLARIFICATION: <question + default>]` items to the 3–5 highest-impact unknowns. `spec-check.sh` blocks any `Approved`/`In Progress`/`Implemented` spec containing open clarifications.
- Express `AC-*` as `Given / When / Then` or exact I/O assertions covering happy path, invalid inputs, and failure modes; map slices (`S1`, `S2`, ...) to allowed modules in `docs/ARCHITECTURE.md`; reference `AC-*` IDs in test names/comments.
- Before commit (`verify-and-commit`), run `./scripts/spec-check.sh` (via `check`), check off completed `AC-*` boxes, mark the feature spec `Implemented`, and sync durable contracts into `docs/SPEC.md`.
- **Periodic Drift Audit (`reconcile-drift`):** In `full` or multi-agent repos, compare recent `git log`/code contracts/tests against `docs/SPEC.md` and `docs/ARCHITECTURE.md`, outputting a concrete Drift Report and minimal patches for user sign-off.

## 6. Brownfield Protocol: Reverse-Spec, Safe Merge & Ratcheting
1. **Reverse-Spec Grounding:** Inspect real entry points, schemas/types, routes/CLI flags, and existing tests to record **observed** behavior in `docs/SPEC.md`. Tag discrepancies or untested paths as `[NEEDS CLARIFICATION: ...]` or `[GAP]`.
2. **Safe Merge (Zero Clobber):** Never overwrite existing `AGENTS.md`, `CLAUDE.md`, `Makefile`, `CHANGELOG.md`, or `docs/*`. Read and preserve existing custom rules/targets; propose an additive merge diff in Phase 3 (or migrate standalone `CLAUDE.md` rules into `AGENTS.md` + symlink) and write only after approval.
3. **Strictness Ratcheting:** Enable strict typechecking/linting on **new and touched modules** immediately while scoping legacy debt (e.g., `phpstan-baseline.neon`, per-package `tsconfig` or `pyright` `include`/`exclude`, `depguard`/module exclusions). Record legacy exemptions as `[RATCHET]` items in `docs/ARCHITECTURE.md` and enforce: *every touched legacy file ratchets forward; zero new suppressions.*
