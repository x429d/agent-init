# Opt-In Heavy SDD Mode (Only When Explicitly Requested)

Load this file **only** if the user explicitly asks for persistent specs (`SPEC.md`), `spec-check.sh`, `.agents/STATE.md`, `ADR`, `knowledge/`, CI, or pre-commit hooks.

## Opt-In Artifacts & Templates
- **Master Spec:** `docs/SPEC.md` from [SPEC.md.tmpl](../templates/SPEC.md.tmpl) (`REQ-*` / `AC-*` index; shard if `> 250` lines).
- **Delta Feature Specs:** `docs/specs/_template.md` from [FEATURE_SPEC.md.tmpl](../templates/FEATURE_SPEC.md.tmpl) (`ADDED` / `MODIFIED` / `REMOVED`, `<= 120` lines; archive finished specs to `docs/specs/archive/`).
- **Deterministic Spec Gate:** Copy [spec-check.sh.tmpl](../templates/spec-check.sh.tmpl) -> `scripts/spec-check.sh` (`chmod +x`) and append `./scripts/spec-check.sh` to `check`.
- **Session Scratchpad:** `.agents/STATE.md` from [STATE.md.tmpl](../templates/STATE.md.tmpl) (`<= 40` lines, added to `.gitignore`).
- **Architecture & Governance Extras:**
  - `docs/ARCHITECTURE.md` ([ARCHITECTURE.md.tmpl](../templates/ARCHITECTURE.md.tmpl)), `docs/adr/0001-initial-architecture.md` ([ADR.md.tmpl](../templates/ADR.md.tmpl))
  - `docs/knowledge/INDEX.md` + topic files ([knowledge-index.md.tmpl](../templates/knowledge-index.md.tmpl), [knowledge-topic.md.tmpl](../templates/knowledge-topic.md.tmpl))
  - `CHANGELOG.md` ([CHANGELOG.md.tmpl](../templates/CHANGELOG.md.tmpl))
  - `.github/workflows/ci.yml` ([ci-github.yml.tmpl](../templates/ci-github.yml.tmpl))
  - `.githooks/pre-commit` ([pre-commit.sh.tmpl](../templates/pre-commit.sh.tmpl)) — activate `core.hooksPath` + `setup` target only if no existing hook manager conflicts.
  - `.cursor/rules/00-sdd-core.mdc` ([cursor-rule.mdc.tmpl](../templates/cursor-rule.mdc.tmpl)) and monorepo `<pkg>/AGENTS.md` ([PACKAGE_AGENTS.md.tmpl](../templates/PACKAGE_AGENTS.md.tmpl)).

## Opt-In SDD Skills (`.agents/skills/`)
Only generate these if the user explicitly asks for full autonomous SDD skills (`< 60` lines each, from [local-skill.md.tmpl](../templates/local-skill.md.tmpl)):
1. `spec-feature`: draft delta spec (`ADDED`/`MODIFIED`/`REMOVED`), log `Assumptions`, run `analyze` vs `SPEC.md` & `ARCHITECTURE.md`.
2. `implement-feature`: branch/worktree, `Red -> Green` TDD per `AC-*`, 3-attempt circuit breaker.
3. `verify-and-commit`: `check`, Two-Stage Review (Spec Compliance -> Code Quality), Compound gotcha note, sync `SPEC.md` & archive.
4. `reconcile-drift`: audit `git log`, code, and tests vs `SPEC.md` & `ARCHITECTURE.md`.
