# Cross-Harness Wiring Conventions

Single source of truth across AI coding harnesses with zero duplicate rule files.

## Standard Skill Locations

| Scope | Canonical Path | Purpose |
| :--- | :--- | :--- |
| Global skills | `~/.agents/skills/<name>/SKILL.md` | Personal skills shared across repos (e.g., `agent-init`) |
| Project-local skills | `.agents/skills/<name>/SKILL.md` | Repo-specific SDD workflows committed to git (3–4 max) |
| Repo instructions | `AGENTS.md` | Primary agent control plane (`< 120` lines) |

## Harness-Specific Wiring

### 1. OpenCode
- **Global & Project Skills:** Discovers `~/.agents/skills/` and `.agents/skills/` natively.
- **Custom Paths (optional):** Can register extra directories under `skills.paths` in `~/.config/opencode/opencode.json`.
- **Repo Rules:** Reads `AGENTS.md` automatically at session start.

### 2. Antigravity
- **Global Skills:** Register the **resolved absolute path** (never rely on literal `~` expansion) of `~/.agents/skills` inside `~/.gemini/config/skills.json` under `"entries"`:
  ```json
  {
    "entries": [
      { "path": "/absolute/path/to/.agents/skills" }
    ]
  }
  ```
  *Note:* If that entry defines `"include_only"`, ensure `"agent-init"` is included in the array (or omit `include_only` to load all skills in the directory). Run `scripts/install-global.sh` to wire this idempotently with a `.bak` backup.
- **Project-Local Skills:** Antigravity automatically discovers `.agents/skills/<name>/SKILL.md` by walking up from CWD to the git root (and honors `.agents/skills.json` if custom paths are needed).
- **Repo Rules:** Reads `AGENTS.md` natively; list project skills under `Project Skills` in `AGENTS.md` so the agent activates them reliably.

### 3. Claude Code
- **Global Skills:** Symlink individual skill folders from `~/.agents/skills/*` into `~/.claude/skills/`:
  `ln -s "$HOME/.agents/skills/agent-init" "$HOME/.claude/skills/agent-init"`
  (or pass `--with-claude` to `scripts/install-global.sh`).
- **Project-Local Skills:** Symlink `.claude/skills/<name>` -> `../../.agents/skills/<name>` only if Claude Code compatibility is explicitly requested.
- **Repo Rules (`CLAUDE.md`):** **NEVER** duplicate `AGENTS.md`. Use either:
  - Symlink: `ln -s AGENTS.md CLAUDE.md`
  - Or a 3-line pointer file:
    ```markdown
    # Claude Code Instructions

    @AGENTS.md
    ```

### 4. Codex & Cursor
- **Skills:** Read `~/.agents/skills/` and `.agents/skills/` natively (`agentskills.io` standard).
- **Repo Rules:** Read `AGENTS.md` at the repository root natively.
