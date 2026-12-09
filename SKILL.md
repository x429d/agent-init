---
name: agent-init
description: >-
  Bootstrap a new repository—or retrofit an existing one—for Spec-Driven
  Development (SDD) and high-reliability AI-agent engineering with minimal
  bloat. Use when the user asks to initialize a project, set up SDD specs,
  AGENTS.md, architecture boundaries, session state, unified check commands,
  and tailored project-local skills.
version: "2.1.0"
compatibility: "OpenCode, Antigravity, Codex, Cursor, Claude Code (agentskills.io)"
---

# Agent-Init (Spec-Driven Development)

Bootstrap a Spec-Driven Development (SDD) control plane and walking skeleton with zero bloat.

## Core Rules

1. **Spec-First Truth & Routing:** Never write skeleton or feature code before behavioral requirements, domain contracts, and `REQ-*` / `AC-*` acceptance criteria are free of `[NEEDS CLARIFICATION: ...]` and approved at Phase 3. Follow the Change Routing Matrix in [spec-driven-development.md](./references/spec-driven-development.md) (full `spec-feature` for new features/contracts; regression `AC-*` in `docs/SPEC.md` for small bugfixes; `check`-only for pure refactors).
2. **English-Only Repository (Everything):** Write **100% of repository artifacts in English**—identifiers, comments, docstrings, error/log messages, tests, CLI/UI copy (unless spec mandates i18n), configs, commit messages, `AGENTS.md`, `docs/*`, `CHANGELOG.md`, `README.md`, `scripts/spec-check.sh`, and `.agents/skills/*`—regardless of conversation language.
3. **Hard Size & Signal Caps:** Root `AGENTS.md` `< 120` lines (`< 80` lines for monorepo `<pkg>/AGENTS.md`). Project-local skills in `.agents/skills/` MUST be **3–4** in `lean` profile or **3–5** in `full` profile, each `< 60` lines. Feature specs in `docs/specs/` `<= 120` lines; `docs/knowledge/*` `<= 50` lines; `docs/STATE.md` `<= 40` lines (gitignored local session memory). Enforce deterministically via `./scripts/spec-check.sh` inside `check`.
4. **Cross-Harness Portability & Thin Adapters (All 5 Harnesses by Default):** Keep `SKILL.md` and generated skills strictly harness-neutral (`agentskills.io` YAML `name`/`description`, portable relative links, zero harness-specific tool names or proprietary XML) so they work identically in **OpenCode, Antigravity, Codex, Cursor, and Claude Code**. Never duplicate `AGENTS.md` into `CLAUDE.md`—wire thin adapters by default (`CLAUDE.md -> AGENTS.md` symlink or `@AGENTS.md` pointer, `.claude/skills/<name>` -> `../../.agents/skills/<name>`, and `<= 15`-line `.cursor/rules/00-sdd-core.mdc`). Monorepo `<pkg>/AGENTS.md` stays `< 80` lines.
5. **Verified Versions & Circuit Breaker:** Verify live tool/package versions (or fall back to local caches tagged `[OFFLINE-PINNED]`). Never declare bootstrap complete until unified `check` (including `./scripts/spec-check.sh`) passes 100%. Enforce a **3-attempt circuit breaker** in `implement-feature`: after 3 failed fix attempts, stop, log the blocker in `docs/STATE.md`, and escalate.
6. **Implicit Senior Craft & Strict Typing:** Prioritize strictest typing and boundary linters (`import-linter`, `dependency-cruiser`, `depguard`, `deptrac`, workspace crate isolation) per [stack-presets.md](./references/stack-presets.md) and [coding-standards.md](./references/coding-standards.md).
7. **Progressive Disclosure:** Load `references/*` and `templates/*` only at the phase that needs them.

## Existing Repo Mode (Brownfield Reverse-Spec, Safe Merge & Ratcheting)

If the target directory is non-empty or already has source code / git history:
- **Safe Merge (Zero Clobber):** Never overwrite existing source code, git history, `AGENTS.md`, `CLAUDE.md`, `Makefile`, or `CHANGELOG.md`. Preserve existing custom commands/rules and propose additive merge diffs in Phase 3 before writing.
- **Reverse-Spec Grounding:** Inspect entry points, schemas/types, routes/CLI flags, and tests to document **observed** behavior in `docs/SPEC.md` and `docs/ARCHITECTURE.md` (tag gaps as `[NEEDS CLARIFICATION: ...]` or `[GAP]`; never invent intent).
- **Strictness Ratcheting:** Enable strict typechecking/boundary linting on **new and touched modules** immediately while scoping legacy debt via baseline/exclusions (`[RATCHET]` entries in `docs/ARCHITECTURE.md`).

## Workflow (6 Phases)

### Phase 1 — Discovery & Specification Interview

Load [spec-driven-development.md](./references/spec-driven-development.md). Ask 6 concise questions in **one compact turn** with sensible defaults (skip items already answered):
1. **Problem, Users & Core Flows:** What does it do, for whom, and what are the 1–3 core end-to-end flows?
2. **Invariants & Non-Goals:** What rules must *never* break, and what is explicitly *out of scope* for MVP? *(default: minimal walking skeleton, fail loudly on invalid input)*
3. **Interfaces & Domain Contracts:** Primary interface (CLI / API / UI / Library) and key input/output/error contracts? *(default: strictly typed CLI or service boundary)*
4. **Stack & Dependency Policy:** Language/runtime + stdlib-first vs ecosystem? *(default: infer strictly-typed stack, minimal deps)*
5. **Profile, Architecture & Verification:** `lean` (CLI/lib/small service) vs `full` (app/team/monorepo), plus layout/strictness? *(default: infer `lean`/`full`, pure-core + I/O shell, strictest typecheck + boundary linter)*
6. **Git, CI & Target Harnesses:** VCS/CI/release needs + AI harnesses? *(default: git init + Conventional Commits; all 5 harnesses: OpenCode, Antigravity, Codex, Cursor, Claude Code)*

Surface at most 3–5 `[NEEDS CLARIFICATION: <question + default>]` items if behavioral/contract ambiguities remain, and resolve them before Phase 3 approval.

### Phase 2 — Live Freshness Verification (& Offline Fallback)

Read [stack-presets.md](./references/stack-presets.md) for the chosen stack:
- Run local toolchain checks (`--version`) and query official registries for current stable versions.
- **Offline Fallback:** If network/registry access fails, verify versions from local package caches or existing lockfiles and tag them `[OFFLINE-PINNED]` (never guess).
- In Existing Repo Mode, extract observed contracts, legacy `[RATCHET]` scope, and existing config merge plan.

### Phase 3 — Spec & Blueprint Gate

Present a compact **Spec + Blueprint** summary and **wait for user approval** before creating or merging files:
1. **Draft Specification (WHAT & WHY):** Invariants, MVP scope & non-goals, domain contracts, baseline `REQ-01` + `AC-01.*` (`Given / When / Then`), and **zero** unresolved `[NEEDS CLARIFICATION: ...]`.
2. **Technical Blueprint (HOW):** Profile (`lean` vs `full`), directory tree (incl. `docs/specs/`, `scripts/spec-check.sh`, monorepo `<pkg>/AGENTS.md` if needed), stack & verified/`[OFFLINE-PINNED]` versions, module boundaries + boundary linter, unified commands (`fmt`, `lint`, `typecheck`, `test`, `build`, `spec-check`, `check`), harness adapters, brownfield merge diffs (if any), and planned `.agents/skills/*`.

### Phase 4 — Scaffold Spec Plane, Architecture & Walking Skeleton

Load [harness-wiring.md](./references/harness-wiring.md), [coding-standards.md](./references/coding-standards.md), and needed `templates/*`:
1. Create (or safely merge) `.gitignore` (include `docs/STATE.md`), `.editorconfig`, dependency manifest, strict linter/typechecker + boundary linter configs, and `Makefile`/`justfile` with `fmt`, `lint`, `typecheck`, `test`, `build`, `spec-check`, and `check`.
2. Copy [spec-check.sh.tmpl](./templates/spec-check.sh.tmpl) to `scripts/spec-check.sh` (`chmod +x`).
3. Instantiate control-plane files (zero leftover `{{...}}` markers):
   - `AGENTS.md` from [AGENTS.md.tmpl](./templates/AGENTS.md.tmpl) (`< 120` lines) + default thin harness adapters (`CLAUDE.md -> AGENTS.md` symlink or `@AGENTS.md` pointer, `.cursor/rules/00-sdd-core.mdc` from [cursor-rule.mdc.tmpl](./templates/cursor-rule.mdc.tmpl), and `<pkg>/AGENTS.md` from [PACKAGE_AGENTS.md.tmpl](./templates/PACKAGE_AGENTS.md.tmpl) for monorepos).
   - `docs/SPEC.md` from [SPEC.md.tmpl](./templates/SPEC.md.tmpl), `docs/specs/_template.md` from [FEATURE_SPEC.md.tmpl](./templates/FEATURE_SPEC.md.tmpl), `docs/ARCHITECTURE.md` from [ARCHITECTURE.md.tmpl](./templates/ARCHITECTURE.md.tmpl), and gitignored local `docs/STATE.md` from [STATE.md.tmpl](./templates/STATE.md.tmpl) (`<= 40` lines).
   - **`full` profile extras** (or `lean` only when non-obvious facts exist): `docs/adr/0001-initial-architecture.md` from [ADR.md.tmpl](./templates/ADR.md.tmpl), `docs/knowledge/INDEX.md` + topic files from [knowledge-index.md.tmpl](./templates/knowledge-index.md.tmpl) / [knowledge-topic.md.tmpl](./templates/knowledge-topic.md.tmpl), and `CHANGELOG.md` from [CHANGELOG.md.tmpl](./templates/CHANGELOG.md.tmpl).
4. Create a minimal walking-skeleton entry point (pure core isolated from I/O, strict boundary types, top-down flow) and real tests explicitly verifying every baseline `AC-01.*`.

### Phase 5 — Generate Project-Local SDD Skills

Using [local-skill.md.tmpl](./templates/local-skill.md.tmpl) and [spec-driven-development.md](./references/spec-driven-development.md), create **3–4** (`lean`) or **3–5** (`full`) harness-neutral skills (`< 60` lines each) in `.agents/skills/<name>/SKILL.md`, and symlink `.claude/skills/<name>` -> `../../.agents/skills/<name>` (unless Claude Code is excluded in Phase 1):
1. `spec-feature`: follow the Change Routing Matrix -> draft `docs/specs/NNNN-<slug>.md` from `_template.md` (or add regression `AC-*` in `docs/SPEC.md` for small bugfixes) -> define contracts, edge cases, `Given/When/Then` `AC-*`, and slices -> resolve `[NEEDS CLARIFICATION: ...]` and **stop for user approval** before coding.
2. `implement-feature`: verify `Status: Approved` and zero `[NEEDS CLARIFICATION: ...]` (else route to `spec-feature`) -> implement vertical slices with `AC-*` tests -> enforce **3-attempt circuit breaker** (stop & log blocker in `docs/STATE.md` if stuck) -> update slice checkboxes.
3. `verify-and-commit`: run `check` (incl. `./scripts/spec-check.sh`) -> **Spec Compliance Audit** (every `AC-*` tested, zero unspec'd diff) -> **Principal Engineer Diff Audit** -> **Spec Reconciliation** (mark `Implemented`, sync durable contracts to `docs/SPEC.md`, update `docs/STATE.md` / `CHANGELOG.md`) -> Conventional Commit.
4. `reconcile-drift` *(in `full` or multi-agent repos)*: compare recent `git log`, code contracts, and tests against `docs/SPEC.md` and `docs/ARCHITECTURE.md`; output a Drift Report and propose minimal spec/code patches.
5. **0–1 domain/stack skill** only if genuinely high-leverage (e.g., `db-migration`, `api-contract`, `release-cut`).

List all generated skills concisely in `AGENTS.md` under `Project Skills`.

### Phase 6 — Green-Baseline Verification & Handoff

1. Initialize git (`git init`) if not already a repository.
2. Run unified `check` (including `./scripts/spec-check.sh`) until it exits `0`; verify baseline `AC-01.*` tests pass.
3. Commit tracked files: `git add -A && git commit -m "chore: bootstrap spec-driven architecture and agent harness"` (note: `docs/STATE.md` stays local/gitignored).
4. Report concisely: file tree & `AGENTS.md` line count, `check` + `spec-check.sh` summary, generated SDD skills & adapters, and the exact prompt to run `spec-feature` for Feature #1.
