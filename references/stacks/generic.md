# Generic / Custom Stack Fallback

- **Freshness Checks:** Verify compiler/interpreter `--version` and local/remote package index before pinning.
- **Boundary Enforcement:** Add a lightweight `rg`/`grep` forbidden-import assertion in `lint` matching `docs/ARCHITECTURE.md` rules when no AST boundary tool exists.
- **Required Baseline:**
  - `.editorconfig` and `.gitignore` (including `.agents/STATE.md` and `.agents/*.local.md`)
  - Deterministic lockfile or `.tool-versions` / `mise.toml`
  - `scripts/spec-check.sh`
  - `Makefile` or `justfile` implementing `fmt`, `lint`, `typecheck` (strictest static checker available), `test`, `build`, `spec-check`, and `check`
  - Real smoke/contract tests verifying baseline `AC-*` behavior exits cleanly.
