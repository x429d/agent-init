# Cross-Harness Wiring, Hooks & Monorepo Conventions

Single source of truth across **OpenCode**, **Antigravity**, **Codex**, **Cursor**, **Claude Code**, **Pi**, and **Hermes** (`<= 70` lines).

## Standard Locations & Global Wiring

| Harness | Global Discovery | Project-Level Discovery |
| :--- | :--- | :--- |
| OpenCode / Codex / Cursor / Pi | Native `~/.agents/skills/` (Pi also reads `~/.pi/agent/skills/`) | Native `AGENTS.md` + `.agents/skills/` (Pi also `.pi/skills/`) |
| Antigravity | `~/.gemini/config/skills.json` -> resolved `~/.agents/skills` | Native `AGENTS.md` + `.agents/skills/` |
| Claude Code | Symlink `~/.claude/skills/agent-init` (`--with-claude` or `--all`) | `CLAUDE.md` (`@AGENTS.md` 1-line pointer) + optional `.claude/skills/*` |
| Hermes | Symlink `~/.hermes/skills/agent-init` (`--with-hermes` or `--all`) or `external_dirs` | Native `AGENTS.md` + `.agents/skills/` (when workspace trusted) |

## Cross-OS Thin Project Adapters
- **`CLAUDE.md`:** Write a 1-line pointer file containing `@AGENTS.md` (works identically on Windows, macOS, and Linux without symlink privileges; never duplicate `AGENTS.md`).
- **`.claude/skills/<name>`:** Create symlinks (`../../.agents/skills/<name>`) **only** when Claude Code is targeted (or copy on symlink-restricted OSes).
- **`.cursor/rules/00-sdd-core.mdc`:** Optional `<= 15`-line `alwaysApply: true` pointer from [cursor-rule.mdc.tmpl](../templates/cursor-rule.mdc.tmpl) when Cursor is targeted in `full` profile.
- **Pi & Hermes:** Both discover `AGENTS.md` and `.agents/skills/` natively in project repositories—zero extra project adapters needed.

## Harness-Neutral Authoring & Safe Git Hooks
- Never put harness-specific tool names (`read_file`, `run_command`, `ask_question`, `skill_view`) or proprietary XML inside `SKILL.md` or generated skills; use `agentskills.io` frontmatter + relative links.
- **Git & Harness Hooks (`full` profile):**
  1. First check `git config --get core.hooksPath` and existing hook tools (`.husky/`, `lefthook.yml`, `.pre-commit-config.yaml`). If another manager exists, **never overwrite `core.hooksPath`**—integrate `spec-check.sh` into that manager instead.
  2. Otherwise, install `.githooks/pre-commit` from [pre-commit.sh.tmpl](../templates/pre-commit.sh.tmpl) (`chmod +x`), activate it in Phase 4 (`git config core.hooksPath .githooks`), and expose a `setup` target in `Makefile`/`justfile` so fresh clones enable hooks in one command.
  3. For Claude Code, an optional `PreToolUse` hook can similarly block `git add -A` or `--no-verify`.

## Monorepo Support (`apps/*`, `packages/*`)
1. Root `AGENTS.md` (`< 120` lines) holds global SDD rules, routing matrix, and root `check`.
2. Package `<pkg>/AGENTS.md` (`< 80` lines, from [PACKAGE_AGENTS.md.tmpl](../templates/PACKAGE_AGENTS.md.tmpl)) holds only package-local commands and boundaries (never duplicates root rules).
3. Keep cross-service contracts in root `docs/SPEC.md`; add `<pkg>/docs/SPEC.md` only for independently versioned services/libs.
