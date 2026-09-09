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

### Phase Dependencies

- Phase 2 depends on Phase 1: the version-sync script must be proven correct locally before
  being wired into GitHub Actions.
- Phase 3 depends on Phase 2: the CI/CD scripts and install scripts must be complete before
  the script modernization workstream refactors them.
- Phase 4 depends on Phase 3: skill SKILL.md enhancements must be complete before eval sets
  can be written against the stabilized content.
- Phase 5 depends on Phase 4: new skills must pass the eval infrastructure before shipping.
- Phase 6 depends on Phase 5: new skills, agent personas, and workflows must pass the eval infrastructure before enhancing the release skills.
- Phase 7 depends on Phase 6: release skill `references/` subdirectories must be complete
  before eval sets can be written and CI validation added.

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

## Phase 7 — CHANGELOG Format Enforcement & Release Skill Eval Infrastructure

**Target Release:** v1.7.0
**Status:** ✅ Complete 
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

---