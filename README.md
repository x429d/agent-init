# agent-init

A Spec-Driven Development (SDD) bootstrap skill for AI coding agents. Initializes new repositories—or retrofits existing ones non-destructively—with a deterministic control plane, living specs, architecture boundary linters, unified verification gates, and tailored project-local SDD skills with zero bloat.

Compatible with **OpenCode**, **Antigravity**, **Codex**, **Cursor**, and **Claude Code** ([agentskills.io](https://agentskills.io)).

---

## Why `agent-init`?

Most AI-generated repos drift quickly: specs go stale, architecture boundaries erode, `STATE.md` causes merge conflicts, and agents get stuck in fix loops or jump straight into coding without resolving ambiguity.

`agent-init` solves this from commit #1:

- **Spec-First Truth & Routing Matrix:** Full `spec-feature` for new features/contracts, fast regression `AC-*` in `docs/SPEC.md` for small bugfixes, `check`-only for pure refactors.
- **Deterministic `spec-check.sh` Gate:** Built right into `check`—enforces line caps (`AGENTS.md < 120`, skills `< 60`, feature specs `<= 120`, `STATE.md <= 40`), bans `[NEEDS CLARIFICATION: ...]` in `Approved`/`Implemented` specs, and blocks unchecked `AC-*` boxes in `Implemented` specs.
- **`lean` vs `full` Profiles & Conflict-Free `STATE.md`:** `docs/STATE.md` is gitignored local session memory (zero branch conflicts); shared milestones live in `docs/SPEC.md` and `CHANGELOG.md`.
- **Brownfield Reverse-Spec, Safe Merge & Ratcheting:** Never clobbers existing configs; merges additively after approval, extracts observed contracts, and ratchets strict typing/linting on new/touched files.
- **Enforced Architecture Boundaries & Circuit Breaker:** Configures `import-linter`, `dependency-cruiser`, `depguard`, `deptrac`, or workspace crate isolation, plus a **3-attempt circuit breaker** in `implement-feature`.
- **Thin Harness Adapters & Monorepo Support:** Symlinks `.claude/skills/*` and `CLAUDE.md -> AGENTS.md`, optional `.cursor/rules/00-sdd-core.mdc`, and `<pkg>/AGENTS.md` overrides (`< 80` lines).

---

## Installation

Clone into your global `~/.agents/skills/` directory:

```bash
git clone https://github.com/x429d/agent-init.git ~/.agents/skills/agent-init
```

### Harness Wiring

- **All 5 Harnesses in One Command (Recommended):**

```bash
~/.agents/skills/agent-init/scripts/install-global.sh --all-harnesses
```

- **What gets wired:**
  - **OpenCode / Codex / Cursor:** Native discovery via `~/.agents/skills/agent-init` (plus symlinks into detected `~/.codex/skills`, `~/.cursor/skills`, `~/.config/opencode/skills`).
  - **Antigravity:** Registers the resolved absolute path in `~/.gemini/config/skills.json`.
  - **Claude Code:** Symlinks `agent-init` into `~/.claude/skills/agent-init` (use `--with-claude` for Claude only).

> Bootstrapped repos also include thin cross-harness adapters by default: `AGENTS.md`, `CLAUDE.md -> AGENTS.md`, `.claude/skills/*`, and `.cursor/rules/00-sdd-core.mdc`.

---

## Workflow

`agent-init` runs in **6 gated phases**:

```text
1. Discovery & Spec Interview  ──▶  6 compact questions (incl. lean/full profile) + clarifications
2. Freshness / Brownfield Audit──▶  Live registry or [OFFLINE-PINNED] cache + reverse-spec/ratchet
3. Spec & Blueprint Gate       ──▶  Approve SPEC draft (REQ/AC), tree, boundary linter & merge diffs
4. Scaffold & Walking Skeleton ──▶  Control plane + scripts/spec-check.sh + typed core & AC-* tests
5. Local SDD Skills & Adapters ──▶  spec-feature, implement-feature, verify-and-commit (+ reconcile-drift)
6. Green Baseline & Commit     ──▶  Run unified `check` (incl. spec-check.sh), git commit
```

### Generated Repository Layout (`lean` / `full`)

```text
.
├── AGENTS.md                       # Primary agent control plane (< 120 lines)
├── CLAUDE.md -> AGENTS.md          # Optional thin adapter for Claude Code
├── .cursor/rules/00-sdd-core.mdc   # Optional thin Cursor pointer (<= 15 lines, full profile)
├── Makefile / justfile             # Unified fmt, lint (boundary linter), typecheck, test, build, spec-check, check
├── scripts/
│   └── spec-check.sh               # Deterministic SDD line-cap, clarification & AC-* validator
├── docs/
│   ├── SPEC.md                     # Living system spec, invariants, contracts & REQ-* index
│   ├── ARCHITECTURE.md             # Module boundaries, dependency rules & [RATCHET] log
│   ├── STATE.md                    # Local session scratchpad (gitignored, <= 40 lines)
│   ├── specs/
│   │   └── _template.md            # Lean per-feature spec template (NNNN-<slug>.md)
│   ├── adr/                        # full profile (or on demand)
│   └── knowledge/                  # full profile (or when non-obvious facts exist)
└── .agents/
    └── skills/
        ├── spec-feature/           # Draft & clarify spec + slices; gate before coding
        ├── implement-feature/      # Execute approved slices with AC-* tests & 3-try circuit breaker
        ├── verify-and-commit/      # Run check, audit spec compliance + diff, sync SPEC.md & commit
        └── reconcile-drift/        # Optional (full profile): audit code/tests vs SPEC.md & ARCHITECTURE.md
```

---

## Repository Structure

| Path | Purpose |
| :--- | :--- |
| [SKILL.md](./SKILL.md) | Main skill instructions and 6-phase workflow |
| [references/spec-driven-development.md](./references/spec-driven-development.md) | `lean`/`full` profiles, routing matrix, circuit breaker & brownfield ratcheting |
| [references/coding-standards.md](./references/coding-standards.md) | Implicit senior craft, strict typing, and surgical diff rules |
| [references/stack-presets.md](./references/stack-presets.md) | Boundary linters, ratcheting, offline fallback & strict toolchains |
| [references/harness-wiring.md](./references/harness-wiring.md) | Thin harness adapters and monorepo support |
| [templates/](./templates) | Control-plane, spec, `spec-check.sh`, Cursor/monorepo, ADR, state & skill templates |
| [examples/](./examples) | Sample instantiated [AGENTS.md](./examples/sample-agents.md) and [feature spec](./examples/sample-spec.md) |
| [evals/run-evals.sh](./evals/run-evals.sh) | Self-test suite verifying links, frontmatter, caps, and `spec-check.sh` cases |
| [scripts/install-global.sh](./scripts/install-global.sh) | Idempotent global wiring script for Antigravity, OpenCode, and Claude Code |

---

## Self-Verification

Run the built-in evaluation suite after any edit to `agent-init`:

```bash
./evals/run-evals.sh
```

---

## License

[MIT](./LICENSE)
