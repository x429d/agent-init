# Cross-Harness Wiring, Hooks & Monorepo Conventions

Single source of truth across **OpenCode**, **Antigravity**, **Codex**, **Cursor**, and **Claude Code** (`<= 70` lines).

## Standard Locations & Global Wiring

| Harness | Global Discovery | Project-Level Discovery |
| :--- | :--- | :--- |
| OpenCode / Codex / Cursor | Native `~/.agents/skills/` (never duplicate symlinks) | Native `AGENTS.md` + `.agents/skills/` |
| Antigravity | `~/.gemini/config/skills.json` -> resolved `~/.agents/skills` | Native `AGENTS.md` + `.agents/skills/` |
| Claude Code | Symlink `~/.claude/skills/agent-init` (`install-global.sh --with-claude`) | `CLAUDE.md` (`@AGENTS.md` 1-line pointer) + optional `.claude/skills/*` |

## Cross-OS Thin Project Adapters
- **`CLAUDE.md`:** Always write a 1-line pointer file containing `@AGENTS.md` (works identically on Windows, macOS, and Linux without symlink privileges; never duplicate `AGENTS.md`).
- **`.claude/skills/<name>`:** Create symlinks (`../../.agents/skills/<name>`) **only** when Claude Code is targeted (or copy if on a symlink-restricted OS).
- **`.cursor/rules/00-sdd-core.mdc`:** Optional `<= 15`-line `alwaysApply: true` pointer from [cursor-rule.mdc.tmpl](../templates/cursor-rule.mdc.tmpl) when Cursor is targeted in `full` profile.

## Harness-Neutral Authoring & Guard Hooks
- Never put harness-specific tool names (`read_file`, `run_command`, `ask_question`) or proprietary XML inside `SKILL.md` or generated skills; use `agentskills.io` frontmatter + relative links.
- **Git & Harness Hooks (`full` profile):** Optionally install `.githooks/pre-commit` from [pre-commit.sh.tmpl](../templates/pre-commit.sh.tmpl) (`git config core.hooksPath .githooks`) to block `.env`/`.agents/STATE.md` commits and run `spec-check.sh`. For Claude Code, a `PreToolUse` hook can similarly block `git add -A` or `--no-verify`.

## Monorepo Support (`apps/*`, `packages/*`)
1. Root `AGENTS.md` (`< 120` lines) holds global SDD rules, routing matrix, and root `check`.
2. Package `<pkg>/AGENTS.md` (`< 80` lines, from [PACKAGE_AGENTS.md.tmpl](../templates/PACKAGE_AGENTS.md.tmpl)) holds only package-local commands and boundaries (never duplicates root rules).
3. Keep cross-service contracts in root `docs/SPEC.md`; add `<pkg>/docs/SPEC.md` only for independently versioned services/libs.
