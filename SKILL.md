---
name: agent-init
description: >-
  Bootstrap a new repository—or retrofit/upgrade an existing one—for
  Spec-Driven Development (SDD) and high-reliability AI-agent engineering with
  minimal bloat. Use when the user asks to initialize a project, set up SDD
  specs, AGENTS.md, architecture boundaries, session state, unified check
  commands, and tailored project-local skills.
version: "2.3.1"
compatibility: "OpenCode, Antigravity, Codex, Cursor, Claude Code, Pi, Hermes (agentskills.io)"
---

# Agent-Init (Spec-Driven Development)

Bootstrap or upgrade a Spec-Driven Development (SDD) control plane and walking skeleton with zero bloat.

## Core Rules

1. **Spec-First Truth, Routing & `analyze`:** Never write code before `REQ-*` / `AC-*` specs are free of `[NEEDS CLARIFICATION: ...]`, cross-checked against `SPEC.md` & `ARCHITECTURE.md` (`analyze`), and approved at Phase 3. Follow the routing matrix in [spec-driven-development.md](./references/spec-driven-development.md).
2. **English-Only Repository:** Write **100% of repository artifacts in English**—code, comments, tests, docs, skills, scripts, configs, and commit messages—regardless of conversation language.
3. **Hard Size & Signal Caps:** Root `AGENTS.md < 120` lines (`< 80` for `<pkg>/AGENTS.md`), skills `< 60` lines (**3–4** in `lean`, **3–5** in `full`), `docs/specs/*.md <= 120` lines, `docs/knowledge/* <= 50` lines, `.agents/STATE.md <= 40` lines (gitignored). Enforced deterministically via `./scripts/spec-check.sh` inside `check`.
4. **Cross-OS & Cross-Harness Portability:** Keep skills `agentskills.io`-neutral (no proprietary tool names or XML) so they work identically in **OpenCode, Antigravity, Codex, Cursor, Claude Code, Pi, and Hermes**. Write `CLAUDE.md` as a **1-line `@AGENTS.md` pointer** (works on Windows/macOS/Linux; never duplicate `AGENTS.md`). Create `.claude/skills/*` optionally when Claude Code is selected, and `.cursor/rules/00-sdd-core.mdc` (`<= 15` lines) when Cursor is selected in `full` profile.
5. **TDD (`Red -> Green`), Anti-Rationalization & Circuit Breaker:** Verify live (or `[OFFLINE-PINNED]`) versions. Enforce failing-first **Red -> Green -> Refactor** tests, anti-rationalization bans ([coding-standards.md](./references/coding-standards.md)), and a **3-attempt circuit breaker** (stop, log blocker to `.agents/STATE.md`, run Compound check, escalate).
6. **Isolation & Safe Git:** Build features in a branch/worktree (never direct to `main`). Check `git status`, stage **explicit paths only** (ban `git add -A`), and honor pre-commit hooks and git signing.
7. **Progressive Disclosure:** Load [stack-presets.md](./references/stack-presets.md) and **only** the matching `references/stacks/<lang>.md` file.

## Existing Repo Modes

- **Brownfield Retrofit:** Never overwrite source code or existing `AGENTS.md`/`CLAUDE.md`/`Makefile`/`CHANGELOG.md`. Reverse-spec observed contracts (`[GAP]`/`[NEEDS CLARIFICATION: ...]`), propose additive merge diffs in Phase 3, and ratchet strictness on new/touched modules (`[RATCHET]` in `docs/ARCHITECTURE.md`).
- **Upgrade / Refresh (`# agent-init: v*` detected in `scripts/spec-check.sh`):** Skip the 6-phase interview; diff and update only control-plane tooling (`scripts/spec-check.sh`, `docs/specs/_template.md`, `.gitignore`, non-custom `.agents/skills/*`) while preserving all project specs, knowledge, and custom rules; re-run `check`.

## Workflow (6 Phases)

### Phase 1 — Discovery & Specification Interview

Load [spec-driven-development.md](./references/spec-driven-development.md). Ask 6 concise questions in **one turn** with defaults (skip answered items):
1. **Problem, Users & Flows:** What does it do, for whom, and the 1–3 core end-to-end flows?
2. **Invariants & Non-Goals:** Rules that must never break, and explicit MVP non-goals? *(default: minimal skeleton, fail loudly)*
3. **Interfaces & Contracts:** Primary interface (CLI/API/UI/Lib) and key I/O/error contracts? *(default: typed CLI/service boundary)*
4. **Stack & Policy:** Language/runtime + minimal stdlib-first vs ecosystem? *(default: strictly-typed stack, minimal deps)*
5. **Profile & Verification:** `lean` (CLI/lib) vs `full` (app/team/monorepo + CI/hooks)? *(default: infer profile, strict typecheck + boundary linter)*
6. **Git & Target Harnesses:** VCS/CI/hooks + target AI harnesses? *(default: git init + Conventional Commits; OpenCode, Antigravity, Codex, Cursor, Claude Code, Pi, Hermes)*

Resolve at most 3–5 `[NEEDS CLARIFICATION: <question + default>]` items before Phase 3 approval.

### Phase 2 — Live Freshness Verification (& Codebase Audit)

Load [stack-presets.md](./references/stack-presets.md) and the single matching `references/stacks/<lang>.md`:
- Verify toolchains (`--version`) and live registry versions (or `[OFFLINE-PINNED]` from local caches/lockfiles).
- In Brownfield mode, extract observed contracts, `[RATCHET]` boundaries, and safe config merge diffs.

### Phase 3 — Spec & Blueprint Gate

Present and **wait for user approval** before creating or merging files:
1. **Specification (WHAT & WHY):** Invariants, MVP scope & non-goals, domain contracts, baseline `REQ-01` + `AC-01.*`, and zero `[NEEDS CLARIFICATION: ...]`.
2. **Blueprint (HOW):** Profile (`lean`/`full`), directory tree, verified/`[OFFLINE-PINNED]` stack, boundaries + boundary linter, `check` command (`incl. spec-check`), harness adapters, brownfield merge diffs, and `.agents/skills/*`.

### Phase 4 — Scaffold Spec Plane, Architecture & Walking Skeleton

Load [harness-wiring.md](./references/harness-wiring.md), [coding-standards.md](./references/coding-standards.md), and needed `templates/*`:
1. Create/merge `.gitignore` (include `.agents/STATE.md` and `.agents/*.local.md`), `.editorconfig`, manifest, strict typecheck + boundary linter configs, and `Makefile`/`justfile` (`fmt`, `lint`, `typecheck`, `test`, `build`, `spec-check`, `check`).
2. Copy [spec-check.sh.tmpl](./templates/spec-check.sh.tmpl) -> `scripts/spec-check.sh` (`chmod +x`).
3. Instantiate control-plane files (zero `{{...}}` leftovers): `AGENTS.md` ([AGENTS.md.tmpl](./templates/AGENTS.md.tmpl)), 1-line `CLAUDE.md` (`@AGENTS.md`), `docs/SPEC.md` ([SPEC.md.tmpl](./templates/SPEC.md.tmpl)), `docs/specs/_template.md` ([FEATURE_SPEC.md.tmpl](./templates/FEATURE_SPEC.md.tmpl)), `docs/ARCHITECTURE.md` ([ARCHITECTURE.md.tmpl](./templates/ARCHITECTURE.md.tmpl)), and gitignored `.agents/STATE.md` ([STATE.md.tmpl](./templates/STATE.md.tmpl)).
4. In `full` profile (or on demand): `docs/adr/0001-initial-architecture.md` ([ADR.md.tmpl](./templates/ADR.md.tmpl)), `docs/knowledge/*`, `CHANGELOG.md` ([CHANGELOG.md.tmpl](./templates/CHANGELOG.md.tmpl)), `.cursor/rules/00-sdd-core.mdc` ([cursor-rule.mdc.tmpl](./templates/cursor-rule.mdc.tmpl)), `<pkg>/AGENTS.md` ([PACKAGE_AGENTS.md.tmpl](./templates/PACKAGE_AGENTS.md.tmpl)), and optional `.github/workflows/ci.yml` ([ci-github.yml.tmpl](./templates/ci-github.yml.tmpl)) + `.githooks/pre-commit` ([pre-commit.sh.tmpl](./templates/pre-commit.sh.tmpl), activated via `setup` target only if no existing hook manager conflicts).
5. Build a minimal pure-core/shell walking skeleton and Red->Green tests referencing baseline `AC-01.*`.

### Phase 5 — Generate Project-Local SDD Skills

Using [local-skill.md.tmpl](./templates/local-skill.md.tmpl), create **3–4** (`lean`) or **3–5** (`full`) skills (`< 60` lines each) in `.agents/skills/<name>/SKILL.md` (and symlink `.claude/skills/<name>` only if Claude Code is selected):
1. `spec-feature`: route change -> draft delta spec (`ADDED`/`MODIFIED`/`REMOVED`) from `_template.md` -> resolve `[NEEDS CLARIFICATION: ...]` -> run read-only `analyze` cross-check vs `SPEC.md` & `ARCHITECTURE.md` -> stop for approval.
2. `implement-feature`: verify `Approved` spec -> work on branch/worktree -> strict **Red -> Green -> Refactor** per `AC-*` with anti-rationalization bans and **3-attempt circuit breaker** -> update slice checkboxes.
3. `verify-and-commit`: run `check` (incl. `spec-check.sh`) -> **Two-Stage Review** (Pass 1: Spec Compliance; Pass 2: Code Quality, fresh subagent/context when available) -> **Compound Step** (3–5 lines in `docs/knowledge/gotchas.md` if traps emerged) -> sync `SPEC.md`, move spec to `docs/specs/archive/`, stage explicit files, Conventional Commit.
4. `reconcile-drift` *(`full` / multi-agent)*: audit `git log`, code, and tests vs `SPEC.md` & `ARCHITECTURE.md`; propose minimal sync patches.
5. **0–1 domain skill** only if genuinely high-leverage.

### Phase 6 — Green-Baseline Verification & Safe Handoff

1. Initialize git (`git init`) if needed; verify `git status --short`.
2. Run unified `check` (incl. `./scripts/spec-check.sh`) until exit `0`.
3. Stage explicit files (never `git add -A`, never stage `.agents/STATE.md`), honor hooks/signing, and commit: `chore: bootstrap spec-driven architecture and agent harness`.
4. Report file tree, `AGENTS.md` line count, `check` summary, local SDD skills, and next `spec-feature` prompt.
