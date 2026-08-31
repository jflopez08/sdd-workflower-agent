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

