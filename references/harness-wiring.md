# Cross-Harness Wiring & Monorepo Conventions

Single source of truth across all 5 supported AI coding harnesses (**OpenCode**, **Antigravity**, **Codex**, **Cursor**, **Claude Code**) with zero duplicate rule files.

## Standard Skill Locations

| Scope | Canonical Path | Purpose |
| :--- | :--- | :--- |
| Global skills | `~/.agents/skills/<name>/SKILL.md` | Personal skills shared across repos (e.g., `agent-init`) |
| Project-local skills | `.agents/skills/<name>/SKILL.md` | Repo-specific SDD workflows committed to git (3–4 in `lean`, 3–5 in `full`) |
| Repo instructions | `AGENTS.md` | Primary agent control plane (`< 120` lines) |

## Default Cross-Harness Thin Adapters (Enabled Out-of-the-Box)

Bootstrapped repositories work natively across all 5 harnesses unless the user explicitly narrows target harnesses in Phase 1:

### 1. OpenCode & Codex
- **Global & Project Skills:** Discover `~/.agents/skills/` and `.agents/skills/` natively (`agentskills.io` standard).
- **Repo Rules:** Read `AGENTS.md` automatically at session start (including nested `<pkg>/AGENTS.md` in monorepos).

### 2. Antigravity
- **Global Skills:** Register the resolved absolute path of `~/.agents/skills` inside `~/.gemini/config/skills.json` under `"entries"`. Run `scripts/install-global.sh --all-harnesses` to wire idempotently.
- **Project-Local Skills:** Automatically discovers `.agents/skills/<name>/SKILL.md` by walking up from CWD to the git root.
- **Repo Rules:** Reads `AGENTS.md` natively; list project skills under `Project Skills` in `AGENTS.md`.

### 3. Claude Code
- **Global Skills:** Run `scripts/install-global.sh --all-harnesses` (or `--with-claude`) to symlink `agent-init` into `~/.claude/skills/agent-init`.
- **Project-Local Skills (thin adapter):** Symlink each generated skill `.claude/skills/<name>` -> `../../.agents/skills/<name>` by default.
- **Repo Rules (`CLAUDE.md`):** **NEVER** duplicate `AGENTS.md`. Create `ln -s AGENTS.md CLAUDE.md` (or a 3-line `@AGENTS.md` pointer file on filesystems without symlinks). Enforced by `scripts/spec-check.sh`.

### 4. Cursor
- **Skills:** Reads `~/.agents/skills/` and `.agents/skills/` natively (`agentskills.io`).
- **Repo Rules (thin adapter):** Reads `AGENTS.md` natively, and `.cursor/rules/00-sdd-core.mdc` (`<= 15` lines, from [cursor-rule.mdc.tmpl](../templates/cursor-rule.mdc.tmpl)) guarantees `alwaysApply: true` loading across Cursor versions without duplicating `AGENTS.md`.

## Harness-Neutral Skill Authoring Rule
- Never reference harness-specific tool names (e.g. `read_file`, `run_command`, `ask_question`, slash-command syntax) or proprietary XML inside `SKILL.md` or generated `.agents/skills/*/SKILL.md`.
- Stick strictly to standard `agentskills.io` YAML frontmatter (`name`, `description`) and portable relative markdown links so every skill runs identically across all 5 harnesses.

## Monorepo Support
When bootstrapping or retrofitting a workspace with `apps/*` or `packages/*`:
1. **Root `AGENTS.md`:** Holds global SDD rules, Change Routing Matrix, cross-package dependency rules, and root `check` orchestration (`< 120` lines).
2. **Package Overrides (`<pkg>/AGENTS.md`):** Instantiate from [PACKAGE_AGENTS.md.tmpl](../templates/PACKAGE_AGENTS.md.tmpl) (`< 80` lines) **only** for packages with distinct toolchains or strict boundary rules; never repeat root rules.
3. **Specs Placement:** Keep cross-service contracts and system invariants in root `docs/SPEC.md` and `docs/specs/`; add `<pkg>/docs/SPEC.md` only for independently versioned deployables/libraries.
4. **Validation:** `scripts/spec-check.sh` automatically validates root files, thin harness adapters, and any `<apps|packages>/*/AGENTS.md` and `<apps|packages>/*/docs/SPEC.md`.
