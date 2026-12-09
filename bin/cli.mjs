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

Install the agent-init SDD skill into ~/.agents/skills/agent-init and wire
Antigravity / OpenCode / Codex / Cursor / Pi (and optionally Claude Code / Hermes).

Options:
  --all            Enable both --with-claude and --with-hermes
  --with-claude    Also link/copy into ~/.claude/skills/agent-init
  --with-hermes    Also link/copy into ~/.hermes/skills/agent-init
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

function wireAntigravity(home, skillsDir, dryRun) {
  const geminiCfgDir = path.join(home, ".gemini", "config");
  const skillsJson = path.join(geminiCfgDir, "skills.json");
  const resolvedDir = fs.existsSync(skillsDir) ? fs.realpathSync(skillsDir) : skillsDir;

  let data = {};
  let before = null;
  if (fs.existsSync(skillsJson)) {
    const raw = fs.readFileSync(skillsJson, "utf8");
    data = JSON.parse(raw);
    if (!data || typeof data !== "object" || Array.isArray(data)) {
      throw new Error(`Invalid JSON object in ${skillsJson}`);
    }
    before = JSON.stringify(data);
  }

  if (!Array.isArray(data.entries)) {
    data.entries = [];
  }

  const matched = data.entries.find((entry) => {
    if (!entry || typeof entry !== "object" || typeof entry.path !== "string") {
      return false;
    }
    const expanded = entry.path.startsWith("~")
      ? path.join(home, entry.path.slice(1))
      : entry.path;
    const abs = path.isAbsolute(expanded)
      ? expanded
      : path.resolve(geminiCfgDir, expanded);
    try {
      return fs.realpathSync(abs) === resolvedDir;
    } catch {
      return path.resolve(abs) === resolvedDir;
    }
  });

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

  fs.mkdirSync(geminiCfgDir, { recursive: true });
  if (fs.existsSync(skillsJson)) {
    fs.copyFileSync(skillsJson, `${skillsJson}.bak`);
  }
  const tmpFile = path.join(geminiCfgDir, `.skills.${process.pid}.json`);
  fs.writeFileSync(tmpFile, `${JSON.stringify(data, null, 2)}\n`, "utf8");
  fs.renameSync(tmpFile, skillsJson);
  console.log(`[ok] Wired Antigravity in ${skillsJson}`);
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
