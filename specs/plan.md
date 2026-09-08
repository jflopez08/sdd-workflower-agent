# SDD Workflow Skills — Multi-Phase Roadmap

## Roadmap Overview

| Phase | Title | Status | Version Range |
|-------|-------|--------|---------------|
| Phase 1 | Skill Metadata Audit & Version Automation | ✅ Complete | v1.0.0 → v1.1.0 |
| Phase 2 | CI/CD Integration, Install Scripts & Skill Distribution | ✅ Complete | v1.1.0 → v1.2.0 |
| Phase 3 | Script Modernization & Skill Enhancement | ✅ Complete | v1.2.0 → v1.3.0 |
| Phase 4 | Eval Infrastructure & Skill Quality Validation | ✅ Complete | v1.3.0 → v1.4.0 |
| Phase 5 | New Skills, Subagent Personas & Workflow Completion | ✅ Complete | v1.4.0 → v1.5.0 |
| Phase 6 | Release Skill Enhancement & Script Templates | ✅ Complete | v1.5.0 → v1.6.0 |
| Phase 7 | CHANGELOG Format Enforcement & Release Skill Eval Infrastructure | ✅ Complete | v1.6.0 → v1.7.0 |
| Phase 8 | Subagent Personas for Release Skills & Deferred Skill Candidates | ✅ Complete | v1.7.0 → v1.8.0 |
| Phase 9 | `quick-commit` Skill Enhancement | ✅ Complete | v1.8.0 → v1.9.0 |
| Phase 10 | `go-qa` Skill Enhancement | ✅ Complete | v1.9.0 → v1.10.0 |
| Phase 11 | `rust-qa` Skill Enhancement | ✅ Complete | v1.10.0 → v1.11.0 |
| Phase 12 | `python-qa` Skill Enhancement | ✅ Complete | v1.11.0 → v1.12.0 |
| Phase 13 | `git-workflows` Skill Enhancement | 🔒 Frozen | v1.12.0 → v1.13.0 |
| Phase 14 | `task-run` Skill Enhancement | 🔒 Frozen | v1.13.0 → v1.14.0 |
| Phase 15 | `task-merge` Skill Enhancement | 🔒 Frozen | v1.14.0 → v1.15.0 |
| Phase 16 | `task-commit` Skill Enhancement | 🔒 Frozen | v1.15.0 → v1.16.0 |
| Phase 17 | `task-implement` Skill Enhancement | 🔲 Planned | v1.16.0 → v1.17.0 |
| Phase 18 | `task-verify` Skill Enhancement | 🔲 Planned | v1.17.0 → v1.18.0 |

### Phase Dependencies

- Phase 2 depends on Phase 1: the version-sync script must be proven correct locally before
  being wired into GitHub Actions.
- Phase 3 depends on Phase 2: the CI/CD scripts and install scripts must be complete before
  the script modernization workstream refactors them.
- Phase 4 depends on Phase 3: skill SKILL.md enhancements must be complete before eval sets
  can be written against the stabilized content.
- Phase 5 depends on Phase 4: new skills must pass the eval infrastructure before shipping.
- Phase 7 depends on Phase 6: release skill `references/` subdirectories must be complete
  before eval sets can be written and CI validation added.
- Phase 8 depends on Phase 7: Phase 7 eval results are the primary evidence for go/no-go
  decisions on agent personas and deferred skill candidates.
- Phase 9 depends on Phase 8: Phase 8 must be complete (v1.8.0 released) before Phase 9 work
  begins.
- Phase 10 depends on Phase 9: Phase 9 must be complete (v1.9.0 released) before Phase 10 work
  begins.
- Phase 11 depends on Phase 10: Phase 10 must be complete (v1.10.0 released) before Phase 11
  work begins.
- Phase 12 depends on Phase 11: Phase 11 must be complete (v1.11.0 released) before Phase 12
  work begins.
- Phase 13 depends on Phase 12: Phase 12 must be complete (v1.12.0 released) before Phase 13
  work begins.
- Phase 14 depends on Phase 13: Phase 13 must be complete (v1.13.0 released) before Phase 14
  work begins.
- Phase 15 depends on Phase 14: Phase 14 must be complete (v1.14.0 released) before Phase 15
  work begins.
- Phase 16 depends on Phase 15: Phase 15 must be complete (v1.15.0 released) before Phase 16
  work begins.
- Phase 17 depends on Phase 16: Phase 16 must be complete (v1.16.0 released) before Phase 17
  work begins.
- Phase 18 depends on Phase 17: Phase 17 must be complete (v1.17.0 released) before Phase 18
  work begins.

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

## Phase 1 — Skill Metadata Audit & Version Automation

**Target Release:** v1.1.0
**Status:** ✅ Complete — 2026-08-24 — Snapshot: `specs/phases/phase-01/`
**Depends On:** —

### Objectives

1. Audit all SKILL.md files in the repository against the required metadata schema.
2. Patch any missing or malformed metadata fields to bring every skill into compliance.
3. Write and validate `scripts/sync-skill-versions.sh` — the version-sync script.
4. Integrate the sync script call into the `release-publish` skill workflow.
5. Set the initial `metadata.version` for all skills to the current repository VERSION.

### Deliverables

#### Workstream A — Metadata Audit & Patch

- Read each SKILL.md and compare against required schema from `persona-creator`.
- Produce a findings table (see `tasks.md` T1-01).
- Apply targeted `apply_diff` patches for each missing field (T1-02 through T1-12, one per skill).
- Commit: `feat(skills): complete metadata audit and fill missing frontmatter fields`.

#### Workstream B — Version Sync Script

- Write `scripts/sync-skill-versions.sh` with `--dry-run` support (T1-13).
- Run the script in dry-run mode; verify output lists all skills (T1-14).
- Run the script live; verify all `metadata.version` fields updated (T1-15).
- Add YAML validity check post-patch (T1-16).
- Commit: `feat(scripts): add sync-skill-versions.sh for tag-triggered version sync`.

#### Workstream C — Release Integration

- Update `release-publish/SKILL.md` to call `sync-skill-versions.sh` after VERSION is written
  and before the git tag is pushed (T1-17).
- Update `release-run/SKILL.md` to reflect the sync step in its pipeline description (T1-18).
- Commit: `feat(release): integrate skill version sync into release-publish workflow`.

#### Workstream D — SDD Docs

- Write the full SDD spec suite in `specs/` (this document and its siblings) (T1-19).
- Commit: `docs(specs): initialize Phase 1 SDD documentation`.

### Non-Goals for Phase 1

- CI/CD wiring (GitHub Actions workflow) — deferred to Phase 2.
- Per-skill independent versioning — all skills share the repository version.
- Automated content generation for SKILL.md bodies — only frontmatter metadata is patched.
- Skill eval infrastructure — deferred to Phase 2.

### Dependencies

- `persona-creator/SKILL.md` at `~/.bob/skills/persona-creator/SKILL.md` — source of truth
  for required metadata schema.
- `VERSION` file at repository root — source of truth for the current version.
- `release-publish/SKILL.md` — must be updated to call the sync script.

### Exit Criteria

- [x] All SKILL.md files pass metadata completeness audit (zero missing required fields).
- [x] `scripts/sync-skill-versions.sh --dry-run` lists all skill files without error.
- [x] `scripts/sync-skill-versions.sh` (live) updates all `metadata.version` fields to the
      current VERSION value.
- [x] All modified SKILL.md files parse as valid YAML frontmatter.
- [x] `release-publish/SKILL.md` references the sync script in its pipeline steps.
- [x] `specs/` documents are committed and complete.
- [x] Git tag `v1.1.0` created and pushed; all SKILL.md files carry `metadata.version: "1.1.0"`;
      GitHub release `v1.1.0` published.

**Status:** ✅ Complete — 2026-08-24

---

## Phase 2 — CI/CD Integration, Install Scripts & Skill Distribution

**Target Release:** v1.2.0
**Status:** ✅ Complete — 2026-08-25 — Snapshot: `specs/phases/phase-02/`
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

**Status:** ✅ Complete — 2026-08-25

---

---

## Phase 2 — Implementation Notes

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

---

## Phase 1 Implementation Notes (retained for reference)

### Script Cross-Platform Portability

The `sync-skill-versions.sh` script must run on both macOS (`sed -i ''`) and GNU Linux
(`sed -i`). The recommended approach is to use `python3` for the in-place substitution, which
is portable and avoids `sed` flag differences:

```python
import re, sys

def patch_version(filepath, new_version):
    with open(filepath) as f:
        content = f.read()
    # Only patch inside first ---...--- block
    parts = content.split('---', 2)
    if len(parts) < 3:
        return False
    frontmatter = re.sub(
        r'(version:\s*)["\']?[\d.]+["\']?',
        f'\\1"{new_version}"',
        parts[1]
    )
    patched = '---' + frontmatter + '---' + parts[2]
    with open(filepath, 'w') as f:
        f.write(patched)
    return True
```

### SKILL.md Frontmatter Parsing

The frontmatter is the content between the first `---` and the second `---` (lines 1 and N).
The body follows after the second `---`. Scripts must split on `---` as a standalone line
(regex: `^---$` in multiline mode) rather than any occurrence of `---`.

### Version Format Decision

See `specs/decisions.md` DEC-001 for the decision on version format (`"1.0"` vs `"1.0.0"`).
The outcome of Phase 1 determines the canonical format going forward.

---

## Version History

- **Phase 1 baseline** (initial): Roadmap drafted covering metadata audit, version sync script,
  release integration, and SDD docs creation.
- **Phase 2 baseline**: Added Phase 2 section — CI/CD, install scripts, release pipeline.
  Updated Roadmap Overview table; added Phase 2 Interfaces, Failure Modes, and Implementation Notes.
- **Phase 3 baseline**: Marked Phase 2 Complete. Added Phases 3, 4, and 5 sections. Updated
  Phase Dependencies. Added DEC-012 (script decomposition), DEC-013 (500-line limit),
  DEC-014 (eval-first ordering).
- **Phase 4 baseline**: Marked Phase 3 Complete. Checked off Phase 4 Exit Criteria 1–8
  (eval sets, grading script, validate-skill.sh, CI workflow, eval-loop reference docs,
  per-skill validate_skill.py, shared eval-viewer). Remaining open: new-skill-candidates.md
  (T4-23) and v1.4.0 release tag (T4-22).
- **Phase 5 close**: Marked Phase 5 Complete (v1.5.0 released 2025-07-07). Updated Roadmap
  Overview table; promoted Phase 5 status from Active → Complete. Added Phase 6 row (Active,
  TBD). Snapshot archived in `specs/phases/phase-05/`. Root `tasks.md` and `validation.md`
  rotated for Phase 6.
- **Phase 12 close**: Marked Phase 12 Complete (v1.12.0 released 2026-09-03) and started
  Phase 13. Snapshot archived in `specs/phases/phase-12/`; root `tasks.md` and
  `validation.md` are prepared as Phase 13 stubs.

---

## Phase 3 — Script Modernization & Skill Enhancement

**Target Release:** v1.3.0
**Status:** ✅ Complete — 2026-08-26 — Snapshot: `specs/phases/phase-03/`
**Depends On:** Phase 2 complete (v1.2.0 released)

### Objectives

1. **Replace `scripts/ci-release.sh`** with a modular script suite matching the
   `external-references/scripts/` patterns: separate concerns for lint-validation,
   cleanup, and orchestration.
2. **Enhance the three core SDD skills** (`sdd-docs`, `status-sdd`, `rotate-phase-sdd`)
   using the `skill-creator` skill to add reference files, templates, subagent guidance,
   and cross-skill links — while keeping each SKILL.md ≤ 500 lines.
3. **Create supporting file structures** for each skill (modelled on `persona-creator/`):
   `references/`, `templates/`, validation scripts, and optional eval stubs.
4. **Document new doc conventions** driven by insights from `external-references/docs/`.
5. **Update SDD spec documents** for Phase 3 and close Phase 2.

### Deliverables

#### Workstream A — Script Modernization

| Script | Description |
|--------|-------------|
| `scripts/cleanup.sh` | Post-release: prepend RELEASE_NOTES.md into CHANGELOG.md. Modelled on `external-references/scripts/cleanup.sh` but adapted to skill repo (no dist/ or release/ dirs). |
| `scripts/ci-validate.sh` | Validate-only pass: YAML lint + metadata completeness check; no side effects. Split from ci-release.sh for composability. |
| `scripts/ci-release.sh` | **Refactored** orchestrator calling `ci-validate.sh` → `sync-skill-versions.sh` → commit → tag → push → gh release. Replaces the Phase 2 monolith with a cleaner delegation model. |

#### Workstream B — Skill SKILL.md Rewrite

- Rewrite `sdd-docs/SKILL.md` (≤ 500 lines) — add cross-skill references, subagent usage guidance, and links to new `sdd-docs/references/` files.
- Rewrite `rotate-phase-sdd/SKILL.md` (≤ 500 lines) — add subagent guidance, cross-skill references, and links to `rotate-phase-sdd/references/`.
- Rewrite `status-sdd/SKILL.md` (≤ 500 lines) — add cross-skill references, subagent usage guidance.

#### Workstream C — Reference & Template Files

- `sdd-docs/references/doc-conventions.md` — folder and file naming conventions from external references
- `sdd-docs/references/cross-skill-map.md` — which skills complement sdd-docs in a full SDD workflow
- `sdd-docs/references/subagent-guide.md` — when and how to use subagents in SDD workflows
- `sdd-docs/templates/` — `requirements.md.template`, `plan.md.template`, `tasks.md.template`, `validation.md.template`, `constitution.md.template`
- `rotate-phase-sdd/references/phase-rotation-patterns.md` — common rotation scenarios with examples
- `rotate-phase-sdd/references/subagent-guide.md` — delegating snapshot creation to subagents
- `status-sdd/references/commit-patterns.md` — commit message conventions and examples
- `status-sdd/references/subagent-guide.md` — delegating status analysis to subagents

#### Workstream D — Agent Personas (optional stubs)

- `agents/sdd-snapshot-agent.yaml` — subagent for parallel snapshot file creation
- `agents/sdd-status-analyzer.yaml` — subagent for analyzing task progress across large task lists

#### Workstream E — SDD Docs Phase 3

- Update `specs/plan.md` with Phase 3–5 (this document)
- Replace `specs/tasks.md` with Phase 3 task list
- Replace `specs/validation.md` with Phase 3 validation gates
- Snapshot Phase 2 into `specs/phases/phase-02/`
- Update `specs/spec-index.md` with Phase 3 entries
- Append new decisions (DEC-012+) to `specs/decisions.md`

### Non-Goals for Phase 3

- No binary compilation — this is still a skill-only repository.
- No new skills authored in Phase 3 (deferred to Phase 5).
- No eval runner infrastructure (deferred to Phase 4).
- The `docs/` reference documents (`ARCHITECTURE.md`, `OPERATIONS.md`, `TOOLS.md`, etc.) are informational references only; no analogues are created in Phase 3.

### Dependencies

- Phase 2 complete (v1.2.0 released, CI workflows active, install scripts working).
- `skill-creator` skill available to guide SKILL.md rewrites.
- `persona-creator` skill available to guide agent persona authoring.

### Interfaces

#### `scripts/cleanup.sh` Interface

```
Usage:
  ./scripts/cleanup.sh [--dry-run]

Purpose:
  Prepend release-notes/RELEASE_NOTES.md into CHANGELOG.md (before first ## entry).
  Unlike the jira-mcp reference, does NOT remove dist/ or release/ (no such dirs here).

Exit codes:
  0  — success or dry-run preview complete
  1  — CHANGELOG.md or RELEASE_NOTES.md not found
```

#### `scripts/ci-validate.sh` Interface

```
Usage:
  ./scripts/ci-validate.sh [--fix]

Purpose:
  Run YAML validity and metadata completeness lint only.
  With --fix: run sync-skill-versions.sh after a version-only mismatch.

Exit codes:
  0  — all SKILL.md files pass
  1  — one or more SKILL.md files fail metadata check
  2  — VERSION file not found
```

### Exit Criteria

- [x] `scripts/cleanup.sh` exists, is executable, dry-run mode works, and correctly prepends RELEASE_NOTES.md into CHANGELOG.md.
- [x] `scripts/ci-validate.sh` exists, passes on clean repo, fails on corrupted SKILL.md.
- [x] `scripts/ci-release.sh` delegates to `ci-validate.sh` (calls it rather than reimplementing lint logic).
- [x] All three SKILL.md files (`sdd-docs`, `rotate-phase-sdd`, `status-sdd`) are ≤ 500 lines.
- [x] All three SKILL.md files contain cross-skill references and subagent guidance.
- [x] Each skill directory has a `references/` subfolder with at least two reference documents.
- [x] `sdd-docs/templates/` contains template stubs for all five core SDD documents.
- [x] `agents/sdd-snapshot-agent.yaml` and `agents/sdd-status-analyzer.yaml` exist and are valid agent YAML.
- [x] `specs/phases/phase-02/` snapshot created (plan.md, tasks.md, validation.md, notes.md).
- [x] `specs/spec-index.md` updated with Phase 3 entries.
- [x] Git tag `v1.3.0` created and pushed; GitHub release published.

**Status:** ✅ Complete — 2026-08-26

---

## Phase 4 — Eval Infrastructure & Skill Quality Validation

**Target Release:** v1.4.0
**Status:** ✅ Complete — 2026-08-27 — Snapshot: `specs/phases/phase-04/`
**Depends On:** Phase 3 complete (v1.3.0 released)

### Objectives

1. Build eval sets for the three core SDD skills (`sdd-docs`, `status-sdd`, `rotate-phase-sdd`) modelled on the `persona-creator` eval structure.
2. Create grading scripts (adapted from `external-references/persona-creator/scripts/grade_run.py`).
3. Wire skill evals into CI as an optional gate.
4. Introduce `scripts/validate-skill.sh` — a portable YAML + schema + eval-structure validator for any skill directory.

### Deliverables

#### Workstream A — Eval Sets

- `sdd-docs/evals/evals.json` — 6 execution-quality eval prompts for sdd-docs skill
- `sdd-docs/evals/train.json` — 24-query trigger/no-trigger eval set
- `rotate-phase-sdd/evals/evals.json` — 6 eval prompts for rotate-phase-sdd
- `rotate-phase-sdd/evals/train.json` — 24-query trigger eval set
- `status-sdd/evals/evals.json` — 6 eval prompts for status-sdd
- `status-sdd/evals/train.json` — 24-query trigger eval set

#### Workstream B — Grading Infrastructure

- `scripts/grade-skill-evals.py` — deterministic grader for skill eval runs; adapted from `persona-creator/scripts/grade_run.py`
- `scripts/validate-skill.sh` — validates a skill directory for correct structure (SKILL.md frontmatter, required fields, ≤500 lines, references/ present)

#### Workstream C — CI Integration

- `.github/workflows/skill-eval.yml` — optional CI workflow that runs `validate-skill.sh` for changed skill directories
- Add `validate-skill.sh` call to `scripts/ci-validate.sh`

#### Workstream D — SDD Docs Phase 4

- Snapshot Phase 3 → `specs/phases/phase-03/`
- Update `specs/tasks.md` and `specs/validation.md` for Phase 4
- Update `specs/spec-index.md`
- Append DEC-013+ to `specs/decisions.md`

#### Workstream E — Eval-Loop Reference Docs & Per-Skill Eval Infrastructure

Modelled on `external-references/persona-creator/` — each skill needs reference docs that
explain *how to run and iterate on its evals*, not just the eval content itself. Without
these, the `evals/` directories created in Workstream A are unusable in practice.

**Eval-loop reference docs** (one set per skill, same role as `persona-creator/references/testing-workflow.md`,
`references/schemas.md`, and `references/platform-bob-*.md`):

- `sdd-docs/references/testing-workflow.md` — how to run `evals/evals.json`, grade with shared `scripts/grade-skill-evals.py`, interpret `grading.json`, and iterate on the SKILL.md
- `sdd-docs/references/eval-schemas.md` — exact field names/shapes for `evals.json`, `grading.json`, and `train.json` as they apply to the sdd-docs skill
- `rotate-phase-sdd/references/testing-workflow.md` — same pattern for rotate-phase-sdd
- `rotate-phase-sdd/references/eval-schemas.md` — eval schema reference for rotate-phase-sdd
- `status-sdd/references/testing-workflow.md` — same pattern for status-sdd
- `status-sdd/references/eval-schemas.md` — eval schema reference for status-sdd

**Per-skill eval runner scripts:**

- `sdd-docs/scripts/validate_skill.py` — thin wrapper around `scripts/validate-skill.sh` that validates `sdd-docs/` structure; produces a machine-readable result
- `rotate-phase-sdd/scripts/validate_skill.py` — same for rotate-phase-sdd
- `status-sdd/scripts/validate_skill.py` — same for status-sdd
- `scripts/eval-viewer/generate_review.py` — shared eval-viewer generator (adapted from `persona-creator/eval-viewer/`); scans a skill workspace eval run and produces a self-contained HTML review page
- `scripts/eval-viewer/viewer.html` — shared viewer template

> **Note:** The shared eval-viewer lives at `scripts/eval-viewer/` rather than being duplicated
> per skill. Each skill's `references/testing-workflow.md` references the shared viewer path.

#### Workstream F — New Skill Candidates Survey

Leveraging eval results and gap analysis from Workstreams A–E, produce a structured
recommendation document for new skills that would enhance the SDD workflow.

- `specs/new-skill-candidates.md` — authored at end of Phase 4; captures:
  - Gaps identified from eval runs and skill quality review
  - Candidate skill names, descriptions, and trigger phrases
  - Prioritised shortlist (≥ 2 candidates beyond the two already planned for Phase 5)
  - Go/no-go rationale for each candidate

> **Note:** This document gates Phase 5 Workstream A. The two skills already planned
> (`sdd-validate`, `sdd-plan-next-phase`) are pre-approved; this survey may surface
> additional candidates for Phase 5 or a later phase.

### Non-Goals for Phase 4

- No per-skill eval-viewer copies (one shared viewer at `scripts/eval-viewer/` is sufficient).
- No automated grade result publishing.
- No coverage requirements on eval pass rates (manual review only).

### Dependencies

- Phase 3 complete (v1.3.0 released, SKILL.md rewrites done).
- `skill-creator` skill for eval authoring guidance.
- Python 3.x available for grading scripts.
- `external-references/persona-creator/references/` as the reference model for testing-workflow and eval-schemas docs.

### Exit Criteria

- [x] All three skill `evals/` directories exist with `evals.json` and `train.json`.
- [x] `scripts/grade-skill-evals.py` produces a `grading.json` for a given eval run.
- [x] `scripts/validate-skill.sh` passes on all 17 managed skill directories.
- [x] `scripts/validate-skill.sh` fails on a deliberately malformed test fixture.
- [x] `.github/workflows/skill-eval.yml` exists and YAML is valid.
- [x] Each of the three SDD skills has `references/testing-workflow.md` and `references/eval-schemas.md`.
- [x] Each of the three SDD skills has a `scripts/validate_skill.py`.
- [x] `scripts/eval-viewer/generate_review.py` and `scripts/eval-viewer/viewer.html` exist and are non-empty.
- [x] `specs/new-skill-candidates.md` exists with ≥ 2 new candidates beyond the Phase 5 pre-approved pair, each with a name, description, trigger phrases, and go/no-go rationale.
- [x] Git tag `v1.4.0` created and pushed; GitHub release published.

**Status:** ✅ Complete — 2026-08-27

---

## Phase 5 — New Skills, Subagent Personas & Workflow Completion

**Target Release:** v1.5.0
**Status:** ✅ Complete — 2025-07-07 — Snapshot: `specs/phases/phase-05/`
**Depends On:** Phase 4 complete (v1.4.0 released)

### Objectives

1. Author two new skills identified as high-value additions to the SDD workflow:
   - **`sdd-validate`** — runs structural validation on all SDD documents in a `specs/` folder; reports gaps, missing sections, and policy violations against the constitution.
   - **`sdd-plan-next-phase`** — guided workflow for drafting the next phase section in `specs/plan.md` based on `requirements.md` and current phase exit status.
2. Enhance three existing skills with real subagent integration (using personas from Phase 3 `agents/`):
   - `rotate-phase-sdd` — use `sdd-snapshot-agent` for parallel snapshot file creation.
   - `status-sdd` — use `sdd-status-analyzer` for large task list progress analysis.
3. Wire the new skills into the install scripts (`install.sh`, `install.ps1`).
4. Cut final release `v1.5.0`.

### Deliverables

#### Workstream A — New Skills

- `sdd-validate/SKILL.md` — validates `specs/` document structure
- `sdd-plan-next-phase/SKILL.md` — guided next-phase planning workflow

#### Workstream B — Subagent Enhancement

- Activate subagent calls in `rotate-phase-sdd/SKILL.md` and `status-sdd/SKILL.md`
- Update `agents/sdd-snapshot-agent.yaml` and `agents/sdd-status-analyzer.yaml` with final production-ready personas

#### Workstream C — Install Script Updates

- Update `install.sh` skills list: add `sdd-validate`, `sdd-plan-next-phase`
- Update `install.ps1` skills list accordingly
- Update `docs/INSTALL.md` skills table

#### Workstream D — SDD Docs Phase 5

- Snapshot Phase 4 → `specs/phases/phase-04/`
- Update all SDD docs for Phase 5
- Final `specs/spec-index.md` update
- Cut `v1.5.0`

### Non-Goals for Phase 5

- No eval viewer UI.
- No registry publishing.

### Exit Criteria

- [x] `sdd-validate/SKILL.md` exists with correct frontmatter and ≤ 500 lines.
- [x] `sdd-plan-next-phase/SKILL.md` exists with correct frontmatter and ≤ 500 lines.
- [x] Subagent calls work end-to-end for `rotate-phase-sdd` and `status-sdd`.
- [x] Install scripts updated with all 19 skill names.
- [x] Git tag `v1.5.0` published.

**Status:** ✅ Complete — 2025-07-07

---

## Phase 6 — Release Skill Enhancement & Script Templates

**Target Release:** v1.6.0
**Status:** ✅ Complete — 2026-08-28 — Snapshot: `specs/phases/phase-06/`
**Depends On:** Phase 5 complete (v1.5.0 released)

### Objectives

1. **Enhance the three release skills** (`release-prepare`, `release-publish`, `release-run`)
   with `references/` companion documents that catalog the actual scripts in `scripts/`
   and provide authoritative, language-agnostic guidance for adapting the release workflow
   to different project types (skill repos, Go binaries, Node.js, Python, docs-only).
2. **Make the skills dynamically adaptive** — each skill's SKILL.md is updated to consult
   its `references/` files at runtime so the workflow adjusts based on detected project
   signals rather than assuming a single pipeline.
3. **Add generic install script template references** — produce `references/install-script-guide.md`
   for `release-publish` documenting `install.sh` and `install.ps1` as parameterizable templates
   that work across binary projects, skill repos, and markdown-document codebases. Both scripts
   must always be placed at the repository root. The reference teaches the publish skill how to
   detect whether the project has install scripts and what guidance to give the user post-release.

### Deliverables

#### Workstream A — `release-prepare` Enhancement

- `release-prepare/references/script-reference.md` — catalog of all scripts in `scripts/`
  with interface, environment variables, exit codes, and the correct execution order
- `release-prepare/references/project-detection.md` — detection algorithm for determining
  project type (skill-repo, Go binary, Node.js, Python, docs-only, unknown); adaptation
  table per type; version file priority rules
- Update `release-prepare/SKILL.md` — rewrite Step 0 to use the detection algorithm from
  `references/project-detection.md`; add a `## References` section linking both companion files

#### Workstream B — `release-publish` Enhancement

- `release-publish/references/script-reference.md` — execution path decision tree
  (release.sh path vs. manual path); per-script interface for all scripts used during
  publish; corrected cleanup.sh description (this repo has no `dist/`/`release/` removal);
  project-type adaptation table for publish steps
- `release-publish/references/install-script-guide.md` — generic template reference for
  `install.sh` (bash, macOS/Linux) and `install.ps1` (PowerShell, Windows); documents the
  configurable variables (`REPO`, `GH_HOST`, `VERSION`, `INSTALL_DIR`/`SKILLS_DIR`/`AGENTS_DIR`,
  auth token), the two canonical patterns (binary installer vs. skill/file installer), placement
  rule (always at repository root), and per-project-type adaptation guidance
- Update `release-publish/SKILL.md` — fix stale Path B description (remove Go-only
  assumptions); add project-type adaptive table; add install script awareness section that
  detects `install.sh`/`install.ps1` at root and provides post-release guidance; add
  `## References` section

#### Workstream C — `release-run` Enhancement

- `release-run/references/script-reference.md` — orchestration model diagram; Phase 0
  detection check commands (now including `install.sh`/`install.ps1` presence at root);
  subagent context template with project-type fields; script quick-reference table
- Update `release-run/SKILL.md` — update Phase 0 to capture project type and pass it
  via structured context to both subagents; include `install.sh`/`install.ps1` presence
  in detected context; add `## References` section

#### Workstream D — SDD Docs Phase 6

- Update `specs/plan.md` with Phase 6 section (this entry)
- Update `specs/tasks.md` with Phase 6 task list
- Update `specs/validation.md` with Phase 6 validation gates
- Update `specs/spec-index.md` with SPEC-035, SPEC-036, SPEC-037

### Non-Goals for Phase 6

- No new skills authored in Phase 6.
- No changes to any existing `scripts/` files or existing `install.sh`/`install.ps1` — reference
  docs describe them as templates to be adapted, not modified.
- No eval sets for the release skills (not in scope for this phase).

### Dependencies

- Phase 5 complete (v1.5.0 released).
- The three release skills (`release-prepare`, `release-publish`, `release-run`) are
  in their current v1.5.0 state (no prior rewrites needed).
- `external-references/install.sh` and `external-references/install.ps1` serve as the
  canonical template source for the install script guide.

### Exit Criteria

- [x] `release-prepare/references/script-reference.md` exists and accurately documents all scripts in `scripts/`.
- [x] `release-prepare/references/project-detection.md` exists with detection algorithm and per-type adaptation table.
- [x] `release-prepare/SKILL.md` Step 0 references `references/project-detection.md` and adapts the workflow per detected type.
- [x] `release-publish/references/script-reference.md` exists with corrected cleanup.sh description (no `dist/` removal for this repo).
- [x] `release-publish/references/install-script-guide.md` exists and documents both `install.sh` and `install.ps1` with configurable variables and the two canonical installer patterns.
- [x] `release-publish/SKILL.md` detects `install.sh`/`install.ps1` at root and provides post-release guidance.
- [x] `release-publish/SKILL.md` Path B updated to be language-agnostic (not Go-only).
- [x] `release-run/references/script-reference.md` includes `install.sh`/`install.ps1` presence in Phase 0 detection.
- [x] `release-run/SKILL.md` Phase 0 captures project type and passes it to both subagents.
- [x] All three updated SKILL.md files remain ≤ 500 lines and pass `scripts/ci-validate.sh`.
- [x] Git tag `v1.6.0` created and pushed; GitHub release published.

**Status:** ✅ Complete — 2026-08-28

---

## Phase 7 — CHANGELOG Format Enforcement & Release Skill Eval Infrastructure

**Target Release:** v1.7.0
**Status:** ✅ Complete — 2025-07-14 — Snapshot: `specs/phases/phase-07/`
**Depends On:** Phase 6 complete (v1.6.0 released)

### Objectives

- Ensure that every time release notes are appended to `CHANGELOG.md`, the result
  strictly conforms to the established Keep a Changelog format already present in
  `CHANGELOG.md` (version heading, standard section headings, blank-line discipline).
- Bring `release-prepare/`, `release-publish/`, and `release-run/` directory structures
  to full parity with the mature `persona-creator` reference layout:
  `SKILL.md` + `references/` + `evals/` + `eval-viewer/` + `scripts/`.
- Integrate the three release skills into the CI eval gate so format regressions are
  caught automatically.

### Deliverables

#### Workstream A — CHANGELOG Format Enforcement

- **A1 — `release-prepare/references/changelog-format.md`** — canonical reference
  document describing the `CHANGELOG.md` format: Keep a Changelog header block, version
  heading pattern (`## [vX.Y.Z] - YYYY-MM-DD`), allowed section headings
  (`Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, `Security`), blank-line rules,
  and examples of conforming vs. non-conforming entries. Used by `release-prepare`,
  `cleanup.sh`, and future agents.

- **A2 — `scripts/validate-changelog.sh`** — idempotent shell script that:
  - Accepts a release notes file and the target CHANGELOG as arguments.
  - Validates that the release notes file conforms to the CHANGELOG format:
    - Starts with a `## [vX.Y.Z] - YYYY-MM-DD` heading.
    - Contains only allowed `### <Section>` headings.
    - Has no trailing blank lines before the next `## [` entry.
  - Exits non-zero with a human-readable error if any check fails.
  - Supports `--dry-run` for preview without mutation.
  - Integrates as a pre-step in `cleanup.sh` (called before `prepend_changelog()`).

- **A3 — Update `scripts/cleanup.sh`** — add a call to `validate-changelog.sh` as
  a pre-flight gate before prepending. If validation fails, `cleanup.sh` exits non-zero
  and prints remediation guidance rather than silently writing a malformed CHANGELOG.

- **A4 — Update `release-prepare/SKILL.md`** — activate the `skill-creator` skill
  before making any changes (§7.5 of `constitution.md`). Add a "RELEASE_NOTES.md
  format requirements" section referencing `references/changelog-format.md` so the
  agent always drafts conforming release notes. Add the `validate-changelog.sh`
  invocation to the pre-publish checklist. Verify `wc -l release-prepare/SKILL.md` ≤ 500.

#### Workstream B — Release Skill Eval Infrastructure

- **B1 — `release-prepare/evals/evals.json`** — 6 execution-quality eval prompts
  covering: (1) first-time prepare on a skill-repo, (2) Go binary project with existing
  tag, (3) Node.js project, (4) Python project, (5) malformed VERSION file (error path),
  (6) unknown/mixed project type (fallback to `ask_followup_question`).

- **B2 — `release-prepare/evals/train.json`** — trigger-training eval set with at least
  20 entries covering all documented trigger phrases and near-miss variants (e.g.,
  "prepare release" vs. "cut a release" — should route to `release-run`, not just
  `release-prepare`).

- **B3 — `release-publish/evals/evals.json`** — 6 execution-quality eval prompts
  covering: (1) Path A (`release.sh` present), (2) Path B (manual, skill-repo),
  (3) Path B (manual, binary project), (4) install script absent (fallback guidance),
  (5) cleanup.sh validation failure path, (6) version tag already exists (abort path).

- **B4 — `release-publish/evals/train.json`** — trigger-training eval set.

- **B5 — `release-run/evals/evals.json`** — 6 execution-quality eval prompts covering:
  (1) happy-path skill-repo release, (2) Go binary release with subagent delegation,
  (3) user aborts at review pause, (4) prepare subagent returns error, (5) publish
  subagent returns error, (6) project type unknown (detection fallback).

- **B6 — `release-run/evals/train.json`** — trigger-training eval set.

- **B7 — `release-prepare/eval-viewer/`, `release-publish/eval-viewer/`,
  `release-run/eval-viewer/`** — copy the shared eval-viewer pattern
  (`scripts/eval-viewer/generate_review.py` and `viewer.html`) into each skill's
  `eval-viewer/` subdirectory (or symlink to the shared path — decision to be made at
  implementation time; document in `decisions.md`).

- **B8 — `release-prepare/scripts/validate_skill.py`**,
  **`release-publish/scripts/validate_skill.py`**,
  **`release-run/scripts/validate_skill.py`** — per-skill Python validation wrappers
  matching the pattern in `sdd-docs/scripts/validate_skill.py`.

- **B9 — Update `scripts/ci-validate.sh`** — add the three release skill directories
  to the eval validation pass so the CI eval gate covers them.

#### Workstream C — Eval Reference Docs

- **C1 — `release-prepare/references/testing-workflow.md`** — eval-loop reference
  document for `release-prepare`: how to author prompts, run the grader, interpret
  scores, and iterate on the SKILL.md.

- **C2 — `release-prepare/references/eval-schemas.md`** — `evals.json` and
  `train.json` schema reference for `release-prepare`.

- **C3 — `release-publish/references/testing-workflow.md`** — eval-loop reference
  for `release-publish`.

- **C4 — `release-publish/references/eval-schemas.md`** — schema reference for
  `release-publish`.

- **C5 — `release-run/references/testing-workflow.md`** — eval-loop reference for
  `release-run`.

- **C6 — `release-run/references/eval-schemas.md`** — schema reference for
  `release-run`.

#### Workstream D — SDD Docs Phase 7

- Update `specs/spec-index.md` with SPEC-038–SPEC-042.
- Update `specs/tasks.md` with Phase 7 tasks (T7-01 through T7-XX).
- Update `specs/validation.md` with Phase 7 validation gates.
- Snapshot Phase 6 → `specs/phases/phase-06/` and rotate root files.
- Cut `v1.7.0` release.

### Non-Goals for Phase 7

- Do **not** rewrite the CHANGELOG from scratch or change its historical entries.
- Do **not** add new section headings to the Keep a Changelog format beyond the six
  standard ones already used in `CHANGELOG.md` (`Added`, `Changed`, `Deprecated`,
  `Removed`, `Fixed`, `Security`).
- Do **not** add agent personas or subagent delegation in this phase (deferred to Phase 8).
- Do **not** add `LICENSE.txt` files to release skill directories (not required by
  the `persona-creator` pattern for internal skills).
- Do **not** change the SKILL.md content of release skills beyond adding the
  format-requirements section (deeper SKILL.md rewrites are Phase 6 scope).

### Dependencies

- Phase 6 must be complete: `release-prepare/`, `release-publish/`, `release-run/` must
  each have their `references/` subdirectory populated (T6-01 through T6-08).
- `scripts/validate-skill.sh` (SPEC-027) must be passing for all three skills before adding
  them to the CI eval gate.
- **`skill-creator` skill** must be activated before any SKILL.md in `release-prepare/`,
  `release-publish/`, or `release-run/` is modified (constitution.md §7.5). This applies
  to deliverable A4 and any SKILL.md edits that arise from eval iteration in Workstream B/C.

### Exit Criteria

- [x] `scripts/validate-changelog.sh` exists, passes with a conforming `RELEASE_NOTES.md`,
      and fails with a non-conforming one (automated test via eval gate).
- [x] `scripts/cleanup.sh` calls `validate-changelog.sh` before prepending; a malformed
      release notes file causes `cleanup.sh` to exit non-zero.
- [x] `release-prepare/SKILL.md` references `references/changelog-format.md` and includes
      the `validate-changelog.sh` pre-publish step.
- [x] `release-prepare/`, `release-publish/`, `release-run/` each contain:
      `SKILL.md`, `references/` (≥2 files), `evals/evals.json`, `evals/train.json`,
      `eval-viewer/` (viewer files), `scripts/validate_skill.py`.
- [x] `scripts/ci-validate.sh` includes all three release skill directories in its pass.
- [x] All six `evals.json` eval sets contain at least 6 prompts covering the required
      scenario dimensions.
- [x] `v1.7.0` tag published and GitHub release visible.

**Status:** ✅ Complete — 2025-07-14

---

## Phase 8 — Subagent Personas for Release Skills & Deferred Skill Candidates

**Target Release:** v1.8.0
**Status:** ✅ Complete — 2026-08-31 — Snapshot: `specs/phases/phase-08/`
**Depends On:** Phase 7 complete (v1.7.0 released)

### Objectives

- Evaluate and, where justified, introduce agent personas that can be delegated to by the
  release skills via `spawn_subagent`, making release workflows more robust and composable.
- Deliver the highest-priority deferred skill candidate from `specs/new-skill-candidates.md`:
  `sdd-populate-tasks` (P1 — translate `plan.md` deliverables into a populated `tasks.md`).
- Evaluate the remaining deferred candidates (`sdd-eval-runner`, `sdd-review-pr`,
  `sdd-risk-update`) and produce a go/no-go disposition for each, updating
  `specs/new-skill-candidates.md`.

### Subagent Evaluation Framework

Before introducing any new agent persona, each candidate must be assessed against three
criteria derived from DEC-017 (subagent delegation strategy):

1. **Isolation benefit** — is the work sufficiently self-contained that a summary back
   to the parent skill is all that's needed (no deep context sharing required)?
2. **Context size savings** — would delegating reduce parent-skill context length
   meaningfully (e.g., large file reads, multi-step loops)?
3. **Idempotency** — can the subagent be retried on failure without side effects?

#### Candidate Personas for Evaluation

| Persona | Delegated By | Delegation Rationale |
|---------|-------------|---------------------|
| `release-changelog-validator` | `release-prepare`, `cleanup.sh` integration | Validates `RELEASE_NOTES.md` format against `references/changelog-format.md`; returns structured pass/fail with line-level errors. Isolated — reads two files, produces a report. |
| `release-notes-formatter` | `release-prepare` | Given raw commit log or partial notes, drafts a conforming `RELEASE_NOTES.md` section. Self-contained — input is a commit range, output is formatted markdown. |
| `release-qa-reviewer` | `release-run` | Post-publish QA check: verifies tag pushed, GitHub release visible, `CHANGELOG.md` updated, install scripts reference the new version. Read-only; can be retried safely. |

#### Disposition Rules

- A persona is **Go** if it passes all three criteria AND its absence creates a measurable
  gap in the release skill eval set results (from Phase 7 eval runs).
- A persona is **Conditional Go** if two of three criteria pass; implement as a reference
  doc first (e.g., `references/subagent-guide.md`) and activate the `spawn_subagent`
  call only after an eval-loop iteration confirms improvement.
- A persona is **Deferred** if it fails the isolation-benefit criterion — the work is
  better done inline in the parent skill.

### Deliverables

#### Workstream A — Subagent Persona Creation (post-evaluation)

- **A1** — Disposition table in `specs/decisions.md` (DEC-019 or next available) recording
  the go/no-go verdict for each candidate persona with evidence from Phase 7 eval results.

- **A2** — For each persona assessed as **Go**:
  - Create `agents/<persona-name>.yaml` — activate the `persona-creator` skill
    (`use_skill("persona-creator")`) before authoring (constitution.md §7.6).
  - Create `release-<skill>/references/subagent-guide.md` documenting the delegation
    contract: when to spawn, what context to pass, how to handle failure, expected output
    schema (following the pattern in `rotate-phase-sdd/references/subagent-guide.md`).
  - Update the parent SKILL.md to include the `spawn_subagent` call — activate the
    `skill-creator` skill (`use_skill("skill-creator")`) before making changes (§7.5).

- **A3** — For each persona assessed as **Conditional Go**:
  - Create the `references/subagent-guide.md` companion file only.
  - Leave `spawn_subagent` activation as a follow-up task in the next phase.

#### Workstream B — `sdd-populate-tasks` New Skill

- **B1 — `sdd-populate-tasks/SKILL.md`** — new skill (activate `skill-creator` before
  authoring) that reads a completed `## Phase N` section in `specs/plan.md` and generates
  a full `specs/tasks.md` task list. Must:
  - Extract Deliverables and Exit Criteria from the target phase section.
  - Generate task entries with IDs (`T<N>-XX`), goals (one sentence), sequential steps,
    verification blocks, expected file changes, and dependency chains.
  - Prepend a task index table.
  - Respect the `tasks.md` format defined in `sdd-docs/SKILL.md`.
  - Stay ≤ 500 lines.

- **B2 — `sdd-populate-tasks/references/quick-reference.md`** — condensed one-page
  reference for the task decomposition algorithm and output format rules.

- **B3 — `sdd-populate-tasks/evals/evals.json`** — 6 execution-quality eval prompts
  covering: (1) single-workstream phase with 3 deliverables, (2) multi-workstream phase
  with 5+ workstreams, (3) phase with deferred tasks carried forward from prior phase,
  (4) phase with explicit dependency chains between deliverables, (5) phase with exit
  criteria that map 1:N to tasks, (6) edge case where plan.md phase section is incomplete
  (error path: must ask for missing information rather than hallucinate).

- **B4 — `sdd-populate-tasks/evals/train.json`** — trigger-training eval set.

- **B5 — Update `install.sh` and `install.ps1`** — add `sdd-populate-tasks` to the
  managed skills array.

- **B6 — Update `docs/INSTALL.md`** — update skill count and table.

#### Workstream C — Deferred Candidate Re-evaluation

- **C1** — Re-evaluate `sdd-eval-runner` against the expanded eval corpus (which now
  includes `release-prepare`, `release-publish`, `release-run` from Phase 7). If the
  combined corpus size exceeds 10 skill directories with eval sets, promote to **Go**.

- **C2** — Re-evaluate `sdd-review-pr` using Phase 7 `task-merge` usage data from
  eval runs. If `task-merge` eval pass rate on SDD-specific PRs is below 85%, promote
  to **Go**.

- **C3** — Re-evaluate `sdd-risk-update` against current `specs/risk-register.md` row
  count. Promote to **Go** if row count exceeds 10 active rows by Phase 8 start.

- **C4** — Update `specs/new-skill-candidates.md` with Phase 8 disposition verdicts.

#### Workstream D — SDD Docs Phase 8

- Update `specs/spec-index.md` with SPEC-043–SPEC-047 (or next available).
- Update `specs/tasks.md` with Phase 8 tasks.
- Update `specs/validation.md` with Phase 8 validation gates.
- Snapshot Phase 7 → `specs/phases/phase-07/` and rotate root files.
- Cut `v1.8.0` release.

### Non-Goals for Phase 8

- Do **not** create agent personas that are assessed as **Deferred** under the evaluation
  framework above — defer to the next phase with updated evidence.
- Do **not** change the SKILL.md content of `release-prepare/`, `release-publish/`, or
  `release-run/` beyond the targeted `spawn_subagent` additions for activated personas.
- Do **not** create `sdd-eval-runner`, `sdd-review-pr`, or `sdd-risk-update` in this phase
  unless the re-evaluation criteria in Workstream C are met.
- Do **not** add new project-type support to the release skills (that is Phase 6 scope).

### Dependencies

- Phase 7 must be complete: all three release skill `evals/` sets must exist and have
  been run at least once through the CI eval gate.
- DEC-017 (subagent delegation strategy) from `decisions.md` governs persona authoring;
  all new agents must pass the three-criterion evaluation before being created.
- **`skill-creator` skill** must be activated (`use_skill("skill-creator")`) before any
  SKILL.md file in a managed skill directory is created or modified — this includes
  `sdd-populate-tasks/SKILL.md` and any parent SKILL.md updated in Workstream A
  (constitution.md §7.5).
- **`persona-creator` skill** must be activated (`use_skill("persona-creator")`) before
  any agent persona YAML file in `agents/` is created or modified (constitution.md §7.6).

### Exit Criteria

- [x] `specs/decisions.md` contains a DEC entry recording go/no-go verdicts for all three
      candidate personas with evidence from Phase 7 eval results.
- [x] For each persona rated **Go**: `agents/<name>.yaml` exists, `references/subagent-guide.md`
      exists, parent SKILL.md updated with active `spawn_subagent` call.
- [x] `sdd-populate-tasks/SKILL.md` exists, passes `./scripts/ci-validate.sh`, and is ≤ 500 lines.
- [x] `sdd-populate-tasks/evals/evals.json` contains 6 prompts and all pass the grader.
- [x] `install.sh` and `install.ps1` include `sdd-populate-tasks`.
- [x] `specs/new-skill-candidates.md` updated with Phase 8 disposition verdicts for
      `sdd-eval-runner`, `sdd-review-pr`, and `sdd-risk-update`.
- [x] `v1.8.0` tag published and GitHub release visible.

**Status:** ✅ Complete — 2026-08-31


## Phase 9 — `quick-commit` Skill Enhancement

**Target Release:** v1.9.0
**Status:** ✅ Complete
**Depends On:** Phase 8 complete (v1.8.0 released)

### Objectives

- Elevate `quick-commit` from a single-branch (main-only) utility to a general-purpose
  commit-and-push skill that works on any branch.
- Mirror the file-system structure of `persona-creator` — adding `references/`, `templates/`,
  and `scripts/` sub-directories so the skill is self-contained and extensible.
- Keep SKILL.md at or below 500 lines; move bulky reference material into companion files.
- Introduce a workspace-local agent persona (`quick-commit-agent.yaml`) that parent skills can
  delegate commit operations to headlessly.
- Add eval infrastructure (`evals/`, `eval-viewer/`, `scripts/validate_skill.py`) so the
  enhanced skill participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Rewrite `quick-commit/SKILL.md` (activate `skill-creator` first — §7.5) so that:
  - The target branch is auto-detected from `git branch --show-current` (no longer hard-coded
    to `main`).
  - Main-branch guard becomes an advisory warning, not a hard stop: the user is shown a prompt
    confirming they intend to push directly to a protected branch. Record the design rationale
    (warning vs. hard stop) in `specs/decisions.md` as DEC-020.
  - Conventional commit message rules are tightened; breaking changes (`!`) and `feat` are
    documented with examples.
  - File is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
  - Version bumped to `"1.9.0"` in frontmatter; run `scripts/sync-skill-versions.sh` at
    release time to propagate to all managed skill directories.

#### Workstream B — Reference Files

- **B1** — `quick-commit/references/branch-strategy.md` — describes safe-to-push-direct vs.
  PR-required branch patterns; includes bypass guidance and team convention notes.
- **B2** — `quick-commit/references/conventional-commits.md` — complete type/scope reference,
  breaking-change syntax, multi-line body rules, and 10 annotated examples.

#### Workstream C — Templates

- **C1** — `quick-commit/templates/commit-message.md` — fill-in-the-blank template for the
  conventional commit format with inline rules.

#### Workstream D — Scripts

- **D1** — `quick-commit/scripts/validate_commit.py` — validates a commit message string
  against conventional commit rules; exits non-zero with a human-readable error on failure.
  Must be cross-platform (macOS + Linux); no external dependencies beyond the Python stdlib.
  ```
  python quick-commit/scripts/validate_commit.py "feat(api): add endpoint"
  python quick-commit/scripts/validate_commit.py --file .git/COMMIT_EDITMSG
  ```

#### Workstream E — Agent Persona

- **E1** — `agents/quick-commit-agent.yaml` — headless agent that accepts a branch name,
  staged file list, and change summary; writes a conventional commit message; runs `git commit`
  and `git push`; returns a structured result (commit SHA, pushed branch, push outcome).
  Activate `persona-creator` skill before authoring (§7.6). Agent disposition recorded in
  `specs/decisions.md` as DEC-021.

#### Workstream F — Eval Infrastructure

- **F1** — `quick-commit/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) commit on a feature branch, (2) commit on `main` with advisory prompt accepted,
  (3) commit on `main` with advisory prompt declined, (4) conventional commit message
  validation failure (invalid type), (5) non-fast-forward push failure path,
  (6) staging specific files only.
- **F2** — `quick-commit/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **F3** — `quick-commit/eval-viewer/` — copy shared eval-viewer pattern from
  `scripts/eval-viewer/` (following the decision recorded for release skills in Phase 7).
- **F4** — `quick-commit/scripts/validate_skill.py` — per-skill validation wrapper
  matching the pattern in `sdd-docs/scripts/validate_skill.py`.
- **F5** — Update `scripts/ci-validate.sh` to include `quick-commit` in the eval
  validation pass.

#### Workstream G — SDD Docs Phase 9

- Update `specs/spec-index.md` with SPEC-048–SPEC-052.
- Update `specs/tasks.md` with Phase 9 tasks.
- Update `specs/validation.md` with Phase 9 validation gates.
- Update `specs/decisions.md` with DEC-020 (advisory warning design) and DEC-021
  (quick-commit-agent disposition).
- Update `specs/risk-register.md` with risks R-09 and R-10 (see Risks below).
- Snapshot Phase 8 → `specs/phases/phase-08/` and rotate root files.
- Cut `v1.9.0` release.

### Interfaces

#### `quick-commit/scripts/validate_commit.py` Interface

```bash
# Usage
python quick-commit/scripts/validate_commit.py "<subject>"
python quick-commit/scripts/validate_commit.py --file <path>

# Exit codes
0   Message is valid conventional commit
1   Message is invalid — error printed to stderr with line-level detail
2   Input file not found or unreadable

# Example output on failure
ERROR: subject line exceeds 72 characters (got 78)
ERROR: type "hotfix" is not a recognised conventional commit type
```

### Failure Modes

| Scenario | Behaviour |
|----------|-----------|
| `validate_commit.py` run on a non-standard but internally consistent commit message | Exits 1 with specific rule violation listed; never silently passes |
| `git push` fails non-fast-forward | Skill stops, prints remediation instructions; never force-pushes |
| `git branch --show-current` returns empty (detached HEAD) | Skill warns user and requires explicit branch name before proceeding |
| Bootstrap scripts attempt to overwrite an existing `.golangci.yml` | Script detects presence, skips write, prints `[SKIP] file already exists: <path>` |

### Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-09 | `validate_commit.py` rejects non-standard scopes used by the project | M | M | Scope validation is advisory only; tool reports but does not block on unknown scopes |
| R-10 | Advisory main-branch warning creates false sense of safety for teams using branch protection | L | L | `references/branch-strategy.md` documents that branch protection rules at the remote are the authoritative gate |

### Non-Goals for Phase 9

- Do **not** add PR creation to `quick-commit` — that belongs in `task-commit`.
- Do **not** add merge or rebase logic.
- Do **not** create a CI workflow for commit-message linting in this phase.

### Dependencies

- Phase 8 must be complete.
- `skill-creator` must be activated before modifying `quick-commit/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring `agents/quick-commit-agent.yaml` (§7.6).
- `scripts/ci-validate.sh` must be passing for `quick-commit` before adding it to the CI eval gate.

### Exit Criteria

- [x] `quick-commit/SKILL.md` supports any branch, is ≤ 500 lines, and passes `./scripts/ci-validate.sh`.
- [x] `quick-commit/references/branch-strategy.md` and `conventional-commits.md` exist.
- [x] `quick-commit/templates/commit-message.md` exists.
- [x] `quick-commit/scripts/validate_commit.py` exits 0 on valid messages and non-zero on invalid.
- [x] `agents/quick-commit-agent.yaml` exists and passes `scripts/validate_agent.py`.
- [x] `quick-commit/evals/evals.json` contains 6 prompts and all pass the grader.
- [x] `quick-commit/evals/train.json` contains ≥ 20 entries.
- [x] `scripts/ci-validate.sh` includes `quick-commit` in its eval pass.
- [x] `specs/decisions.md` contains DEC-020 and DEC-021.
- [x] `specs/risk-register.md` contains R-09 and R-10.
- [x] `specs/spec-index.md` updated with SPEC-048–SPEC-052.
- [x] `v1.9.0` tag published and GitHub release visible.

---

## Phase 10 — `go-qa` Skill Enhancement

**Target Release:** v1.10.0
**Status:** ✅ Complete
**Depends On:** Phase 9 complete (v1.9.0 released)

### Objectives

- Slim `go-qa/SKILL.md` to ≤ 500 lines by extracting heavy reference content into companion
  files under `references/`, `templates/`, and `scripts/`.
- Provide scaffolding scripts so an agent or user can bootstrap Go test and lint tooling
  without reading the full skill.
- Introduce a headless `go-qa-runner` agent persona that can be spawned to execute quality
  checks and return a structured report.
- Add eval infrastructure so `go-qa` participates in the CI eval gate alongside the release
  skills.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Rewrite `go-qa/SKILL.md` (activate `skill-creator` first — §7.5) to ≤ 500 lines.
  Move CI/CD examples, full golangci-lint config blocks, and Makefile templates to reference
  files. Keep the core decision logic, patterns, and tool command reference inline.
  Version bumped to `"1.10.0"` in frontmatter; run `scripts/sync-skill-versions.sh` at
  release time.

#### Workstream B — Reference Files

- **B1** — `go-qa/references/testing-patterns.md` — table-driven tests, golden files, async
  patterns, race detection, testify usage, and benchmark templates with full annotated examples.
- **B2** — `go-qa/references/linting-config.md` — full `.golangci.yml` configuration reference
  with all key linter explanations, severity levels, and rationale.
- **B3** — `go-qa/references/ci-templates.md` — GitHub Actions and GitLab CI YAML snippets
  ready to copy-paste; parameterised for Go version and module path.

#### Workstream C — Templates

- **C1** — `go-qa/templates/table_test.go` — annotated table-driven test scaffold for a
  standard Go function, with subtests and error-case coverage.
- **C2** — `go-qa/templates/.golangci.yml` — production-ready golangci-lint config with
  commented rationale for each enabled linter.
- **C3** — `go-qa/templates/Makefile` — standard Go QA Makefile with `test`, `lint`, `vet`,
  `fmt`, and `coverage` targets.

#### Workstream D — Scripts

- **D1** — `go-qa/scripts/bootstrap_qa.sh` — idempotent script that installs `golangci-lint`
  and `goimports`, writes the template `.golangci.yml` if absent, and adds pre-commit hooks.
  Must be cross-platform (macOS + Linux); uses `go install` rather than a package manager.
  ```
  bash go-qa/scripts/bootstrap_qa.sh [--project-dir <path>]
  ```
- **D2** — `go-qa/scripts/run_checks.sh` — runs `go vet`, `golangci-lint run`, `gofmt -l`,
  and `go test ./... -race -cover`; exits non-zero on any failure with a per-check summary.

#### Workstream E — Agent Persona

- **E1** — `agents/go-qa-runner.yaml` — headless agent that accepts a Go module root path
  and a scope (unit / lint / all); runs `run_checks.sh`; returns a structured QA report with
  sections: Test Results, Lint Findings, Coverage, Recommendations, and Blocking Issues.
  Activate `persona-creator` skill before authoring (§7.6). Agent disposition recorded in
  `specs/decisions.md` as DEC-022.

#### Workstream F — Eval Infrastructure

- **F1** — `go-qa/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) write table-driven tests for a given function, (2) set up golangci-lint from scratch,
  (3) add race-detection to an existing test suite, (4) configure pre-commit hooks,
  (5) interpret a golangci-lint failure output and suggest fixes,
  (6) add benchmarks to a performance-critical function.
- **F2** — `go-qa/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **F3** — `go-qa/eval-viewer/` — copy shared eval-viewer pattern.
- **F4** — `go-qa/scripts/validate_skill.py` — per-skill validation wrapper.
- **F5** — Update `scripts/ci-validate.sh` to include `go-qa` in the eval pass.

#### Workstream G — SDD Docs Phase 10

- Update `specs/spec-index.md` with SPEC-053–SPEC-057.
- Update `specs/tasks.md` with Phase 10 tasks.
- Update `specs/validation.md` with Phase 10 validation gates.
- Update `specs/decisions.md` with DEC-022 (go-qa-runner disposition).
- Update `specs/risk-register.md` with risks R-11 and R-12 (see Risks below).
- Snapshot Phase 9 → `specs/phases/phase-09/` and rotate root files.
- Cut `v1.10.0` release.

### Interfaces

#### `go-qa/scripts/bootstrap_qa.sh` Interface

```bash
# Usage
bash go-qa/scripts/bootstrap_qa.sh [--project-dir <path>] [--dry-run]

# Exit codes
0   Bootstrap complete (or already up-to-date)
1   Required toolchain missing (go not found)
2   Template write failed (permissions error)

# Dry-run output format
[DRY RUN] Would install: golangci-lint → $(go env GOPATH)/bin/golangci-lint
[DRY RUN] Would write: <project-dir>/.golangci.yml (template)
[SKIP] .golangci.yml already exists — not overwriting
```

#### `go-qa/scripts/run_checks.sh` Interface

```bash
# Usage
bash go-qa/scripts/run_checks.sh [--project-dir <path>] [--scope unit|lint|all]

# Exit codes
0   All checks passed
1   One or more checks failed — summary printed to stdout

# Output format
[PASS] go vet ./...
[FAIL] golangci-lint run: 3 issues found
[PASS] gofmt -l: no unformatted files
[FAIL] go test ./... -race: 1 test failed
```

### Failure Modes

| Scenario | Behaviour |
|----------|-----------|
| `bootstrap_qa.sh` run in a directory that is not a Go module | Exits 1 with message: `ERROR: no go.mod found in <dir>` |
| `bootstrap_qa.sh` detects existing `.golangci.yml` | Skips write, prints `[SKIP]`; never overwrites without `--force` flag |
| `run_checks.sh` invoked when `golangci-lint` is not installed | Exits 1 with installation hint pointing to `bootstrap_qa.sh` |
| `go test` fails with race condition | `run_checks.sh` marks check as `[FAIL]` and prints the race report; does not suppress output |

### Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-11 | `golangci-lint` version installed by `bootstrap_qa.sh` diverges from version assumed by template `.golangci.yml` | M | M | Script pins a minimum version via `--version` flag; template header documents the minimum version requirement |
| R-12 | `go-qa-runner` agent invoked against a module that does not compile | M | M | `run_checks.sh` runs `go build ./...` as a pre-flight check; agent schema includes a Blocking Issues section for compile errors |

### Non-Goals for Phase 10

- Do **not** add new linting rules beyond what golangci-lint already supports.
- Do **not** add fuzz testing support in this phase.
- Do **not** change the skill's frontmatter `name` field.

### Dependencies

- Phase 9 must be complete.
- `skill-creator` must be activated before modifying `go-qa/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring `agents/go-qa-runner.yaml` (§7.6).
- `scripts/ci-validate.sh` must be passing for `go-qa` before adding it to the CI eval gate.

### Exit Criteria

- [x] `go-qa/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [x] `go-qa/references/testing-patterns.md`, `linting-config.md`, and `ci-templates.md` exist.
- [x] `go-qa/templates/table_test.go`, `.golangci.yml`, and `Makefile` exist.
- [x] `go-qa/scripts/bootstrap_qa.sh` exits 0 on a fresh Go module and skips existing configs.
- [x] `go-qa/scripts/run_checks.sh` exits 0 on a passing module and non-zero on failures.
- [x] `agents/go-qa-runner.yaml` exists and passes `scripts/validate_agent.py`.
- [x] `go-qa/evals/evals.json` contains 6 prompts and all pass the grader.
- [x] `go-qa/evals/train.json` contains ≥ 20 entries.
- [x] `scripts/ci-validate.sh` includes `go-qa` in its eval pass.
- [x] `specs/decisions.md` contains DEC-022.
- [x] `specs/risk-register.md` contains R-11 and R-12.
- [x] `specs/spec-index.md` updated with SPEC-053–SPEC-057.
- [x] `v1.10.0` tag published and GitHub release visible.

---

## Phase 11 — `rust-qa` Skill Enhancement

**Target Release:** v1.11.0
**Status:** ✅ Complete
**Depends On:** Phase 10 complete (v1.10.0 released)

### Objectives

- Slim `rust-qa/SKILL.md` to ≤ 500 lines by extracting heavy reference content into companion
  files under `references/`, `templates/`, and `scripts/`.
- Provide Rust-specific scaffolding for clippy, rustfmt, criterion, and proptest.
- Introduce a headless `rust-qa-runner` agent persona for CI-quality reporting.
- Add eval infrastructure so `rust-qa` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Rewrite `rust-qa/SKILL.md` (activate `skill-creator` first — §7.5) to ≤ 500 lines.
  Move full clippy config blocks, CI YAML, criterion benchmark templates, and unsafe-code
  guidelines into reference files. Version bumped to `"1.11.0"` in frontmatter; run
  `scripts/sync-skill-versions.sh` at release time.

#### Workstream B — Reference Files

- **B1** — `rust-qa/references/testing-patterns.md` — unit tests, integration tests, doc tests,
  async testing, property-based tests with proptest, and test fixture helpers with full examples.
- **B2** — `rust-qa/references/linting-config.md` — full `clippy.toml` and `rustfmt.toml`
  reference with rationale; common clippy lint categories and known false-positive workarounds.
- **B3** — `rust-qa/references/ci-templates.md` — GitHub Actions and GitLab CI templates for
  `cargo test`, `cargo clippy`, `cargo fmt --check`, and criterion benchmark runs.
- **B4** — `rust-qa/references/unsafe-guidelines.md` — when unsafe is justified, required safety
  comments, ownership invariant documentation, and audit checklist.

#### Workstream C — Templates

- **C1** — `rust-qa/templates/unit_test.rs` — annotated unit test module stub with AAA pattern,
  error testing, and `#[cfg(test)]` block.
- **C2** — `rust-qa/templates/clippy.toml` — opinionated clippy config with commented rationale.
- **C3** — `rust-qa/templates/rustfmt.toml` — opinionated rustfmt config.
- **C4** — `rust-qa/templates/criterion_bench.rs` — criterion benchmark scaffold with
  `black_box` usage and throughput measurement example.

#### Workstream D — Scripts

- **D1** — `rust-qa/scripts/bootstrap_qa.sh` — idempotent script that ensures `clippy` and
  `rustfmt` are installed via `rustup component add`, writes template config files if absent,
  and configures pre-commit hooks. Must be cross-platform (macOS + Linux).
- **D2** — `rust-qa/scripts/run_checks.sh` — runs `cargo fmt --check`, `cargo clippy -- -D warnings`,
  `cargo test`, and optionally `cargo tarpaulin` for coverage; exits non-zero on any failure
  with a per-check summary.

#### Workstream E — Agent Persona

- **E1** — `agents/rust-qa-runner.yaml` — headless agent that accepts a Rust workspace path
  and a scope (unit / clippy / all); runs `run_checks.sh`; returns a structured report with
  sections: Test Results, Clippy Findings, Format Issues, Coverage, Unsafe Usage, and Blocking
  Issues. Activate `persona-creator` skill before authoring (§7.6). Agent disposition recorded
  in `specs/decisions.md` as DEC-023.

#### Workstream F — Eval Infrastructure

- **F1** — `rust-qa/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) write unit tests for a Rust module using AAA pattern, (2) configure clippy with strict
  settings, (3) add criterion benchmarks, (4) set up property-based tests with proptest,
  (5) configure pre-commit hooks for Rust, (6) interpret a clippy warning output and apply
  the suggested fix.
- **F2** — `rust-qa/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **F3** — `rust-qa/eval-viewer/` — copy shared eval-viewer pattern.
- **F4** — `rust-qa/scripts/validate_skill.py` — per-skill validation wrapper.
- **F5** — Update `scripts/ci-validate.sh` to include `rust-qa` in the eval pass.

#### Workstream G — SDD Docs Phase 11

- Update `specs/spec-index.md` with SPEC-058–SPEC-062.
- Update `specs/tasks.md` with Phase 11 tasks.
- Update `specs/validation.md` with Phase 11 validation gates.
- Update `specs/decisions.md` with DEC-023 (rust-qa-runner disposition).
- Update `specs/risk-register.md` with risks R-13 and R-14 (see Risks below).
- Snapshot Phase 10 → `specs/phases/phase-10/` and rotate root files.
- Cut `v1.11.0` release.

### Interfaces

#### `rust-qa/scripts/bootstrap_qa.sh` Interface

```bash
# Usage
bash rust-qa/scripts/bootstrap_qa.sh [--workspace <path>] [--dry-run] [--force]

# Exit codes
0   Bootstrap complete (or already up-to-date)
1   rustup not found — cannot install components
2   Template write failed (permissions error)

# Flags
--workspace <path>   Target a specific Rust workspace (default: current directory)
--dry-run            Print actions without writing any files
--force              Overwrite existing clippy.toml / rustfmt.toml (skips [SKIP] guard)

# Dry-run output format
[DRY RUN] Would run: rustup component add clippy rustfmt
[DRY RUN] Would write: <workspace>/clippy.toml (template)
[SKIP] clippy.toml already exists — not overwriting (use --force to overwrite)
```

#### `rust-qa/scripts/run_checks.sh` Interface

```bash
# Usage
bash rust-qa/scripts/run_checks.sh [--workspace <path>] [--scope unit|clippy|all] [--coverage]

# Exit codes
0   All checks passed
1   One or more checks failed — summary printed to stdout

# Output format
[PASS] cargo fmt --check
[FAIL] cargo clippy -- -D warnings: 2 warnings promoted to errors
[PASS] cargo test
[INFO] Coverage: run with --coverage to enable tarpaulin
```

### Failure Modes

| Scenario | Behaviour |
|----------|-----------|
| `bootstrap_qa.sh` run without `rustup` on PATH | Exits 1 with message: `ERROR: rustup not found; install from https://rustup.rs` |
| `bootstrap_qa.sh` detects existing `clippy.toml` or `rustfmt.toml` | Skips write, prints `[SKIP]`; never overwrites without `--force` |
| `run_checks.sh` run against a workspace that does not compile | Runs `cargo check` first; if it fails, marks all downstream checks as `[SKIP]` and exits 1 |
| `cargo tarpaulin` not installed when `--coverage` is requested | Prints installation hint; skips coverage without failing the overall run |

### Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-13 | `rust-qa-runner` agent invoked against a workspace using nightly-only features without the correct toolchain pinned | M | L | `run_checks.sh` emits the active toolchain from `rustup show active-toolchain` in its output header; agent schema surfaces this in Blocking Issues |
| R-14 | `clippy.toml` template uses lint rules not available in the user's toolchain version | L | M | Template header documents the minimum stable Rust version required; `bootstrap_qa.sh` warns if `rustc --version` is below the minimum |

### Non-Goals for Phase 11

- Do **not** add MIRI or address-sanitizer integration in this phase.
- Do **not** create a custom derive macro testing guide.
- Do **not** change the skill's frontmatter `name` field.

### Dependencies

- Phase 10 must be complete.
- `skill-creator` must be activated before modifying `rust-qa/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring `agents/rust-qa-runner.yaml` (§7.6).
- `scripts/ci-validate.sh` must be passing for `rust-qa` before adding it to the CI eval gate.

### Exit Criteria

- [x] `rust-qa/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [x] `rust-qa/references/testing-patterns.md`, `linting-config.md`, `ci-templates.md`, and `unsafe-guidelines.md` exist.
- [x] `rust-qa/templates/unit_test.rs`, `clippy.toml`, `rustfmt.toml`, and `criterion_bench.rs` exist.
- [x] `rust-qa/scripts/bootstrap_qa.sh` exits 0 on a fresh Rust workspace and skips existing configs.
- [x] `rust-qa/scripts/run_checks.sh` exits 0 on a passing workspace and non-zero on failures.
- [x] `agents/rust-qa-runner.yaml` exists and passes `scripts/validate_agent.py`.
- [x] `rust-qa/evals/evals.json` contains 6 prompts and all pass the grader.
- [x] `rust-qa/evals/train.json` contains ≥ 20 entries.
- [x] `scripts/ci-validate.sh` includes `rust-qa` in its eval pass.
- [x] `specs/decisions.md` contains DEC-023.
- [x] `specs/risk-register.md` contains R-13 and R-14.
- [x] `specs/spec-index.md` updated with SPEC-058–SPEC-062.
- [x] `v1.11.0` tag published and GitHub release visible.

---

## Phase 12 — `python-qa` Skill Enhancement

**Target Release:** v1.12.0
**Status:** ✅ Complete
**Depends On:** Phase 11 complete (v1.11.0 released)

### Objectives

- Slim `python-qa/SKILL.md` to ≤ 500 lines by extracting heavy reference content into
  companion files under `references/`, `templates/`, and `scripts/`.
- Provide Python-specific scaffolding for pytest, ruff, mypy, and pre-commit.
- Introduce a headless `python-qa-runner` agent persona for CI-quality reporting.
- Add eval infrastructure so `python-qa` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Rewrite `python-qa/SKILL.md` (activate `skill-creator` first — §7.5) to ≤ 500 lines.
  Move full ruff config blocks, mypy/pyright config, CI YAML templates, and pre-commit hook
  config to reference files. Version bumped to `"1.12.0"` in frontmatter; run
  `scripts/sync-skill-versions.sh` at release time.

#### Workstream B — Reference Files

- **B1** — `python-qa/references/testing-patterns.md` — parametrized tests, fixture scopes,
  mock patterns (unittest.mock, pytest-mock), async testing with anyio/asyncio, and snapshot
  testing patterns with full annotated examples.
- **B2** — `python-qa/references/linting-config.md` — full `ruff.toml` and `mypy.ini`
  configuration reference with rule category explanations and known false-positive suppression.
- **B3** — `python-qa/references/ci-templates.md` — GitHub Actions and GitLab CI templates for
  `pytest`, `ruff check`, `ruff format --check`, and `mypy`; matrix strategy examples.
- **B4** — `python-qa/references/type-annotation-guide.md` — common annotation patterns,
  Protocol usage, TypeVar, overload, and `typing_extensions` backward-compat guide.

#### Workstream C — Templates

- **C1** — `python-qa/templates/test_module.py` — annotated pytest test file with parametrize,
  fixtures, mock, and exception-testing examples.
- **C2** — `python-qa/templates/ruff.toml` — opinionated ruff config with commented rationale.
- **C3** — `python-qa/templates/mypy.ini` — strict mypy config with common per-module overrides.
- **C4** — `python-qa/templates/pre-commit-config.yaml` — pre-commit config combining ruff,
  mypy, and pytest for local dev enforcement.

#### Workstream D — Scripts

- **D1** — `python-qa/scripts/bootstrap_qa.sh` — idempotent script that installs ruff, mypy,
  and pytest into the active virtual environment (or creates one at `.venv`); writes template
  config files if absent; installs pre-commit hooks. Must be cross-platform (macOS + Linux).
  Checks `VIRTUAL_ENV` first — if set, installs into the active venv rather than creating `.venv`
  (R-15 mitigation). Accepts `--force` to overwrite existing config files.
- **D2** — `python-qa/scripts/run_checks.sh` — runs `ruff check .`, `ruff format --check .`,
  `mypy .`, and `pytest --tb=short`; exits non-zero on any failure with a per-check summary.
  Does **not** manage venv activation; expects tools on `PATH`. Exits 1 with a clear
  `ERROR: <tool> not found` message when a required tool is absent.

#### Workstream E — Agent Persona

- **E1** — `agents/python-qa-runner.yaml` — headless agent that accepts a Python project root
  and a scope (unit / lint / types / all); runs `run_checks.sh`; returns a structured report
  with sections: Test Results, Ruff Findings, Type Errors, Format Issues, Coverage, and
  Blocking Issues. Activate `persona-creator` skill before authoring (§7.6). Agent disposition
  recorded in `specs/decisions.md` as DEC-024.

#### Workstream F — Eval Infrastructure

- **F1** — `python-qa/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) write pytest tests with fixtures and parametrize, (2) set up ruff linting from scratch,
  (3) add type hints and configure mypy, (4) configure pre-commit hooks for Python,
  (5) interpret a mypy type error and apply the fix, (6) create parametrized test cases for
  an edge-case-heavy function.
- **F2** — `python-qa/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **F3** — `python-qa/eval-viewer/` — copy shared eval-viewer pattern.
- **F4** — `python-qa/scripts/validate_skill.py` — per-skill validation wrapper; stdlib-only
  (`json`, `re`, `subprocess`, `sys`, `pathlib`) — no third-party deps, no venv required.
  Delegates to `scripts/validate-skill.sh`, which manages its own temporary venv for `pyyaml`.
- **F5** — Update `scripts/ci-validate.sh` to add `python-qa` to the `sdd_skills` array so
  `validate-skill.sh` runs against it. The CI script already owns its temporary venv — no
  additional venv wiring is needed.

#### Workstream G — SDD Docs Phase 12

- Update `specs/spec-index.md` with SPEC-063–SPEC-067.
- Update `specs/tasks.md` with Phase 12 tasks.
- Update `specs/validation.md` with Phase 12 validation gates.
- Update `specs/decisions.md` with DEC-024 (python-qa-runner disposition).
- Update `specs/risk-register.md` with risks R-15 and R-16 (see Risks below).
- Snapshot Phase 11 → `specs/phases/phase-11/` and rotate root files.
- Cut `v1.12.0` release.

### Interfaces

#### `python-qa/scripts/bootstrap_qa.sh` Interface

```bash
# Usage
bash python-qa/scripts/bootstrap_qa.sh [--project-dir <path>] [--venv <path>] [--dry-run] [--force]

# Venv resolution order (first match wins):
#   1. $VIRTUAL_ENV is set      → install into the active venv
#   2. --venv <path> supplied   → use (or create) the specified path
#   3. default                  → create/use <project-dir>/.venv

# Exit codes
0   Bootstrap complete (or already up-to-date)
1   python3 not found
2   venv creation failed or pip install failed

# Dry-run output format
[DRY RUN] Would create venv: <project-dir>/.venv
[DRY RUN] Would install: ruff mypy pytest pytest-cov
[DRY RUN] Would write: <project-dir>/ruff.toml (template)
[SKIP] ruff.toml already exists — not overwriting (use --force to overwrite)
```

#### `python-qa/scripts/run_checks.sh` Interface

```bash
# Usage
bash python-qa/scripts/run_checks.sh [--project-dir <path>] [--scope unit|lint|types|all]

# Exit codes
0   All checks passed
1   One or more checks failed — summary printed to stdout

# Output format
[PASS] ruff check .
[FAIL] ruff format --check .: 3 files would be reformatted
[PASS] mypy .
[FAIL] pytest --tb=short: 2 tests failed
```

### Failure Modes

| Scenario | Behaviour |
|----------|-----------|
| `bootstrap_qa.sh` run with no active venv and `python3` not on PATH | Exits 1 with message: `ERROR: python3 not found; install Python 3.9 or later` |
| `bootstrap_qa.sh` detects existing `ruff.toml` or `mypy.ini` | Skips write, prints `[SKIP] <file> already exists — not overwriting (use --force to overwrite)`; never overwrites without `--force` |
| `bootstrap_qa.sh` run while `VIRTUAL_ENV` is set | Installs packages into the active venv; does not create `.venv`; prints `[INFO] Using active venv: $VIRTUAL_ENV` |
| `run_checks.sh` invoked when `ruff`, `mypy`, or `pytest` is not on PATH | Exits 1 with message: `ERROR: <tool> not found — run bootstrap_qa.sh first, or activate your venv` |
| `mypy` reports errors in a third-party library with missing stubs | Prints note pointing to `references/linting-config.md` for the `[[mypy.overrides]]` pattern; does not suppress errors automatically |
| `validate_skill.py` run without a venv | Runs successfully — stdlib only, no third-party deps required |

### Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-15 | `bootstrap_qa.sh` creates a venv at `.venv` that conflicts with an existing project venv at a different path | M | M | Script checks `VIRTUAL_ENV` env var first; if set, installs into the active venv rather than creating `.venv`. `--venv <path>` gives explicit override. |
| R-16 | `ruff.toml` template rules are incompatible with legacy Python 2-era code in the project | L | L | Template documents the `target-version` field; `references/linting-config.md` covers per-file ignore patterns for legacy files |
| R-17 | Developer runs `run_checks.sh` without activating a venv, causing silent tool-not-found errors | L | M | `run_checks.sh` pre-flight checks each required tool (`ruff`, `mypy`, `pytest`) with `command -v`; exits 1 with an actionable message before running any checks |

### Non-Goals for Phase 12

- Do **not** add Bandit or security-scanning tooling in this phase.
- Do **not** add hypothesis (property-based) test integration.
- Do **not** change the skill's frontmatter `name` field.

### Dependencies

- Phase 11 must be complete.
- `skill-creator` must be activated before modifying `python-qa/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring `agents/python-qa-runner.yaml` (§7.6).
- `scripts/ci-validate.sh` must be passing for `python-qa` before adding it to the CI eval gate.

### Exit Criteria

- [x] `python-qa/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [x] `python-qa/references/testing-patterns.md`, `linting-config.md`, `ci-templates.md`, and `type-annotation-guide.md` exist.
- [x] `python-qa/templates/test_module.py`, `ruff.toml`, `mypy.ini`, and `pre-commit-config.yaml` exist.
- [x] `python-qa/scripts/bootstrap_qa.sh` exits 0 on a fresh Python project and skips existing configs.
- [x] `python-qa/scripts/run_checks.sh` exits 0 on a passing project and non-zero on failures.
- [x] `agents/python-qa-runner.yaml` exists and passes `scripts/validate_agent.py`.
- [x] `python-qa/evals/evals.json` contains 6 prompts and all pass the grader.
- [x] `python-qa/evals/train.json` contains ≥ 20 entries.
- [x] `scripts/ci-validate.sh` includes `python-qa` in its eval pass.
- [x] `specs/decisions.md` contains DEC-024.
- [x] `specs/risk-register.md` contains R-15 and R-16.
- [x] `specs/spec-index.md` updated with SPEC-063–SPEC-067.
- [x] `v1.12.0` tag published and GitHub release visible.

## Phase 13 — `git-workflows` Skill Enhancement

**Target Release:** v1.13.0
**Status:** 🔧 In Progress
**Depends On:** Phase 12 complete (v1.12.0 released)

### Objectives

- Slim `git-workflows/SKILL.md` to ≤ 500 lines by extracting heavy reference material
  into companion files under `references/` and `templates/`.
- Align the `git-workflows/` directory structure with the established pattern used by
  `external-references/github-cli/` — i.e., a top-level `README.md`, `SKILL.md`, and a
  `reference/` sub-directory of granular topic files.
- Provide Git-specific scaffolding scripts for branch management, commit validation,
  and pre-commit hook setup.
- Introduce a headless `git-workflows-runner` agent persona for automated Git hygiene
  enforcement in CI-style pipelines.
- Add eval infrastructure so `git-workflows` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Rewrite `git-workflows/SKILL.md` (activate `skill-creator` first — §7.5) to
  ≤ 500 lines. Move full workflow command blocks (branch cleanup, interactive rebase,
  cherry-pick, stash, history, tag management, troubleshooting) to reference files.
  Version bumped to `"1.13.0"` in frontmatter; run `scripts/sync-skill-versions.sh` at
  release time.

#### Workstream B — Reference Files

Directory: `git-workflows/reference/` (mirrors `external-references/github-cli/reference/`)

- **B1** — `git-workflows/reference/branching.md` — comprehensive branching strategy
  reference: naming conventions (`feature/`, `fix/`, `hotfix/`, `refactor/`, `docs/`,
  `test/`, `chore/`), trunk-based development vs. GitFlow trade-offs, branch lifetime
  policies, stale-branch detection, and local/remote cleanup patterns with annotated
  `git branch` and `git push origin --delete` examples.
- **B2** — `git-workflows/reference/commits.md` — full Conventional Commits reference:
  type taxonomy, scope guidelines, subject-line rules, body/footer conventions, multi-
  commit squash strategies, `git commit --amend` patterns, interactive rebase workflows
  (`reword`, `squash`, `fixup`, `drop`), and `git log` query recipes.
- **B3** — `git-workflows/reference/pull-requests.md` — pull request lifecycle from
  branch push to merge: PR title format, description templates, review etiquette,
  `--force-with-lease` vs `--force`, rebase vs merge vs squash merge trade-offs, draft
  PRs, and post-merge cleanup.
- **B4** — `git-workflows/reference/troubleshooting.md` — common failure patterns with
  their resolution commands: detached HEAD recovery, undo commit (`--soft` / `--hard`),
  reflog-based branch recovery, conflict resolution during rebase and merge, lost stash
  recovery, and submodule sync issues.

#### Workstream C — Templates

- **C1** — `git-workflows/templates/commit-message.txt` — annotated Conventional Commits
  template with inline comments explaining each section and type/scope selection guide;
  suitable for use as a `git commit --template` target.
- **C2** — `git-workflows/templates/pr-description.md` — pull request description
  template with sections: Summary, Motivation & Context, Changes Made, Testing Done,
  Commits (list of commit SHAs and subjects contributing to this PR, generated via
  `git log <base>..<head> --oneline`), Checklist (tests pass, no secrets, branch up
  to date, self-reviewed diff).
- **C3** — `git-workflows/templates/.gitmessage` — minimal one-file commit message
  template for teams who prefer `git config commit.template`.

#### Workstream D — Scripts

- **D1** — `git-workflows/scripts/setup_hooks.sh` — idempotent script that installs a
  `commit-msg` pre-commit hook validating Conventional Commits format; writes hooks to
  `.git/hooks/` (or the configured `core.hooksPath`); supports `--dry-run` and `--force`.
  Must work on macOS and Linux.
- **D2** — `git-workflows/scripts/validate_commit.sh` — standalone Conventional Commits
  validator (non-git-hook entry point); reads message from stdin or a file argument;
  exits non-zero on malformed messages with a human-readable explanation and a corrected
  suggestion. Compatible with CI commit-lint pipelines.
- **D3** — `git-workflows/scripts/clean_branches.sh` — identifies and optionally deletes
  local branches already merged into `main` (or `master`); lists stale branches not
  updated in the last N days (configurable via `--stale-days`); supports `--dry-run`.

#### Workstream E — Agent Persona

Two focused personas with a hard boundary between local Git operations and GitHub remote
operations. Rationale recorded in `specs/decisions.md` as **DEC-025**.

- **E1** — `agents/git-workflows-runner.yaml` — headless agent scoped exclusively to
  local Git operations (no `gh` dependency). Accepts a repository path and a scope
  (`commit-lint` / `branch-audit` / `pre-merge` / `all`); invokes the scripts from
  Workstream D; returns a structured report with sections: Commit Lint Results,
  Branch Hygiene, Pre-Merge Checklist, Blocking Issues, and Recommendations.
  Activates the `git-workflows` skill only.

- **E2** — `agents/gh-workflows-runner.yaml` — headless agent scoped exclusively to
  GitHub remote operations (no raw `git` dependency). Accepts a repository
  (`owner/repo`) and a scope (`pr-status` / `issue-audit` / `workflow-run` /
  `release-check` / `all`); delegates all operations to the `github-cli` skill via
  `external-references/github-cli/` reference material; returns a structured report
  with sections: Open PRs, Failing Workflows, Issue Backlog Health, Release Readiness,
  Blocking Issues, and Recommendations. Activates the `github-cli` skill only.

**Boundary rule** (enforced in both persona system prompts):
- `git-workflows-runner` must never invoke `gh` commands.
- `gh-workflows-runner` must never invoke raw `git` commands.
- When a task requires both layers (e.g. rebase locally then open a PR), the caller
  invokes the two personas in sequence.

Activate `persona-creator` skill before authoring either YAML file (§7.6). Disposition
recorded in `specs/decisions.md` as DEC-025.

#### Workstream F — Eval Infrastructure

- **F1** — `git-workflows/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) create a feature branch and write a Conventional Commit message,
  (2) rebase a feature branch onto main and resolve a mock conflict,
  (3) set up the `commit-msg` pre-commit hook from scratch,
  (4) identify and clean up merged local branches,
  (5) cherry-pick a specific commit onto a hotfix branch,
  (6) recover a deleted branch from the reflog.
- **F2** — `git-workflows/evals/train.json` — trigger-training eval set (≥ 20 entries)
  covering Git operation vocabulary (`rebase`, `stash`, `cherry-pick`, `branch`, `merge
  conflict`, `commit conventions`, etc.).
- **F3** — `git-workflows/eval-viewer/` — copy shared eval-viewer pattern.
- **F4** — `git-workflows/scripts/validate_skill.py` — per-skill validation wrapper.
- **F5** — Update `scripts/ci-validate.sh` to include `git-workflows` in the eval pass.

#### Workstream G — SDD Docs Phase 13

- Update `specs/spec-index.md` with SPEC-068–SPEC-074.
- Update `specs/tasks.md` with Phase 13 tasks.
- Update `specs/validation.md` with Phase 13 validation gates.
- Update `specs/decisions.md` with DEC-025 (persona architecture decision: two focused
  personas — `git-workflows-runner` for local Git, `gh-workflows-runner` for GitHub remote;
  include rationale) and DEC-026 (`quick-commit` delegation strategy — which persona(s)
  and which skill assets it delegates to for each operation type).
- Update `specs/risk-register.md` with risks R-17, R-18, and R-19 (see Risks below).
- Snapshot Phase 12 → `specs/phases/phase-12/` and rotate root files.
- Cut `v1.13.0` release.

#### Workstream H — `quick-commit` Integration

Update `quick-commit/` to delegate Git and GitHub operations to the new shared assets
introduced in this phase rather than duplicating logic inline.

##### H1 — SKILL.md cross-references

- Update `quick-commit/SKILL.md` to reference `git-workflows` skill assets where the
  skill currently inlines Git guidance. Specifically:
  - Step 2 (branch detection & advisory) → cross-reference
    `git-workflows/reference/branching.md` for the full branch-strategy rules instead of
    repeating them inline.
  - Step 4 (commit message authoring) → cross-reference
    `git-workflows/reference/commits.md` as the canonical Conventional Commits reference,
    superseding the current inline type list. The existing
    `quick-commit/references/conventional-commits.md` becomes a thin adapter that defers
    to `git-workflows/reference/commits.md` for the full specification.
  - Step 6 (push) → cross-reference `git-workflows/reference/troubleshooting.md` for
    the non-fast-forward and no-upstream-set recovery patterns instead of duplicating them.

##### H2 — Commit validation script alignment

- Align `quick-commit/scripts/validate_commit.py` with `git-workflows/scripts/validate_commit.sh`
  on type taxonomy and subject-line rules so both validators accept the same set of valid
  messages. Document the alignment in a shared note inside
  `quick-commit/references/conventional-commits.md`.
- If the shell validator in Workstream D2 covers all cases handled by the Python script,
  add a note to `quick-commit/references/conventional-commits.md` pointing callers to the
  shell validator as the canonical lint tool; the Python script is retained for CI
  environments without bash.

##### H3 — Template cross-references

- Update `quick-commit/templates/commit-message.md` to explicitly reference
  `git-workflows/templates/commit-message.txt` and `git-workflows/templates/.gitmessage`
  as the upstream source of truth for the commit message format, so teams that adopt the
  `git-workflows` templates automatically get consistent guidance in `quick-commit` too.

##### H4 — Subagent guide updates (E1 and E2 delegation)

- Update `quick-commit/references/subagent-guide.md` to document how parent skills may
  delegate commit-and-push operations via the new agent personas from Workstream E:
  - **For local Git operations** (stage, commit, push on any branch): delegate to
    `agents/git-workflows-runner.yaml` (E1) with scope `pre-merge` or `commit-lint` as
    appropriate, instead of spawning `quick-commit-agent` directly when a richer Git
    hygiene check is needed alongside the commit.
  - **For post-push GitHub operations** (open a PR, check workflow run status after push):
    delegate to `agents/gh-workflows-runner.yaml` (E2) with scope `pr-status` or
    `workflow-run`.
  - **Boundary rule** (re-stated for `quick-commit` callers): `quick-commit` itself remains
    a local-Git-only skill — it must never invoke `gh` commands. When a caller needs
    both a commit and a subsequent GitHub action, it sequences `quick-commit` (or E1) first,
    then E2.
  - Add a delegation decision table to `subagent-guide.md`:

    | User intent | Delegate to | Scope |
    |---|---|---|
    | Stage + commit + push on a feature branch | `quick-commit` skill or E1 | `pre-merge` |
    | Validate commit message only | `git-workflows/scripts/validate_commit.sh` (D2) or `validate_commit.py` | — |
    | Check branch hygiene before committing | E1 | `branch-audit` |
    | Open a PR after push | E2 | `pr-status` |
    | Check CI status after push | E2 | `workflow-run` |

### Target Directory Structure

At phase close, `git-workflows/` must match the layout established by
`external-references/github-cli/`:

```text
git-workflows/
├── README.md                          # human-facing skill overview (existing, may need update)
├── SKILL.md                           # LLM-facing instructions, ≤ 500 lines (rewritten)
├── reference/
│   ├── branching.md                   # B1
│   ├── commits.md                     # B2
│   ├── pull-requests.md               # B3
│   └── troubleshooting.md             # B4
├── templates/
│   ├── commit-message.txt             # C1
│   ├── pr-description.md              # C2
│   └── .gitmessage                    # C3
├── scripts/
│   ├── setup_hooks.sh                 # D1
│   ├── validate_commit.sh             # D2
│   └── clean_branches.sh             # D3
├── evals/
│   ├── evals.json                     # F1
│   └── train.json                     # F2
├── eval-viewer/                       # F3 (shared pattern copy)
└── scripts/
    └── validate_skill.py              # F4 (note: merged into scripts/ above)
```

> **Note:** `scripts/validate_skill.py` (F4) lives alongside the shell scripts in
> `git-workflows/scripts/`; the directory is not duplicated.

### Interfaces

#### `git-workflows/scripts/setup_hooks.sh` Interface

```bash
# Usage
bash git-workflows/scripts/setup_hooks.sh [--repo-dir <path>] [--dry-run] [--force]

# Exit codes
0   Hooks installed (or already up-to-date)
1   Not inside a Git repository at <repo-dir>
2   Write to hooks directory failed (permissions)

# Dry-run output format
[DRY RUN] Would install commit-msg hook at: <repo-dir>/.git/hooks/commit-msg
[SKIP] commit-msg hook already exists — use --force to overwrite
```

#### `git-workflows/scripts/validate_commit.sh` Interface

```bash
# Usage
bash git-workflows/scripts/validate_commit.sh [<message-file>]
echo "feat: add login" | bash git-workflows/scripts/validate_commit.sh

# Exit codes
0   Message is valid Conventional Commits format
1   Message does not conform — error printed to stderr with suggestion

# Error output format
ERROR: Commit message does not follow Conventional Commits format.
  Got:    "wip stuff"
  Expect: "<type>(<scope>): <subject>"  e.g. "feat(auth): add login endpoint"
```

#### `git-workflows/scripts/clean_branches.sh` Interface

```bash
# Usage
bash git-workflows/scripts/clean_branches.sh [--base <branch>] [--stale-days <n>] [--dry-run] [--delete]

# Exit codes
0   No merged/stale branches found, or deletion completed successfully
1   <base> branch does not exist or git is not available

# Dry-run output format
[DRY RUN] Would delete merged branch: feature/old-thing
[STALE]   Branch docs/old-readme not updated in 45 days
```

### Failure Modes

| Scenario | Behaviour |
|----------|-----------|
| `setup_hooks.sh` run outside a Git repository | Exits 1 with: `ERROR: No Git repository found at <path>` |
| `setup_hooks.sh` detects existing `commit-msg` hook not written by this script | Prints `[SKIP]` and advises `--force`; never silently overwrites a user hook |
| `validate_commit.sh` receives an empty message | Exits 1 with: `ERROR: Commit message is empty` |
| `clean_branches.sh` run with `--delete` but no merged branches found | Exits 0 with: `No merged branches to delete` |
| `clean_branches.sh` attempts to delete the currently checked-out branch | Skips it with a `[PROTECTED]` message; never deletes HEAD |

### Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-17 | `setup_hooks.sh` overwrites an existing `commit-msg` hook authored by another tool (e.g. commitlint, Husky) | M | M | Script reads the first line of the existing hook; if it does not contain a managed-by marker, it skips and prints `[SKIP]` unless `--force` is passed |
| R-18 | `validate_commit.sh` regex is too strict and rejects valid team-local commit conventions (e.g. `WIP:` prefix) | L | M | Validator accepts an optional `--allow-pattern <regex>` flag to whitelist additional formats; documents the escape hatch in `reference/commits.md` |
| R-19 | `quick-commit/scripts/validate_commit.py` and `git-workflows/scripts/validate_commit.sh` drift out of sync after Phase 13, causing the two validators to disagree on the same message | M | M | H2 documents a single canonical type list in `quick-commit/references/conventional-commits.md` that both validators reference; a CI test asserts agreement between them on a shared fixture set |

### Non-Goals for Phase 13

- Do **not** add GitLab CI or Azure DevOps integration — Git operations only.
- Do **not** add GitHub API / `gh` CLI commands — those belong in `external-references/github-cli/`.
- Do **not** add GUI or IDE-specific Git instructions (VS Code Git, SourceTree, etc.).
- Do **not** change the skill's frontmatter `name` field.
- Do **not** add `git-lfs`, `git-annex`, or large-file handling patterns in this phase.

### Dependencies

- Phase 12 must be complete.
- `skill-creator` must be activated before modifying `git-workflows/SKILL.md` or
  `quick-commit/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring either agent YAML (§7.6).
- Workstream E (both agent personas) must be complete before Workstream H4 is written,
  as H4 references E1 and E2 by name.
- Workstream B and D must be complete before Workstream H1–H3 are written, as they
  reference `git-workflows/reference/` and `git-workflows/scripts/` assets.
- `scripts/ci-validate.sh` must be passing for `git-workflows` before adding it to the CI eval gate.
- `external-references/github-cli/` reference material must be present (already exists) for
  `gh-workflows-runner` to reference `gh` operations correctly.

### Exit Criteria

- [x] `git-workflows/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [x] `git-workflows/reference/branching.md`, `commits.md`, `pull-requests.md`, and `troubleshooting.md` exist.
- [x] `git-workflows/templates/commit-message.txt`, `pr-description.md`, and `.gitmessage` exist.
- [x] `git-workflows/scripts/setup_hooks.sh` exits 0 on a fresh repository and skips existing hooks.
- [x] `git-workflows/scripts/validate_commit.sh` exits 0 on a valid Conventional Commits message and non-zero on malformed messages.
- [x] `git-workflows/scripts/clean_branches.sh` exits 0 in dry-run mode and lists merged branches correctly.
- [x] `agents/git-workflows-runner.yaml` (local Git only) exists and passes `scripts/validate_agent.py`.
- [x] `agents/gh-workflows-runner.yaml` (GitHub `gh` only) exists and passes `scripts/validate_agent.py`.
- [x] `git-workflows/evals/evals.json` contains 6 prompts and all pass the grader.
- [x] `git-workflows/evals/train.json` contains ≥ 20 entries.
- [x] `scripts/ci-validate.sh` includes `git-workflows` in its eval pass.
- [x] `quick-commit/SKILL.md` cross-references `git-workflows/reference/branching.md`, `commits.md`, and `troubleshooting.md` (H1).
- [x] `quick-commit/scripts/validate_commit.py` type taxonomy matches `git-workflows/scripts/validate_commit.sh` (H2).
- [x] `quick-commit/templates/commit-message.md` references `git-workflows/templates/` as upstream source (H3).
- [x] `quick-commit/references/subagent-guide.md` documents E1/E2 delegation patterns and delegation decision table (H4).
- [x] `quick-commit/references/conventional-commits.md` defers to `git-workflows/reference/commits.md` for the full spec (H1/H2).
- [x] `specs/decisions.md` contains DEC-025 and DEC-026.
- [x] `specs/risk-register.md` contains R-17, R-18, and R-19.
- [x] `specs/spec-index.md` updated with SPEC-068–SPEC-074.
- [x] `v1.13.0` tag published and GitHub release visible.

## Phase 14 — `task-run` Skill Enhancement

**Target Release:** v1.14.0
**Status:** 🔒 Frozen / Complete
**Depends On:** Phase 13 complete (v1.13.0 released)

### Objectives

- Slim `task-run/SKILL.md` to ≤ 500 lines by extracting heavy procedural content into
  companion reference and template files, following the `external-references/persona-creator/`
  directory pattern.
- Add companion skills cross-references to `qa-go`, `qa-rust`, `qa-python`, `git-workflows`,
  `github-cli`, `release-publish`, and `release-prepare` where they are contextually relevant
  to the task pipeline.
- Evaluate agent personas from `agents/` for reuse; author new personas (via `persona-creator`)
  if a new subagent role would meaningfully improve orchestration.
- Add eval infrastructure so `task-run` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Activate `skill-creator` before modifying (per DEC-007 and §7.5). Rewrite
  `task-run/SKILL.md` to ≤ 500 lines. Move verbose command examples for the implement,
  verify, and commit sub-phases into reference files under `task-run/references/`.
  Add a **Companion Skills** section near the top listing:
  - `git-workflows` — branching, commit conventions, pre-merge hygiene
  - `github-cli` — PR creation, CI status, review operations
  - `qa-go` / `qa-rust` / `qa-python` — language-specific verify-phase test runners
  - `release-prepare` / `release-publish` — when the completed task triggers a release
  Version bumped to `"1.14.0"` in frontmatter.

#### Workstream B — Reference Files

Directory: `task-run/references/` (mirrors `external-references/persona-creator/references/`)

- **B1** — `task-run/references/pipeline-overview.md` — narrative description of the four
  phases (branch, implement, verify, commit), data flow between phases, confirmation pause
  contract, and stop/restart semantics. Includes decision table for when each sub-skill
  (`task-implement`, `task-verify`, `task-commit`) is invoked standalone vs. orchestrated.
- **B2** — `task-run/references/companion-skills.md` — concise catalogue of all companion
  skills: when to invoke each, which phase of the pipeline they serve, and example invocation
  patterns. Covers `git-workflows`, `github-cli`, `qa-go`, `qa-rust`, `qa-python`,
  `release-prepare`, `release-publish`.
- **B3** — `task-run/references/verify-phase-guide.md` — expand on Phase 2 (Verify):
  parallel subagent strategy for multi-suite projects, toolchain detection heuristics
  (Makefile, package.json, pyproject.toml, go.mod, Cargo.toml), and known edge cases.
- **B4** — `task-run/references/troubleshooting.md` — common failure patterns during the
  pipeline: dirty working tree on branch creation, task ID ambiguity, dependency task
  incomplete, test suite flakiness, push rejection, PR creation unavailable.

#### Workstream C — Templates

- **C1** — `task-run/templates/confirmation-pause.md` — structured template for the
  Confirmation Pause message (files changed, proposed commit, proceed prompt); annotated
  with the decision rules (yes / no / edit message).
- **C2** — `task-run/templates/final-report.md` — template for the Final Report output
  (task ID + goal, files, verification results, commit SHA, PR URL, next task).

#### Workstream D — Agent Personas

Evaluate existing agent personas in `agents/` for potential reuse in the `task-run` pipeline:

- **D1 — Evaluation:** Review `agents/git-workflows-runner.yaml` (local Git, pre-merge
  checks), `agents/gh-workflows-runner.yaml` (GitHub remote ops), `agents/quick-commit-agent.yaml`
  (commit + push delegate), and language-specific QA runners (`go-qa-runner.yaml`,
  `rust-qa-runner.yaml`, `python-qa-runner.yaml`). Assess whether any current persona
  can be delegated to during Phase 2 (Verify) or Phase 3 (Commit) without modification.
  Record assessment in `specs/decisions.md` as **DEC-028**.

- **D2 — New Persona (if warranted):** If DEC-028 concludes that a `task-run` orchestrator
  persona would provide meaningful value (e.g., a single entry-point agent that sequences
  implement → verify → commit delegation), activate `persona-creator` and author
  `agents/task-run-orchestrator.yaml`. The persona must define a strict canonical output
  schema (task result, files changed, verification status, commit SHA, PR URL, blocking
  issues) and a hard boundary on what it may and may not do (no force-push, no direct push
  to main, no auto-merge without user confirmation).

#### Workstream E — Eval Infrastructure

- **E1** — `task-run/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) run a simple Go task end-to-end,
  (2) stop at a failing verify step and report the error correctly,
  (3) present the Confirmation Pause and honor a user "no" response,
  (4) open a PR after a successful run,
  (5) handle a task with a dependency that is not yet complete,
  (6) delegate verify to a parallel subagent for a multi-suite project.
- **E2** — `task-run/evals/train.json` — trigger-training eval set (≥ 20 entries) covering
  task pipeline vocabulary.
- **E3** — `task-run/eval-viewer/` — copy shared eval-viewer pattern.
- **E4** — `task-run/scripts/validate_skill.py` — per-skill validation wrapper.
- **E5** — Update `scripts/ci-validate.sh` to include `task-run` in the eval pass.

#### Workstream F — SDD Docs Phase 14

- Update `specs/spec-index.md` with SPEC-075–SPEC-079.
- Update `specs/tasks.md` with Phase 14 tasks.
- Update `specs/validation.md` with Phase 14 validation gates.
- Update `specs/decisions.md` with DEC-028 (persona evaluation for `task-run`).
- Snapshot Phase 13 → `specs/phases/phase-13/` and rotate root files.
- Cut `v1.14.0` release.

### Target Directory Structure

```text
task-run/
├── SKILL.md                              # LLM-facing instructions, ≤ 500 lines (rewritten)
├── references/
│   ├── pipeline-overview.md              # B1
│   ├── companion-skills.md               # B2
│   ├── verify-phase-guide.md             # B3
│   └── troubleshooting.md                # B4
├── templates/
│   ├── confirmation-pause.md             # C1
│   └── final-report.md                   # C2
├── evals/
│   ├── evals.json                        # E1
│   └── train.json                        # E2
├── eval-viewer/                          # E3 (shared pattern copy)
└── scripts/
    └── validate_skill.py                 # E4
```

### Non-Goals for Phase 14

- Do **not** change the functional behavior of `task-run` — this is documentation and
  structure only.
- Do **not** add new pipeline phases or steps beyond what the current SKILL.md defines.
- Do **not** integrate a CI runner or GitHub Actions workflow specific to `task-run`.
- Do **not** change the skill's frontmatter `name` field.

### Dependencies

- Phase 13 must be complete.
- `skill-creator` must be activated before modifying `task-run/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring any new agent YAML (§7.6).
- DEC-028 (persona evaluation) must be recorded before D2 is authored.
- Workstream B must be complete before Workstream A is written, as A1 references
  the `task-run/references/` files.

### Exit Criteria

- [x] `task-run/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [x] `task-run/references/pipeline-overview.md`, `companion-skills.md`, `verify-phase-guide.md`, and `troubleshooting.md` exist.
- [x] `task-run/templates/confirmation-pause.md` and `final-report.md` exist.
- [x] Companion skills cross-references (`git-workflows`, `github-cli`, `qa-go`, `qa-rust`, `qa-python`, `release-prepare`, `release-publish`) are present in `task-run/SKILL.md`.
- [x] DEC-028 recorded in `specs/decisions.md` (persona evaluation result).
- [x] If a new persona was created: `agents/task-run-orchestrator.yaml` exists and passes `scripts/validate_agent.py`.
- [x] `task-run/evals/evals.json` contains 6 prompts.
- [x] `task-run/evals/train.json` contains ≥ 20 entries.
- [x] `scripts/ci-validate.sh` includes `task-run` in its eval pass.
- [x] `specs/decisions.md` contains DEC-028.
- [x] `specs/spec-index.md` updated with SPEC-075–SPEC-079.
- [x] `v1.14.0` tag published and GitHub release visible.

---

## Phase 15 — `task-merge` Skill Enhancement

**Target Release:** v1.15.0
**Status:** 🔒 Frozen / Complete
**Depends On:** Phase 14 complete (v1.14.0 released)

### Objectives

- Slim `task-merge/SKILL.md` to ≤ 500 lines by extracting heavy procedural content into
  companion reference and template files, following the `external-references/persona-creator/`
  directory pattern.
- Add companion skills cross-references to `qa-go`, `qa-rust`, `qa-python`, `git-workflows`,
  `github-cli`, `release-publish`, and `release-prepare`.
- **Fix the post-merge branch cleanup sequence:** After `gh pr merge --rebase --delete-branch`
  succeeds, the next step must check whether the local feature branch still exists using
  `git branch --list <branch>` (not `git branch -d <branch>`). If the branch is found
  locally, it is then deleted with `git branch -d <branch>`. This prevents an error when
  the branch was already deleted or had not been checked out locally.
- Evaluate agent personas from `agents/` for reuse; author new personas (via `persona-creator`)
  if a new subagent role would meaningfully improve the review-and-merge workflow.
- Add eval infrastructure so `task-merge` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Activate `skill-creator` before modifying (per DEC-007 and §7.5). Rewrite
  `task-merge/SKILL.md` to ≤ 500 lines. Move the full five-dimension code review
  checklist and the manual gh-unavailable fallback sequence into reference files under
  `task-merge/references/`.
  Add a **Companion Skills** section listing:
  - `git-workflows` — local rebase, branch hygiene, force-with-lease patterns
  - `github-cli` — PR status, review operations, merge strategy guidance
  - `qa-go` / `qa-rust` / `qa-python` — re-running the test suite during Phase 2 review
  - `release-prepare` / `release-publish` — when a merge triggers a release workflow
  Version bumped to `"1.15.0"` in frontmatter.

- **A2 — Post-merge branch cleanup fix (Phase 4, Step 6):** Replace the current step:
  ```bash
  git branch -d <branch>
  ```
  with the safe two-step sequence:
  ```bash
  # Check whether the local branch still exists before attempting deletion
  git branch --list <branch>
  # Only delete if the branch is present locally (non-empty output from above)
  git branch -d <branch>
  ```
  Add an inline comment: "The remote branch was already removed by `--delete-branch`;
  the local copy may or may not exist — check first to avoid a fatal error."
  This change is the normative fix; the old unconditional `git branch -d` is removed.

#### Workstream B — Reference Files

Directory: `task-merge/references/`

- **B1** — `task-merge/references/review-checklist.md` — complete five-dimension code
  review checklist (Correctness, Tests, Naming & Style, Security, Architecture & Alignment)
  with scoring guide (✅ / ⚠️ / ❌), blocking rules, and example findings for each dimension.
- **B2** — `task-merge/references/merge-strategies.md` — rebase vs. merge vs. squash trade-offs,
  when to use `--force-with-lease`, GitHub Enterprise merge recording semantics, and the
  manual fallback sequence for when `gh` is unavailable.
- **B3** — `task-merge/references/companion-skills.md` — concise catalogue of companion
  skills: `git-workflows`, `github-cli`, `qa-go`, `qa-rust`, `qa-python`, `release-prepare`,
  `release-publish`, with usage patterns for each.
- **B4** — `task-merge/references/troubleshooting.md` — common failure patterns: rebase
  conflicts, `--force-with-lease` rejection, `gh` unavailable, local branch already deleted,
  PR not found, GHE records PR as closed vs. merged.

#### Workstream C — Templates

- **C1** — `task-merge/templates/review-report.md` — structured template for Phase 3
  review report output (five-dimension results, overall verdict, proceed prompt).
- **C2** — `task-merge/templates/final-report.md` — template for Phase 5 final report
  (branch merged, strategy, PR status, commits landed, branch cleanup, next step).

#### Workstream D — Agent Personas

- **D1 — Evaluation:** Review `agents/git-workflows-runner.yaml` (local Git, pre-merge
  checks) and `agents/gh-workflows-runner.yaml` (GitHub remote ops, PR status). Assess
  whether the merge review and/or merge execution steps can delegate to existing personas.
  Record assessment in `specs/decisions.md` as **DEC-029**.

- **D2 — New Persona (if warranted):** If DEC-029 concludes that a `task-merge` reviewer
  persona provides value, activate `persona-creator` and author
  `agents/task-merge-reviewer.yaml`. The persona must accept a branch name and PR number,
  run the five-dimension review, return a structured verdict (approved / needs-changes /
  blocked), and must never auto-merge.

#### Workstream E — Eval Infrastructure

- **E1** — `task-merge/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) review a clean diff and return APPROVED,
  (2) block merge due to a hardcoded secret found in Phase 2d (Security),
  (3) handle a rebase conflict correctly (stop, display files, wait),
  (4) succeed when the local branch was already deleted before step 6 cleanup,
  (5) fall back to the manual sequence when `gh` is unavailable,
  (6) confirm PR state as Merged via `gh pr view` in Phase 5.
- **E2** — `task-merge/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **E3** — `task-merge/eval-viewer/` — copy shared eval-viewer pattern.
- **E4** — `task-merge/scripts/validate_skill.py` — per-skill validation wrapper.
- **E5** — Update `scripts/ci-validate.sh` to include `task-merge` in the eval pass.

#### Workstream F — SDD Docs Phase 15

- Update `specs/spec-index.md` with SPEC-080–SPEC-084.
- Update `specs/tasks.md` with Phase 15 tasks.
- Update `specs/validation.md` with Phase 15 validation gates.
- Update `specs/decisions.md` with DEC-029 (persona evaluation for `task-merge`).
- Snapshot Phase 14 → `specs/phases/phase-14/` and rotate root files.
- Cut `v1.15.0` release.

### Target Directory Structure

```text
task-merge/
├── SKILL.md                              # LLM-facing instructions, ≤ 500 lines (rewritten)
├── references/
│   ├── review-checklist.md               # B1
│   ├── merge-strategies.md               # B2
│   ├── companion-skills.md               # B3
│   └── troubleshooting.md                # B4
├── templates/
│   ├── review-report.md                  # C1
│   └── final-report.md                   # C2
├── evals/
│   ├── evals.json                        # E1
│   └── train.json                        # E2
├── eval-viewer/                          # E3 (shared pattern copy)
└── scripts/
    └── validate_skill.py                 # E4
```

### Non-Goals for Phase 15

- Do **not** add support for squash-merge or fast-forward merge as defaults — rebase
  remains the mandated merge strategy.
- Do **not** add GitHub Actions CI integration specific to `task-merge`.
- Do **not** change the skill's frontmatter `name` field.
- Do **not** change the fundamental Phase 1–5 pipeline structure.

### Dependencies

- Phase 14 must be complete.
- `skill-creator` must be activated before modifying `task-merge/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring any new agent YAML (§7.6).
- DEC-029 (persona evaluation) must be recorded before D2 is authored.
- Workstream B and the A2 fix must both be complete before Workstream A (A1) finalises,
  as the rewrite must incorporate the branch-cleanup fix.

### Exit Criteria

- [x] `task-merge/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`. *(239 lines)*
- [x] Phase 4 Step 7 uses `git branch --list <branch>` to check existence before `git branch -d <branch>`.
- [x] `task-merge/references/review-checklist.md`, `merge-strategies.md`, `companion-skills.md`, and `troubleshooting.md` exist.
- [x] `task-merge/templates/review-report.md` and `final-report.md` exist.
- [x] Companion skills cross-references are present in `task-merge/SKILL.md`.
- [x] DEC-029 recorded in `specs/decisions.md`.
- [x] If a new persona was created: `agents/task-merge-reviewer.yaml` exists and passes `scripts/validate_agent.py`. *(N/A — DEC-029 concluded no new persona needed)*
- [x] `task-merge/evals/evals.json` contains 6 prompts including a local-branch-already-deleted scenario.
- [x] `task-merge/evals/train.json` contains ≥ 20 entries. *(30 entries)*
- [x] `scripts/ci-validate.sh` includes `task-merge` in its eval pass.
- [x] `specs/decisions.md` contains DEC-029.
- [x] `specs/spec-index.md` updated with SPEC-080–SPEC-084.
- [x] `v1.15.0` tag published and GitHub release visible.

---

## Phase 16 — `task-commit` Skill Enhancement

**Target Release:** v1.16.0
**Status:** 🔒 Frozen / Complete
**Depends On:** Phase 15 complete (v1.15.0 released)

### Objectives

- Slim `task-commit/SKILL.md` to ≤ 500 lines by extracting supporting content into
  companion reference and template files, following the `external-references/persona-creator/`
  directory pattern.
- Add companion skills cross-references to `qa-go`, `qa-rust`, `qa-python`, `git-workflows`,
  `github-cli`, `release-publish`, and `release-prepare`.
- Evaluate agent personas from `agents/` for reuse; author new personas (via `persona-creator`)
  if a subagent role would meaningfully improve the commit workflow.
- Add eval infrastructure so `task-commit` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Activate `skill-creator` before modifying (per DEC-007 and §7.5). Rewrite
  `task-commit/SKILL.md` to ≤ 500 lines. Move the commit message format guide and PR
  body template into reference/template files. Keep the nine steps lean and
  cross-reference companion files for additional detail.
  Add a **Companion Skills** section listing:
  - `git-workflows` — commit message conventions, branch strategy, push troubleshooting
  - `github-cli` — PR creation, base branch detection, PR body construction
  - `qa-go` / `qa-rust` / `qa-python` — re-confirming verification passed before commit
  - `release-prepare` / `release-publish` — when the commit feeds a release
  Version bumped to `"1.16.0"` in frontmatter.

#### Workstream B — Reference Files

Directory: `task-commit/references/`

- **B1** — `task-commit/references/commit-message-guide.md` — conventional commit format
  reference: type taxonomy, scope guidelines, subject-line rules, body/footer conventions,
  cross-referencing `git-workflows/reference/commits.md` as the upstream authoritative source.
- **B2** — `task-commit/references/pr-creation-guide.md` — PR body structure, base branch
  detection (`git branch -r | grep -E 'origin/main|origin/master'`), `create_pull_request`
  tool vs. `gh pr create` fallback, and cross-reference to `github-cli` skill.
- **B3** — `task-commit/references/companion-skills.md` — concise catalogue of companion
  skills with invocation patterns.
- **B4** — `task-commit/references/troubleshooting.md` — common failures: no upstream set,
  non-fast-forward push rejection, PR creation unavailable, unexpected files in diff.

#### Workstream C — Templates

- **C1** — `task-commit/templates/commit-message.md` — annotated commit message template
  (cross-references `git-workflows/templates/commit-message.txt` as upstream source).
- **C2** — `task-commit/templates/pr-body.md` — template for the pull request body
  (task ID, goal, summary of changes, verification status link).

#### Workstream D — Agent Personas

- **D1 — Evaluation:** Review `agents/quick-commit-agent.yaml` (headless commit + push
  delegate) and `agents/git-workflows-runner.yaml` (local Git hygiene). Assess whether
  `task-commit` can delegate its commit + push steps to `quick-commit-agent` or
  `git-workflows-runner` without duplication. Record in `specs/decisions.md` as **DEC-030**.

- **D2 — New Persona (if warranted):** If DEC-030 concludes that a `task-commit` specific
  persona is needed (e.g., one that handles the full nine-step workflow including PR
  creation), activate `persona-creator` and author `agents/task-commit-agent.yaml`.

#### Workstream E — Eval Infrastructure

- **E1** — `task-commit/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) commit and push on a clean feature branch,
  (2) flag unexpected files in the diff and wait for user input,
  (3) create a PR via `create_pull_request` tool,
  (4) fall back to `gh pr create` when the tool is unavailable,
  (5) detect that `task-verify` has not been run and stop,
  (6) handle a push rejection (no upstream set) by retrying with `--set-upstream`.
- **E2** — `task-commit/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **E3** — `task-commit/eval-viewer/` — copy shared eval-viewer pattern.
- **E4** — `task-commit/scripts/validate_skill.py` — per-skill validation wrapper.
- **E5** — Update `scripts/ci-validate.sh` to include `task-commit` in the eval pass.

#### Workstream F — SDD Docs Phase 16

- Update `specs/spec-index.md` with SPEC-085–SPEC-089.
- Update `specs/tasks.md` with Phase 16 tasks.
- Update `specs/validation.md` with Phase 16 validation gates.
- Update `specs/decisions.md` with DEC-030 (persona evaluation for `task-commit`).
- Snapshot Phase 15 → `specs/phases/phase-15/` and rotate root files.
- Cut `v1.16.0` release.

### Target Directory Structure

```text
task-commit/
├── SKILL.md                              # LLM-facing instructions, ≤ 500 lines (rewritten)
├── references/
│   ├── commit-message-guide.md           # B1
│   ├── pr-creation-guide.md              # B2
│   ├── companion-skills.md               # B3
│   └── troubleshooting.md                # B4
├── templates/
│   ├── commit-message.md                 # C1
│   └── pr-body.md                        # C2
├── evals/
│   ├── evals.json                        # E1
│   └── train.json                        # E2
├── eval-viewer/                          # E3 (shared pattern copy)
└── scripts/
    └── validate_skill.py                 # E4
```

### Non-Goals for Phase 16

- Do **not** change the nine-step commit workflow structure.
- Do **not** integrate a CI runner specific to `task-commit`.
- Do **not** change the skill's frontmatter `name` field.
- Do **not** duplicate `git-workflows/reference/commits.md` — cross-reference it instead.

### Dependencies

- Phase 15 must be complete.
- `skill-creator` must be activated before modifying `task-commit/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring any new agent YAML (§7.6).
- DEC-030 (persona evaluation) must be recorded before D2 is authored.
- `git-workflows/reference/commits.md` must exist (delivered in Phase 13) before B1 is written.

### Exit Criteria

- [x] `task-commit/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [x] `task-commit/references/commit-message-guide.md`, `pr-creation-guide.md`, `companion-skills.md`, and `troubleshooting.md` exist.
- [x] `task-commit/templates/commit-message.md` and `pr-body.md` exist.
- [x] Companion skills cross-references are present in `task-commit/SKILL.md`.
- [x] DEC-030 recorded in `specs/decisions.md`.
- [x] If a new persona was created: `agents/task-commit-agent.yaml` exists and passes `scripts/validate_agent.py`. *(N/A — DEC-030 concluded no new persona needed)*
- [x] `task-commit/evals/evals.json` contains 6 prompts.
- [x] `task-commit/evals/train.json` contains ≥ 20 entries.
- [x] `task-commit/eval-viewer/` directory exists and mirrors the shared eval-viewer pattern.
- [x] `scripts/ci-validate.sh` includes `task-commit` in its eval pass.
- [x] `specs/decisions.md` contains DEC-030.
- [x] `specs/spec-index.md` updated with SPEC-085–SPEC-089.
- [x] `v1.16.0` tag published and GitHub release visible.

---

## Phase 17 — `task-implement` Skill Enhancement

**Target Release:** v1.17.0
**Status:** 🔲 Planned
**Depends On:** Phase 16 complete (v1.16.0 released)

### Objectives

- Slim `task-implement/SKILL.md` to ≤ 500 lines by extracting supporting content into
  companion reference files, following the `external-references/persona-creator/` directory
  pattern.
- Add companion skills cross-references to `qa-go`, `qa-rust`, `qa-python`, `git-workflows`,
  `github-cli`, `release-publish`, and `release-prepare`.
- Evaluate agent personas from `agents/` for reuse; author new personas (via `persona-creator`)
  if a subagent role would meaningfully improve the implementation workflow.
- Add eval infrastructure so `task-implement` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Activate `skill-creator` before modifying (per DEC-007 and §7.5). Rewrite
  `task-implement/SKILL.md` to ≤ 500 lines. Move the detailed step-by-step tool selection
  guidance and dependency checking heuristics to reference files.
  Add a **Companion Skills** section listing:
  - `git-workflows` — branch strategy, commit conventions (referenced at report time)
  - `github-cli` — PR context for dependency look-up
  - `qa-go` / `qa-rust` / `qa-python` — running per-step verification commands
  - `release-prepare` / `release-publish` — when the implemented task feeds a release
  Version bumped to `"1.17.0"` in frontmatter.

#### Workstream B — Reference Files

Directory: `task-implement/references/`

- **B1** — `task-implement/references/implementation-guide.md` — detailed tool-selection
  guide: when to use `apply_diff` vs `search_and_replace` vs `write_file`, how to read
  context before writing, minimal-change discipline, and deviation reporting.
- **B2** — `task-implement/references/dependency-checking.md` — how to evaluate task
  Dependencies fields, how to detect incomplete predecessor tasks, and escalation paths.
- **B3** — `task-implement/references/companion-skills.md` — catalogue of companion skills
  with invocation patterns for each phase of implementation.
- **B4** — `task-implement/references/troubleshooting.md` — common failures: task ID not
  found, spec file missing, dependency task incomplete, unexpected file state, step
  verification failure.

#### Workstream C — Templates

- **C1** — `task-implement/templates/todo-list.md` — annotated example of a task todo list
  structure (`[-]` / `[x]` convention, one item per task step, final `Run verification` item).
- **C2** — `task-implement/templates/completion-report.md` — template for the Step 6
  completion report (files created/modified, verification output, deviations, next step).

#### Workstream D — Agent Personas

- **D1 — Evaluation:** Review all existing `agents/` personas for relevance to the
  implementation workflow. Specifically assess whether `agents/sdd-snapshot-agent.yaml` or
  `agents/sdd-status-analyzer.yaml` could be used to read task state or dependency status.
  Record in `specs/decisions.md` as **DEC-031**.

- **D2 — New Persona (if warranted):** If DEC-031 concludes that an implementation assistant
  persona would add value (e.g., a headless agent that reads a task block and returns a
  structured implementation plan with file list, steps, and expected verification commands),
  activate `persona-creator` and author `agents/task-implement-assistant.yaml`.

#### Workstream E — Eval Infrastructure

- **E1** — `task-implement/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) locate a task by ID and implement all steps,
  (2) stop when a dependency task is incomplete and name the blocking task,
  (3) read a target file before editing (never overwrite blind),
  (4) apply a minimal change (no unrelated refactoring),
  (5) mark each step `[-]` then `[x]` correctly in the todo list,
  (6) run verification commands and report a failure with diagnosis.
- **E2** — `task-implement/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **E3** — `task-implement/eval-viewer/` — copy shared eval-viewer pattern.
- **E4** — `task-implement/scripts/validate_skill.py` — per-skill validation wrapper.
- **E5** — Update `scripts/ci-validate.sh` to include `task-implement` in the eval pass.

#### Workstream F — SDD Docs Phase 17

- Update `specs/spec-index.md` with SPEC-090–SPEC-094.
- Update `specs/tasks.md` with Phase 17 tasks.
- Update `specs/validation.md` with Phase 17 validation gates.
- Update `specs/decisions.md` with DEC-031 (persona evaluation for `task-implement`).
- Snapshot Phase 16 → `specs/phases/phase-16/` and rotate root files.
- Cut `v1.17.0` release.

### Target Directory Structure

```text
task-implement/
├── SKILL.md                              # LLM-facing instructions, ≤ 500 lines (rewritten)
├── references/
│   ├── implementation-guide.md           # B1
│   ├── dependency-checking.md            # B2
│   ├── companion-skills.md               # B3
│   └── troubleshooting.md                # B4
├── templates/
│   ├── todo-list.md                      # C1
│   └── completion-report.md              # C2
├── evals/
│   ├── evals.json                        # E1
│   └── train.json                        # E2
├── eval-viewer/                          # E3 (shared pattern copy)
└── scripts/
    └── validate_skill.py                 # E4
```

### Non-Goals for Phase 17

- Do **not** change the six-step implementation workflow structure.
- Do **not** add language-specific code generation logic — keep `task-implement` language-agnostic.
- Do **not** integrate a CI runner specific to `task-implement`.
- Do **not** change the skill's frontmatter `name` field.

### Dependencies

- Phase 16 must be complete.
- `skill-creator` must be activated before modifying `task-implement/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring any new agent YAML (§7.6).
- DEC-031 (persona evaluation) must be recorded before D2 is authored.

### Exit Criteria

- [ ] `task-implement/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [ ] `task-implement/references/implementation-guide.md`, `dependency-checking.md`, `companion-skills.md`, and `troubleshooting.md` exist.
- [ ] `task-implement/templates/todo-list.md` and `completion-report.md` exist.
- [ ] Companion skills cross-references are present in `task-implement/SKILL.md`.
- [ ] DEC-031 recorded in `specs/decisions.md`.
- [ ] If a new persona was created: `agents/task-implement-assistant.yaml` exists and passes `scripts/validate_agent.py`.
- [ ] `task-implement/evals/evals.json` contains 6 prompts.
- [ ] `task-implement/evals/train.json` contains ≥ 20 entries.
- [ ] `scripts/ci-validate.sh` includes `task-implement` in its eval pass.
- [ ] `specs/decisions.md` contains DEC-031.
- [ ] `specs/spec-index.md` updated with SPEC-090–SPEC-094.
- [ ] `v1.17.0` tag published and GitHub release visible.

---

## Phase 18 — `task-verify` Skill Enhancement

**Target Release:** v1.18.0
**Status:** 🔲 Planned
**Depends On:** Phase 17 complete (v1.17.0 released)

### Objectives

- Slim `task-verify/SKILL.md` to ≤ 500 lines by extracting supporting content into
  companion reference files, following the `external-references/persona-creator/` directory
  pattern.
- Add companion skills cross-references to `qa-go`, `qa-rust`, `qa-python`, `git-workflows`,
  `github-cli`, `release-publish`, and `release-prepare`.
- Evaluate agent personas from `agents/` for reuse; author new personas (via `persona-creator`)
  if a subagent role would meaningfully improve the verification workflow. The language-specific
  QA runner personas (`go-qa-runner`, `rust-qa-runner`, `python-qa-runner`) are prime candidates
  for delegation from the verify phase.
- Add eval infrastructure so `task-verify` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Activate `skill-creator` before modifying (per DEC-007 and §7.5). Rewrite
  `task-verify/SKILL.md` to ≤ 500 lines. Move the toolchain detection heuristics and
  verbose command examples into reference files.
  Add a **Companion Skills** section listing:
  - `qa-go` — delegate Go test and vet runs; spawn `go-qa-runner` for parallel execution
  - `qa-rust` — delegate Cargo test and Clippy runs; spawn `rust-qa-runner`
  - `qa-python` — delegate pytest and ruff runs; spawn `python-qa-runner`
  - `git-workflows` — pre-merge hygiene checks alongside verify
  - `github-cli` — check CI workflow run status as a verify gate
  - `release-prepare` / `release-publish` — when verify is a release pre-flight
  Version bumped to `"1.18.0"` in frontmatter.

#### Workstream B — Reference Files

Directory: `task-verify/references/`

- **B1** — `task-verify/references/toolchain-detection.md` — heuristics for identifying
  the project's test toolchain: Makefile targets, `package.json` scripts, `pyproject.toml`
  tool sections, `go.mod` presence, `Cargo.toml` presence, fallback order, and how to
  report ambiguity.
- **B2** — `task-verify/references/parallel-verification.md` — strategy for spawning
  independent test suites as parallel subagents: which test targets can safely run in
  parallel, how to collect results, fail-fast semantics, and integration with QA runner
  agents (`go-qa-runner`, `rust-qa-runner`, `python-qa-runner`).
- **B3** — `task-verify/references/companion-skills.md` — catalogue of companion skills
  with invocation patterns: when to invoke each QA runner agent, when to use `github-cli`
  for CI status, and when `release-prepare` verification applies.
- **B4** — `task-verify/references/troubleshooting.md` — common failures: missing expected
  files, test command not found, flaky tests, partial test suite failure, coverage delta
  reporting, lint/vet failures vs. test failures.

#### Workstream C — Templates

- **C1** — `task-verify/templates/verification-report.md` — template for the Step 5
  verification report (per-command ✅ / ❌, full suite result, lint result, failure
  details with file path and line number, coverage delta, readiness conclusion).

#### Workstream D — Agent Personas

- **D1 — Evaluation:** Assess whether the existing language-specific QA runner personas
  (`agents/go-qa-runner.yaml`, `agents/rust-qa-runner.yaml`, `agents/python-qa-runner.yaml`)
  can be directly delegated to from the `task-verify` Phase 4 step (Broader Test Suite).
  Also assess `agents/git-workflows-runner.yaml` for pre-verify branch hygiene.
  Record in `specs/decisions.md` as **DEC-032**.

- **D2 — New Persona (if warranted):** If DEC-032 concludes that a language-agnostic
  verification coordinator persona would provide value — one that detects the toolchain
  and dispatches to the appropriate QA runner — activate `persona-creator` and author
  `agents/task-verify-coordinator.yaml`. The persona must accept a repository path,
  detect the active toolchain, delegate to the appropriate QA runner agent, and return
  a consolidated structured verification report.

#### Workstream E — Eval Infrastructure

- **E1** — `task-verify/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) verify a Go task with passing tests,
  (2) detect a missing expected file and stop with a clear report,
  (3) run a task verification command that fails and diagnose the error,
  (4) detect the toolchain from `pyproject.toml` and run the correct commands,
  (5) spawn parallel subagents for independent test suites,
  (6) report a coverage delta when the test runner provides it.
- **E2** — `task-verify/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **E3** — `task-verify/eval-viewer/` — copy shared eval-viewer pattern.
- **E4** — `task-verify/scripts/validate_skill.py` — per-skill validation wrapper.
- **E5** — Update `scripts/ci-validate.sh` to include `task-verify` in the eval pass.

#### Workstream F — SDD Docs Phase 18

- Update `specs/spec-index.md` with SPEC-095–SPEC-099.
- Update `specs/tasks.md` with Phase 18 tasks.
- Update `specs/validation.md` with Phase 18 validation gates.
- Update `specs/decisions.md` with DEC-032 (persona evaluation for `task-verify`).
- Snapshot Phase 17 → `specs/phases/phase-17/` and rotate root files.
- Cut `v1.18.0` release.

### Target Directory Structure

```text
task-verify/
├── SKILL.md                              # LLM-facing instructions, ≤ 500 lines (rewritten)
├── references/
│   ├── toolchain-detection.md            # B1
│   ├── parallel-verification.md          # B2
│   ├── companion-skills.md               # B3
│   └── troubleshooting.md                # B4
├── templates/
│   └── verification-report.md            # C1
├── evals/
│   ├── evals.json                        # E1
│   └── train.json                        # E2
├── eval-viewer/                          # E3 (shared pattern copy)
└── scripts/
    └── validate_skill.py                 # E4
```

### Non-Goals for Phase 18

- Do **not** change the five-step verification workflow structure.
- Do **not** add language-specific QA logic inline — delegate to QA skill companions instead.
- Do **not** integrate a CI runner specific to `task-verify`.
- Do **not** change the skill's frontmatter `name` field.

### Dependencies

- Phase 17 must be complete.
- `skill-creator` must be activated before modifying `task-verify/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring any new agent YAML (§7.6).
- DEC-032 (persona evaluation) must be recorded before D2 is authored.
- Phase 10, 11, and 12 QA runner agents (`go-qa-runner.yaml`, `rust-qa-runner.yaml`,
  `python-qa-runner.yaml`) must exist (already delivered) for D1 evaluation and D2 authoring.

### Exit Criteria

- [ ] `task-verify/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [ ] `task-verify/references/toolchain-detection.md`, `parallel-verification.md`, `companion-skills.md`, and `troubleshooting.md` exist.
- [ ] `task-verify/templates/verification-report.md` exists.
- [ ] Companion skills cross-references (`qa-go`, `qa-rust`, `qa-python`, `git-workflows`, `github-cli`, `release-prepare`, `release-publish`) are present in `task-verify/SKILL.md`.
- [ ] DEC-032 recorded in `specs/decisions.md`.
- [ ] If a new persona was created: `agents/task-verify-coordinator.yaml` exists and passes `scripts/validate_agent.py`.
- [ ] `task-verify/evals/evals.json` contains 6 prompts.
- [ ] `task-verify/evals/train.json` contains ≥ 20 entries.
- [ ] `scripts/ci-validate.sh` includes `task-verify` in its eval pass.
- [ ] `specs/decisions.md` contains DEC-032.
- [ ] `specs/spec-index.md` updated with SPEC-095–SPEC-099.
- [ ] `v1.18.0` tag published and GitHub release visible.
