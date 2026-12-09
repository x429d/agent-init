# Stack Presets, Boundary Linters & Live Freshness Checks

Use this reference in **Phase 2** (version verification + offline fallback) and **Phase 4** (tooling, boundary linters & `Makefile`/`justfile` targets). Always prioritize the **strictest available static/type checking** and include `./scripts/spec-check.sh` inside `check`.

## Offline Freshness Fallback (Phase 2)
When registry/network access is unavailable (air-gapped env, proxy, rate limit):
1. Check local toolchain binaries (`--version`) and local caches/lockfiles (`~/.cargo/registry`, `uv cache dir`, `pnpm store path`, `go env GOMODCACHE`, existing lockfile).
2. Pin versions from verified local cache/lockfile and tag them `[OFFLINE-PINNED]` in the Phase 3 Blueprint. Never guess unverified version numbers.

## 1. Rust
- **Freshness Checks:** `rustc --version`, `cargo --version`, `cargo search <crate> --limit 1`
- **Toolchain & Strictness:** `rustfmt`, `clippy` (`[lints.clippy]` `all = "warn"`, `pedantic = "warn"`, deny `unwrap_used` in lib code), `cargo check --all-targets --all-features`, `cargo nextest run` / `cargo test`
- **Boundary Enforcement:** Split pure core into a workspace crate (`crates/core`) with zero dependencies on I/O crates (`cli`/`http`/`db`), or enforce module privacy (`pub(crate)`) + `cargo-deny` (`deny.toml` bans).
- **Brownfield Ratchet:** Keep crate-level `#![warn(...)]` on legacy modules; enforce `#![deny(clippy::all, clippy::unwrap_used)]` inside new modules.
- **Unified Targets:** `fmt`: `cargo fmt --all` | `lint`: `cargo clippy --all-targets --all-features -- -D warnings` | `typecheck`: `cargo check --all-targets --all-features` | `test`: `cargo test` | `build`: `cargo build` | `spec-check`: `./scripts/spec-check.sh` | `check`: `cargo fmt --all -- --check && $(MAKE) lint test build spec-check`

## 2. Python
- **Freshness Checks:** `uv --version`, `python3 --version`, `uv pip index versions <pkg>`
- **Toolchain & Strictness:** `uv` (`pyproject.toml` + `uv.lock`), `ruff` (`select = ["E", "F", "I", "UP", "B", "SIM", "RET", "RUF", "ANN"]`), `pyright` (`typeCheckingMode = "strict"`) or `mypy --strict`, `pytest`
- **Boundary Enforcement:** `import-linter` (`[tool.importlinter]` `layers` or `forbidden` contracts in `pyproject.toml`, e.g., `domain` cannot import `infra`/`cli`), run `uv run lint-imports` in `lint`.
- **Brownfield Ratchet:** Set `pyright` `strict = ["src/new_pkg"]` or `exclude` legacy paths temporarily while recording `[RATCHET]` entries in `docs/ARCHITECTURE.md`.
- **Unified Targets:** `fmt`: `uv run ruff format .` | `lint`: `uv run ruff check . && uv run lint-imports` | `typecheck`: `uv run pyright` | `test`: `uv run pytest` | `build`: `uv build` | `spec-check`: `./scripts/spec-check.sh` | `check`: `uv run ruff format --check . && $(MAKE) lint typecheck test spec-check`

## 3. TypeScript / Web
- **Freshness Checks:** `node --version`, `pnpm --version` / `bun --version`, `npm view <pkg> version`
- **Toolchain & Strictness:** TypeScript (`"strict": true`, `"noUncheckedIndexedAccess": true`, `"exactOptionalPropertyTypes": true`, `"noImplicitOverride": true`, `"verbatimModuleSyntax": true`), `biome` (or `eslint` + `prettier`), `vitest run` / `bun test`
- **Boundary Enforcement:** `dependency-cruiser` (`.dependency-cruiser.cjs` forbidding `src/domain` -> `src/infra`/`src/ui` and circular deps) or `eslint-plugin-boundaries`, run in `lint`.
- **Brownfield Ratchet:** Add strict `tsconfig.strict.json` covering new/touched directories and gradually shrink `tsconfig.json` `exclude`/legacy overrides.
- **Unified Targets:** `fmt`: `pnpm exec biome format --write .` | `lint`: `pnpm exec biome lint . && pnpm exec depcruise src --config .dependency-cruiser.cjs` | `typecheck`: `pnpm exec tsc --noEmit` | `test`: `pnpm exec vitest run` | `build`: `pnpm run build` | `spec-check`: `./scripts/spec-check.sh` | `check`: `pnpm exec biome ci . && $(MAKE) lint typecheck test build spec-check`

## 4. Go
- **Freshness Checks:** `go version`, `golangci-lint version`, `go list -m -versions <module>`
- **Toolchain & Strictness:** `gofmt -s -w .`, `golangci-lint run`, `go vet ./...`, `go test -race -count=1 ./...`
- **Boundary Enforcement:** `internal/` package layout + `depguard` in `.golangci.yml` forbidding `internal/domain` from importing `internal/infra`, `net/http`, or `database/sql`.
- **Brownfield Ratchet:** Scope `golangci-lint` exclusions per legacy path (`issues.exclude-rules`) and keep strict rules on all new `internal/*` packages.
- **Unified Targets:** `fmt`: `gofmt -s -w .` | `lint`: `golangci-lint run` | `typecheck`: `go vet ./...` | `test`: `go test -race -count=1 ./...` | `build`: `go build ./...` | `spec-check`: `./scripts/spec-check.sh` | `check`: `test -z "$$(gofmt -l .)" && $(MAKE) lint typecheck test build spec-check`

## 5. PHP
- **Freshness Checks:** `php -v`, `composer --version`, `composer show -a <vendor/pkg>`
- **Toolchain & Strictness:** `declare(strict_types=1);` in every file, `phpstan` (`level: max`), `laravel/pint` (or `php-cs-fixer`), `pest` / `phpunit`
- **Boundary Enforcement:** `deptrac` (`deptrac.yaml` enforcing `Domain` -> `Application` -> `Infrastructure` layer rules), run `vendor/bin/deptrac analyse` in `lint`.
- **Brownfield Ratchet:** Generate `phpstan-baseline.neon` once for legacy errors; ban increasing baseline size and require `level: max` on all new files.
- **Unified Targets:** `fmt`: `vendor/bin/pint` | `lint`: `vendor/bin/pint --test && vendor/bin/deptrac analyse` | `typecheck`: `vendor/bin/phpstan analyse` | `test`: `vendor/bin/pest` | `build`: `composer validate --strict` | `spec-check`: `./scripts/spec-check.sh` | `check`: `$(MAKE) lint typecheck test build spec-check`

## 6. Generic / Custom Fallback
- **Freshness Checks:** Verify compiler/interpreter `--version` and local/remote package index before pinning.
- **Boundary Enforcement:** Add a lightweight `rg`/`grep` forbidden-import assertion in `lint` matching `docs/ARCHITECTURE.md` rules when no AST boundary tool exists.
- **Required Baseline:** `.editorconfig`, `.gitignore` (incl. `docs/STATE.md`), deterministic lockfile / `.tool-versions`, `scripts/spec-check.sh`, `Makefile`/`justfile` (`fmt`, `lint`, `typecheck`, `test`, `build`, `spec-check`, `check`), and real smoke/contract tests verifying baseline `AC-*`.
