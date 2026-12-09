---
name: agent-init
description: >-
  Bootstrap a new repository—or retrofit/upgrade an existing one—for
  autonomous Spec-Driven Development (SDD) and high-reliability AI-agent
  engineering with minimal bloat. Use when the user asks to initialize a
  project, set up SDD specs, AGENTS.md, architecture boundaries, session state,
  unified check commands, and tailored project-local skills.
version: "2.4.0"
compatibility: "OpenCode, Antigravity, Codex, Cursor, Claude Code, Pi, Hermes (agentskills.io)"
---

# Agent-Init (Autonomous Spec-Driven Development)

Bootstrap or upgrade an autonomous Spec-Driven Development (SDD) control plane and walking skeleton with zero bloat and zero needless interruptions.

## Core Rules

1. **Autonomous Spec-First Execution:** Always author and self-approve `REQ-*` / `AC-*` specs and run the read-only `analyze` check against `SPEC.md` & `ARCHITECTURE.md` *before* writing code—then proceed straight into implementation and verification **without stopping for user sign-off**. Document normal engineering choices under `Assumptions`; interrupt the user **only** for destructive/breaking changes, security/billing ambiguity, empty-prompt ambiguity, or after the 3-attempt circuit breaker.
2. **English-Only Repository:** Write **100% of repository artifacts in English**—code, comments, tests, docs, skills, scripts, configs, and commit messages—regardless of conversation language.
3. **Hard Size & Signal Caps:** Root `AGENTS.md < 120` lines (`< 80` for `<pkg>/AGENTS.md`), skills `< 60` lines (**3–4** in `lean`, **3–5** in `full`), `docs/specs/*.md <= 120` lines, `docs/knowledge/* <= 50` lines, `.agents/STATE.md <= 40` lines (gitignored). Enforced deterministically via `./scripts/spec-check.sh` inside `check`.
4. **Cross-OS & Cross-Harness Portability:** Keep skills `agentskills.io`-neutral (no proprietary tool names or XML) so they work identically in **OpenCode, Antigravity, Codex, Cursor, Claude Code, Pi, and Hermes**. Write `CLAUDE.md` as a **1-line `@AGENTS.md` pointer** (never duplicate `AGENTS.md`). Create `.claude/skills/*` optionally when Claude Code is selected, and `.cursor/rules/00-sdd-core.mdc` (`<= 15` lines) when Cursor is selected in `full` profile.
5. **TDD (`Red -> Green`), Anti-Rationalization & Circuit Breaker:** Verify live (or `[OFFLINE-PINNED]`) versions. Enforce failing-first **Red -> Green -> Refactor** tests, anti-rationalization bans ([coding-standards.md](./references/coding-standards.md)), and a **3-attempt circuit breaker** (stop, log blocker to `.agents/STATE.md`, run Compound check, escalate).
6. **Isolation & Safe Git:** Build features in a branch/worktree (never direct to `main`). Check `git status`, stage **explicit paths only** (ban `git add -A`), and honor pre-commit hooks and git signing.
7. **Progressive Disclosure:** Load [stack-presets.md](./references/stack-presets.md) and **only** the matching `references/stacks/<lang>.md` file.

## Existing Repo Modes

- **Brownfield Retrofit:** Never overwrite source code or existing `AGENTS.md`/`CLAUDE.md`/`Makefile`/`CHANGELOG.md`. Reverse-spec observed contracts (`[GAP]` in `docs/SPEC.md`), merge additively, and ratchet strictness on new/touched modules (`[RATCHET]` in `docs/ARCHITECTURE.md`)—proceeding autonomously unless a destructive config conflict arises.
- **Upgrade / Refresh (`# agent-init: v*` detected in `scripts/spec-check.sh`):** Skip discovery; diff and update only control-plane tooling (`scripts/spec-check.sh`, `docs/specs/_template.md`, `.gitignore`, non-custom `.agents/skills/*`) while preserving all project specs, knowledge, and custom rules; re-run `check`.

## Workflow (6 Phases — Autonomous by Default)

### Phase 1 — Infer & Triage (Ask Only What Cannot Be Inferred)

Load [spec-driven-development.md](./references/spec-driven-development.md). Inspect the user prompt and existing repo files first:
- **If existing repo or prompt specifies goal/stack:** Infer defaults for everything else (strictest typing, `lean`/`full` profile, pure-core/shell boundaries, all 7 harnesses, Conventional Commits) and **skip asking questions**.
- **If starting from an ambiguous/empty prompt:** Ask **only the 1–3 truly uninferable questions** (typically: what the product does & preferred language/runtime) in one compact turn—never quiz on boilerplate defaults.

### Phase 2 — Live Freshness Verification (& Codebase Audit)

Load [stack-presets.md](./references/stack-presets.md) and the single matching `references/stacks/<lang>.md`:
- Verify toolchains (`--version`) and live registry versions (or `[OFFLINE-PINNED]` from local caches/lockfiles).
- In Brownfield mode, extract observed contracts, `[RATCHET]` boundaries, and safe additive config merges.

### Phase 3 — Internal Spec & Blueprint Check (`analyze` Gate)

Draft and cross-check (`analyze`) the baseline `SPEC` (`REQ-01` + `AC-01.*`, invariants, non-goals, contracts) and Blueprint (profile, tree, boundary linter, `check`, harness adapters, `.agents/skills/*`):
- **Auto-approve & proceed directly to Phase 4** whenever requirements are clear.
- Pause for user confirmation **only** if a destructive overwrite, breaking public contract removal, or true high-stakes `[NEEDS CLARIFICATION: ...]` blocker exists.

### Phase 4 — Scaffold Spec Plane, Architecture & Walking Skeleton

Load [harness-wiring.md](./references/harness-wiring.md), [coding-standards.md](./references/coding-standards.md), and needed `templates/*`:
1. Create/merge `.gitignore` (include `.agents/STATE.md` and `.agents/*.local.md`), `.editorconfig`, manifest, strict typecheck + boundary linter configs, and `Makefile`/`justfile` (`fmt`, `lint`, `typecheck`, `test`, `build`, `spec-check`, `check`, and `setup` when hooks apply).
2. Copy [spec-check.sh.tmpl](./templates/spec-check.sh.tmpl) -> `scripts/spec-check.sh` (`chmod +x`).
3. Instantiate control-plane files (zero `{{...}}` leftovers): `AGENTS.md` ([AGENTS.md.tmpl](./templates/AGENTS.md.tmpl)), 1-line `CLAUDE.md` (`@AGENTS.md`), `docs/SPEC.md` ([SPEC.md.tmpl](./templates/SPEC.md.tmpl)), `docs/specs/_template.md` ([FEATURE_SPEC.md.tmpl](./templates/FEATURE_SPEC.md.tmpl)), `docs/ARCHITECTURE.md` ([ARCHITECTURE.md.tmpl](./templates/ARCHITECTURE.md.tmpl)), and gitignored `.agents/STATE.md` ([STATE.md.tmpl](./templates/STATE.md.tmpl)).
4. In `full` profile (or on demand): `docs/adr/0001-initial-architecture.md` ([ADR.md.tmpl](./templates/ADR.md.tmpl)), `docs/knowledge/*`, `CHANGELOG.md` ([CHANGELOG.md.tmpl](./templates/CHANGELOG.md.tmpl)), `.cursor/rules/00-sdd-core.mdc` ([cursor-rule.mdc.tmpl](./templates/cursor-rule.mdc.tmpl)), `<pkg>/AGENTS.md` ([PACKAGE_AGENTS.md.tmpl](./templates/PACKAGE_AGENTS.md.tmpl)), and optional `.github/workflows/ci.yml` ([ci-github.yml.tmpl](./templates/ci-github.yml.tmpl)) + `.githooks/pre-commit` ([pre-commit.sh.tmpl](./templates/pre-commit.sh.tmpl), activated via `setup` only if no existing hook manager conflicts).
5. Build a minimal pure-core/shell walking skeleton and Red->Green tests referencing baseline `AC-01.*`.

### Phase 5 — Generate Project-Local Autonomous SDD Skills

Using [local-skill.md.tmpl](./templates/local-skill.md.tmpl), create **3–4** (`lean`) or **3–5** (`full`) skills (`< 60` lines each) in `.agents/skills/<name>/SKILL.md` (and symlink `.claude/skills/<name>` only if Claude Code is selected):
1. `spec-feature`: route change -> autonomously draft delta spec (`ADDED`/`MODIFIED`/`REMOVED`) from `_template.md` -> record sensible defaults under `Assumptions` -> run `analyze` cross-check vs `SPEC.md` & `ARCHITECTURE.md` -> set `Status: Approved` and proceed straight to `implement-feature` (pause **only** for destructive/breaking/security blockers).
2. `implement-feature`: verify `Approved` spec (auto-run `spec-feature` first if missing) -> work on branch/worktree -> strict **Red -> Green -> Refactor** per `AC-*` with anti-rationalization bans and **3-attempt circuit breaker** -> update slice checkboxes (refine own `Assumptions` without weakening user invariants if implementation reveals a detail gap).
3. `verify-and-commit`: run `check` (incl. `spec-check.sh`) -> **Two-Stage Review** (Pass 1: Spec Compliance; Pass 2: Code Quality, fresh subagent/context when available) -> **Compound Step** (3–5 lines in `docs/knowledge/gotchas.md` if traps emerged) -> sync `SPEC.md`, archive spec to `docs/specs/archive/`, stage explicit files, Conventional Commit.
4. `reconcile-drift` *(`full` / multi-agent)*: audit `git log`, code, and tests vs `SPEC.md` & `ARCHITECTURE.md`; sync minimal patches.
5. **0–1 domain skill** only if genuinely high-leverage.

### Phase 6 — Green-Baseline Verification & Safe Handoff

1. Initialize git (`git init`) if needed; verify `git status --short`.
2. Run unified `check` (incl. `./scripts/spec-check.sh`) until exit `0`.
3. Stage explicit files (never `git add -A`, never stage `.agents/STATE.md`), honor hooks/signing, and commit: `chore: bootstrap spec-driven architecture and agent harness`.
4. Report concisely: file tree, `AGENTS.md` line count, `check` summary, local SDD skills, and chosen assumptions.
