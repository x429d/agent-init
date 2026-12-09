# PHP Stack Preset

- **Freshness Checks:** `php -v`, `composer --version`, `composer show -a <vendor/pkg>`
- **Toolchain & Strictness:**
  - `declare(strict_types=1);` in **every** PHP file
  - Static analysis: `phpstan` (`level: max` in `phpstan.neon`) or `psalm` (`errorLevel="1"`)
  - Formatter: `laravel/pint` (`pint --test`) or `friendsofphp/php-cs-fixer`
  - Tests: `pest` or `phpunit`
- **Boundary Enforcement:** `deptrac` (`deptrac.yaml` enforcing `Domain` -> `Application` -> `Infrastructure` layer direction), run `vendor/bin/deptrac analyse` in `lint`.
- **Brownfield Ratchet:** Generate `phpstan-baseline.neon` once for legacy errors; ban growing the baseline and require `level: max` on all new files (`[RATCHET]` in `docs/ARCHITECTURE.md`).
- **Unified Targets:**
  - `fmt`: `vendor/bin/pint`
  - `lint`: `vendor/bin/pint --test && vendor/bin/deptrac analyse`
  - `typecheck`: `vendor/bin/phpstan analyse`
  - `test`: `vendor/bin/pest`
  - `build`: `composer validate --strict`
  - `spec-check`: `./scripts/spec-check.sh`
  - `check`: `$(MAKE) lint typecheck test build spec-check`
