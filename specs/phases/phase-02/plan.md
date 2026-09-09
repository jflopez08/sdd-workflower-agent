# SDD Workflow Skills — Multi-Phase Roadmap

## Roadmap Overview

| Phase | Title | Status | Version Range |
|-------|-------|--------|---------------|
| Phase 1 | Skill Metadata Audit & Version Automation | ✅ Complete | v1.0.0 → v1.1.0 |
| Phase 2 | CI/CD Integration, Install Scripts & Skill Distribution | ✅ Complete | v1.1.0 → v1.2.0 |

### Phase Dependencies

- Phase 2 depends on Phase 1: the version-sync script must be proven correct locally before
  being wired into GitHub Actions.

---

## Architecture Overview

### System Components

```
sdd-workflow/
├── SKILL.md files          # One per skill directory; frontmatter = metadata contract
├── VERSION                 # Single source of version truth ("1.0.0", no v prefix)
├── CHANGELOG.md            # Keep a Changelog format; updated per release
├── agents/                 # Agent persona YAML files for subagent-enhanced skills
│                           # (use persona-creator skill before authoring — see §7.6)
├── scripts/
│   ├── sync-skill-versions.sh   # [Phase 1] Updates metadata.version in all SKILL.md files
│   ├── ci-lint.sh               # [Phase 2] Metadata completeness + YAML validity lint gate
│   └── ci-release.sh            # [Phase 2] Full release pipeline (tag → sync → push → GH release)
├── install.sh              # [Phase 2] macOS/Linux skill + agent installer
├── install.ps1             # [Phase 2] Windows skill + agent installer
├── docs/
│   └── INSTALL.md          # [Phase 2] Installation guide
├── .github/
│   └── workflows/
│       ├── skill-lint.yml  # [Phase 2] PR gate: metadata lint on every PR
│       └── release.yml     # [Phase 2] Release gate: version sync + GH release on tag push
└── specs/                  # SDD specification documents (this folder)
```

### Component Responsibilities

| Component | Responsibility |
|-----------|----------------|
| `SKILL.md` frontmatter | Declares skill identity, metadata, and trigger patterns |
| `VERSION` file | Single version source of truth for the repository |
| `sync-skill-versions.sh` | Reads VERSION, patches `metadata.version` in every SKILL.md |
| `ci-lint.sh` | Validates metadata completeness + YAML validity; called from CI and locally |
| `ci-release.sh` | Full release pipeline: preflight → sync → tag → push → GitHub release |
| `install.sh` | Installs all skills into `~/.bob/skills/` and agents into `~/.bob/agents/` |
| `install.ps1` | Windows equivalent of `install.sh` |
| `release-prepare` skill | Analyzes git log, proposes version bump, writes RELEASE_NOTES.md |
| `release-publish` skill | Tags the repo, runs build/release scripts |
| `release-run` skill | Orchestrates prepare → review → publish end-to-end |
| `agents/` directory | Holds persona YAML files for skills that use subagents; governed by DEC-008 |

### Data Flow

```
git tag vX.Y.Z
     │
     ▼
release-publish / ci-release.sh runs sync-skill-versions.sh
     │
     ▼
VERSION file read  →  version string extracted
     │
     ▼
Each SKILL.md  →  metadata.version: "X.Y.Z"  (patch-in-place)
     │
     ▼
git commit "chore: sync skill versions to vX.Y.Z"
     │
     ▼
GitHub Actions release.yml uploads GitHub Release (tag-triggered)

━━━━ Install flow ━━━━

User: curl -fsSL .../install.sh | bash
     │
     ▼
Script fetches latest GitHub release tag (or uses $VERSION env var)
     │
     ▼
Clones repository at that tag (or downloads source tarball)
     │
     ▼
Copies skill dirs  →  ~/.bob/skills/<skill-name>/
Copies agents/     →  ~/.bob/agents/
     │
     ▼
Prints confirmation + list of installed skills
```

---

## Data Model

### Entities

#### SKILL.md Frontmatter (required fields)

```yaml
---
name: <kebab-case>               # Unique skill identifier
description: >-                  # One+ sentence; trigger phrases included
  ...
metadata:
  author: <string>               # e.g. "Product Excellence Office"
  version: "<semver>"            # e.g. "1.0.0" — synced by release script
  display_name: <string>         # Human-readable title
  short_description: <string>    # One sentence shown in skill list UI
  iconName: <string>             # Icon identifier (e.g. "notebook", "tools")
  example_prompts:               # 3-5 example invocations
    - "..."
---
```

Optional metadata fields (allowed, not required):
- `argument-hint`: Short hint shown in command palette (e.g. `"[version, e.g. v1.9.0]"`)
- `user-invocable`: Boolean (default true)
- `disable-model-invocation`: Boolean (default false)

#### VERSION File

Plain text, single line, no `v` prefix. Example: `1.0.0`

### Invariants

- `metadata.version` in every SKILL.md must always equal the content of the `VERSION` file
  after a release commit.
- The `---` YAML frontmatter delimiters must always appear on their own lines (no trailing
  content on the same line as `---`).
- `name` must be kebab-case and match the containing directory name.

### Data Lifecycle

1. **Initial authoring**: `metadata.version` is set to `"1.0"` (placeholder) by the author.
2. **First release commit**: `sync-skill-versions.sh` overwrites placeholder with
   authoritative version from VERSION file.
3. **Subsequent releases**: Script applies in-place patch; only the version value changes.

---

## Interfaces & API Contracts

### `scripts/sync-skill-versions.sh` Interface

```bash
# Usage
./scripts/sync-skill-versions.sh [--dry-run]

# Exit codes
0   All SKILL.md files updated (or already up-to-date)
1   VERSION file not found
2   At least one SKILL.md produced invalid YAML after patching

# Dry-run output format
[DRY RUN] Would update: git-workflows/SKILL.md  1.0 -> 1.1.0
```

### SKILL.md Metadata Audit Output

The Phase 1 metadata audit (agent-assisted) produces findings in this format for each file:

```
FILE: <skill-dir>/SKILL.md
  MISSING: metadata.iconName
  MISSING: metadata.example_prompts
  MALFORMED: description (too short, no trigger phrases)
  OK: name, author, version, display_name, short_description
```

### Error Responses

| Condition | Script Behavior |
|-----------|-----------------|
| VERSION file missing | Print error, exit 1 |
| SKILL.md has no frontmatter | Print warning, skip file, continue |
| Post-patch YAML invalid | Print error with file path, exit 2 |
| version: line not found | Print warning, append version line after last metadata field |

---

## Failure Modes & Resilience

### Script Idempotency

The `sync-skill-versions.sh` script must be safe to run multiple times. If the version in
SKILL.md already matches VERSION, the file is not written (no git diff). This is verified
by comparing the `version:` value before and after substitution.

### Partial Failure Handling

If patching fails for one SKILL.md (e.g. invalid YAML produced), the script prints an error
and exits with code 2. It does not roll back already-written files — the caller (release
pipeline) is responsible for running `git checkout -- .` if the release should be aborted.

### Dry-Run Safety

The `--dry-run` flag makes the script completely read-only. It prints what would change but
writes nothing. This allows safe preview before a release commit.

---

## Security & Privacy

### Sensitive Data Handling

- No credentials, tokens, or API keys appear in any SKILL.md file or in the version-sync script.
- The VERSION file contains only a semver string.

### Logging Rules

- The script prints one line per modified file to stdout.
- Errors print to stderr.
- No file contents are printed to stdout (only file paths and version values).

---

## Observability

### Script Logging

```
Syncing skill versions to 1.1.0...
  Updated: git-workflows/SKILL.md
  Skipped (already 1.1.0): sdd-docs/SKILL.md
Done. 11 updated, 1 skipped.
```

### Validation

After every release commit, the CI/CD pipeline (Phase 2) or the release engineer manually
verifies that all SKILL.md files have the correct `metadata.version` using:

```bash
grep -r 'version:' */SKILL.md | grep -v '1.1.0'
# Should produce no output
```

> **pyyaml / virtual environment requirement:** `pyyaml` is not installed by default on
> macOS or many Linux distributions. All YAML validation commands that import `yaml` must
> use a virtual environment:
> ```bash
> VENV_DIR=$(mktemp -d)
> python3 -m venv "$VENV_DIR"
> "$VENV_DIR/bin/pip" install --quiet pyyaml
> # Use "$VENV_DIR/bin/python3" for any "import yaml" commands.
> rm -rf "$VENV_DIR"
> ```
> The `sync-skill-versions.sh` script itself does not import `yaml` — it uses pure regex
> patching — so it does **not** require this virtual environment.

---

## Risks & Tradeoffs

### Technical Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-01 | `sed` behavior differs between macOS and GNU | M | M | Use `sed -i ''` (macOS) with fallback `sed -i` (Linux); or use `python3` for in-place edit |
| R-02 | SKILL.md body accidentally truncated by script | H | L | Script only modifies the `version:` line inside `---` delimiters; validate post-patch with `python3 yaml.safe_load` |
| R-03 | New skills added after Phase 1 audit miss metadata fields | M | M | Add lint check in Phase 2 CI gate |
| R-04 | `version:` appears in SKILL.md body (not just frontmatter) | L | L | Script only operates within first `---...---` block |

### Operational Risks

| ID | Risk | Mitigation |
|----|------|------------|
| R-05 | Release engineer forgets to run sync script | Integrate sync call into `release-publish` skill (Phase 1 exit criteria) |
| R-06 | VERSION file diverges from latest git tag | `release-publish` writes VERSION before tagging; enforced by script |

---

## Phase 2 — CI/CD Integration, Install Scripts & Skill Distribution

**Target Release:** v1.2.0
**Status:** ✅ Complete 
**Depends On:** Phase 1 complete (v1.1.0 released)

### Objectives

1. Wire the metadata lint check and version-sync script into a GitHub Actions CI workflow.
2. Create `install.sh` and `install.ps1` so any Bob user can install all skills and agents
   from this repository into the standard Bob directories (`~/.bob/skills/` and
   `~/.bob/agents/`) with a single command.
3. Write CI scripts (`scripts/ci-lint.sh`, `scripts/ci-release.sh`) that mirror the quality
   and style of reference scripts in `external-references/scripts/`.
4. Enforce metadata completeness as a required CI gate on every PR.
5. Produce a `docs/INSTALL.md` that describes the install experience end-to-end.

### Deliverables

#### Workstream A — CI Scripts

- `scripts/ci-lint.sh` — standalone metadata lint script; callable from CI and locally.
  - Validates all required SKILL.md frontmatter fields are present.
  - Validates YAML frontmatter parses without error.
  - Exits 0 for pass, non-zero for failures.
  - Supports `--fix` flag to re-run sync script when only `metadata.version` is wrong.
- `scripts/ci-release.sh` — full release pipeline orchestrator.
  - Preflight: clean working tree, VERSION file matches requested version, tag does not exist.
  - Step 1: runs `sync-skill-versions.sh` to update all `metadata.version` fields.
  - Step 2: commits the version-sync changes.
  - Step 3: creates and pushes the annotated git tag.
  - Step 4: creates the GitHub release with the RELEASE_NOTES.md body.
  - Supports `DRY_RUN=true` to skip the tag/push/release steps.

#### Workstream B — GitHub Actions Workflows

- `.github/workflows/skill-lint.yml` — triggers on every PR; runs `scripts/ci-lint.sh`.
  - Fails the PR check if any SKILL.md has missing required fields or invalid YAML.
- `.github/workflows/release.yml` — triggers on `push` events matching `v*` tags.
  - Runs `sync-skill-versions.sh` (belt-and-suspenders in case it was not run locally).
  - Creates the GitHub release from the tag annotation and `RELEASE_NOTES.md`.

#### Workstream C — Install Scripts

- `install.sh` — macOS and Linux installer.
  - Accepts optional `VERSION` env var; defaults to latest GitHub release tag.
  - Copies all skill directories (listed in constitution §7.5 plus `task-verify`) into
    `~/.bob/skills/<skill-name>/`.
  - Copies all files from `agents/` into `~/.bob/agents/`.
  - Idempotent: safe to re-run; overwrites existing versions.
  - Accepts `SKILLS_DIR` and `AGENTS_DIR` env var overrides.
  - Prints a confirmation table of installed skills and their versions.
- `install.ps1` — Windows equivalent.
  - Same behavior as `install.sh` adapted for PowerShell 5.1+.
  - Default install paths: `$HOME\.bob\skills\` and `$HOME\.bob\agents\`.

#### Workstream D — Documentation

- `docs/INSTALL.md` — installation guide.
  - Quick start (one-liner curl command).
  - Manual install instructions (clone + script).
  - What gets installed (skill list with descriptions).
  - Override options (`VERSION`, `SKILLS_DIR`, `AGENTS_DIR`).
  - Upgrade instructions.
  - Uninstall instructions.

#### Workstream E — SDD Docs

- Update root SDD documents for Phase 2 (this file, `tasks.md`, `validation.md`).
- Snapshot Phase 2 artifacts to `specs/phases/phase-02/` at phase close.

### Non-Goals for Phase 2

- Skill eval infrastructure / eval runner — deferred to Phase 3.
- Distributing skills via a registry or package manager.
- Per-skill independent versioning.
- Windows binary `.exe` artifacts (install script clones the source tree, not compiled artifacts).

### Dependencies

- Phase 1 complete: sync script and release integration must be proven locally first. ✅
- GitHub Actions runner access for the repository.
- The repository must have at least one published release tag (`v1.1.0`) before the release
  workflow can be tested end-to-end.

### Interfaces

#### `scripts/ci-lint.sh` Interface

```bash
# Usage
./scripts/ci-lint.sh [--fix]

# Exit codes
0   All SKILL.md files pass metadata completeness and YAML validity checks
1   One or more SKILL.md files have missing required fields or invalid YAML
2   VERSION file not found (should not happen in CI but covered for local use)

# Output (stdout) — one line per file
OK:   git-workflows/SKILL.md
FAIL: some-skill/SKILL.md — missing: metadata.iconName, metadata.example_prompts
```

#### `scripts/ci-release.sh` Interface

```bash
# Usage
./scripts/ci-release.sh <version>

# Exit codes
0   Release created successfully
1   Preflight failed (dirty tree, existing tag, VERSION mismatch)
2   sync-skill-versions.sh failed
3   git operations failed
4   GitHub release creation failed

# Environment overrides
DRY_RUN=true   Skip tag/push/release steps (build + sync only)
GH_HOST        GitHub host (default: github.com)
GITHUB_TOKEN   Personal access token for gh CLI authentication
```

#### `install.sh` Interface

```bash
# Usage
curl -fsSL https://raw.githubusercontent.com/<org>/<repo>/main/install.sh | bash
# or
VERSION=v1.2.0 bash install.sh

# Environment variables
VERSION      Override the release to install (default: latest)
SKILLS_DIR   Override the skills install directory (default: ~/.bob/skills)
AGENTS_DIR   Override the agents install directory (default: ~/.bob/agents)
GH_HOST      GitHub host (default: github.com)
REPO         Repository path (default: <org>/sdd-workflow)

# Exit codes
0   All skills and agents installed successfully
1   Could not determine version / network error
2   git clone / download failed
3   One or more copy operations failed
```

### Failure Modes

#### Install Script Failures

| Condition | Behavior |
|-----------|----------|
| `~/.bob/skills/` does not exist | Script creates it with `mkdir -p` |
| `~/.bob/agents/` does not exist | Script creates it with `mkdir -p` |
| Skill already installed | Overwritten (idempotent) |
| Network unavailable | Prints error with curl/git exit code; exits 1 |
| `git` not found | Prints dependency error; exits 1 |

### Install Script: What Gets Installed

The install scripts copy the following directories from the repository into `~/.bob/skills/`:

```
git-workflows    go-qa           python-qa        quick-commit
release-notes    release-prepare release-publish  release-run
rotate-phase-sdd rust-qa         sdd-docs         status-sdd
task-commit      task-implement  task-merge       task-run
task-verify
```

All files inside `agents/` are copied into `~/.bob/agents/`.

These two directories are unchanged:
- `specs/` — SDD documents, not installed.
- `scripts/` — Automation scripts, not installed.
- `external-references/` — Reference material, not installed.
- `.github/` — CI workflows, not installed.
- `docs/` — Repository documentation, not installed.

### Install Script: Source Strategy

The install scripts fetch the source tree for the requested tag from GitHub. Two strategies
are supported, tried in order:

1. **`git clone --depth 1 --branch <tag>`** — preferred; reliable and produces a clean tree.
2. **`curl` tarball download** — fallback when `git` is unavailable or produces an error.

The scripts never download pre-compiled binaries — there are none. The install source is
always the SKILL.md + supporting file tree.

### CI Lint Script: Dependency Strategy

`scripts/ci-lint.sh` must validate YAML frontmatter without requiring `pyyaml` to be
globally installed. It follows the venv pattern established in DEC-005:

```bash
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR" && "$VENV_DIR/bin/pip" install --quiet pyyaml
# … validate …
rm -rf "$VENV_DIR"
```

This is safe to run in a stock GitHub Actions `ubuntu-latest` runner.

### GitHub Actions: Runner & Permissions

Both workflow files use `ubuntu-latest` and require the following permissions:
- `contents: read` for the lint workflow.
- `contents: write` for the release workflow (to create the GitHub Release).

No secrets beyond `GITHUB_TOKEN` (auto-provided by Actions) are required.

#### CI Lint Failures

| Condition | Behavior |
|-----------|----------|
| Missing required field | Prints `FAIL: <file> — missing: <fields>`; continues checking all files; exits 1 |
| Invalid YAML frontmatter | Prints `FAIL: <file> — YAML parse error`; exits 1 |
| No SKILL.md files found | Prints warning; exits 0 (no skills = no failures) |

### Exit Criteria

- [x] `scripts/ci-lint.sh` exits 0 on the current repository (all skills pass).
- [x] PR to `main` with a SKILL.md missing a required metadata field fails the `skill-lint` CI check.
- [x] `install.sh` installs all skills to `~/.bob/skills/` and any agents to `~/.bob/agents/` correctly.
- [x] `install.ps1` installs all skills to `$HOME\.bob\skills\` and agents to `$HOME\.bob\agents\` on Windows.
- [x] `scripts/ci-release.sh` dry-run completes without error.
- [x] Release workflow (`release.yml`) is present and syntactically valid.
- [x] `docs/INSTALL.md` is committed and covers quick-start through uninstall.
- [x] Git tag `v1.2.0` created and published; all SKILL.md files carry `metadata.version: "1.2.0"`.

---