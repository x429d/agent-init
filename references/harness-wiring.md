# Cross-Harness Wiring & Monorepo Conventions

Single source of truth across AI coding harnesses with zero duplicate rule files.

## Standard Skill Locations

| Scope | Canonical Path | Purpose |
| :--- | :--- | :--- |
| Global skills | `~/.agents/skills/<name>/SKILL.md` | Personal skills shared across repos (e.g., `agent-init`) |
| Project-local skills | `.agents/skills/<name>/SKILL.md` | Repo-specific SDD workflows committed to git (3–4 in `lean`, 3–5 in `full`) |
| Repo instructions | `AGENTS.md` | Primary agent control plane (`< 120` lines) |

## Thin Harness Adapters (Zero Rule Duplication)

### 1. OpenCode & Codex
- **Skills:** Discovers `~/.agents/skills/` and `.agents/skills/` natively (`agentskills.io` standard).
- **Repo Rules:** Reads `AGENTS.md` automatically at session start.

### 2. Antigravity
- **Global Skills:** Register the resolved absolute path of `~/.agents/skills` inside `~/.gemini/config/skills.json` under `"entries"`. Run `scripts/install-global.sh` to wire idempotently with a `.bak` backup.
- **Project-Local Skills:** Automatically discovers `.agents/skills/<name>/SKILL.md` by walking up from CWD to the git root.
- **Repo Rules:** Reads `AGENTS.md` natively; list project skills under `Project Skills` in `AGENTS.md`.

### 3. Claude Code
- **Global Skills:** Run `scripts/install-global.sh --with-claude` to symlink `~/.agents/skills/*` into `~/.claude/skills/`.
- **Project-Local Skills (thin adapter):** Symlink each generated skill `.claude/skills/<name>` -> `../../.agents/skills/<name>` when Claude Code is among target harnesses.
- **Repo Rules (`CLAUDE.md`):** **NEVER** duplicate `AGENTS.md`. Use `ln -s AGENTS.md CLAUDE.md` (or a 3-line `@AGENTS.md` pointer file if symlinks are disallowed).

### 4. Cursor
- **Skills:** Reads `~/.agents/skills/` and `.agents/skills/` natively (`agentskills.io`).
- **Repo Rules (thin adapter):** Reads `AGENTS.md` natively. When Cursor is among target harnesses in `full` profile, optionally add `.cursor/rules/00-sdd-core.mdc` from [cursor-rule.mdc.tmpl](../templates/cursor-rule.mdc.tmpl) (`alwaysApply: true`, `<= 15` lines) pointing to `AGENTS.md` and `docs/SPEC.md` without duplicating rules.

## Monorepo Support
When bootstrapping or retrofitting a workspace with `apps/*` or `packages/*`:
1. **Root `AGENTS.md`:** Holds global SDD rules, Change Routing Matrix, cross-package dependency rules, and root `check` orchestration (`< 120` lines).
2. **Package Overrides (`<pkg>/AGENTS.md`):** Instantiate from [PACKAGE_AGENTS.md.tmpl](../templates/PACKAGE_AGENTS.md.tmpl) (`< 80` lines) **only** for packages with distinct toolchains or strict boundary rules; never repeat root rules.
3. **Specs Placement:** Keep cross-service contracts and system invariants in root `docs/SPEC.md` and `docs/specs/`; add `<pkg>/docs/SPEC.md` only for independently versioned deployables/libraries.
4. **Validation:** `scripts/spec-check.sh` automatically validates root files plus any `<apps|packages>/*/AGENTS.md` and `<apps|packages>/*/docs/SPEC.md`.
