#!/usr/bin/env bash
set -euo pipefail

WITH_CLAUDE=false
WITH_HERMES=false
ALL_SKILLS=false

usage() {
  cat <<'EOF'
Usage: install-global.sh [--all] [--with-claude] [--with-hermes] [--all-skills] [--help]

Idempotently wires ~/.agents/skills/agent-init across supported AI coding harnesses:
  - OpenCode / Codex / Cursor / Pi : native discovery at ~/.agents/skills/agent-init
  - Antigravity                    : registered in ~/.gemini/config/skills.json
  - Claude Code                    : symlinked in ~/.claude/skills/ (with --with-claude or --all)
  - Hermes                         : symlinked in ~/.hermes/skills/ (with --with-hermes or --all)

Options:
  --all          Enable both --with-claude and --with-hermes
  --with-claude  Symlink agent-init into ~/.claude/skills/
  --with-hermes  Symlink agent-init into ~/.hermes/skills/
  --all-skills   When symlinking, link all skills under ~/.agents/skills/ (default: agent-init only)
  -h, --help     Show this help message
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --all)
      WITH_CLAUDE=true
      WITH_HERMES=true
      shift
      ;;
    --with-claude)
      WITH_CLAUDE=true
      shift
      ;;
    --with-hermes)
      WITH_HERMES=true
      shift
      ;;
    --all-skills)
      ALL_SKILLS=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 is required to validate frontmatter and update skills.json safely." >&2
  exit 1
fi

RAW_SKILLS_DIR="$HOME/.agents/skills"
if [ ! -d "$RAW_SKILLS_DIR" ]; then
  echo "Error: skills directory not found: $RAW_SKILLS_DIR" >&2
  exit 1
fi

SKILLS_DIR="$(cd "$RAW_SKILLS_DIR" && pwd -P)"
SKILL_FILE="$SKILLS_DIR/agent-init/SKILL.md"
GEMINI_CFG_DIR="$HOME/.gemini/config"
SKILLS_JSON="$GEMINI_CFG_DIR/skills.json"

if [ ! -f "$SKILL_FILE" ]; then
  echo "Error: missing skill file: $SKILL_FILE" >&2
  exit 1
fi

# 1. Verify SKILL.md frontmatter + update ~/.gemini/config/skills.json atomically.
mkdir -p "$GEMINI_CFG_DIR"

python3 - "$SKILL_FILE" "$SKILLS_DIR" "$SKILLS_JSON" <<'PY'
import json
import os
import shutil
import sys
import tempfile

skill_file, skills_dir, skills_json = sys.argv[1], sys.argv[2], sys.argv[3]

with open(skill_file, "r", encoding="utf-8") as fh:
    content = fh.read()

if not content.startswith("---\n"):
    raise SystemExit(f"Error: {skill_file} is missing YAML frontmatter opening '---'.")

end_idx = content.find("\n---\n", 4)
if end_idx == -1:
    raise SystemExit(f"Error: {skill_file} is missing YAML frontmatter closing '---'.")

frontmatter = content[4:end_idx]
has_name = any(line.strip() == "name: agent-init" for line in frontmatter.splitlines())
has_desc = any(line.strip().startswith("description:") for line in frontmatter.splitlines())
if not (has_name and has_desc):
    raise SystemExit(f"Error: {skill_file} frontmatter must define 'name: agent-init' and 'description:'.")

print(f"[ok] Validated frontmatter: {skill_file}")

target_real = os.path.realpath(skills_dir)

if os.path.exists(skills_json):
    with open(skills_json, "r", encoding="utf-8") as fh:
        try:
            data = json.load(fh)
        except json.JSONDecodeError as exc:
            raise SystemExit(f"Error: existing {skills_json} is invalid JSON: {exc}") from exc
    if not isinstance(data, dict):
        raise SystemExit(f"Error: existing {skills_json} must contain a JSON object.")
    before = json.dumps(data, sort_keys=True)
else:
    data = {}
    before = None

entries = data.get("entries")
if entries is None:
    entries = []
    data["entries"] = entries
elif not isinstance(entries, list):
    raise SystemExit(f"Error: 'entries' in {skills_json} must be a JSON array.")

matched_entry = None
for entry in entries:
    if not isinstance(entry, dict):
        continue
    raw_path = entry.get("path")
    if not isinstance(raw_path, str):
        continue
    expanded = os.path.expanduser(raw_path)
    if not os.path.isabs(expanded):
        expanded = os.path.join(os.path.dirname(skills_json), expanded)
    if os.path.realpath(expanded) == target_real:
        matched_entry = entry
        break

if matched_entry is None:
    entries.append({"path": skills_dir})
else:
    if matched_entry.get("path") != skills_dir:
        matched_entry["path"] = skills_dir
    include_only = matched_entry.get("include_only")
    if isinstance(include_only, list) and "agent-init" not in include_only:
        include_only.append("agent-init")
    exclude = matched_entry.get("exclude")
    if isinstance(exclude, list) and "agent-init" in exclude:
        exclude.remove("agent-init")

after = json.dumps(data, sort_keys=True)

if before != after:
    if os.path.exists(skills_json):
        backup_path = f"{skills_json}.bak"
        shutil.copy2(skills_json, backup_path)
        print(f"[ok] Backed up existing config to {backup_path}")
    fd, tmp_path = tempfile.mkstemp(prefix=".skills.", suffix=".json", dir=os.path.dirname(skills_json))
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as tmp_fh:
            json.dump(data, tmp_fh, indent=2)
            tmp_fh.write("\n")
        os.replace(tmp_path, skills_json)
    except Exception:
        if os.path.exists(tmp_path):
            os.unlink(tmp_path)
        raise
    print(f"[ok] Updated {skills_json} with resolved path {skills_dir}")
else:
    print(f"[ok] {skills_json} already configured for {skills_dir}")
PY

# 2. Avoid duplicate symlinks in harnesses that natively read ~/.agents/skills/
for native_dir in "$HOME/.codex/skills/agent-init" "$HOME/.cursor/skills/agent-init" "$HOME/.config/opencode/skills/agent-init" "$HOME/.pi/agent/skills/agent-init"; do
  if [ -L "$native_dir" ] && [ "$(readlink "$native_dir")" = "$SKILLS_DIR/agent-init" ]; then
    rm "$native_dir"
    echo "[ok] Removed redundant symlink $native_dir (harness reads ~/.agents/skills natively)"
  fi
done

symlink_to_target_dir() {
  local target_dir="$1"
  local label="$2"
  mkdir -p "$target_dir"
  local linked_count=0

  if [ "$ALL_SKILLS" = true ]; then
    for dir in "$SKILLS_DIR"/*/; do
      [ -d "$dir" ] || continue
      [ -f "${dir}SKILL.md" ] || continue
      local skill_path="${dir%/}"
      local skill_name
      skill_name="$(basename "$skill_path")"
      local dest="$target_dir/$skill_name"
      if [ -L "$dest" ]; then
        ln -sfn "$skill_path" "$dest"
        linked_count=$((linked_count + 1))
      elif [ -e "$dest" ]; then
        echo "[warn] Skipping $dest (non-symlink already exists)"
      else
        ln -s "$skill_path" "$dest"
        linked_count=$((linked_count + 1))
      fi
    done
  else
    local dest="$target_dir/agent-init"
    if [ -L "$dest" ]; then
      ln -sfn "$SKILLS_DIR/agent-init" "$dest"
      linked_count=1
    elif [ -e "$dest" ]; then
      echo "[warn] Skipping $dest (non-symlink already exists)"
    else
      ln -s "$SKILLS_DIR/agent-init" "$dest"
      linked_count=1
    fi
  fi
  echo "[ok] Symlinked $linked_count skill(s) into $target_dir ($label)"
}

# 3. Claude Code & Hermes skill symlinks
if [ "$WITH_CLAUDE" = true ]; then
  symlink_to_target_dir "$HOME/.claude/skills" "Claude Code"
fi

if [ "$WITH_HERMES" = true ]; then
  symlink_to_target_dir "$HOME/.hermes/skills" "Hermes"
fi

echo ""
echo "Status:"
echo "  - OpenCode / Codex / Cursor / Pi : Ready (native discovery at $SKILLS_DIR/agent-init)"
echo "  - Antigravity                    : Ready (registered in $SKILLS_JSON)"
if [ "$WITH_CLAUDE" = true ]; then
  echo "  - Claude Code                    : Ready (symlinked in $HOME/.claude/skills)"
else
  echo "  - Claude Code                    : Optional (re-run with --with-claude or --all)"
fi
if [ "$WITH_HERMES" = true ]; then
  echo "  - Hermes                         : Ready (symlinked in $HOME/.hermes/skills)"
else
  echo "  - Hermes                         : Optional (re-run with --with-hermes or --all)"
fi
