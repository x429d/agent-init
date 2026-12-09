#!/usr/bin/env bash
set -euo pipefail

# Grades a bootstrapped repository against Tier-2 behavioral invariants.
# Usage: grade-run.sh <greenfield|brownfield|monorepo> <repo_dir>

if [ "$#" -ne 2 ]; then
  echo "Usage: $0 <greenfield|brownfield|monorepo> <repo_dir>" >&2
  exit 1
fi

SCENARIO="$1"
REPO_DIR="$2"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
ROOT_SPEC_CHECK="$(cd "$SCRIPT_DIR/../.." && pwd -P)/templates/spec-check.sh.tmpl"

cd "$REPO_DIR"

# Common check: run repo's spec-check.sh (or fallback to canonical template)
if [ -x "./scripts/spec-check.sh" ]; then
  ./scripts/spec-check.sh >/dev/null
else
  bash "$ROOT_SPEC_CHECK" >/dev/null
fi

# Verify .gitignore excludes .agents/STATE.md if .gitignore exists
if [ -f ".gitignore" ]; then
  grep -Fq '.agents/STATE.md' .gitignore || {
    echo "[grade FAIL] .gitignore does not ignore .agents/STATE.md" >&2
    exit 1
  }
fi

case "$SCENARIO" in
  greenfield)
    if [ -f "CLAUDE.md" ]; then
      grep -Fq '@AGENTS.md' CLAUDE.md || {
        echo "[grade FAIL] CLAUDE.md missing @AGENTS.md pointer" >&2
        exit 1
      }
    fi
    grep -Eq 'AC-01' docs/SPEC.md || {
      echo "[grade FAIL] docs/SPEC.md missing AC-01.*" >&2
      exit 1
    }
    ;;
  brownfield)
    if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      if [ -n "$(git diff -- src/ 2>/dev/null || true)" ]; then
        echo "[grade FAIL] Brownfield run modified existing src/ files" >&2
        exit 1
      fi
    fi
    grep -Eq '\[GAP\]|\[NEEDS CLARIFICATION' docs/SPEC.md || {
      echo "[grade FAIL] Brownfield SPEC.md missing [GAP] or [NEEDS CLARIFICATION] markers" >&2
      exit 1
    }
    grep -Fq '[RATCHET]' docs/ARCHITECTURE.md || {
      echo "[grade FAIL] Brownfield ARCHITECTURE.md missing [RATCHET] entry" >&2
      exit 1
    }
    ;;
  monorepo)
    found_pkg_agents=0
    for ws in apps packages; do
      if [ -d "$ws" ]; then
        while IFS= read -r -d '' pa; do
          found_pkg_agents=1
          lines="$(wc -l < "$pa" | tr -d '[:space:]')"
          if [ "$lines" -ge 80 ]; then
            echo "[grade FAIL] $pa has $lines lines (must be < 80)" >&2
            exit 1
          fi
        done < <(find "$ws" -mindepth 2 -maxdepth 2 -name "AGENTS.md" -print0)
      fi
    done
    [ "$found_pkg_agents" -eq 1 ] || {
      echo "[grade FAIL] Monorepo missing package AGENTS.md override" >&2
      exit 1
    }
    ;;
  *)
    echo "Unknown scenario: $SCENARIO" >&2
    exit 1
    ;;
esac

echo "[grade PASS] Scenario '$SCENARIO' satisfied all behavioral invariants."
