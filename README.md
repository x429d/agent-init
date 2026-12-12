# agent-init

[![CI](https://github.com/x429d/agent-init/actions/workflows/ci.yml/badge.svg)](https://github.com/x429d/agent-init/actions/workflows/ci.yml)
[![npm](https://img.shields.io/npm/v/%40x429d%2Fagent-init?label=npm&color=CB3837&logo=npm&logoColor=white)](https://www.npmjs.com/package/@x429d/agent-init)
[![Node](https://img.shields.io/badge/Node-%3E%3D18-339933?logo=node.js&logoColor=white)](https://nodejs.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A zero-ceremony bootstrap skill for AI coding agents. Sets up strict typing, architecture boundary linters, tests, a unified `check` command, and a compact `AGENTS.md` (35–50 lines) in 2 steps—with optional lightweight planning (`plan-spec`) and zero forced `.md` bureaucracy.

Compatible with **OpenCode**, **Antigravity**, **Codex**, **Cursor**, **Claude Code**, **Pi**, and **Hermes** ([agentskills.io](https://agentskills.io)) · [npm (`@x429d/agent-init`)](https://www.npmjs.com/package/@x429d/agent-init) · [GitHub](https://github.com/x429d/agent-init).

---

## Philosophy: Code Checks > Paperwork

- **Strict Code Gates by Default:** Enforces strict typing, boundary linters (`import-linter`, `dependency-cruiser`, `depguard`, `deptrac`, workspace crates), tests, and a single `check` command.
- **Zero Forced Docs:** No `SPEC.md`, `STATE.md`, `ADR`, `CHANGELOG.md`, `spec-check.sh`, or multi-skill pipelines unless you explicitly ask for them.
- **80/20 Opt-In Planning (`plan-spec`):** Routine tasks go straight to code and tests. When a feature is genuinely complex, invoke `plan-spec` for a 20–30 line inline plan before coding.
- **You Stay in Control:** Never auto-commits without asking and never traps you in multi-turn interviews when stack and goal are already clear.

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

## Workflow (2 Steps)

```text
Step 1: Scan & Compact Plan   ──▶  Infer stack/repo + live versions -> 5–10 line init plan
Step 2: Scaffold & Green check──▶  Strict configs + boundary linter + AGENTS.md + CLAUDE.md + test -> `check`
```

### Default Generated Layout

```text
.
├── AGENTS.md                       # Compact control plane (35–50 lines)
├── CLAUDE.md                       # 1-line `@AGENTS.md` pointer (cross-OS, zero symlinks)
├── Makefile / justfile             # Unified fmt, lint (boundary linter), typecheck, test, build, check
├── src/                            # Walking skeleton (pure core isolated from I/O)
├── tests/                          # Real smoke/unit test
└── .agents/
    └── skills/
        └── plan-spec/              # Optional 1-skill opt-in: 20–30 line inline plan on request
```

> **Opt-In Heavy SDD:** If you explicitly ask for persistent specs, `spec-check.sh`, `.agents/STATE.md`, `ADR`, `knowledge/`, CI, or `.githooks/pre-commit`, `agent-init` loads [references/opt-in-sdd.md](./references/opt-in-sdd.md) and adds only what you requested.

---

## Repository Structure

| Path | Purpose |
| :--- | :--- |
| [SKILL.md](./SKILL.md) | Main 2-step workflow, brownfield & upgrade modes |
| [references/coding-standards.md](./references/coding-standards.md) | Strict typing, clean core & readability standards |
| [references/stack-presets.md](./references/stack-presets.md) | Stack index + offline fallback -> [stacks/](./references/stacks) (`rust`, `python`, `ts`, `go`, `php`, `generic`) |
| [references/harness-wiring.md](./references/harness-wiring.md) | Cross-OS harness adapters (all 7 harnesses), hooks & monorepo rules |
| [references/opt-in-sdd.md](./references/opt-in-sdd.md) | Opt-in SDD docs/skills/hooks (loaded only on explicit request) |
| [templates/](./templates) | Default (`AGENTS.md`, `plan-spec`) and opt-in (`SPEC.md`, `spec-check.sh`, CI, hooks) templates |
| [examples/](./examples) | Sample compact [AGENTS.md](./examples/sample-agents.md) and opt-in [feature spec](./examples/sample-spec.md) |
| [evals/](./evals) | Self-verification suite ([run-evals.sh](./evals/run-evals.sh)) + [behavioral grader](./evals/behavioral/README.md) |
| [bin/cli.mjs](./bin/cli.mjs) | Zero-dependency Node CLI for `npx` / `npm` installation across harnesses |
| [scripts/install-global.sh](./scripts/install-global.sh) | Global bash wiring script for all 7 harnesses |

---

## Self-Verification

```bash
./evals/run-evals.sh
npx @x429d/agent-init --doctor
```

---

## License

[MIT](./LICENSE)
