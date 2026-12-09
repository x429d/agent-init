---
name: agent-init
description: >-
  Bootstrap a new repository—or retrofit an existing one—for Spec-Driven
  Development (SDD) and high-reliability AI-agent engineering with minimal
  bloat. Use when the user asks to initialize a project, set up SDD specs,
  AGENTS.md, architecture boundaries, session state, unified check commands,
  and tailored project-local skills.
version: "2.0.0"
compatibility: "OpenCode, Antigravity, Codex, Cursor, Claude Code (agentskills.io)"
---

# Agent-Init (Spec-Driven Development)

Bootstrap a Spec-Driven Development (SDD) control plane and walking skeleton with zero bloat.

## Core Rules

1. **Spec-First Truth (No Code Without Approved Spec):** Never generate skeleton or feature implementation before behavioral requirements, domain contracts, invariants, and testable `REQ-*` / `AC-*` acceptance criteria are explicit, free of unresolved `[NEEDS CLARIFICATION]` markers, and approved at Phase 3. Generated repos enforce the same SDD loop (`spec-feature` -> `implement-feature` -> `verify-and-commit`).
2. **English-Only Repository (Everything):** Write **100% of repository artifacts in English**—identifiers, code comments, docstrings, error/log messages, test names, CLI/UI copy (unless the spec explicitly mandates another locale), config comments, commit messages, `AGENTS.md`, `docs/*` (`SPEC.md`, `specs/*`, `ARCHITECTURE.md`, `adr/*`, `STATE.md`, `knowledge/*`), `CHANGELOG.md`, `README.md`, and `.agents/skills/*`—regardless of conversation language (reply to the user in their language, never leak non-English text into repo files).
3. **Hard Size & Signal Caps:** Generated `AGENTS.md` MUST stay **under 120 lines**. Project-local skills in `.agents/skills/` MUST be **3 to 4** focused skills (3 core SDD skills + 0–1 domain skill), each **under 60 lines**. Feature specs in `docs/specs/` MUST stay **<= 120 lines**; `docs/knowledge/` files MUST stay **<= 50 lines** each with only durable, high-signal facts.
4. **No Duplication:** Never copy `AGENTS.md` into `CLAUDE.md` (use a symlink `CLAUDE.md -> AGENTS.md` or a 3-line `@AGENTS.md` pointer). Never duplicate full feature specs inside `docs/SPEC.md`—reconcile only durable contracts and the Feature Specs Index.
5. **No Hallucinated Versions or Unverified Passes:** Verify live tool/package versions before writing manifests. Never declare bootstrap complete until the unified `check` command passes 100% and every baseline `AC-*` has a passing test.
6. **Implicit Senior Craft & Strict Typing (Zero Slop):** Prioritize the strictest available typing (TypeScript over JS, strict `pyright`/`mypy --strict`, `phpstan` `max`, `declare(strict_types=1)`) and enforce [coding-standards.md](./references/coding-standards.md) in the walking skeleton, `AGENTS.md`, linter strictness, and local skills.
7. **Progressive Disclosure:** Load [spec-driven-development.md](./references/spec-driven-development.md), [stack-presets.md](./references/stack-presets.md), [harness-wiring.md](./references/harness-wiring.md), [coding-standards.md](./references/coding-standards.md), and `templates/*.tmpl` only at the phase that needs them.

## Existing Repo Mode (Brownfield Reverse-Spec)

If the target directory is non-empty or already has source code / git history:
- Switch to **non-destructive audit & overlay mode**—**NEVER** overwrite existing source files, configs, or git history.
- Follow the Reverse-Spec protocol in [spec-driven-development.md](./references/spec-driven-development.md): inspect real entry points, boundary types/schemas, and tests to document **observed** contracts in `docs/SPEC.md` and `docs/ARCHITECTURE.md` (tag inconsistencies or untested gaps as `[NEEDS CLARIFICATION]` or `[GAP]`; never invent intent).
- Confirm all extracted specs and overlays (`AGENTS.md`, `docs/*`, `CHANGELOG.md`, `check` targets, `.agents/skills/`) in Phase 3 before writing.

## Workflow (6 Phases)

### Phase 1 — Discovery & Specification Interview

Load [spec-driven-development.md](./references/spec-driven-development.md). Ask 6 concise questions in **one compact turn**, each with a sensible default (skip any item already answered in the prompt):
1. **Problem, Users & Core Flows:** What does it do, who uses it, and what are the 1–3 core end-to-end flows?
2. **Invariants & Non-Goals:** What rules must *never* break, and what is explicitly *out of scope* for MVP? *(default: minimal walking skeleton, fail loudly on invalid input)*
3. **Interfaces & Domain Contracts:** Primary interface (CLI / API / UI / Library) and key input/output/error contracts? *(default: strictly typed CLI or service boundary)*
4. **Stack & Dependency Policy:** Language/runtime + stdlib-first vs ecosystem? *(default: infer strictly-typed stack, minimal deps)*
5. **Architecture & Verification Bar:** Preferred layout & strictness level? *(default: pure-core + I/O shell, strictest typecheck + lint + contract tests)*
6. **Git, CI & Target Harnesses:** VCS/CI/release needs + AI coding harnesses? *(default: git init + Conventional Commits + Keep a Changelog; OpenCode + Antigravity)*

If critical behavioral or contract ambiguities remain after the reply, surface at most 3–5 `[NEEDS CLARIFICATION: <question + default>]` items and resolve them before Phase 3 approval.

### Phase 2 — Live Freshness Verification (& Codebase Audit)

Read [stack-presets.md](./references/stack-presets.md) for the chosen stack. Before writing any manifest:
- Run local toolchain checks (`--version`) for installed compilers/runners.
- Query official registries or local package managers for current stable versions; record exact verified versions.
- In Existing Repo Mode, extract the ground-truth behavioral inventory from existing entry points, types, and tests.

### Phase 3 — Spec & Blueprint Gate

Present a compact **Spec + Blueprint** summary and **wait for user approval** before creating files:
1. **Draft Specification (WHAT & WHY):**
   - Non-negotiable system invariants, MVP scope & non-goals
   - Core domain entities & boundary contracts
   - Baseline `REQ-01` + testable `AC-01.*` (`Given / When / Then`) and failure modes
   - Confirmation that **zero** `[NEEDS CLARIFICATION]` markers remain open
2. **Technical Blueprint (HOW):**
   - Proposed directory tree (including `docs/specs/`)
   - Stack & verified versions
   - Module boundaries (allowed vs forbidden imports) mapping `REQ-*` to modules
   - Unified commands (`fmt`, `lint`, `typecheck`, `test`, `build`, `check`)
   - Planned **3–4** project-local SDD skills under `.agents/skills/`

### Phase 4 — Scaffold Spec Plane, Architecture & Walking Skeleton

Load [harness-wiring.md](./references/harness-wiring.md), [coding-standards.md](./references/coding-standards.md), and the needed templates from `templates/`:
1. Create directory skeleton, `.gitignore`, `.editorconfig`, dependency manifest, and strict linter/formatter/typechecker configs.
2. Create `Makefile` or `justfile` exposing unified targets: `fmt`, `lint`, `typecheck`, `test`, `build`, and `check`.
3. Instantiate control-plane files from `templates/` (filling all placeholders; zero leftover `{{...}}` markers):
   - `AGENTS.md` from [AGENTS.md.tmpl](./templates/AGENTS.md.tmpl) (`< 120` lines) + optional `CLAUDE.md` pointer/symlink.
   - `docs/SPEC.md` from [SPEC.md.tmpl](./templates/SPEC.md.tmpl) (`Status: Approved` baseline `REQ-01` / `AC-01.*`).
   - `docs/specs/_template.md` from [FEATURE_SPEC.md.tmpl](./templates/FEATURE_SPEC.md.tmpl) (kept `<= 50` lines as the ready-to-copy template for `spec-feature`).
   - `docs/ARCHITECTURE.md` from [ARCHITECTURE.md.tmpl](./templates/ARCHITECTURE.md.tmpl) + `docs/adr/0001-initial-architecture.md` from [ADR.md.tmpl](./templates/ADR.md.tmpl).
   - `docs/STATE.md` from [STATE.md.tmpl](./templates/STATE.md.tmpl) (`<= 40` lines).
   - `docs/knowledge/INDEX.md` from [knowledge-index.md.tmpl](./templates/knowledge-index.md.tmpl) + separate topic files (`domain.md`, `environment.md`, `gotchas.md`) from [knowledge-topic.md.tmpl](./templates/knowledge-topic.md.tmpl) — populate only verified, non-obvious facts.
   - `CHANGELOG.md` from [CHANGELOG.md.tmpl](./templates/CHANGELOG.md.tmpl) with `[Unreleased]`.
4. Create a minimal walking-skeleton entry point (top-down narrative, pure domain logic isolated from I/O, strict boundary types, explicit contextual errors) and real tests explicitly verifying every baseline `AC-01.*` (happy path + boundary/failure case).

### Phase 5 — Generate Project-Local SDD Skills

Using [local-skill.md.tmpl](./templates/local-skill.md.tmpl) and [spec-driven-development.md](./references/spec-driven-development.md), create **3 to 4** tailored SDD skills (`< 60` lines each) in `.agents/skills/<name>/SKILL.md`:
1. `spec-feature`: read `docs/SPEC.md`, `docs/ARCHITECTURE.md`, `docs/STATE.md`, and `docs/knowledge/` -> draft `docs/specs/NNNN-<slug>.md` from `docs/specs/_template.md` (or add a regression `AC-*` in `docs/SPEC.md` for minor bugfixes) -> define contracts, edge cases, testable `Given/When/Then` `AC-*`, and vertical slices -> surface `[NEEDS CLARIFICATION]` and **stop for user approval** before any code is written.
2. `implement-feature`: verify an approved spec exists (`Status: Approved`, zero open `[NEEDS CLARIFICATION]`; invoke `spec-feature` if missing) -> search existing helpers/types and `docs/knowledge/` -> implement vertical slice-by-slice with tests tied to `AC-*` (happy + failure/boundary), strict boundary types, pure core + I/O shell -> update spec slice checkboxes and `docs/STATE.md` (pause & update spec first if a gap surfaces).
3. `verify-and-commit`: run `check` (`exit 0`) -> **Spec Compliance Audit** (verify every `AC-*` has passing tests and `git diff` has zero unspec'd scope creep) -> **Principal Engineer Diff Audit** (`AGENTS.md` boundaries, English-only, craft standards) -> **Spec Reconciliation** (mark feature spec `Implemented`, sync durable contracts & index into `docs/SPEC.md`, update `docs/STATE.md`, `CHANGELOG.md`, and signal-only `docs/knowledge/`) -> commit with Conventional Commits.
4. **0–1 domain/stack skill** only if genuinely high-leverage for this project (e.g., `db-migration`, `api-contract`, `perf-audit`, `release-cut`).

Ensure all generated skills are listed concisely in `AGENTS.md` under `Project Skills`.

### Phase 6 — Green-Baseline Verification & Handoff

1. Initialize git (`git init`) if not already a repository.
2. Run the unified `check` command end-to-end until it exits `0`; verify `AGENTS.md` `< 120` lines, local skills `< 60` lines each, and every baseline `AC-01.*` passes.
3. Update `docs/STATE.md` with baseline status, then commit:
   `git add -A && git commit -m "chore: bootstrap spec-driven architecture and agent harness"`
4. Report concisely:
   - Created file tree & line count of `AGENTS.md`
   - Actual `check` command output summary & verified `AC-01.*` baseline coverage
   - Generated local SDD skills and their triggers
   - Exact next command/prompt to run `spec-feature` for Feature #1.
