# Installing the sdd-workflower agent for Bob

This guide covers installing the **sdd-workflower agent for Bob** — a coherent bundle of a custom
mode, a skills collection, and agent personas for subagents — into your local Bob environment.
For usage after installation see the [README](../README.md).

---

## Overview

The `sdd-workflower-agent` repository is the **sdd-workflower agent for Bob**: a bundle of a
custom mode, skills, and agent personas that deliver a complete spec-driven development (SDD)
workflow. The install scripts copy each `skills/<name>` subdirectory from the repository into
`~/.bob/skills/` and any agent persona files into `~/.bob/agents/`.

No compiled binaries are installed — the installer copies `SKILL.md` files and supporting
content that Bob reads directly.

---

## Prerequisites

- **Bob AI** must be installed and configured on your machine.
- **Internet access** to reach `github.ibm.com`.
- **`git`** in your PATH (recommended; the installer falls back to `curl` if git is absent).
- **`GH_TOKEN`** — a GitHub Enterprise personal access token with the following minimum
  permissions on the `jfls/sdd-workflower-agent` repository:

| Permission  | Scope                | Why                                                              |
|-------------|----------------------|------------------------------------------------------------------|
| **Contents** | Read               | Download `install.sh` / `install.ps1` from the repository       |
| **Releases** | Read (via Contents) | Fetch release metadata and download the source archive           |

> **Classic PAT:** Select the `repo` scope (read-only access to private repositories is
> sufficient — `public_repo` alone is not enough for GHE private repos).
>
> **Fine-grained PAT:** Grant **Contents → Read** on the `jfls/sdd-workflower-agent` repository.
> No other permissions are needed.

---

## Quick Start

### macOS / Linux

The installer requires a GitHub Enterprise personal access token. You can supply it in two ways:

**Option A — temp variable (one-time export):**

```bash
# Set the token for this shell session only
export GH_TOKEN="ghp_your_token_here"

# Install the latest release
curl -fsSL -H "Authorization: token $GH_TOKEN" \
  https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.sh | bash
```

**Option B — 1Password CLI (recommended; avoids storing the token in shell history):**

```bash
# Requires the 1Password CLI (op) — https://developer.1password.com/docs/cli/get-started
# Replace "op://vault/item/field" with your actual secret reference
GH_TOKEN=$(op read "op://Tools/GHES-PAT/credential") \
  curl -fsSL -H "Authorization: token $GH_TOKEN" \
  https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.sh | bash
```

> **Tip:** You can also use `op run` to inject secrets automatically:
> ```bash
> op run --env-file=.env -- bash -c 'curl -fsSL -H "Authorization: token $GH_TOKEN" \
>   https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.sh | bash'
> ```
> where `.env` contains `GH_TOKEN=op://Tools/GHES-PAT/credential`.

This installs the latest published release into the default directories:

| Type   | Default path                       |
|--------|------------------------------------|
| Skills | `~/.bob/skills/`                   |
| Agents | `~/.bob/agents/`                   |
| Rules  | `~/.bob/rules-sdd-workflower/`     |

### Windows (PowerShell)

The installer requires a GitHub Enterprise personal access token. You can supply it in two ways:

**Option A — temp variable (current session only):**

```powershell
# Set the token for this session only (not persisted)
$env:GH_TOKEN = "ghp_your_token_here"
$headers = @{ Authorization = "token $env:GH_TOKEN" }

# Install the latest release
irm -Headers $headers https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.ps1 | iex
```

**Option B — 1Password CLI (recommended; avoids storing the token in session history):**

```powershell
# Requires the 1Password CLI (op) — https://developer.1password.com/docs/cli/get-started
$env:GH_TOKEN = op read "op://Tools/GHES-PAT/credential"
$headers = @{ Authorization = "token $env:GH_TOKEN" }

# Install the latest release
irm -Headers $headers https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.ps1 | iex

# Clear the token from the session when done
Remove-Item Env:GH_TOKEN
```

This installs into:

| Type   | Default path                         |
|--------|--------------------------------------|
| Skills | `$HOME\.bob\skills\`                 |
| Agents | `$HOME\.bob\agents\`                 |
| Rules  | `$HOME\.bob\rules-sdd-workflower\`   |

---

## Install a Specific Version

### macOS / Linux

```bash
# Inline version pin — no separate export needed
GH_TOKEN=$(op read "op://Tools/GHES-PAT/credential") \
  VERSION=v1.20.0 \
  curl -fsSL -H "Authorization: token $GH_TOKEN" \
  https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.sh | bash
```

Or download and run directly:

```bash
curl -fsSL -H "Authorization: token $GH_TOKEN" \
  https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.sh -o install.sh
VERSION=v1.20.0 bash install.sh
```

### Windows (PowerShell)

```powershell
$env:GH_TOKEN = op read "op://Tools/GHES-PAT/credential"
$env:VERSION  = "v1.20.0"
$headers      = @{ Authorization = "token $env:GH_TOKEN" }

irm -Headers $headers https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.ps1 | iex

Remove-Item Env:GH_TOKEN
```

---

## Override Install Directories

By default the installer uses `~/.bob/skills/`, `~/.bob/agents/`, and `~/.bob/rules-sdd-workflower/`. You can override any of them:

### macOS / Linux

```bash
SKILLS_DIR=/custom/path/skills \
AGENTS_DIR=/custom/path/agents \
RULES_DIR=/custom/path/rules-sdd-workflower \
bash install.sh
```

### Windows (PowerShell)

```powershell
$env:SKILLS_DIR = "C:\custom\path\skills"
$env:AGENTS_DIR = "C:\custom\path\agents"
$env:RULES_DIR  = "C:\custom\path\rules-sdd-workflower"
$headers = @{ Authorization = "token $env:GH_TOKEN" }
irm -Headers $headers https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.ps1 | iex
```

---

## Manual Install (without piping to shell)

If you prefer to review the script before running it:

```bash
# 1. Download the script
curl -fsSL -H "Authorization: token $GH_TOKEN" \
  https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.sh -o install.sh

# 2. Review it
less install.sh

# 3. Run it
bash install.sh
```

Alternatively, clone the repository and run the script from the clone:

```bash
git clone --depth 1 https://x-token:$GH_TOKEN@github.ibm.com/jfls/sdd-workflower-agent.git
cd sdd-workflower-agent
bash install.sh
```

---

## What Gets Installed

### Skills (`~/.bob/skills/`)

Each skill corresponds to a subdirectory under `skills/` in the repository
(e.g. `skills/task-implement/SKILL.md`).

| Skill                  | Description                                                              |
|------------------------|--------------------------------------------------------------------------|
| `git-workflows`        | Git operations: branching, commits, rebases, and repository maintenance   |
| `go-qa`                | Go code quality: `go test`, `go vet`, `golangci-lint`, and `gofmt`      |
| `python-qa`            | Python code quality: `pytest`, `ruff`, `mypy`/`pyright`, and fixtures    |
| `quick-commit`         | Commit and push miscellaneous changes directly to main                   |
| `release-prepare`      | Analyze git log, propose version bump, and write release notes           |
| `release-publish`      | Tag the repo, run sync script, create GitHub release                     |
| `rust-qa`              | Rust code quality: `cargo test`, `clippy`, `rustfmt`, and `cargo audit`  |
| `sdd-docs`             | Create and maintain spec-driven development documents                    |
| `sdd-plan-next-phase`  | Draft the next phase section in `specs/plan.md` from current exit status  |
| `sdd-populate-tasks`   | Generate `specs/tasks.md` task blocks from a phase plan in `specs/plan.md` |
| `sdd-rotate-phase`     | Complete current SDD phase, snapshot docs, prepare for next phase        |
| `sdd-status`           | Update project status, commit progress, sync SDD documentation           |
| `sdd-validate`         | Validate `specs/` documents against structural rules in `constitution.md` |
| `task-commit`          | Commit and push a completed `tasks.md` task, open a PR                   |
| `task-implement`       | Implement a task from `tasks.md` step by step                            |
| `task-merge`           | Review and merge a PR created by `task-commit`                           |
| `task-verify`          | Verify and test that a completed task is working correctly                |

### Agents (`~/.bob/agents/`)

Agent persona YAML files in the repository's `agent_personas/` directory are copied to
`~/.bob/agents/`. These are used by skills that spawn specialist subagents.

### Rules (`~/.bob/rules-sdd-workflower/`)

Markdown rule files in the repository's `rules/` directory are copied to
`~/.bob/rules-sdd-workflower/`. The `sdd-workflower` mode reads these files at runtime
before executing any workflow, applying the rules they define:

| Rule File | Contents |
|-----------|----------|
| `critical.md` | Mandatory constraints (C-00 … C-19) — always read first |
| `code-style.md` | Coding conventions (S-01 … S-33) |
| `testing.md` | Testing standards (T-01 … T-15) |
| `documentation.md` | Documentation and process standards (D-01 … D-26) |

---

## Upgrade

Re-run the install command to upgrade to the latest version. The install is idempotent:
existing skill directories are replaced cleanly.

```bash
# Upgrade to latest
GH_TOKEN=$(op read "op://Tools/GHES-PAT/credential") \
  curl -fsSL -H "Authorization: token $GH_TOKEN" \
  https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.sh | bash

# Upgrade to a specific version
GH_TOKEN=$(op read "op://Tools/GHES-PAT/credential") \
  VERSION=v1.20.0 \
  curl -fsSL -H "Authorization: token $GH_TOKEN" \
  https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.sh | bash
```

---

## Uninstall

To remove all installed skills and agents:

### macOS / Linux

```bash
# Remove all sdd-workflower-agent skills
for skill in git-workflows go-qa python-qa quick-commit \
             release-prepare release-publish \
             rust-qa sdd-docs sdd-plan-next-phase sdd-populate-tasks sdd-rotate-phase \
             sdd-status sdd-validate \
             task-commit task-implement task-merge task-verify; do
  rm -rf "${HOME}/.bob/skills/${skill}"
  echo "Removed: ${skill}"
done

# Remove agents (if any were installed)
# ls ~/.bob/agents/  — identify files installed by sdd-workflower-agent
# rm ~/.bob/agents/<agent-file>
```

### Windows (PowerShell)

```powershell
$skills = @(
    "git-workflows", "go-qa", "python-qa", "quick-commit",
    "release-prepare", "release-publish",
    "rust-qa", "sdd-docs", "sdd-plan-next-phase", "sdd-populate-tasks", "sdd-rotate-phase",
    "sdd-status", "sdd-validate",
    "task-commit", "task-implement", "task-merge", "task-verify"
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

**`git: command not found`**

The installer prefers `git clone` but falls back to a `curl` tarball download. If both are
unavailable, install git first:

- **macOS:** `xcode-select --install` or `brew install git`
- **Linux:** `sudo apt install git` or `sudo yum install git`
- **Windows:** [https://git-scm.com/download/win](https://git-scm.com/download/win)

**Could not determine latest release version**

The installer queries the GitHub API to find the latest tag. Set `VERSION` explicitly as a
workaround:

```bash
VERSION=v1.20.0 bash install.sh
```

**Permission denied**

If `~/.bob/skills/` requires elevated permissions, use `SKILLS_DIR` to install to a writable
location:

```bash
SKILLS_DIR="${HOME}/my-bob-skills" bash install.sh
```

**Bob does not recognize the installed skills**

- Confirm the skills are in the correct directory: `ls ~/.bob/skills/`
- Ensure each skill directory contains a `SKILL.md` file: `ls ~/.bob/skills/sdd-docs/`
- Restart Bob (some hosts require a restart to pick up new skills).

**Windows: execution policy error**

If PowerShell blocks the script, run:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

Then retry the install command.

---

## Environment Variable Reference

| Variable          | Platform   | Default                          | Description                                        |
|-------------------|------------|----------------------------------|----------------------------------------------------|
| `GH_TOKEN`        | Both       | _(required)_                     | Personal access token for `github.ibm.com`         |
| `VERSION`         | Both       | latest release                   | Release tag to install (e.g. `v1.20.0`)            |
| `SKILLS_DIR`      | bash       | `~/.bob/skills`                  | Skills install directory                            |
| `AGENTS_DIR`      | bash       | `~/.bob/agents`                  | Agents install directory                            |
| `RULES_DIR`       | bash       | `~/.bob/rules-sdd-workflower`    | Rules install directory                             |
| `GH_HOST`         | Both       | `github.ibm.com`                 | GitHub host (use `github.com` for public GitHub)    |
| `REPO`            | Both       | `jfls/sdd-workflower-agent`      | Repository path                                     |
| `$env:SKILLS_DIR` | PowerShell | `$HOME\.bob\skills`              | Skills install directory                            |
| `$env:AGENTS_DIR` | PowerShell | `$HOME\.bob\agents`              | Agents install directory                            |
| `$env:RULES_DIR`  | PowerShell | `$HOME\.bob\rules-sdd-workflower` | Rules install directory                            |
