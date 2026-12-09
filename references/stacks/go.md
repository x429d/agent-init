# Go Stack Preset

- **Freshness Checks:** `go version`, `golangci-lint version`, `go list -m -versions <module>`
- **Toolchain & Strictness:**
  - `gofmt -s -w .` (or `gofumpt`), `golangci-lint run`, `go vet ./...`, `go test -race -count=1 ./...`
  - Commit `go.mod` + `go.sum`
- **Boundary Enforcement:** `internal/` package boundaries + `depguard` in `.golangci.yml` forbidding `internal/domain` from importing `internal/infra`, `net/http`, or `database/sql`.
- **Brownfield Ratchet:** Scope `golangci-lint` exclusions (`issues.exclude-rules`) to legacy paths while keeping strict rules on all new `internal/*` packages (`[RATCHET]` in `docs/ARCHITECTURE.md`).
- **Unified Targets:**
  - `fmt`: `gofmt -s -w .`
  - `lint`: `golangci-lint run`
  - `typecheck`: `go vet ./...`
  - `test`: `go test -race -count=1 ./...`
  - `build`: `go build ./...`
  - `spec-check`: `./scripts/spec-check.sh`
  - `check`: `test -z "$$(gofmt -l .)" && $(MAKE) lint typecheck test build spec-check`
