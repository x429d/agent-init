# Spec-Driven Development (SDD) Protocol

High-signal, minimal-bloat SDD rules loaded on demand during discovery, spec gates, scaffolding, and local-skill generation.

## 1. Core Principle: Spec Before Code
- **Specs are the source of truth:** Behavioral requirements, domain contracts, and acceptance criteria are written, clarified, and approved *before* implementation starts.
- **Zero silent improvisation:** Never invent unstated business rules, fallback behavior, or scope. Surface uncertainty explicitly and update the spec before coding.
- **Zero spec-code drift:** Code conforms to the spec; when a feature completes, durable contracts are reconciled back into `docs/SPEC.md`.

## 2. Two-Layer Spec Layout (Zero Bloat)
1. **`docs/SPEC.md` — Living System Spec & Constitution:**
   - System invariants (non-negotiable product/safety rules), MVP scope & non-goals, durable domain model & boundary contracts, baseline `REQ-*` / `AC-*`, and the Feature Specs Index.
2. **`docs/specs/NNNN-<slug>.md` — Feature / Change Spec (`<= 120` lines):**
   - Instantiated from `docs/specs/_template.md` for each new feature or behavior change.
   - Lifecycle status: `Draft` -> `Approved` -> `In Progress` -> `Implemented` (or `Superseded`).

## 3. Proportional Sizing (No Waterfall Overhead)
| Change Type | Required Spec Action | Gate |
| :--- | :--- | :--- |
| **Bootstrap / MVP** | Author `docs/SPEC.md` with baseline `REQ-01` + `AC-01.*` | Approve at Phase 3 before Phase 4 scaffold |
| **New feature / behavior change** | Create `docs/specs/NNNN-<slug>.md` from `_template.md` | Resolve clarifications & get `Approved` before coding |
| **Bugfix / minor behavior tweak** | Add or update `AC-*` in `docs/SPEC.md` (or active spec) | Prove regression test fails/covers `AC-*`, then fix |
| **Pure refactor / chore / docs** | Confirm zero external behavior change | Existing `AC-*` suite + `check` remain green |

## 4. Ambiguity & Clarification Gate
- When requirements, error contracts, permissions, or edge cases are ambiguous, insert explicit `[NEEDS CLARIFICATION: <question + recommended default>]` items (limit to the 3–5 highest-impact unknowns; never block on trivial formatting or naming).
- A spec **cannot** move to `Approved` or enter implementation while any `[NEEDS CLARIFICATION]` marker remains open.

## 5. Traceability (`REQ` -> `AC` -> Slice -> Test -> Diff)
- **Testable Acceptance Criteria (`AC-*`):** Use crisp `Given / When / Then` or exact input/output assertions covering happy paths, invalid boundary inputs, and failure modes.
- **Vertical Slice Plan:** Group work into small, ordered vertical slices (`S1`, `S2`, ...), each mapped to specific `AC-*` IDs and allowed modules in `docs/ARCHITECTURE.md`.
- **Test Traceability:** Name tests clearly or include a concise `AC-*` reference in test headers/assertions so `verify-and-commit` can audit 1:1 coverage.
- **Scope Discipline:** If implementation reveals a spec flaw or missing edge case, update the spec (and re-confirm if external behavior changes) *before* altering code.

## 6. Reconciliation & Anti-Drift
Before committing a completed feature (`verify-and-commit`):
1. Audit `git diff` and test results against every `AC-*` in the active spec; reject or revert unspec'd scope creep.
2. Mark `docs/specs/NNNN-<slug>.md` as `Implemented`.
3. Reconcile new durable entities, interfaces, invariants, and `REQ-*` entries into `docs/SPEC.md` and update its Feature Specs Index.

## 7. Existing Repo (Brownfield) Reverse-Spec Protocol
- Never overwrite source code or invent unverified claims.
- Inspect real entry points, boundary schemas/types, routes/CLI commands, and existing tests to record **observed** contracts in `docs/SPEC.md`.
- Tag observed inconsistencies, silent fallbacks, or untested critical paths as `[NEEDS CLARIFICATION]` or `[GAP]` for user review at the Phase 3 Gate.
