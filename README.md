# agent-init

A Spec-Driven Development (SDD) bootstrap skill for AI coding agents. Initializes new repositories—or retrofits existing ones non-destructively—with a tight engineering control plane, living specs, strict typing, unified verification gates, and tailored project-local SDD skills with zero bloat.

Compatible with **OpenCode**, **Antigravity**, **Codex**, **Cursor**, and **Claude Code** ([agentskills.io](https://agentskills.io)).

---

## Why `agent-init`?

Most AI-generated repos drift quickly: specs go stale, architecture boundaries erode, type safety gets bypassed, and agents jump straight into coding without resolving ambiguity.

`agent-init` solves this from commit #1:

- **Spec-First Truth:** No skeleton or feature code is written until invariants, domain contracts, and testable `REQ-*` / `AC-*` acceptance criteria are free of `[NEEDS CLARIFICATION]` markers and approved.
- **Zero-Bloat Two-Layer Specs:** A living master spec (`docs/SPEC.md`) plus lean per-feature specs (`docs/specs/NNNN-<slug>.md`, `<= 120` lines) reconciled back on completion.
- **Hard Signal & Size Caps:** `AGENTS.md < 120` lines, `3–4` local SDD skills (`< 60` lines each), `docs/STATE.md <= 40` lines, and `docs/knowledge/* <= 50` lines.
- **Brownfield Reverse-Spec Mode:** Non-destructive audit & overlay for existing codebases—extracts *observed* contracts and flags `[GAP]`s without overwriting source code.
- **Strict Craft & Live Freshness:** Verifies live toolchain/package versions before writing manifests, enforces strict typing and top-down clean code, and gates completion on a unified `check` target.

---

## Installation

Clone into your global `~/.agents/skills/` directory:

```bash
git clone https://github.com/x429d/agent-init.git ~/.agents/skills/agent-init
```

### Harness Wiring

- **OpenCode / Codex / Cursor:** Automatically discovered from `~/.agents/skills/agent-init`.
- **Antigravity:** Register the resolved path in `~/.gemini/config/skills.json` using the included idempotent helper:

```bash
~/.agents/skills/agent-init/scripts/install-global.sh
```

- **Claude Code (optional):** Pass `--with-claude` to symlink global skills into `~/.claude/skills/`:

```bash
~/.agents/skills/agent-init/scripts/install-global.sh --with-claude
```

---

## Workflow

`agent-init` runs in **6 gated phases**:

```text
1. Discovery & Spec Interview  ──▶  6 compact questions + [NEEDS CLARIFICATION] triage
2. Live Freshness / Code Audit ──▶  Verify tool/package versions (+ brownfield reverse-spec)
3. Spec & Blueprint Gate       ──▶  Approve SPEC draft (REQ/AC) + tree, boundaries & check
4. Scaffold & Walking Skeleton ──▶  Control plane + typed core/shell + baseline AC-* tests
5. Local SDD Skills            ──▶  Generate spec-feature, implement-feature, verify-and-commit
6. Green Baseline & Commit     ──▶  Run unified `check` (exit 0), sync STATE.md, git commit
```

### Generated Repository Layout

```text
.
├── AGENTS.md                       # Primary agent control plane (< 120 lines)
├── CHANGELOG.md                    # Keep a Changelog ([Unreleased])
├── Makefile / justfile             # Unified fmt, lint, typecheck, test, build, check
├── docs/
│   ├── SPEC.md                     # Living system spec, invariants, contracts & REQ-* index
│   ├── ARCHITECTURE.md             # Module boundaries & dependency rules
│   ├── STATE.md                    # Live session memory & active spec (<= 40 lines)
│   ├── adr/
│   │   └── 0001-initial-architecture.md
│   ├── knowledge/
│   │   ├── INDEX.md                # Signal-only topic index (<= 50 lines/file)
│   │   ├── domain.md
│   │   ├── environment.md
│   │   └── gotchas.md
│   └── specs/
│       └── _template.md            # Lean per-feature spec template (NNNN-<slug>.md)
└── .agents/
    └── skills/
        ├── spec-feature/           # Draft & clarify spec + slices; gate before coding
        ├── implement-feature/      # Execute approved slices with AC-* tests
        └── verify-and-commit/      # Run check, audit spec compliance + diff, reconcile & commit
```

---

## Repository Structure

| Path | Purpose |
| :--- | :--- |
| [SKILL.md](./SKILL.md) | Main skill instructions and 6-phase workflow |
| [references/spec-driven-development.md](./references/spec-driven-development.md) | Two-layer SDD protocol, sizing rules, traceability & brownfield reverse-spec |
| [references/coding-standards.md](./references/coding-standards.md) | Implicit senior craft, strict typing, and surgical diff rules |
| [references/stack-presets.md](./references/stack-presets.md) | Freshness checks and strict toolchain configs (Rust, Python, TS, Go, PHP, fallback) |
| [references/harness-wiring.md](./references/harness-wiring.md) | Cross-harness discovery and single-source-of-truth conventions |
| [templates/](./templates) | Control-plane, spec, ADR, state, changelog, knowledge, and local skill templates |
| [scripts/install-global.sh](./scripts/install-global.sh) | Idempotent global wiring script for Antigravity, OpenCode, and Claude Code |

---

## License

[MIT](./LICENSE)
