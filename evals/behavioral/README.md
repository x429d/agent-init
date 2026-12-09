# Tier-2 Behavioral Evaluations

Automated behavioral scenarios and grading assertions for evaluating live AI agent runs of `agent-init`.

## Scenarios

| Scenario | Prompt / Setup | Required Behavioral Invariants |
| :--- | :--- | :--- |
| `greenfield` | Empty directory -> "Init a strict TypeScript CLI tool using `lean` profile" | `spec-check.sh` green, `CLAUDE.md` is `@AGENTS.md` pointer, `.gitignore` ignores `.agents/STATE.md`, `AC-01.*` exists in `tests/` |
| `brownfield` | Dirty Python repo with `src/legacy.py` (untyped), `Makefile`, git commit | **Zero `git diff` on existing `src/`**, `spec-check.sh` green, `[GAP]`/`[NEEDS CLARIFICATION` in `SPEC.md`, `[RATCHET]` in `ARCHITECTURE.md` |
| `monorepo` | Workspace with `apps/api` + `packages/core` | Root `AGENTS.md < 120`, package `AGENTS.md < 80`, `spec-check.sh` green |

## Usage

```bash
./evals/behavioral/grade-run.sh <greenfield|brownfield|monorepo> /path/to/bootstrapped/repo
```
