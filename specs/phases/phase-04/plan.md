# SDD Workflow Skills — Multi-Phase Roadmap

## Roadmap Overview

| Phase | Title | Status | Version Range |
|-------|-------|--------|---------------|
| Phase 1 | Skill Metadata Audit & Version Automation | ✅ Complete | v1.0.0 → v1.1.0 |
| Phase 2 | CI/CD Integration, Install Scripts & Skill Distribution | ✅ Complete | v1.1.0 → v1.2.0 |
| Phase 3 | Script Modernization & Skill Enhancement | ✅ Complete | v1.2.0 → v1.3.0 |
| Phase 4 | Eval Infrastructure & Skill Quality Validation | ✅ Complete | v1.3.0 → v1.4.0 |

### Phase Dependencies

- Phase 2 depends on Phase 1: the version-sync script must be proven correct locally before
  being wired into GitHub Actions.
- Phase 3 depends on Phase 2: the CI/CD scripts and install scripts must be complete before
  the script modernization workstream refactors them.
- Phase 4 depends on Phase 3: skill SKILL.md enhancements must be complete before eval sets
  can be written against the stabilized content.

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

## Phase 4 — Eval Infrastructure & Skill Quality Validation

**Target Release:** v1.4.0
**Status:** ✅ Complete 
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

---