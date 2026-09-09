# SDD Workflow Skills — Multi-Phase Roadmap

## Roadmap Overview

| Phase | Title | Status | Version Range |
|-------|-------|--------|---------------|
| Phase 1 | Skill Metadata Audit & Version Automation | ✅ Complete | v1.0.0 → v1.1.0 |
| Phase 2 | CI/CD Integration, Install Scripts & Skill Distribution | ✅ Complete | v1.1.0 → v1.2.0 |
| Phase 3 | Script Modernization & Skill Enhancement | ✅ Complete | v1.2.0 → v1.3.0 |

### Phase Dependencies

- Phase 2 depends on Phase 1: the version-sync script must be proven correct locally before
  being wired into GitHub Actions.
- Phase 3 depends on Phase 2: the CI/CD scripts and install scripts must be complete before
  the script modernization workstream refactors them.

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

## Phase 3 — Script Modernization & Skill Enhancement

**Target Release:** v1.3.0
**Status:** ✅ Complete 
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

---