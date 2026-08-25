# Installing sdd-workflow Skills

This guide covers installing all skills and agent personas from the `sdd-workflow` repository into your local Bob environment.

---

## Overview

The `sdd-workflow` repository ships 17 Bob skills that guide spec-driven development,
release automation, code quality workflows, and more. The install scripts copy each skill
directory into `~/.bob/skills/` and any agent persona YAML files into `~/.bob/agents/`.

No compiled binaries are installed — the install copies the SKILL.md files and supporting
content that Bob reads directly.

---

## Prerequisites

- **Bob AI** must be installed and configured on your machine.
- **Internet access** to download the release from GitHub.
- **`git`** in your PATH (recommended; the installer falls back to `curl` if git is absent).

---

## Quick Start

### macOS / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/jfls/sdd-workflow/main/install.sh | bash
```

This installs the latest published release into the default directories:

| Type | Default path |
|------|-------------|
| Skills | `~/.bob/skills/` |
| Agents | `~/.bob/agents/` |

### Windows (PowerShell)

```powershell
irm https://raw.githubusercontent.com/jfls/sdd-workflow/main/install.ps1 | iex
```

This installs into:

| Type | Default path |
|------|-------------|
| Skills | `$HOME\.bob\skills\` |
| Agents | `$HOME\.bob\agents\` |

---

## Install a Specific Version

### macOS / Linux

```bash
VERSION=v1.2.0 bash <(curl -fsSL https://raw.githubusercontent.com/jfls/sdd-workflow/main/install.sh)
```

Or download and run directly:

```bash
curl -fsSL https://raw.githubusercontent.com/jfls/sdd-workflow/main/install.sh -o install.sh
VERSION=v1.2.0 bash install.sh
```

### Windows (PowerShell)

```powershell
$env:VERSION = "v1.2.0"
irm https://raw.githubusercontent.com/jfls/sdd-workflow/main/install.ps1 | iex
```

---

## Override Install Directories

By default the installer uses `~/.bob/skills/` and `~/.bob/agents/`. You can override both:

### macOS / Linux

```bash
SKILLS_DIR=/custom/path/skills \
AGENTS_DIR=/custom/path/agents \
bash install.sh
```

### Windows (PowerShell)

```powershell
$env:SKILLS_DIR = "C:\custom\path\skills"
$env:AGENTS_DIR = "C:\custom\path\agents"
irm .../install.ps1 | iex
```

---

## Manual Install (without piping to shell)

If you prefer to review the script before running it:

```bash
# 1. Download the script
curl -fsSL https://raw.githubusercontent.com/jfls/sdd-workflow/main/install.sh -o install.sh

# 2. Review it
less install.sh

# 3. Run it
bash install.sh
```

Alternatively, clone the repository and run the script from the clone:

```bash
git clone --depth 1 https://github.com/jfls/sdd-workflow.git
cd sdd-workflow
bash install.sh
```

---

## What Gets Installed

### Skills (`~/.bob/skills/`)

| Skill | Description |
|-------|-------------|
| `git-workflows` | GitHub CLI (gh) operations: repositories, issues, PRs, and Actions |
| `go-qa` | Go code quality automation: fmt, vet, test, and lint gates |
| `python-qa` | Python code quality: black, isort, flake8, mypy, and pytest gates |
| `quick-commit` | Commit and push miscellaneous changes directly to main |
| `release-notes` | Draft and format RELEASE_NOTES.md from git history |
| `release-prepare` | Analyze git log, propose version bump, write release notes |
| `release-publish` | Tag the repo, run sync script, create GitHub release |
| `release-run` | Orchestrate full prepare → review → publish pipeline end-to-end |
| `rotate-phase-sdd` | Complete current SDD phase, snapshot docs, prepare for next phase |
| `rust-qa` | Rust code quality: fmt, clippy, test, and audit gates |
| `sdd-docs` | Create and maintain spec-driven development documents |
| `status-sdd` | Update project status, commit progress, sync SDD documentation |
| `task-commit` | Commit and push a completed tasks.md task |
| `task-implement` | Implement a task from tasks.md step by step |
| `task-merge` | Review and merge a PR created by task-run or task-commit |
| `task-run` | Run a full task end-to-end: implement → verify → commit → PR |
| `task-verify` | Verify and test that a completed task is working correctly |

### Agents (`~/.bob/agents/`)

Agent persona YAML files, if any exist in the repository's `agents/` directory, are copied
to `~/.bob/agents/`. These are used by skills that spawn specialist subagents.

---

## Upgrade

Re-run the install command to upgrade to the latest version. The install is idempotent:
existing skill directories are replaced cleanly.

```bash
# Upgrade to latest
curl -fsSL https://raw.githubusercontent.com/jfls/sdd-workflow/main/install.sh | bash

# Upgrade to a specific version
VERSION=v1.3.0 bash <(curl -fsSL https://raw.githubusercontent.com/jfls/sdd-workflow/main/install.sh)
```

---

## Uninstall

To remove all installed skills and agents:

### macOS / Linux

```bash
# Remove all sdd-workflow skills
for skill in git-workflows go-qa python-qa quick-commit release-notes \
             release-prepare release-publish release-run rotate-phase-sdd \
             rust-qa sdd-docs status-sdd task-commit task-implement \
             task-merge task-run task-verify; do
  rm -rf "${HOME}/.bob/skills/${skill}"
  echo "Removed: ${skill}"
done

# Remove agents (if any were installed)
# ls ~/.bob/agents/  — identify files installed by sdd-workflow
# rm ~/.bob/agents/<agent-file>
```

### Windows (PowerShell)

```powershell
$skills = @(
    "git-workflows", "go-qa", "python-qa", "quick-commit", "release-notes",
    "release-prepare", "release-publish", "release-run", "rotate-phase-sdd",
    "rust-qa", "sdd-docs", "status-sdd", "task-commit", "task-implement",
    "task-merge", "task-run", "task-verify"
)
foreach ($skill in $skills) {
    $path = Join-Path $HOME ".bob\skills\$skill"
    if (Test-Path $path) {
        Remove-Item -Recurse -Force $path
        Write-Host "Removed: $skill"
    }
}
```

---

## Troubleshooting

### `git: command not found`

The installer prefers `git clone` but falls back to a `curl` tarball download. If both are
unavailable, install git first:

- **macOS:** `xcode-select --install` or `brew install git`
- **Linux:** `sudo apt install git` or `sudo yum install git`
- **Windows:** [https://git-scm.com/download/win](https://git-scm.com/download/win)

### Could not determine latest release version

The installer queries the GitHub API to find the latest tag. If this fails:

```bash
VERSION=v1.2.0 bash install.sh
```

### Permission denied

If `~/.bob/skills/` requires elevated permissions, use the `SKILLS_DIR` override to install
to a writable location:

```bash
SKILLS_DIR="${HOME}/my-bob-skills" bash install.sh
```

### Bob does not recognize the installed skills

1. Confirm the skills are in the correct directory: `ls ~/.bob/skills/`
2. Ensure each skill directory contains a `SKILL.md` file: `ls ~/.bob/skills/sdd-docs/`
3. Restart Bob (some hosts require a restart to pick up new skills).

### Windows: execution policy error

If PowerShell blocks the script, run:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

Then retry the install command.

---

## Environment Variable Reference

| Variable | Platform | Default | Description |
|----------|----------|---------|-------------|
| `VERSION` | Both | latest release tag | Release tag to install (e.g. `v1.2.0`) |
| `SKILLS_DIR` | bash | `~/.bob/skills` | Skills install directory |
| `AGENTS_DIR` | bash | `~/.bob/agents` | Agents install directory |
| `GH_HOST` | Both | `github.com` | GitHub host (for GitHub Enterprise) |
| `REPO` | Both | `jfls/sdd-workflow` | Repository path |
| `$env:SKILLS_DIR` | PowerShell | `$HOME\.bob\skills` | Skills install directory |
| `$env:AGENTS_DIR` | PowerShell | `$HOME\.bob\agents` | Agents install directory |
