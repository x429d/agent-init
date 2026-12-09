# Stack Presets & Live Freshness Checks

Use this reference in **Phase 2** (version verification) and **Phase 4** (tooling & `Makefile`/`justfile` targets). Always prioritize the **strictest available static/type checking** for the stack. All stacks must expose unified `fmt`, `lint`, `typecheck`, `test`, `build`, and `check` targets.

## 1. Rust

- **Freshness Checks:**
  - `rustc --version`, `cargo --version`, `rustup show`
  - Crates: `cargo search <crate> --limit 1` or `cargo info <crate>`
- **Toolchain & Config:**
  - Formatter: `rustfmt` (`rustfmt.toml` if non-default)
  - Linter: `clippy` with `Cargo.toml` `[lints.clippy]` (`all = "warn"`, `pedantic = "warn"`, explicit denies for `unwrap_used` in lib code if appropriate)
  - Typecheck: `cargo check --all-targets --all-features`
  - Tests: `cargo nextest run` if installed, else `cargo test`
  - Dependency hygiene: `cargo audit` / `cargo deny` (optional CI), minimal feature flags (`default-features = false` when leaning minimal)
- **Unified Targets:**
  - `fmt`: `cargo fmt --all`
  - `lint`: `cargo clippy --all-targets --all-features -- -D warnings`
  - `typecheck`: `cargo check --all-targets --all-features`
  - `test`: `cargo test` (or `cargo nextest run`)
  - `build`: `cargo build`
  - `check`: `cargo fmt --all -- --check && $(MAKE) lint test build`

## 2. Python

- **Freshness Checks:**
  - `uv --version`, `python3 --version`
  - Packages: `uv pip index versions <pkg>` or PyPI JSON (`https://pypi.org/pypi/<pkg>/json`)
- **Toolchain & Config (`pyproject.toml`):**
  - Package/venv manager: `uv` (`uv sync --frozen` in CI, `pyproject.toml` + `uv.lock`)
  - Formatter & Linter: `ruff` (`ruff format`, `ruff check`, `select = ["E", "F", "I", "UP", "B", "SIM", "RET", "RUF", "ANN"]` or strict `pyright` enforcement; disallow untyped `Any` in domain code)
  - Typechecker: `pyright` (`typeCheckingMode = "strict"` in `pyproject.toml`) — preferred default, or `mypy --strict` (`disallow_any_generics = true`, `warn_return_any = true`)
  - Tests: `pytest` (`testpaths = ["tests"]`)
- **Unified Targets:**
  - `fmt`: `uv run ruff format .`
  - `lint`: `uv run ruff check .`
  - `typecheck`: `uv run pyright` (or `uv run mypy src tests`)
  - `test`: `uv run pytest`
  - `build`: `uv build` (libs) or smoke CLI run (apps)
  - `check`: `uv run ruff format --check . && uv run ruff check . && $(MAKE) typecheck test`

## 3. TypeScript / Web

- **Freshness Checks:**
  - `node --version`, `pnpm --version` / `bun --version`
  - Packages: `npm view <pkg> version`
- **Toolchain & Config:**
  - Always default to **TypeScript** over plain JavaScript unless explicitly forbidden.
  - Strict `tsconfig.json`: `"strict": true`, `"noUncheckedIndexedAccess": true`, `"exactOptionalPropertyTypes": true`, `"noImplicitOverride": true`, `"noFallthroughCasesInSwitch": true`, `"verbatimModuleSyntax": true`, `"moduleResolution": "bundler"` (or `"nodenext"`)
  - Formatter & Linter: `biome` (`biome check`, preferred single-tool minimal) OR `eslint` + `prettier`
  - Tests: `vitest run` or `bun test`
  - Dependency hygiene: lockfile committed (`pnpm-lock.yaml` / `bun.lock` / `package-lock.json`)
- **Unified Targets:**
  - `fmt`: `pnpm exec biome format --write .`
  - `lint`: `pnpm exec biome lint .`
  - `typecheck`: `pnpm exec tsc --noEmit`
  - `test`: `pnpm exec vitest run` (or `bun test`)
  - `build`: `pnpm run build`
  - `check`: `pnpm exec biome ci . && $(MAKE) typecheck test build`

## 4. Go

- **Freshness Checks:**
  - `go version`, `golangci-lint version`
  - Modules: `go list -m -versions <module>`
- **Toolchain & Config:**
  - Formatter: `gofmt -s -w .` (or `gofumpt`)
  - Linter: `golangci-lint run` (`.golangci.yml` v2/current schema matching installed version)
  - Typecheck: `go vet ./...`
  - Tests: `go test -race -count=1 ./...`
  - Dependency hygiene: `go mod tidy` + `go.sum`
- **Unified Targets:**
  - `fmt`: `gofmt -s -w .`
  - `lint`: `golangci-lint run`
  - `typecheck`: `go vet ./...`
  - `test`: `go test -race -count=1 ./...`
  - `build`: `go build ./...`
  - `check`: `test -z "$$(gofmt -l .)" && $(MAKE) lint typecheck test build`

## 5. PHP

- **Freshness Checks:**
  - `php -v`, `composer --version`
  - Packages: `composer show -a <vendor/pkg>`
- **Toolchain & Config:**
  - Language rule: `declare(strict_types=1);` in **every** PHP file
  - Static analysis: `phpstan` (`level: max` in `phpstan.neon`) or `psalm` (`errorLevel="1"`)
  - Formatter / Style: `laravel/pint` (`pint --test`) or `friendsofphp/php-cs-fixer`
  - Tests: `pest` or `phpunit`
- **Unified Targets:**
  - `fmt`: `vendor/bin/pint`
  - `lint`: `vendor/bin/pint --test`
  - `typecheck`: `vendor/bin/phpstan analyse`
  - `test`: `vendor/bin/pest` (or `vendor/bin/phpunit`)
  - `build`: `composer validate --strict`
  - `check`: `$(MAKE) lint typecheck test build`

## 6. Generic / Custom Fallback

- **Freshness Checks:** Verify compiler/interpreter `--version` and package manager index before pinning.
- **Required Baseline:**
  - Explicit `.editorconfig` and `.gitignore`
  - Deterministic dependency lockfile or pinned toolchain file (`.tool-versions` / `mise.toml`)
  - `Makefile` or `justfile` implementing `fmt`, `lint`, `typecheck` (enable the ecosystem's strict static/type checker whenever one exists—e.g. Dialyzer, Sorbet/RBS, LuaLS, strict compiler warnings—only use a no-op echo if the runtime genuinely has zero type tooling), `test`, `build`, and `check`
  - At least 1 real executable smoke/contract test verifying the baseline `AC-*` behavior exits cleanly.
