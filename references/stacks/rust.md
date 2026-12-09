# Rust Stack Preset

- **Freshness Checks:** `rustc --version`, `cargo --version`, `cargo search <crate> --limit 1`
- **Toolchain & Strictness:**
  - `rustfmt` (`rustfmt.toml` if non-default)
  - `clippy` (`[lints.clippy]` `all = "warn"`, `pedantic = "warn"`, deny `unwrap_used` in library code)
  - `cargo check --all-targets --all-features`, `cargo nextest run` or `cargo test`
- **Boundary Enforcement:** Split pure domain logic into a workspace crate (`crates/core`) with zero dependencies on I/O crates (`cli`/`http`/`db`), or enforce module privacy (`pub(crate)`) + `cargo-deny` (`deny.toml`).
- **Brownfield Ratchet:** Keep crate-level `#![warn(...)]` on legacy modules; enforce `#![deny(clippy::all, clippy::unwrap_used)]` on new modules and record exemptions as `[RATCHET]` in `docs/ARCHITECTURE.md`.
- **Unified Targets:**
  - `fmt`: `cargo fmt --all`
  - `lint`: `cargo clippy --all-targets --all-features -- -D warnings`
  - `typecheck`: `cargo check --all-targets --all-features`
  - `test`: `cargo test`
  - `build`: `cargo build`
  - `spec-check`: `./scripts/spec-check.sh`
  - `check`: `cargo fmt --all -- --check && $(MAKE) lint test build spec-check`
