#!/usr/bin/env bash
set -euo pipefail

# Self-test & evaluation suite for agent-init skill integrity and spec-check.sh behavior.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SPEC_CHECK="$ROOT_DIR/templates/spec-check.sh.tmpl"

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

# 1. Static checks: frontmatter, markdown links, line caps, example validity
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

# Validate SKILL.md frontmatter
with open(os.path.join(root, "SKILL.md"), "r", encoding="utf-8") as fh:
    skill_text = fh.read()
assert skill_text.startswith("---\n")
end = skill_text.find("\n---\n", 4)
assert end != -1
fm = skill_text[4:end]
assert any(l.strip() == "name: agent-init" for l in fm.splitlines())
assert any(l.strip().startswith("description:") for l in fm.splitlines())

# Validate template and example line caps
caps = {
    "templates/AGENTS.md.tmpl": 119,
    "templates/FEATURE_SPEC.md.tmpl": 50,
    "templates/STATE.md.tmpl": 40,
    "templates/local-skill.md.tmpl": 59,
    "templates/cursor-rule.mdc.tmpl": 15,
    "templates/PACKAGE_AGENTS.md.tmpl": 79,
    "examples/sample-agents.md": 119,
    "examples/sample-spec.md": 120,
}
for rel, limit in caps.items():
    with open(os.path.join(root, rel), "r", encoding="utf-8") as fh:
        lines = len(fh.readlines())
    if lines > limit:
        raise SystemExit(f"{rel} exceeds line cap ({lines} > {limit})")

print("[eval PASS] Static links, frontmatter, and template/example caps")
PY
PASS=$((PASS + 1))

# Helper to build a minimal valid repo fixture
make_valid_repo() {
  local dir="$1"
  mkdir -p "$dir/docs/specs" "$dir/.agents/skills/spec-feature"
  cp "$ROOT_DIR/examples/sample-agents.md" "$dir/AGENTS.md"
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
}

# Case 1: Valid lean repo (no STATE.md on CI checkout)
C1="$TMP_ROOT/c1"
make_valid_repo "$C1"
assert_pass "Valid lean repo without gitignored STATE.md" "$C1"

# Case 2: Valid full + monorepo fixture
C2="$TMP_ROOT/c2"
make_valid_repo "$C2"
mkdir -p "$C2/docs/knowledge" "$C2/apps/api/docs"
cp "$ROOT_DIR/examples/sample-spec.md" "$C2/docs/specs/0001-rate-limiter.md"
printf '# State\nOK\n' > "$C2/docs/STATE.md"
printf '# Domain\n- Token bucket\n' > "$C2/docs/knowledge/domain.md"
printf '# AGENTS.md — api\nScope only.\n' > "$C2/apps/api/AGENTS.md"
printf '# API Spec\n- **REQ-01:** Serve HTTP\n- [ ] **AC-01.1:** Health 200\n' > "$C2/apps/api/docs/SPEC.md"
assert_pass "Valid full + monorepo fixture" "$C2"

# Case 3: AGENTS.md >= 120 lines fails
C3="$TMP_ROOT/c3"
make_valid_repo "$C3"
python3 -c 'print("\n".join(["line"] * 120))' > "$C3/AGENTS.md"
assert_fail "AGENTS.md at 120 lines fails" "$C3"

# Case 4: Skill >= 60 lines fails
C4="$TMP_ROOT/c4"
make_valid_repo "$C4"
python3 -c 'print("\n".join(["line"] * 60))' > "$C4/.agents/skills/spec-feature/SKILL.md"
assert_fail "Local skill at 60 lines fails" "$C4"

# Case 5: Approved spec with [NEEDS CLARIFICATION: ...] fails
C5="$TMP_ROOT/c5"
make_valid_repo "$C5"
cp "$ROOT_DIR/examples/sample-spec.md" "$C5/docs/specs/0001-bad.md"
python3 - "$C5/docs/specs/0001-bad.md" <<'PY'
import sys
p = sys.argv[1]
t = open(p).read().replace("- None", "- [NEEDS CLARIFICATION: What is max burst?]")
open(p, "w").write(t)
PY
assert_fail "Approved spec with open clarification fails" "$C5"

# Case 6: Draft spec with [NEEDS CLARIFICATION: ...] passes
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

# Case 7: Implemented spec with unchecked AC fails
C7="$TMP_ROOT/c7"
make_valid_repo "$C7"
cp "$ROOT_DIR/examples/sample-spec.md" "$C7/docs/specs/0001-impl.md"
python3 - "$C7/docs/specs/0001-impl.md" <<'PY'
import sys
p = sys.argv[1]
t = open(p).read().replace("- **Status:** Approved", "- **Status:** Implemented")
open(p, "w").write(t)
PY
assert_fail "Implemented spec with unchecked AC fails" "$C7"

# Case 8: Leftover placeholder fails
C8="$TMP_ROOT/c8"
make_valid_repo "$C8"
printf '\n{{UNRESOLVED_VAR}}\n' >> "$C8/docs/ARCHITECTURE.md"
assert_fail "Leftover placeholder fails" "$C8"

# Case 9: STATE.md > 40 lines fails
C9="$TMP_ROOT/c9"
make_valid_repo "$C9"
python3 -c 'print("\n".join(["line"] * 41))' > "$C9/docs/STATE.md"
assert_fail "STATE.md > 40 lines fails" "$C9"

# Case 10: Monorepo package AGENTS.md >= 80 lines fails
C10="$TMP_ROOT/c10"
make_valid_repo "$C10"
mkdir -p "$C10/apps/web"
python3 -c 'print("\n".join(["line"] * 80))' > "$C10/apps/web/AGENTS.md"
assert_fail "Monorepo package AGENTS.md >= 80 lines fails" "$C10"

# Case 11: Thin cross-harness adapters (CLAUDE.md symlink, .claude/skills symlink, Cursor rule) pass
C11="$TMP_ROOT/c11"
make_valid_repo "$C11"
ln -s AGENTS.md "$C11/CLAUDE.md"
mkdir -p "$C11/.claude/skills" "$C11/.cursor/rules"
ln -s ../../.agents/skills/spec-feature "$C11/.claude/skills/spec-feature"
sed 's/{{CMD_CHECK}}/make check/g' "$ROOT_DIR/templates/cursor-rule.mdc.tmpl" > "$C11/.cursor/rules/00-sdd-core.mdc"
assert_pass "Valid thin cross-harness adapters pass" "$C11"

# Case 12: Duplicated CLAUDE.md (> 5 lines without @AGENTS.md) fails
C12="$TMP_ROOT/c12"
make_valid_repo "$C12"
python3 -c 'print("\n".join(["rule"] * 8))' > "$C12/CLAUDE.md"
assert_fail "Duplicated non-pointer CLAUDE.md fails" "$C12"

# Case 13: Oversized Cursor rule (> 15 lines) fails
C13="$TMP_ROOT/c13"
make_valid_repo "$C13"
mkdir -p "$C13/.cursor/rules"
python3 -c 'print("\n".join(["line"] * 16))' > "$C13/.cursor/rules/00-sdd-core.mdc"
assert_fail "Cursor rule > 15 lines fails" "$C13"

# Case 14: Broken .claude/skills symlink fails
C14="$TMP_ROOT/c14"
make_valid_repo "$C14"
mkdir -p "$C14/.claude/skills"
ln -s ../../.agents/skills/missing-skill "$C14/.claude/skills/missing-skill"
assert_fail "Broken .claude/skills symlink fails" "$C14"

# Case 15: install-global.sh CLI help exits cleanly
if bash "$ROOT_DIR/scripts/install-global.sh" --help >/dev/null; then
  echo "[eval PASS] install-global.sh --help exits 0"
  PASS=$((PASS + 1))
else
  echo "[eval FAIL] install-global.sh --help failed" >&2
  FAIL=$((FAIL + 1))
fi

echo ""
echo "Eval summary: $PASS passed, $FAIL failed."
if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
