---
name: agent-init
description: >-
  Bootstrap a new repository—or retrofit an existing one—with strict typing,
  architecture boundary linters, unified check commands, and a compact
  AGENTS.md with zero bureaucracy. Use when the user asks to initialize a
  project, set up AGENTS.md, linters, or opt-in lightweight planning.
version: "3.0.0"
compatibility: "OpenCode, Antigravity, Codex, Cursor, Claude Code, Pi, Hermes (agentskills.io)"
---

# Agent-Init

Set up a strict, low-ceremony engineering foundation in 2 steps—then get out of the way.

## Core Rules

1. **Code Over Paperwork:** Enforce quality through strict types, boundary linters, tests, and a unified `check` command—never force `.md` specs, `STATE.md`, `ADR`, or `spec-check.sh` by default.
2. **English-Only Repository:** Write **100% of repository artifacts in English**—code, comments, tests, configs, commit messages, `AGENTS.md`, and skills—regardless of conversation language.
3. **Compact Control Plane:** Default `AGENTS.md` MUST be **35–50 lines** (hard cap `< 80` lines). Add a 1-line `CLAUDE.md` (`@AGENTS.md`) for cross-OS Claude compatibility. Generate at most **0–1** local skill (`plan-spec`, `< 40` lines, invoked only when the user asks to plan a complex feature).
4. **Cross-Harness Neutrality:** Keep `SKILL.md` and any generated local skill `agentskills.io`-neutral (no proprietary tool names or XML) so they work identically across **OpenCode, Antigravity, Codex, Cursor, Claude Code, Pi, and Hermes**.
5. **Implicit Senior Craft & Strict Typing:** Prioritize strictest typing, boundary linters ([stack-presets.md](./references/stack-presets.md) + **only** the matching `references/stacks/<lang>.md`), and [coding-standards.md](./references/coding-standards.md). Verify live versions (or `[OFFLINE-PINNED]` from local caches/lockfiles).
6. **No Unsolicited Commits or Nagging:** Never auto-commit unless the user asks. Never run multi-turn interviews when stack and goal are already clear.

## Existing Repo & Upgrade Modes

- **Brownfield Retrofit:** Non-destructive overlay only—never overwrite existing source files, `AGENTS.md`, `CLAUDE.md`, `Makefile`, or existing hook managers (`.husky/`, `lefthook.yml`, `.pre-commit-config.yaml`). Preserve custom rules and ratchet strictness on new/touched modules.
- **Upgrade / Refresh (`# agent-init: v*` present):** Update only `agent-init`-managed infra files without touching project code or docs; re-run `check`.

## Workflow (2 Steps)

### Step 1 — Scan & Compact Plan

Inspect the directory (or user prompt) and load [stack-presets.md](./references/stack-presets.md) + the single matching `references/stacks/<lang>.md`:
- Verify local toolchain (`--version`) and package versions (or `[OFFLINE-PINNED]`).
- Present a **5–10 line init plan**: stack & versions, module boundaries + boundary linter, unified commands (`fmt`, `lint`, `typecheck`, `test`, `build`, `check`), `AGENTS.md` + `CLAUDE.md`, and optional `plan-spec` skill (plus any opt-in extras *only* if explicitly requested).
- If goal and stack are clear from the prompt/repo, proceed immediately (or pause once only if the directory is empty and goal/language are missing).

### Step 2 — Scaffold & Green `check`

Load [harness-wiring.md](./references/harness-wiring.md), [coding-standards.md](./references/coding-standards.md), and needed templates:
1. Create/merge `.gitignore`, `.editorconfig`, dependency manifest, strict typecheck + boundary linter configs, and `Makefile`/`justfile` (`fmt`, `lint`, `typecheck`, `test`, `build`, `check`).
2. Instantiate `AGENTS.md` from [AGENTS.md.tmpl](./templates/AGENTS.md.tmpl) (**35–50 lines**) + 1-line `CLAUDE.md` (`@AGENTS.md`).
3. Create a clean minimal walking-skeleton entry point (pure core isolated from I/O, strict boundary types, explicit contextual errors) and at least **1 real test**.
4. Optionally create `.agents/skills/plan-spec/SKILL.md` from [plan-spec.md.tmpl](./templates/plan-spec.md.tmpl) (and symlink `.claude/skills/plan-spec` only if Claude Code is targeted).
5. **Opt-In Heavy SDD (only if explicitly requested):** Load [opt-in-sdd.md](./references/opt-in-sdd.md) and instantiate requested extras (`docs/SPEC.md`, `docs/specs/_template.md`, `scripts/spec-check.sh`, `.agents/STATE.md`, `docs/adr/`, `docs/knowledge/`, `CHANGELOG.md`, `.github/workflows/ci.yml`, `.githooks/pre-commit`, `.cursor/rules/00-sdd-core.mdc`).
6. Run `check` until it exits `0`, then report the created tree, `AGENTS.md` line count, and `check` output.
