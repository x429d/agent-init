#!/usr/bin/env bash
set -euo pipefail

# Self-test & evaluation suite for agent-init (meta-caps, Tier-1 spec-check, Tier-2 behavioral grader).

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SPEC_CHECK="$ROOT_DIR/templates/spec-check.sh.tmpl"
GRADER="$ROOT_DIR/evals/behavioral/grade-run.sh"

TMP_ROOT="$(mktemp -d)"
cleanup() {
  rm -rf "$TMP_ROOT"
}
trap cleanup EXIT

PASS=0
FAIL=0

assert_pass() {
  local label="$1"
  local dir="$2"
  if (cd "$dir" && bash "$SPEC_CHECK" >/dev/null 2>&1); then
    echo "[eval PASS] $label"
    PASS=$((PASS + 1))
  else
    echo "[eval FAIL] $label (expected exit 0, got non-zero)" >&2
    (cd "$dir" && bash "$SPEC_CHECK") || true
    FAIL=$((FAIL + 1))
  fi
}

assert_fail() {
  local label="$1"
  local dir="$2"
  if (cd "$dir" && bash "$SPEC_CHECK" >/dev/null 2>&1); then
    echo "[eval FAIL] $label (expected non-zero exit, got 0)" >&2
    FAIL=$((FAIL + 1))
  else
    echo "[eval PASS] $label"
    PASS=$((PASS + 1))
  fi
}

# 1. Meta-checks: frontmatter, version markers, markdown links, line caps on SKILL.md, references, templates & examples
python3 - "$ROOT_DIR" <<'PY'
import os, re, sys

root = sys.argv[1]

def check_links(rel_file):
    path = os.path.join(root, rel_file)
    with open(path, "r", encoding="utf-8") as fh:
        text = fh.read()
    base_dir = os.path.dirname(path)
    for link in re.findall(r'\[[^\]]+\]\((\./[^)#]+|\.\./[^)#]+)\)', text):
        target = os.path.normpath(os.path.join(base_dir, link))
        if not os.path.exists(target):
            raise SystemExit(f"Broken link in {rel_file}: {link} -> {target}")

check_links("SKILL.md")
check_links("README.md")
check_links("references/harness-wiring.md")
check_links("references/stack-presets.md")

with open(os.path.join(root, "SKILL.md"), "r", encoding="utf-8") as fh:
    skill_text = fh.read()
assert skill_text.startswith("---\n")
end = skill_text.find("\n---\n", 4)
assert end != -1
fm = skill_text[4:end]
assert any(l.strip() == "name: agent-init" for l in fm.splitlines())
assert any(l.strip().startswith("description:") for l in fm.splitlines())

# Check version markers for upgrade/refresh support and single-source parity
import json
pkg_ver = json.load(open(os.path.join(root, "package.json"), "r", encoding="utf-8"))["version"]
skill_ver = next(
    l.split(":", 1)[1].strip().strip('"')
    for l in fm.splitlines()
    if l.strip().startswith("version:")
)
assert pkg_ver == skill_ver, f"package.json ({pkg_ver}) != SKILL.md ({skill_ver})"
for rel_marker, prefix in [
    ("templates/spec-check.sh.tmpl", f"# agent-init: v{pkg_ver}"),
    ("templates/pre-commit.sh.tmpl", f"# agent-init: v{pkg_ver}"),
    ("templates/local-skill.md.tmpl", f"<!-- agent-init: v{pkg_ver} -->"),
    ("templates/plan-spec.md.tmpl", f"<!-- agent-init: v{pkg_ver} -->"),
]:
    txt = open(os.path.join(root, rel_marker), "r", encoding="utf-8").read()
    assert prefix in txt, f"{rel_marker} missing synced version marker {prefix!r}"

caps = {
    "SKILL.md": 80,
    "templates/AGENTS.md.tmpl": 50,
    "templates/plan-spec.md.tmpl": 35,
    "templates/FEATURE_SPEC.md.tmpl": 50,
    "templates/STATE.md.tmpl": 40,
    "templates/local-skill.md.tmpl": 59,
    "templates/cursor-rule.mdc.tmpl": 15,
    "templates/PACKAGE_AGENTS.md.tmpl": 79,
    "examples/sample-agents.md": 50,
    "examples/sample-spec.md": 120,
}
for rel_dir in ("references", "references/stacks"):
    for fn in os.listdir(os.path.join(root, rel_dir)):
        if fn.endswith(".md"):
            caps[f"{rel_dir}/{fn}"] = 70

for rel, limit in caps.items():
    with open(os.path.join(root, rel), "r", encoding="utf-8") as fh:
        lines = len(fh.readlines())
    if lines > limit:
        raise SystemExit(f"{rel} exceeds line cap ({lines} > {limit})")

print("[eval PASS] Meta-checks: links, frontmatter, version markers, and all caps")
PY
PASS=$((PASS + 1))

# Helper to build a minimal valid repo fixture
make_valid_repo() {
  local dir="$1"
  mkdir -p "$dir/docs/specs" "$dir/.agents/skills/spec-feature" "$dir/tests"
  cp "$ROOT_DIR/examples/sample-agents.md" "$dir/AGENTS.md"
  printf '@AGENTS.md\n' > "$dir/CLAUDE.md"
  cat > "$dir/docs/SPEC.md" <<'EOF'
# Demo — Specification

> Resolve all [NEEDS CLARIFICATION] items before coding.

## 5. Requirements
- **REQ-01:** Echo input cleanly
  - [x] **AC-01.1:** Given valid input, returns zero.
EOF
  cat > "$dir/docs/ARCHITECTURE.md" <<'EOF'
# Demo — Architecture
Pure core isolated from I/O.
EOF
  cp "$ROOT_DIR/templates/FEATURE_SPEC.md.tmpl" "$dir/docs/specs/_template.md"
  cat > "$dir/.agents/skills/spec-feature/SKILL.md" <<'EOF'
---
name: spec-feature
description: "Draft feature spec"
---
# Spec Feature
EOF
  cat > "$dir/tests/bucket.test.ts" <<'EOF'
// Covers AC-01.1, AC-1, AC-2, AC-3
test("ok", () => {});
EOF
}

# Tier-1 Deterministic spec-check cases
C1="$TMP_ROOT/c1"
make_valid_repo "$C1"
assert_pass "Valid lean repo without gitignored .agents/STATE.md" "$C1"

C2="$TMP_ROOT/c2"
make_valid_repo "$C2"
mkdir -p "$C2/docs/knowledge" "$C2/apps/api/docs"
cp "$ROOT_DIR/examples/sample-spec.md" "$C2/docs/specs/0001-rate-limiter.md"
printf '# State\nOK\n' > "$C2/.agents/STATE.md"
printf '# Domain\n- Token bucket\n' > "$C2/docs/knowledge/domain.md"
printf '# AGENTS.md — api\nScope only.\n' > "$C2/apps/api/AGENTS.md"
printf '# API Spec\n- **REQ-01:** Serve HTTP\n- [ ] **AC-01.1:** Health 200\n' > "$C2/apps/api/docs/SPEC.md"
assert_pass "Valid full + monorepo fixture" "$C2"

C3="$TMP_ROOT/c3"
make_valid_repo "$C3"
python3 -c 'print("\n".join(["line"] * 120))' > "$C3/AGENTS.md"
assert_fail "AGENTS.md at 120 lines fails" "$C3"

C4="$TMP_ROOT/c4"
make_valid_repo "$C4"
python3 -c 'print("\n".join(["line"] * 60))' > "$C4/.agents/skills/spec-feature/SKILL.md"
assert_fail "Local skill at 60 lines fails" "$C4"

C5="$TMP_ROOT/c5"
make_valid_repo "$C5"
cp "$ROOT_DIR/examples/sample-spec.md" "$C5/docs/specs/0001-bad.md"
python3 - "$C5/docs/specs/0001-bad.md" <<'PY'
import sys
p = sys.argv[1]
t = open(p).read().replace("- **Open Blockers:** None", "- **Open Blockers:** [NEEDS CLARIFICATION: What is max burst?]")
open(p, "w").write(t)
PY
assert_fail "Approved spec with open clarification fails" "$C5"

C6="$TMP_ROOT/c6"
make_valid_repo "$C6"
cp "$C5/docs/specs/0001-bad.md" "$C6/docs/specs/0001-draft.md"
python3 - "$C6/docs/specs/0001-draft.md" <<'PY'
import sys
p = sys.argv[1]
t = open(p).read().replace("- **Status:** Approved", "- **Status:** Draft")
open(p, "w").write(t)
PY
assert_pass "Draft spec with open clarification is allowed" "$C6"

C7="$TMP_ROOT/c7"
make_valid_repo "$C7"
cp "$ROOT_DIR/examples/sample-spec.md" "$C7/docs/specs/0001-impl.md"
python3 - "$C7/docs/specs/0001-impl.md" <<'PY'
import sys
p = sys.argv[1]
t = open(p).read().replace("- **Status:** Approved", "- **Status:** Implemented").replace("- [ ] **AC-", "- [x] **AC-")
open(p, "w").write(t)
PY
assert_pass "Implemented active spec with AC-* in tests passes" "$C7"

C7B="$TMP_ROOT/c7b"
make_valid_repo "$C7B"
rm -f "$C7B/tests/bucket.test.ts"
printf '// Only AC-01.1\n' > "$C7B/tests/smoke.test.ts"
cp "$C7/docs/specs/0001-impl.md" "$C7B/docs/specs/0001-impl.md"
assert_fail "Implemented active spec missing AC-* reference in test files fails" "$C7B"

C7C="$TMP_ROOT/c7c"
make_valid_repo "$C7C"
rm -f "$C7C/tests/bucket.test.ts"
printf '// Only AC-01.1 (AC-1/2/3 removed by later REMOVED delta)\n' > "$C7C/tests/smoke.test.ts"
mkdir -p "$C7C/docs/specs/archive"
cp "$C7/docs/specs/0001-impl.md" "$C7C/docs/specs/archive/0001-impl.md"
assert_pass "Archived Implemented spec tolerates later REMOVED delta tests" "$C7C"

C8="$TMP_ROOT/c8"
make_valid_repo "$C8"
printf '\n{{UNRESOLVED_VAR}}\n' >> "$C8/docs/ARCHITECTURE.md"
assert_fail "Leftover placeholder fails" "$C8"

C9="$TMP_ROOT/c9"
make_valid_repo "$C9"
python3 -c 'print("\n".join(["line"] * 41))' > "$C9/.agents/STATE.md"
assert_fail ".agents/STATE.md > 40 lines fails" "$C9"

C10="$TMP_ROOT/c10"
make_valid_repo "$C10"
mkdir -p "$C10/apps/web"
python3 -c 'print("\n".join(["line"] * 80))' > "$C10/apps/web/AGENTS.md"
assert_fail "Monorepo package AGENTS.md >= 80 lines fails" "$C10"

C11="$TMP_ROOT/c11"
make_valid_repo "$C11"
mkdir -p "$C11/.claude/skills" "$C11/.cursor/rules"
ln -s ../../.agents/skills/spec-feature "$C11/.claude/skills/spec-feature"
sed 's/{{CMD_CHECK}}/make check/g' "$ROOT_DIR/templates/cursor-rule.mdc.tmpl" > "$C11/.cursor/rules/00-sdd-core.mdc"
assert_pass "Valid @AGENTS.md CLAUDE.md + thin adapters pass" "$C11"

C12="$TMP_ROOT/c12"
make_valid_repo "$C12"
python3 -c 'print("\n".join(["rule"] * 8))' > "$C12/CLAUDE.md"
assert_fail "Duplicated non-pointer CLAUDE.md fails" "$C12"

C13="$TMP_ROOT/c13"
make_valid_repo "$C13"
mkdir -p "$C13/.cursor/rules"
python3 -c 'print("\n".join(["line"] * 16))' > "$C13/.cursor/rules/00-sdd-core.mdc"
assert_fail "Cursor rule > 15 lines fails" "$C13"

# Check SPEC.md > 250 lines emits WARN (and still exits 0)
C14="$TMP_ROOT/c14"
make_valid_repo "$C14"
python3 -c 'print("\n".join(["note"] * 255))' >> "$C14/docs/SPEC.md"
c14_out="$(cd "$C14" && bash "$SPEC_CHECK" 2>&1)"
if printf '%s\n' "$c14_out" | grep -F '[spec-check] WARN:' >/dev/null; then
  echo "[eval PASS] SPEC.md > 250 lines emits sharding WARN"
  PASS=$((PASS + 1))
else
  echo "[eval FAIL] Expected sharding WARN for SPEC.md > 250 lines" >&2
  FAIL=$((FAIL + 1))
fi

# Tier-2 Behavioral Grader tests
B_GF="$TMP_ROOT/b_gf"
make_valid_repo "$B_GF"
printf '.agents/STATE.md\n' > "$B_GF/.gitignore"
if bash "$GRADER" greenfield "$B_GF" >/dev/null; then
  echo "[eval PASS] Tier-2 grader: greenfield fixture"
  PASS=$((PASS + 1))
else
  echo "[eval FAIL] Tier-2 grader: greenfield fixture" >&2
  FAIL=$((FAIL + 1))
fi

B_BF="$TMP_ROOT/b_bf"
mkdir -p "$B_BF/src"
printf 'def legacy(x): return x\n' > "$B_BF/src/legacy.py"
git -C "$B_BF" init -q
git -C "$B_BF" config user.email "eval@example.com"
git -C "$B_BF" config user.name "Eval"
git -C "$B_BF" add src/legacy.py
git -C "$B_BF" commit -q -m "chore: legacy baseline"
make_valid_repo "$B_BF"
printf '.agents/STATE.md\n' > "$B_BF/.gitignore"
printf '\n- [GAP] legacy() lacks input validation\n' >> "$B_BF/docs/SPEC.md"
printf '\n- [RATCHET] src/legacy.py exempt until touched\n' >> "$B_BF/docs/ARCHITECTURE.md"
if bash "$GRADER" brownfield "$B_BF" >/dev/null; then
  echo "[eval PASS] Tier-2 grader: brownfield fixture (zero src diff + GAP + RATCHET)"
  PASS=$((PASS + 1))
else
  echo "[eval FAIL] Tier-2 grader: brownfield fixture" >&2
  FAIL=$((FAIL + 1))
fi

B_MR="$TMP_ROOT/b_mr"
make_valid_repo "$B_MR"
printf '.agents/STATE.md\n' > "$B_MR/.gitignore"
mkdir -p "$B_MR/packages/core"
printf '# AGENTS.md — core\nPure domain package.\n' > "$B_MR/packages/core/AGENTS.md"
if bash "$GRADER" monorepo "$B_MR" >/dev/null; then
  echo "[eval PASS] Tier-2 grader: monorepo fixture"
  PASS=$((PASS + 1))
else
  echo "[eval FAIL] Tier-2 grader: monorepo fixture" >&2
  FAIL=$((FAIL + 1))
fi

if bash "$ROOT_DIR/scripts/install-global.sh" --help >/dev/null; then
  echo "[eval PASS] install-global.sh --help exits 0"
  PASS=$((PASS + 1))
else
  echo "[eval FAIL] install-global.sh --help failed" >&2
  FAIL=$((FAIL + 1))
fi

if command -v node >/dev/null 2>&1; then
  CLI_INST="$TMP_ROOT/cli_install/agent-init"
  if node "$ROOT_DIR/bin/cli.mjs" --help | grep -F -- '--with-hermes' >/dev/null \
    && node "$ROOT_DIR/bin/cli.mjs" --all --dry-run >/dev/null \
    && node "$ROOT_DIR/bin/cli.mjs" --no-wire --target "$CLI_INST" >/dev/null \
    && [ -f "$CLI_INST/SKILL.md" ] \
    && [ -f "$CLI_INST/templates/spec-check.sh.tmpl" ]; then
    echo "[eval PASS] bin/cli.mjs --help, --all --dry-run, and --target payload install"
    PASS=$((PASS + 1))
  else
    echo "[eval FAIL] bin/cli.mjs install check failed" >&2
    FAIL=$((FAIL + 1))
  fi

  # Sandbox parity test: bin/cli.mjs --all vs scripts/install-global.sh --all
  HOME_CLI="$TMP_ROOT/home_cli"
  HOME_SH="$TMP_ROOT/home_sh"
  mkdir -p "$HOME_CLI" "$HOME_SH/.agents/skills"
  cp -R "$ROOT_DIR" "$HOME_SH/.agents/skills/agent-init"
  rm -rf "$HOME_SH/.agents/skills/agent-init/.git"

  # Also verify cli.mjs preserves existing .git/ from a git-clone install
  mkdir -p "$HOME_CLI/.agents/skills/agent-init/.git"
  printf 'ref: refs/heads/main\n' > "$HOME_CLI/.agents/skills/agent-init/.git/HEAD"

  if HOME="$HOME_CLI" node "$ROOT_DIR/bin/cli.mjs" --all >/dev/null \
    && HOME="$HOME_SH" bash "$HOME_SH/.agents/skills/agent-init/scripts/install-global.sh" --all >/dev/null \
    && [ -f "$HOME_CLI/.agents/skills/agent-init/.git/HEAD" ] \
    && [ -L "$HOME_CLI/.claude/skills/agent-init" ] && [ -L "$HOME_SH/.claude/skills/agent-init" ] \
    && [ -L "$HOME_CLI/.hermes/skills/agent-init" ] && [ -L "$HOME_SH/.hermes/skills/agent-init" ] \
    && HOME="$HOME_CLI" node "$ROOT_DIR/bin/cli.mjs" --doctor >/dev/null \
    && HOME="$HOME_SH" bash "$HOME_SH/.agents/skills/agent-init/scripts/install-global.sh" --doctor >/dev/null \
    && HOME="$HOME_CLI" node "$ROOT_DIR/bin/cli.mjs" --uninstall >/dev/null \
    && [ ! -e "$HOME_CLI/.agents/skills/agent-init" ] \
    && [ ! -L "$HOME_CLI/.claude/skills/agent-init" ] \
    && [ ! -L "$HOME_CLI/.hermes/skills/agent-init" ]; then
    echo "[eval PASS] Sandbox parity (cli.mjs vs install-global.sh), git-clone update, --doctor, --uninstall"
    PASS=$((PASS + 1))
  else
    echo "[eval FAIL] Sandbox parity / doctor / uninstall check failed" >&2
    FAIL=$((FAIL + 1))
  fi
fi

echo ""
echo "Eval summary: $PASS passed, $FAIL failed."
if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
