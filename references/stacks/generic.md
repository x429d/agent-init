# Generic / Custom Stack Fallback

- **Freshness Checks:** Verify compiler/interpreter `--version` and local/remote package index before pinning.
- **Boundary Enforcement:** Add a lightweight `rg`/`grep` forbidden-import assertion in `lint` matching `docs/ARCHITECTURE.md` rules when no AST boundary tool exists.
- **Required Baseline:**
  - `.editorconfig` and `.gitignore`
  - Deterministic lockfile or `.tool-versions` / `mise.toml`
  - `Makefile` or `justfile` implementing `fmt`, `lint`, `typecheck` (strictest static checker available), `test`, `build`, and `check`
  - At least 1 real executable test verifying the entry point exits cleanly.
