#!/usr/bin/env node

import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const PAYLOAD_ITEMS = [
  "SKILL.md",
  "README.md",
  "LICENSE",
  "references",
  "templates",
  "scripts",
  "examples",
];

const NATIVE_DUP_SUBPATHS = [
  [".codex", "skills", "agent-init"],
  [".cursor", "skills", "agent-init"],
  [".config", "opencode", "skills", "agent-init"],
  [".pi", "agent", "skills", "agent-init"],
];

function main() {
  const opts = parseArgs(process.argv.slice(2));
  const pkgRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");

  if (opts.help) {
    printHelp();
    return;
  }
  if (opts.version) {
    const pkg = JSON.parse(fs.readFileSync(path.join(pkgRoot, "package.json"), "utf8"));
    console.log(pkg.version);
    return;
  }

  const home = os.homedir();
  const targetDir = path.resolve(
    opts.target ?? path.join(home, ".agents", "skills", "agent-init"),
  );
  const skillsParent = path.dirname(targetDir);

  if (opts.doctor) {
    process.exitCode = runDoctor(home, targetDir, skillsParent);
    return;
  }

  if (opts.uninstall) {
    runUninstall(pkgRoot, home, targetDir, skillsParent, opts.dryRun);
    return;
  }

  installSkillPayload(pkgRoot, targetDir, opts.dryRun);

  if (!opts.noWire) {
    wireAntigravity(home, skillsParent, opts.dryRun);
    if (opts.withClaude) {
      linkSkillIntoDir(path.join(home, ".claude", "skills"), targetDir, opts.dryRun);
    }
    if (opts.withHermes) {
      linkSkillIntoDir(path.join(home, ".hermes", "skills"), targetDir, opts.dryRun);
    }
  }

  printSummary(targetDir, opts);
}

function parseArgs(argv) {
  const opts = {
    help: false,
    version: false,
    doctor: false,
    uninstall: false,
    withClaude: false,
    withHermes: false,
    noWire: false,
    dryRun: false,
    target: null,
  };

  for (let i = 0; i < argv.length; i += 1) {
    const arg = argv[i];
    if (arg === "-h" || arg === "--help") {
      opts.help = true;
    } else if (arg === "-v" || arg === "--version") {
      opts.version = true;
    } else if (arg === "--doctor") {
      opts.doctor = true;
    } else if (arg === "--uninstall") {
      opts.uninstall = true;
    } else if (arg === "--all") {
      opts.withClaude = true;
      opts.withHermes = true;
    } else if (arg === "--with-claude") {
      opts.withClaude = true;
    } else if (arg === "--with-hermes") {
      opts.withHermes = true;
    } else if (arg === "--no-wire") {
      opts.noWire = true;
    } else if (arg === "--dry-run") {
      opts.dryRun = true;
    } else if (arg === "--target") {
      const next = argv[i + 1];
      if (!next) {
        throw new Error("Missing path argument after --target");
      }
      opts.target = next;
      i += 1;
    } else {
      throw new Error(`Unknown option: ${arg}`);
    }
  }
  return opts;
}

function printHelp() {
  console.log(`Usage: agent-init [options]

Install, verify, or remove the agent-init SDD skill across all 7 harnesses:
OpenCode, Antigravity, Codex, Cursor, Claude Code, Pi, and Hermes.

Options:
  --all            Enable both --with-claude and --with-hermes
  --with-claude    Also link/copy into ~/.claude/skills/agent-init
  --with-hermes    Also link/copy into ~/.hermes/skills/agent-init
  --doctor         Verify skill files and harness links without modifying files
  --uninstall      Remove harness links and installed skill files
  --target <dir>   Custom install directory (default: ~/.agents/skills/agent-init)
  --no-wire        Install skill files only without modifying harness configs
  --dry-run        Print planned actions without writing files
  -v, --version    Print version
  -h, --help       Show help`);
}

function installSkillPayload(srcRoot, destDir, dryRun) {
  const realSrc = fs.realpathSync(srcRoot);
  if (fs.existsSync(destDir) && fs.realpathSync(destDir) === realSrc) {
    console.log(`[ok] Skill already installed at ${destDir}`);
    return;
  }

  if (dryRun) {
    console.log(`[dry-run] Would copy skill files to ${destDir}`);
    return;
  }

  fs.mkdirSync(destDir, { recursive: true });
  for (const item of PAYLOAD_ITEMS) {
    const from = path.join(srcRoot, item);
    const to = path.join(destDir, item);
    if (!fs.existsSync(from)) {
      continue;
    }
    fs.cpSync(from, to, { recursive: true, force: true });
  }
  console.log(`[ok] Installed skill files to ${destDir}`);
}

function resolveDir(home, p) {
  const expanded = p.startsWith("~") ? path.join(home, p.slice(1)) : p;
  const abs = path.isAbsolute(expanded)
    ? expanded
    : path.resolve(path.join(home, ".gemini", "config"), expanded);
  try {
    return fs.realpathSync(abs);
  } catch {
    return path.resolve(abs);
  }
}

function wireAntigravity(home, skillsDir, dryRun) {
  const geminiCfgDir = path.join(home, ".gemini", "config");
  const skillsJson = path.join(geminiCfgDir, "skills.json");
  const resolvedDir = fs.existsSync(skillsDir) ? fs.realpathSync(skillsDir) : skillsDir;

  let data = {};
  let before = null;
  if (fs.existsSync(skillsJson)) {
    data = JSON.parse(fs.readFileSync(skillsJson, "utf8"));
    if (!data || typeof data !== "object" || Array.isArray(data)) {
      throw new Error(`Invalid JSON object in ${skillsJson}`);
    }
    before = JSON.stringify(data);
  }

  if (!Array.isArray(data.entries)) {
    data.entries = [];
  }

  const matched = data.entries.find(
    (e) => e && typeof e === "object" && typeof e.path === "string" && resolveDir(home, e.path) === resolvedDir,
  );

  if (!matched) {
    data.entries.push({ path: resolvedDir });
  } else {
    matched.path = resolvedDir;
    if (Array.isArray(matched.include_only) && !matched.include_only.includes("agent-init")) {
      matched.include_only.push("agent-init");
    }
    if (Array.isArray(matched.exclude)) {
      matched.exclude = matched.exclude.filter((name) => name !== "agent-init");
    }
  }

  const after = JSON.stringify(data);
  if (before === after) {
    console.log(`[ok] ${skillsJson} already configured for ${resolvedDir}`);
    return;
  }

  if (dryRun) {
    console.log(`[dry-run] Would ensure ${resolvedDir} in ${skillsJson}`);
    return;
  }

  writeJsonAtomic(skillsJson, data);
  console.log(`[ok] Wired Antigravity in ${skillsJson}`);
}

function writeJsonAtomic(filePath, data) {
  const dir = path.dirname(filePath);
  fs.mkdirSync(dir, { recursive: true });
  if (fs.existsSync(filePath)) {
    fs.copyFileSync(filePath, `${filePath}.bak`);
  }
  const tmpFile = path.join(dir, `.tmp.${process.pid}.json`);
  fs.writeFileSync(tmpFile, `${JSON.stringify(data, null, 2)}\n`, "utf8");
  fs.renameSync(tmpFile, filePath);
}

function linkSkillIntoDir(skillsDir, targetDir, dryRun) {
  const dest = path.join(skillsDir, "agent-init");

  if (dryRun) {
    console.log(`[dry-run] Would link ${dest} -> ${targetDir}`);
    return;
  }

  fs.mkdirSync(skillsDir, { recursive: true });
  if (fs.existsSync(dest) || isSymlink(dest)) {
    const stat = fs.lstatSync(dest);
    if (!stat.isSymbolicLink()) {
      console.log(`[warn] Skipping ${dest} (non-symlink already exists)`);
      return;
    }
    fs.unlinkSync(dest);
  }

  try {
    fs.symlinkSync(targetDir, dest, "dir");
    console.log(`[ok] Symlinked ${dest} -> ${targetDir}`);
  } catch {
    fs.cpSync(targetDir, dest, { recursive: true, force: true });
    console.log(`[ok] Copied skill to ${dest} (symlink fallback)`);
  }
}

function runDoctor(home, targetDir, skillsParent) {
  let errors = 0;
  const skillFile = path.join(targetDir, "SKILL.md");

  if (!fs.existsSync(skillFile)) {
    console.error(`[doctor FAIL] Missing ${skillFile}`);
    errors += 1;
  } else {
    const content = fs.readFileSync(skillFile, "utf8");
    const hasFm = content.startsWith("---\n") && content.includes("\n---\n");
    const hasName = /^name:\s*agent-init$/m.test(content);
    if (!hasFm || !hasName) {
      console.error(`[doctor FAIL] Invalid frontmatter in ${skillFile}`);
      errors += 1;
    } else {
      console.log(`[doctor ok] Core skill valid at ${skillFile}`);
    }
  }

  const skillsJson = path.join(home, ".gemini", "config", "skills.json");
  const resolvedParent = fs.existsSync(skillsParent) ? fs.realpathSync(skillsParent) : skillsParent;
  if (!fs.existsSync(skillsJson)) {
    console.error(`[doctor FAIL] Missing ${skillsJson}`);
    errors += 1;
  } else {
    try {
      const data = JSON.parse(fs.readFileSync(skillsJson, "utf8"));
      const entries = Array.isArray(data.entries) ? data.entries : [];
      const match = entries.find(
        (e) => e && typeof e === "object" && typeof e.path === "string" && resolveDir(home, e.path) === resolvedParent,
      );
      if (!match) {
        console.error(`[doctor FAIL] ${skillsJson} does not register ${resolvedParent}`);
        errors += 1;
      } else if (Array.isArray(match.exclude) && match.exclude.includes("agent-init")) {
        console.error(`[doctor FAIL] ${skillsJson} excludes agent-init`);
        errors += 1;
      } else if (Array.isArray(match.include_only) && !match.include_only.includes("agent-init")) {
        console.error(`[doctor FAIL] ${skillsJson} include_only omits agent-init`);
        errors += 1;
      } else {
        console.log(`[doctor ok] Antigravity registered in ${skillsJson}`);
      }
    } catch (err) {
      console.error(`[doctor FAIL] Invalid JSON in ${skillsJson}: ${err.message}`);
      errors += 1;
    }
  }

  for (const [label, linkPath] of [
    ["Claude Code", path.join(home, ".claude", "skills", "agent-init")],
    ["Hermes", path.join(home, ".hermes", "skills", "agent-init")],
  ]) {
    if (isSymlink(linkPath) && !fs.existsSync(linkPath)) {
      console.error(`[doctor FAIL] Broken ${label} symlink: ${linkPath}`);
      errors += 1;
    } else if (fs.existsSync(linkPath)) {
      console.log(`[doctor ok] ${label} wired at ${linkPath}`);
    } else {
      console.log(`[doctor info] ${label} optional (not linked at ${linkPath})`);
    }
  }

  for (const parts of NATIVE_DUP_SUBPATHS) {
    const dup = path.join(home, ...parts);
    if (isSymlink(dup)) {
      console.log(`[doctor warn] Redundant symlink ${dup} (native discovery already reads ~/.agents/skills/)`);
    }
  }

  return errors > 0 ? 1 : 0;
}

function runUninstall(srcRoot, home, targetDir, skillsParent, dryRun) {
  for (const linkPath of [
    path.join(home, ".claude", "skills", "agent-init"),
    path.join(home, ".hermes", "skills", "agent-init"),
  ]) {
    if (isSymlink(linkPath)) {
      if (dryRun) {
        console.log(`[dry-run] Would remove symlink ${linkPath}`);
      } else {
        fs.unlinkSync(linkPath);
        console.log(`[ok] Removed symlink ${linkPath}`);
      }
    }
  }

  const skillsJson = path.join(home, ".gemini", "config", "skills.json");
  if (fs.existsSync(skillsJson)) {
    const data = JSON.parse(fs.readFileSync(skillsJson, "utf8"));
    const resolvedParent = fs.existsSync(skillsParent) ? fs.realpathSync(skillsParent) : skillsParent;
    if (Array.isArray(data.entries)) {
      for (const e of data.entries) {
        if (e && typeof e === "object" && typeof e.path === "string" && resolveDir(home, e.path) === resolvedParent) {
          if (Array.isArray(e.include_only)) {
            e.include_only = e.include_only.filter((n) => n !== "agent-init");
          }
        }
      }
      if (dryRun) {
        console.log(`[dry-run] Would update ${skillsJson}`);
      } else {
        writeJsonAtomic(skillsJson, data);
        console.log(`[ok] Updated ${skillsJson}`);
      }
    }
  }

  if (fs.existsSync(targetDir)) {
    const realSrc = fs.realpathSync(srcRoot);
    const realTarget = fs.realpathSync(targetDir);
    if (realSrc === realTarget) {
      console.log(`[info] Keeping active source directory ${targetDir} (remove manually if desired)`);
    } else if (dryRun) {
      console.log(`[dry-run] Would remove ${targetDir}`);
    } else {
      fs.rmSync(targetDir, { recursive: true, force: true });
      console.log(`[ok] Removed ${targetDir}`);
    }
  }
}

function isSymlink(p) {
  try {
    return fs.lstatSync(p).isSymbolicLink();
  } catch {
    return false;
  }
}

function printSummary(targetDir, opts) {
  console.log("");
  console.log("Status:");
  console.log(`  - OpenCode / Codex / Cursor / Pi : Ready (native at ${targetDir})`);
  if (!opts.noWire) {
    console.log("  - Antigravity                    : Ready (~/.gemini/config/skills.json)");
    console.log(
      opts.withClaude
        ? "  - Claude Code                    : Ready (~/.claude/skills/agent-init)"
        : "  - Claude Code                    : Optional (re-run with --with-claude or --all)",
    );
    console.log(
      opts.withHermes
        ? "  - Hermes                         : Ready (~/.hermes/skills/agent-init)"
        : "  - Hermes                         : Optional (re-run with --with-hermes or --all)",
    );
  }
}

try {
  main();
} catch (err) {
  console.error(`Error: ${err instanceof Error ? err.message : String(err)}`);
  process.exit(1);
}
