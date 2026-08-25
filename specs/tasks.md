# Current Tasks — SDD Workflow Skills

**Phase:** 2 — CI/CD Integration, Install Scripts & Skill Distribution

**Version:** v1.1.0 – v1.2.0

**Status:** 🔧 IN PROGRESS — Phase 1 complete (v1.1.0 released); Phase 2 execution in progress

---

> **Lifecycle notice**
>
> **At Phase 2 close:** This file will be snapshotted verbatim to `specs/phases/phase-02/tasks.md`
> (with all task checkboxes in their final state) before any changes are made to the root file.
>
> **Post-Phase-2 purpose (maintenance mode):** The root `tasks.md` becomes the tracker for
> ad-hoc maintenance work (bug fixes, dependency updates, improvements). Each new maintenance
> item follows the same Task ID scheme (`TM-01`, `TM-02`, …) and must include a Verification
> block.

---

> **Phase 1 tasks** are archived in [`specs/phases/phase-01/tasks.md`](phases/phase-01/tasks.md).

---

## Phase 2 — CI/CD Integration, Install Scripts & Skill Distribution

### Overview

Phase 2 delivers the automation infrastructure needed to make skill distribution reliable and repeatable. Phase 1 established the skill authoring conventions; Phase 2 makes them enforceable via CI and trivially installable by end users.

**Phase 2 drivers:**
- **No CI enforcement:** Metadata fields can drift or go missing between releases with no automated gate to catch failures.
- **No install automation:** Users must manually copy skill directories; there is no one-command install path for macOS, Linux, or Windows.
- **No release pipeline:** Cutting a release requires multiple manual steps with no script to orchestrate them consistently.
- **Outdated SDD docs:** `specs/plan.md`, `specs/requirements.md`, and `specs/validation.md` all need a Phase 2 pass.

**Workstreams:**
- **A**: CI Scripts (v1.2.0) — 2 tasks
- **B**: GitHub Actions Workflows (v1.2.0) — 2 tasks
- **C**: Install Scripts (v1.2.0) — 2 tasks
- **D**: Documentation (v1.2.0) — 1 task
- **E**: SDD Docs & Phase Close (v1.2.0) — 4 tasks

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|-----------|--------|
| T2-01 | Write `scripts/ci-lint.sh` | A | [x] |
| T2-02 | Write `scripts/ci-release.sh` | A | [x] |
| T2-03 | Create `.github/workflows/skill-lint.yml` | B | [x] |
| T2-04 | Create `.github/workflows/release.yml` | B | [x] |
| T2-05 | Write `install.sh` (macOS / Linux) | C | [x] |
| T2-06 | Write `install.ps1` (Windows / PowerShell) | C | [x] |
| T2-07 | Create `docs/INSTALL.md` | D | [ ] |
| T2-08 | Update SDD docs for Phase 2 | E | [ ] |
| T2-09 | Replace `specs/validation.md` with Phase 2 gates | E | [ ] |
| T2-10 | Snapshot Phase 2 and create `specs/phases/phase-02/` | E | [ ] |
| T2-11 | Cut release `v1.2.0` | E | [ ] |

---

## Workstream A — CI Scripts

### T2-01 — Write `scripts/ci-lint.sh`

**Objective:** Create a standalone metadata lint script callable from CI and locally.

**Expected changes:** `scripts/ci-lint.sh` (new file)

**Dependencies:** None

**Implementation Steps:**
1. Create `scripts/ci-lint.sh` with `#!/usr/bin/env bash` and `set -euo pipefail`.
2. Implement `--fix` flag: when set, run `sync-skill-versions.sh` after finding only `metadata.version` mismatches.
3. Create a temporary Python virtual environment and install `pyyaml` (per DEC-005).
4. For each `SKILL.md` found under `*/SKILL.md` (excluding `.git/`):
   - Check the YAML frontmatter parses without error.
   - Check that all required fields are present: `name`, `description`, `metadata.author`,
     `metadata.version`, `metadata.display_name`, `metadata.short_description`,
     `metadata.iconName`, `metadata.example_prompts`.
   - Print `OK:   <file>` or `FAIL: <file> — missing: <fields>`.
5. Exit 0 if all pass; exit 1 if any fail; exit 2 if VERSION file not found.
6. Clean up the virtual environment.
7. Make the script executable: `chmod +x scripts/ci-lint.sh`.

**Validation:**
```bash
chmod +x scripts/ci-lint.sh
./scripts/ci-lint.sh
# Expected: all lines print "OK:" with exit 0

# Negative test: temporarily corrupt a SKILL.md
cp git-workflows/SKILL.md git-workflows/SKILL.md.bak
python3 -c "
content = open('git-workflows/SKILL.md').read()
parts = content.split('---', 2)
import re
parts[1] = re.sub(r'  iconName:.*\n', '', parts[1])
open('git-workflows/SKILL.md', 'w').write('---'.join(parts))
"
./scripts/ci-lint.sh; echo "exit: $?"  # Expected: FAIL line, exit 1
cp git-workflows/SKILL.md.bak git-workflows/SKILL.md && rm git-workflows/SKILL.md.bak
```

**Gate:** Script exits 0 on a clean repository; exits 1 with a `FAIL:` line when a required field is missing.

---

### T2-02 — Write `scripts/ci-release.sh`

**Objective:** Create a full release pipeline orchestrator that mirrors the style of `external-references/scripts/build-release.sh` but adapted for a skill-only repository.

**Expected changes:** `scripts/ci-release.sh` (new file)

**Dependencies:** T2-01 (uses ci-lint.sh in preflight)

**Implementation Steps:**
1. Create `scripts/ci-release.sh` with `#!/usr/bin/env bash`, `set -euo pipefail`, and color logging functions (`log_info`, `log_success`, `log_warn`, `log_error`, `log_step`).
2. Accept `<version>` as the first positional argument; strip leading `v` internally; always create the tag as `v${VERSION}`.
3. Support `DRY_RUN=true` environment variable (skip tag/push/release steps).
4. Implement **preflight** checks:
   - Verify `git` and `python3` are in PATH.
   - Verify working tree is clean (no staged or modified tracked files; untracked allowed).
   - Verify tag does not already exist.
   - Verify `VERSION` file matches the requested version; if not, warn and prompt.
5. Implement **Step 1: Lint** — run `./scripts/ci-lint.sh`; fail if non-zero.
6. Implement **Step 2: Version sync** — run `./scripts/sync-skill-versions.sh`; fail with exit 2 if non-zero.
7. Implement **Step 3: Commit** — `git add '*/SKILL.md' VERSION` then `git commit -m "chore: sync skill versions to v${VERSION}"`.
8. Implement **Step 4: Tag** — `git tag -a "v${VERSION}" -m "Release v${VERSION}"`.
9. Implement **Step 5: Push** — `git push origin "v${VERSION}"`.
10. Implement **Step 6: GitHub Release** — use `gh release create` with `--notes-file release-notes/RELEASE_NOTES.md` if the file exists; fall back to printing the manual command.
11. Print a summary with next steps.
12. Make executable: `chmod +x scripts/ci-release.sh`.

**Validation:**
```bash
chmod +x scripts/ci-release.sh
DRY_RUN=true ./scripts/ci-release.sh 1.2.0
# Expected: all steps print; tag/push/release steps print [DRY_RUN] warning; exit 0
```

**Gate:** Dry-run completes with exit 0; all six steps are logged; no tag or push occurs when `DRY_RUN=true`.

---

## Workstream B — GitHub Actions Workflows

### T2-03 — Create `.github/workflows/skill-lint.yml`

**Objective:** Run metadata lint on every PR to `main` so missing fields block merging.

**Expected changes:** `.github/workflows/skill-lint.yml` (new file)

**Dependencies:** T2-01

**Implementation Steps:**
1. Create `.github/workflows/skill-lint.yml`.
2. Set trigger: `on: pull_request` targeting `main`.
3. Set permissions: `contents: read`.
4. Add a single job `lint`:
   - `runs-on: ubuntu-latest`
   - Checkout step with `actions/checkout@v4`.
   - Python setup step with `actions/setup-python@v5` (`python-version: '3.x'`).
   - Run step: `./scripts/ci-lint.sh`.
5. Ensure the workflow file is valid YAML.

**Validation:**
```bash
# Validate YAML syntax locally (requires pyyaml venv)
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR" && "$VENV_DIR/bin/pip" install --quiet pyyaml
"$VENV_DIR/bin/python3" -c "import yaml; yaml.safe_load(open('.github/workflows/skill-lint.yml').read())" \
  && echo "YAML OK" || echo "YAML FAIL"
rm -rf "$VENV_DIR"
```

**Gate:** Workflow YAML parses without error; trigger, permissions, and run step are all present.

---

### T2-04 — Create `.github/workflows/release.yml`

**Objective:** Auto-create a GitHub release when a `v*` tag is pushed; run sync as belt-and-suspenders.

**Expected changes:** `.github/workflows/release.yml` (new file)

**Dependencies:** T2-02

**Implementation Steps:**
1. Create `.github/workflows/release.yml`.
2. Set trigger: `on: push` with `tags: ['v*']`.
3. Set permissions: `contents: write`.
4. Add a single job `release`:
   - `runs-on: ubuntu-latest`
   - Checkout step: `actions/checkout@v4` with `fetch-depth: 0`.
   - Python setup step: `actions/setup-python@v5`.
   - Run sync (belt-and-suspenders): `./scripts/sync-skill-versions.sh`.
   - Create release step: `gh release create "${{ github.ref_name }}"` with `--notes-file` if `release-notes/RELEASE_NOTES.md` exists, else `--generate-notes`.
5. Ensure the workflow file is valid YAML.

**Validation:**
```bash
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR" && "$VENV_DIR/bin/pip" install --quiet pyyaml
"$VENV_DIR/bin/python3" -c "import yaml; yaml.safe_load(open('.github/workflows/release.yml').read())" \
  && echo "YAML OK" || echo "YAML FAIL"
rm -rf "$VENV_DIR"
```

**Gate:** Workflow YAML parses without error; tag trigger, `contents: write` permission, and release step are present.

---

## Workstream C — Install Scripts

### T2-05 — Write `install.sh` (macOS / Linux)

**Objective:** Create a one-command installer that copies all skill directories and agent files into the user's Bob environment.

**Expected changes:** `install.sh` (new file at repository root)

**Dependencies:** None

**Implementation Steps:**
1. Create `install.sh` with `#!/usr/bin/env bash` and `set -euo pipefail`.
2. Define configuration variables (overridable via env):
   - `GH_HOST` (default: `github.com`)
   - `REPO` (default: repository owner/name)
   - `SKILLS_DIR` (default: `~/.bob/skills`)
   - `AGENTS_DIR` (default: `~/.bob/agents`)
   - `VERSION` (default: empty → auto-detect latest)
3. Implement color logging functions matching the style in `external-references/install.sh`.
4. Implement `resolve_version()`: if `VERSION` is not set, call the GitHub API to fetch the latest release tag. Support `GH_HOST` for GitHub Enterprise.
5. Implement `clone_repo()`:
   - Clone the repository at the resolved tag into a temp directory using `git clone --depth 1 --branch "${VERSION}"`.
   - If git clone fails, attempt to download the source tarball via `curl`.
6. Implement `install_skills()`:
   - Define the skills list (all 17 managed skill directories).
   - For each skill directory found in the cloned repo, copy it to `${SKILLS_DIR}/<name>/` using `cp -r` with overwrite.
   - Create `${SKILLS_DIR}` with `mkdir -p` if it does not exist.
7. Implement `install_agents()`:
   - If `agents/` directory exists in the cloned repo and is non-empty, copy all files to `${AGENTS_DIR}/`.
   - Create `${AGENTS_DIR}` with `mkdir -p` if it does not exist.
8. Implement `print_summary()`: print a table of installed skill names and their installed path.
9. Implement `main()` calling all functions in order; clean up temp directory on EXIT via `trap`.
10. Make executable: `chmod +x install.sh`.

**Skills to install:**
```
git-workflows   go-qa           python-qa       quick-commit
release-notes   release-prepare release-publish release-run
rotate-phase-sdd rust-qa        sdd-docs        status-sdd
task-commit     task-implement  task-merge      task-run
task-verify
```

**Validation:**
```bash
chmod +x install.sh

# Dry-run style test (mock SKILLS_DIR)
SKILLS_DIR=$(mktemp -d)/skills AGENTS_DIR=$(mktemp -d)/agents VERSION=v1.1.0 bash install.sh
ls "$SKILLS_DIR"           # Expected: all skill directories present
ls "$AGENTS_DIR" 2>/dev/null || echo "No agents (OK if agents/ is empty)"

# Re-run idempotency
SKILLS_DIR="$SKILLS_DIR" AGENTS_DIR="$AGENTS_DIR" VERSION=v1.1.0 bash install.sh
# Expected: no error; skills overwritten cleanly
```

**Gate:** All 17 skill directories present in `SKILLS_DIR` after install; re-run produces no errors.

---

### T2-06 — Write `install.ps1` (Windows / PowerShell)

**Objective:** Create the Windows equivalent of `install.sh` using PowerShell 5.1+.

**Expected changes:** `install.ps1` (new file at repository root)

**Dependencies:** T2-05 (mirrors its behavior)

**Implementation Steps:**
1. Create `install.ps1` with `#Requires -Version 5.1`, `[CmdletBinding()]`, `Set-StrictMode -Version Latest`, and `$ErrorActionPreference = "Stop"`.
2. Define configuration variables (overridable via `$env:*`):
   - `$GheHost` (default: `github.com`)
   - `$Repo` (default: repository owner/name)
   - `$SkillsDir` (default: `$HOME\.bob\skills`)
   - `$AgentsDir` (default: `$HOME\.bob\agents`)
   - `$Version` (default: empty → auto-detect latest)
3. Implement logging helpers (`Write-Info`, `Write-Success`, `Write-Warn`, `Write-Err`) matching `external-references/install.ps1` style.
4. Implement `Resolve-Version`: call `Invoke-RestMethod` against the GitHub API to fetch the latest release tag; support `$GheHost` for GitHub Enterprise.
5. Implement `Clone-Repo`: call `git clone --depth 1 --branch $Version` into a temp directory; fall back to `Invoke-WebRequest` tarball download if git fails.
6. Implement `Install-Skills`: for each skill directory, `Copy-Item -Recurse -Force` to `$SkillsDir\<name>`.
7. Implement `Install-Agents`: if `agents\` exists and is non-empty, `Copy-Item` all files to `$AgentsDir\`.
8. Implement `Print-Summary`: print the list of installed skills.
9. Implement `Main` calling all functions; clean up temp directory in a `finally` block.

**Validation (manual — requires Windows or WSL with PowerShell):**
```powershell
# Set override dirs for testing
$env:SKILLS_DIR = "$env:TEMP\test-bob\skills"
$env:AGENTS_DIR = "$env:TEMP\test-bob\agents"
$env:VERSION = "v1.1.0"
.\install.ps1
Get-ChildItem $env:SKILLS_DIR  # Expected: all skill directories present
```

**Gate:** All 17 skill directories present in `$SkillsDir` after install; `finally` block cleans up temp directory.

---

## Workstream D — Documentation

### T2-07 — Create `docs/INSTALL.md`

**Objective:** Write the user-facing installation guide covering quick start through uninstall.

**Expected changes:** `docs/INSTALL.md` (new file)

**Dependencies:** T2-05, T2-06

**Implementation Steps:**
1. Create `docs/` directory if it does not exist.
2. Write `docs/INSTALL.md` with the following sections:
   - **Overview** — what this repository installs and where.
   - **Prerequisites** — Bob AI installed, `git` in PATH, internet access.
   - **Quick Start** — one-liner `curl | bash` command.
   - **Install a Specific Version** — `VERSION=vX.Y.Z bash install.sh`.
   - **Override Install Directories** — `SKILLS_DIR` and `AGENTS_DIR` env vars.
   - **Windows** — PowerShell one-liner.
   - **Manual Install** — clone + run script without piping.
   - **What Gets Installed** — table of all 17 skills with short descriptions.
   - **Upgrade** — re-run install command; idempotent.
   - **Uninstall** — `rm -rf ~/.bob/skills/<name>` for each skill; `rm ~/.bob/agents/<file>` for agents.
   - **Troubleshooting** — common errors (git not found, VERSION not resolved, permission denied).

**Validation:**
```bash
[ -s docs/INSTALL.md ] && echo "OK: docs/INSTALL.md" || echo "FAIL"
# Check all 17 skill names appear in the doc
for skill in git-workflows go-qa python-qa quick-commit release-notes \
             release-prepare release-publish release-run rotate-phase-sdd \
             rust-qa sdd-docs status-sdd task-commit task-implement \
             task-merge task-run task-verify; do
  grep -q "${skill}" docs/INSTALL.md && echo "OK: ${skill}" || echo "MISSING: ${skill}"
done
```

**Gate:** `docs/INSTALL.md` exists and is non-empty; all 17 skill names appear in the document.

---

## Workstream E — SDD Docs & Phase Close

### T2-08 — Update SDD Docs for Phase 2

**Objective:** Bring all root SDD documents up to date for Phase 2.

**Expected changes:** `specs/plan.md`, `specs/requirements.md`, `specs/tasks.md` (this file), `specs/validation.md`

**Dependencies:** All T2-01 through T2-07 deliverables defined

**Implementation Steps:**
1. Update `specs/plan.md`: flesh out Phase 2 objectives, deliverables, interfaces, failure modes, and exit criteria. ✅ Done.
2. Update `specs/requirements.md`: add Phase 2 goals, flows, constraints, and success criteria. ✅ Done.
3. Replace `specs/tasks.md` with this Phase 2 task list. ✅ Done (this file).
4. Replace `specs/validation.md` with Phase 2 validation gates (see T2-09).

**Validation:**
```bash
for f in specs/plan.md specs/requirements.md specs/tasks.md specs/validation.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** All four spec files exist and are non-empty; each contains Phase 2 content.

---

### T2-09 — Replace `specs/validation.md` with Phase 2 Gates

**Objective:** Document the objective pass/fail criteria for Phase 2 deliverables.

**Expected changes:** `specs/validation.md`

**Dependencies:** T2-08

**Implementation Steps:**
1. Write Phase 2 validation gates (see the companion `validation.md` for the full gate list).
2. Include gates for: ci-lint.sh passes, PR CI gate blocks bad metadata, install.sh functional,
   install.ps1 functional, ci-release.sh dry-run, workflows YAML validity, INSTALL.md complete.

**Validation:**
```bash
grep -c "^### " specs/validation.md  # Expected: ≥8 gates (V2-01 through V2-08)
```

**Gate:** `specs/validation.md` contains gates V2-01 through V2-08 with explicit pass/fail criteria for each.

---

### T2-10 — Snapshot Phase 2 and Create `specs/phases/phase-02/`

**Objective:** Freeze the Phase 2 artifacts as an auditable snapshot before Phase 3 begins.

**Expected changes:** `specs/phases/phase-02/` (new directory with plan.md, tasks.md, validation.md, notes.md)

**Dependencies:** All Phase 2 gates pass (V2-01 through V2-08)

**Implementation Steps:**
1. Create `specs/phases/phase-02/`.
2. Copy relevant Phase 2 plan content to `specs/phases/phase-02/plan.md`.
3. Copy this tasks file to `specs/phases/phase-02/tasks.md`.
4. Copy the completed validation file to `specs/phases/phase-02/validation.md`.
5. Write `specs/phases/phase-02/notes.md` capturing:
   - Deviations from plan.
   - Lessons learned.
   - Any follow-up risks or open questions for Phase 3.

**Validation:**
```bash
for f in specs/phases/phase-02/plan.md specs/phases/phase-02/tasks.md \
          specs/phases/phase-02/validation.md specs/phases/phase-02/notes.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** All four phase-02 snapshot files exist and are non-empty.

---

### T2-11 — Cut Release `v1.2.0`

**Objective:** Close Phase 2 with a published GitHub release at tag `v1.2.0`.

**Expected changes:** `VERSION`, all `*/SKILL.md` `metadata.version` fields, `CHANGELOG.md`, git tag `v1.2.0`

**Dependencies:** All Phase 2 exit criteria met (T2-01 through T2-10 complete, all validation gates pass)

**Implementation Steps:**
1. Run `release-prepare` skill to draft `release-notes/RELEASE_NOTES.md` for the Phase 2 changes.
2. Review and approve the release notes.
3. Update `VERSION` to `1.2.0`.
4. Run `./scripts/ci-release.sh 1.2.0` (or equivalent via `release-publish`):
   - Preflight passes.
   - `sync-skill-versions.sh` updates all `metadata.version` to `"1.2.0"`.
   - Commit `chore: sync skill versions to v1.2.0`.
   - Tag `v1.2.0` created and pushed.
   - GitHub release `v1.2.0` published.
5. Run `./scripts/cleanup.sh` if applicable to update `CHANGELOG.md`.

**Validation:**
```bash
cat VERSION
# Expected: 1.2.0

git tag | grep v1.2.0
# Expected: v1.2.0

grep -r '"version"' */SKILL.md 2>/dev/null || \
  grep -r 'version:' */SKILL.md | grep -v '"1.2.0"'
# Expected: no output (all skills at 1.2.0)
```

**Gate:** `VERSION` reads `1.2.0`; git tag `v1.2.0` exists; all `*/SKILL.md` files carry `metadata.version: "1.2.0"`; GitHub release published.
