# TypeScript / Web Stack Preset

- **Freshness Checks:** `node --version`, `pnpm --version` / `bun --version`, `npm view <pkg> version`
- **Toolchain & Strictness:**
  - Always prefer TypeScript over plain JS unless forbidden.
  - Strict `tsconfig.json`: `"strict": true`, `"noUncheckedIndexedAccess": true`, `"exactOptionalPropertyTypes": true`, `"noImplicitOverride": true`, `"noFallthroughCasesInSwitch": true`, `"verbatimModuleSyntax": true`
  - Formatter/Linter: `biome` (or `eslint` + `prettier`)
  - Tests: `vitest run` or `bun test`
- **Boundary Enforcement:** `dependency-cruiser` (`.dependency-cruiser.cjs` forbidding `src/domain` -> `src/infra`/`src/ui` and circular deps) or `eslint-plugin-boundaries`, run in `lint`.
- **Brownfield Ratchet:** Add `tsconfig.strict.json` covering new/touched directories and shrink legacy `exclude` paths over time (`[RATCHET]` in `docs/ARCHITECTURE.md`).
- **Unified Targets:**
  - `fmt`: `pnpm exec biome format --write .`
  - `lint`: `pnpm exec biome lint . && pnpm exec depcruise src --config .dependency-cruiser.cjs`
  - `typecheck`: `pnpm exec tsc --noEmit`
  - `test`: `pnpm exec vitest run`
  - `build`: `pnpm run build`
  - `spec-check`: `./scripts/spec-check.sh`
  - `check`: `pnpm exec biome ci . && $(MAKE) lint typecheck test build spec-check`
