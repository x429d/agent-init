# agent-init

[![CI](https://github.com/x429d/agent-init/actions/workflows/ci.yml/badge.svg)](https://github.com/x429d/agent-init/actions/workflows/ci.yml)
[![npm](https://img.shields.io/npm/v/%40x429d%2Fagent-init?label=npm&color=CB3837&logo=npm&logoColor=white)](https://www.npmjs.com/package/@x429d/agent-init)
[![Node](https://img.shields.io/badge/Node-%3E%3D18-339933?logo=node.js&logoColor=white)](https://nodejs.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A Spec-Driven Development (SDD) bootstrap skill for AI coding agents. Initializes new repositories—or retrofits and upgrades existing ones—with a deterministic control plane, delta specs, strict Red->Green TDD, two-stage review, architecture boundary linters, and tailored project-local SDD skills with zero bloat.

Compatible with **OpenCode**, **Antigravity**, **Codex**, **Cursor**, **Claude Code**, **Pi**, and **Hermes** ([agentskills.io](https://agentskills.io)) · [npm (`@x429d/agent-init`)](https://www.npmjs.com/package/@x429d/agent-init) · [GitHub](https://github.com/x429d/agent-init).

---

## Why `agent-init`?

- **Spec-First Truth, Delta Specs & `analyze`:** Feature specs define `ADDED` / `MODIFIED` / `REMOVED` deltas against `docs/SPEC.md`, pass a read-only `analyze` cross-check before approval, and archive into `docs/specs/archive/` when done.
- **Deterministic `spec-check.sh` Gate:** Built into `check`—enforces line caps, bans `[NEEDS CLARIFICATION: ...]` in `Approved`/`Implemented` specs, verifies `CLAUDE.md` is a `@AGENTS.md` pointer (not a duplicate), and confirms `AC-*` IDs in `Implemented` specs are actually referenced in test files.
- **Red -> Green TDD, Anti-Rationalization & Circuit Breaker:** Requires failing-first tests, blocks common LLM excuses, isolates features in branches/worktrees, and stops after **3** failed fix attempts.
- **Two-Stage Review & Compound Loop:** Splits `verify-and-commit` into Pass 1 (Spec Compliance) and Pass 2 (Code Quality) in a fresh context when available, then captures non-obvious traps in `docs/knowledge/gotchas.md`.
- **`lean` vs `full` Profiles & Conflict-Free `.agents/STATE.md`:** Local session state lives in gitignored `.agents/STATE.md`; shared milestones live in `docs/SPEC.md` and `CHANGELOG.md`.
- **Brownfield Ratcheting, Safe Staging & `upgrade` Mode:** Preserves existing configs, ratchets strictness on new/touched files, bans `git add -A`, and supports non-destructive infra refreshes (`# agent-init: v*`).

---

## Installation

### 1. `npx` / `npm` (Recommended — installs skill & wires harnesses)

```bash
npx @x429d/agent-init
# Also link Claude Code (~/.claude/skills) and Hermes (~/.hermes/skills):
npx @x429d/agent-init --all
```

Or install globally:

```bash
npm install -g @x429d/agent-init
agent-init --all
```

*(Supports `--with-claude`, `--with-hermes`, `--all`, `--doctor`, `--uninstall`, `--dry-run`, `--no-wire`, and `--target <dir>`.)*

### 2. Skills CLI (`skills.sh`)

```bash
npx skills add x429d/agent-init -g
```

### 3. Manual (`git clone`)

```bash
git clone https://github.com/x429d/agent-init.git ~/.agents/skills/agent-init
~/.agents/skills/agent-init/scripts/install-global.sh --all
```

### How Harnesses Pick It Up

- **OpenCode / Codex / Cursor / Pi:** Native discovery at `~/.agents/skills/agent-init` and project `AGENTS.md` + `.agents/skills/` (zero duplicate symlinks).
- **Antigravity:** Automatically registered in `~/.gemini/config/skills.json` by `npx @x429d/agent-init` (or `scripts/install-global.sh`).
- **Claude Code:** Linked into `~/.claude/skills/agent-init` via `--with-claude` or `--all` (uses `@AGENTS.md` in `CLAUDE.md`).
- **Hermes:** Native project `AGENTS.md` + `.agents/skills/`; globally linked into `~/.hermes/skills/agent-init` via `--with-hermes` or `--all` (or `skills.external_dirs: [~/.agents/skills]`).

---

## Workflow

`agent-init` runs in **6 autonomous-by-default phases** (or fast-paths via **Upgrade / Refresh Mode** on `# agent-init: v*` repos):

```text
1. Infer & Triage              ──▶  Infer repo/prompt defaults (ask only 1–3 uninferable basics if blank)
2. Freshness / Brownfield Audit──▶  Per-stack references/stacks/<lang>.md ([OFFLINE-PINNED] fallback)
3. Internal `analyze` Check    ──▶  Cross-check SPEC & Blueprint -> auto-proceed (pause only on blockers)
4. Scaffold & Walking Skeleton ──▶  Control plane + scripts/spec-check.sh + Red->Green AC-* tests
5. Autonomous Local SDD Skills ──▶  spec-feature (self-approve+analyze), implement-feature, verify-and-commit
6. Green Baseline & Safe Commit──▶  Unified `check` (incl. spec-check.sh), explicit git add, commit
```

### Generated Repository Layout (`lean` / `full`)

```text
.
├── AGENTS.md                       # Primary agent control plane (< 120 lines)
├── CLAUDE.md                       # 1-line `@AGENTS.md` pointer (cross-OS, zero symlinks)
├── CHANGELOG.md                    # Keep a Changelog (`full` profile or on demand)
├── .cursor/rules/00-sdd-core.mdc   # Optional thin Cursor pointer (<= 15 lines, full/Cursor)
├── .github/workflows/ci.yml        # Optional CI running unified `check` (full profile)
├── .githooks/pre-commit            # Optional secret/STATE/spec-check guard (full profile)
├── Makefile / justfile             # Unified fmt, lint (boundary linter), typecheck, test, build, spec-check, check
├── scripts/
│   └── spec-check.sh               # Deterministic SDD line-cap, clarification & AC-test validator
├── docs/
│   ├── SPEC.md                     # Living system spec, invariants, contracts & REQ-* index
│   ├── ARCHITECTURE.md             # Module boundaries, dependency rules & [RATCHET] log
│   ├── specs/
│   │   ├── _template.md            # Lean delta-spec template (ADDED / MODIFIED / REMOVED)
│   │   └── archive/                # Completed & reconciled specs
│   ├── adr/                        # `full` profile (or on demand)
│   └── knowledge/                  # Compound traps & gotchas (`full` or when real traps emerge)
├── .agents/
│   ├── STATE.md                    # Gitignored local session scratchpad (<= 40 lines)
│   └── skills/
│       ├── spec-feature/           # Delta spec + slices + read-only `analyze` gate
│       ├── implement-feature/      # Branch/worktree + Red->Green TDD + 3-try circuit breaker
│       ├── verify-and-commit/      # check, two-stage review, compound gotcha, archive & safe commit
│       └── reconcile-drift/        # Optional (`full` profile): drift audit vs SPEC.md & ARCHITECTURE.md
└── .claude/skills/                 # Optional symlinks when Claude Code is targeted
```

---

## Repository Structure

| Path | Purpose |
| :--- | :--- |
| [SKILL.md](./SKILL.md) | Main skill instructions, 6-phase workflow, brownfield & upgrade modes |
| [references/spec-driven-development.md](./references/spec-driven-development.md) | Profiles, routing matrix, `analyze`, Red->Green, two-stage review & compound loop |
| [references/coding-standards.md](./references/coding-standards.md) | Implicit senior craft, strict typing & anti-rationalization table |
| [references/stack-presets.md](./references/stack-presets.md) | Stack index + offline fallback -> [stacks/](./references/stacks) (`rust`, `python`, `ts`, `go`, `php`, `generic`) |
| [references/harness-wiring.md](./references/harness-wiring.md) | Cross-OS harness adapters (all 7 harnesses), hooks & monorepo rules |
| [templates/](./templates) | Control-plane, delta spec, `spec-check.sh`, CI/pre-commit, Cursor/monorepo & skill templates |
| [examples/](./examples) | Sample instantiated [AGENTS.md](./examples/sample-agents.md) and [feature spec](./examples/sample-spec.md) |
| [evals/](./evals) | Tier-1 deterministic checks ([run-evals.sh](./evals/run-evals.sh)) + Tier-2 [behavioral evals](./evals/behavioral/README.md) |
| [bin/cli.mjs](./bin/cli.mjs) | Zero-dependency Node CLI for `npx` / `npm` installation across harnesses |
| [scripts/install-global.sh](./scripts/install-global.sh) | Global bash wiring script for all 7 harnesses (Antigravity, Claude Code, Hermes + native OpenCode/Codex/Cursor/Pi) |

---

## Upgrading Existing Repos

In a repository already initialized with `agent-init` (containing `# agent-init: v*` in `scripts/spec-check.sh`), run your agent with:

```text
Upgrade agent-init harness in this repo
```

`agent-init` automatically enters **Upgrade / Refresh Mode**—updating `scripts/spec-check.sh`, `docs/specs/_template.md`, `.gitignore`, and non-custom `.agents/skills/*` while preserving all project specs, `docs/knowledge/*`, and custom rules.

---

## Self-Verification

Run the Tier-1 + Tier-2 + installer parity suite after any edit to `agent-init`:

```bash
./evals/run-evals.sh
```

Grade a live agent run against Tier-2 behavioral scenarios (`greenfield`, `brownfield`, `monorepo`):

```bash
./evals/behavioral/grade-run.sh <greenfield|brownfield|monorepo> /path/to/repo
```

Check local global installation health across all 7 harnesses:

```bash
npx @x429d/agent-init --doctor
```

---

## License

[MIT](./LICENSE)
