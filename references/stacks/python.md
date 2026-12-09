# Python Stack Preset

- **Freshness Checks:** `uv --version`, `python3 --version`, `uv pip index versions <pkg>`
- **Toolchain & Strictness (`pyproject.toml`):**
  - Package manager: `uv` (`pyproject.toml` + `uv.lock`)
  - Formatter/Linter: `ruff` (`select = ["E", "F", "I", "UP", "B", "SIM", "RET", "RUF", "ANN"]`)
  - Typechecker: `pyright` (`typeCheckingMode = "strict"`) or `mypy --strict`
  - Tests: `pytest` (`testpaths = ["tests"]`)
- **Boundary Enforcement:** `import-linter` (`[tool.importlinter]` `layers` or `forbidden` contracts forbidding `domain` -> `infra`/`cli`), run `uv run lint-imports` in `lint`.
- **Brownfield Ratchet:** Scope `pyright` `strict = ["src/new_pkg"]` (or `exclude` legacy paths) while logging `[RATCHET]` items in `docs/ARCHITECTURE.md`.
- **Unified Targets:**
  - `fmt`: `uv run ruff format .`
  - `lint`: `uv run ruff check . && uv run lint-imports`
  - `typecheck`: `uv run pyright`
  - `test`: `uv run pytest`
  - `build`: `uv build`
  - `spec-check`: `./scripts/spec-check.sh`
  - `check`: `uv run ruff format --check . && $(MAKE) lint typecheck test spec-check`
