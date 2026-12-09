# Stack Presets & Live Freshness Index

Load **only** the matching file in `references/stacks/` during Phase 2 & Phase 4 (never load unrelated stacks). All stacks must enforce strictest typing, an architecture boundary linter, and `./scripts/spec-check.sh` inside `check`.

| Stack | Preset File | Strict Typecheck | Boundary Linter |
| :--- | :--- | :--- | :--- |
| Rust | [rust.md](./stacks/rust.md) | `cargo check` + `clippy pedantic` | Workspace `core` crate + `cargo-deny` |
| Python | [python.md](./stacks/python.md) | `pyright` (`strict`) / `mypy --strict` | `import-linter` (`lint-imports`) |
| TypeScript / Web | [ts.md](./stacks/ts.md) | `tsc --noEmit` (`strict` + strict flags) | `dependency-cruiser` / `eslint-plugin-boundaries` |
| Go | [go.md](./stacks/go.md) | `go vet` + `golangci-lint` | `internal/` + `depguard` |
| PHP | [php.md](./stacks/php.md) | `phpstan` (`level: max`) + `strict_types` | `deptrac` |
| Other / Custom | [generic.md](./stacks/generic.md) | Ecosystem strictest static checker | `rg`/`grep` forbidden-import check |

## Offline Freshness Fallback (Phase 2)
When registry/network access is unavailable (air-gapped env, proxy, rate limit):
1. Check local toolchain binaries (`--version`) and local caches/lockfiles (`~/.cargo/registry`, `uv cache dir`, `pnpm store path`, `go env GOMODCACHE`, existing lockfile).
2. Pin versions from verified local cache/lockfile and tag them `[OFFLINE-PINNED]` in the Phase 3 Blueprint. Never guess unverified version numbers.
