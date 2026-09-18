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
| Phase 13 | `git-workflows` Skill Enhancement | ✅ Complete | v1.12.0 → v1.13.0 |
| Phase 14 | `task-run` Skill Enhancement | ✅ Complete | v1.13.0 → v1.14.0 |
| Phase 15 | `task-merge` Skill Enhancement | ✅ Complete | v1.14.0 → v1.15.0 |
| Phase 16 | `task-commit` Skill Enhancement | ✅ Complete | v1.15.0 → v1.16.0 |
| Phase 17 | `task-implement` Skill Enhancement | ✅ Complete | v1.16.0 → v1.17.0 |
| Phase 18 | `task-verify` Skill Enhancement | ✅ Complete | v1.17.0 → v1.18.0 |
| Phase 19 | `sdd-docs` Skill Enhancement | ✅ Complete | v1.18.0 → v1.18.1 |
| Phase 20 | `sdd-plan-next-phase` Skill Enhancement | ✅ Complete | v1.18.1 → v1.18.2 |
| Phase 21 | `sdd-populate-tasks` Skill Enhancement | ✅ Complete | v1.18.2 → v1.18.3 |
| Phase 22 | `sdd-validate` Skill Enhancement | ✅ Complete | v1.18.3 → v1.18.4 |
| Phase 23 | `status-sdd` → `sdd-status` Rename & Enhancement | ✅ Complete | v1.18.4 → v1.18.5 |

### Phase Dependencies

- Phase 2 depends on Phase 1: the version-sync script must be proven correct locally before
  being wired into GitHub Actions.
- Phase 3 depends on Phase 2: the CI/CD scripts and install scripts must be complete before
  the script modernization workstream refactors them.
- Phase 4 depends on Phase 3: skill SKILL.md enhancements must be complete before eval sets
  can be written against the stabilized content.
- Phase 5 depends on Phase 4: new skills must pass the eval infrastructure before shipping.
- Phase 6 depends on Phase 5: new skills, agent personas and workflows must pass the eval infrastructure before enhancing the release skills.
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
- Phase 19 depends on Phase 18: Phase 18 must be complete (v1.18.0 released) before Phase 19
  work begins.
- Phase 20 depends on Phase 19: Phase 19 must be complete (v1.18.1 released) before Phase 20
  work begins.
- Phase 21 depends on Phase 20: Phase 20 must be complete (v1.18.2 released) before Phase 21
  work begins.
- Phase 22 depends on Phase 21: Phase 21 must be complete (v1.18.3 released) before Phase 22
  work begins.
- Phase 23 depends on Phase 22: Phase 22 must be complete (v1.18.4 released) before Phase 23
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

## Phase 23 — `status-sdd` → `sdd-status` Rename & Enhancement

**Target Release:** v1.18.5
**Status:** ✅ Complete
**Depends On:** Phase 22 complete (v1.18.4 released)

### Objectives

- **Cosmetic rename:** Rename the skill directory from `status-sdd/` to `sdd-status/` and
  update the `name` field in `SKILL.md` from `status-sdd` to `sdd-status`. Update all
  cross-references across the repository.
- Enrich `sdd-status/SKILL.md` with supporting files and directories following the
  `external-references/persona-creator/` pattern (references, templates, evals, scripts,
  eval-viewer).
- Add a **Companion Skills** section to `sdd-status/SKILL.md` listing `git-workflows`
  and `github-cli` as companion skills, plus the agent personas `git-workflows-runner` and
  `gh-workflows-runner` as delegatable subagents.
- Activate `skill-creator` before any SKILL.md modification (per DEC-007 and §7.5).
- Evaluate existing agent personas from `agents/` for reuse in the sdd-status workflow;
  author new personas via `persona-creator` only if a new subagent role would add value.
- Add eval infrastructure so `sdd-status` participates in the CI eval gate.

### Deliverables

#### Workstream A — Rename

- **A0** — Rename `status-sdd/` directory to `sdd-status/`. Update the `name` field in
  `sdd-status/SKILL.md` from `status-sdd` to `sdd-status`. Update the `description`
  field's trigger phrases accordingly (replace `"/status-sdd"` with `"/sdd-status"`).
  Grep the entire repository for references to `status-sdd` and update all occurrences:
  - `specs/spec-index.md` (SPEC-003 path and display name)
  - `specs/plan.md` (Roadmap Overview table, any inline references)
  - `specs/decisions.md` (any references)
  - `specs/constitution.md` (any references)
  - `install.sh` / `install.ps1` (skill directory listings)
  - Any other cross-reference files (README.md, CONTRIBUTING.md, etc.)
  Record the rename decision in `specs/decisions.md` as **DEC-037**.

#### Workstream B — SKILL.md Rewrite

- **B1** — Activate `skill-creator` before modifying (per DEC-007 and §7.5). Update
  `sdd-status/SKILL.md` to:
  - Add a **Companion Skills** section listing:
    - `git-workflows` — commit conventions and branch hygiene for status commits
    - `github-cli` — pushing status commits to remote and checking CI
    - Agent personas: `git-workflows-runner` (local Git delegate) and `gh-workflows-runner`
      (GitHub remote ops delegate)
  - Cross-reference new reference files under `sdd-status/references/`.
  - Version bumped to `"1.18.5"` in frontmatter.

#### Workstream C — Reference Files

Directory: `sdd-status/references/` (migrated from `status-sdd/references/`; extend as needed)

- **C1** — `sdd-status/references/companion-skills.md` — concise catalogue of companion
  skills and personas: `git-workflows`, `github-cli`, `git-workflows-runner`,
  `gh-workflows-runner` — when each is relevant to status update workflows.
- **C2** — `sdd-status/references/status-commit-guide.md` — normative guide for what a
  status commit should include: which files to stage, commit message format, when to push
  vs. defer, CHANGELOG.md update rules, and when a status commit triggers a release.
- **C3** — `sdd-status/references/troubleshooting.md` — common failures: nothing to commit,
  tasks.md not updated before status run, CHANGELOG.md conflict, push rejected (no upstream).

#### Workstream D — Templates

- **D1** — `sdd-status/templates/status-commit-message.md` — annotated template for the
  status commit message: conventional commit format, body describing what was updated, and
  trailer lines (task IDs, phase reference).
- **D2** — `sdd-status/templates/status-report.md` — template for the in-chat status
  summary shown before committing: files changed, task states updated, CHANGELOG entry added.

#### Workstream E — Agent Personas

- **E1 — Evaluation:** Review existing `agents/` personas for relevance to the sdd-status
  workflow. Assess whether `agents/git-workflows-runner.yaml` and
  `agents/gh-workflows-runner.yaml` can be directly delegated to for the commit and push
  steps. Record assessment in `specs/decisions.md` as **DEC-038**.

- **E2 — New Persona (if warranted):** If DEC-038 concludes that a status-commit agent
  adds value, activate `persona-creator` and author the appropriate YAML under `agents/`.

#### Workstream F — Eval Infrastructure

- **F1** — `sdd-status/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) commit an in-progress status update with the correct commit message format,
  (2) update `tasks.md` task states before committing,
  (3) add a CHANGELOG.md entry as part of the status commit,
  (4) delegate the commit to `git-workflows-runner`,
  (5) refuse to commit when there are no staged changes,
  (6) handle a push rejection by retrying with `--set-upstream`.
- **F2** — `sdd-status/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **F3** — `sdd-status/eval-viewer/` — copy shared eval-viewer pattern (migrating existing
  `status-sdd/evals/` content if present).
- **F4** — `sdd-status/scripts/validate_skill.py` — per-skill validation wrapper (migrating
  from `status-sdd/scripts/` if present).
- **F5** — Update `scripts/ci-validate.sh` to reference `sdd-status` (replacing `status-sdd`).

#### Workstream G — SDD Docs Phase 23

- Update `specs/spec-index.md` with SPEC-120–SPEC-124; update SPEC-003 path reference.
- Update `specs/tasks.md` with Phase 23 tasks.
- Update `specs/validation.md` with Phase 23 validation gates.
- Update `specs/decisions.md` with DEC-037 (rename decision) and DEC-038 (persona evaluation).
- Cut `v1.18.5` release.

### Target Directory Structure

```text
sdd-status/                               # renamed from status-sdd/
├── SKILL.md                              # name: sdd-status (updated, B1)
├── references/
│   ├── <migrated existing files>         # unchanged content, migrated path
│   ├── companion-skills.md               # C1 (new)
│   ├── status-commit-guide.md            # C2 (new)
│   └── troubleshooting.md                # C3 (new)
├── templates/
│   ├── status-commit-message.md          # D1 (new)
│   └── status-report.md                  # D2 (new)
├── evals/
│   ├── evals.json                        # F1
│   └── train.json                        # F2
├── eval-viewer/                          # F3 (shared pattern copy)
└── scripts/
    └── validate_skill.py                 # F4
```

### Non-Goals for Phase 23

- Do **not** change the functional behavior of the status update workflow — this is a
  rename, enrichment, and documentation phase only.
- Do **not** add new pipeline steps beyond what the current SKILL.md defines.
- Do **not** integrate a CI runner specific to `sdd-status`.

### Dependencies

- Phase 22 must be complete.
- `skill-creator` must be activated before modifying `sdd-status/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring any new agent YAML (§7.6).
- Workstream A (rename) must be complete before all other workstreams.
- DEC-037 (rename decision) must be recorded before A0 is executed.
- DEC-038 (persona evaluation) must be recorded before E2 is authored.
- Workstream C must be complete before Workstream B, as B1 cross-references the new
  reference files.

### Exit Criteria

- [x] `status-sdd/` directory no longer exists; `sdd-status/` directory exists with all
      content migrated.
- [x] `sdd-status/SKILL.md` `name` field is `sdd-status`; trigger phrase `/sdd-status` is present.
- [x] `sdd-status/SKILL.md` passes `./scripts/ci-validate.sh`.
- [x] `sdd-status/SKILL.md` contains a **Companion Skills** section listing `git-workflows`,
      `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`.
- [x] All cross-references to `status-sdd` have been updated to `sdd-status` across the
      repository (spec-index, plan, constitution, install scripts, README, CONTRIBUTING).
- [x] `sdd-status/references/companion-skills.md`, `status-commit-guide.md`, and
      `troubleshooting.md` exist.
- [x] `sdd-status/templates/status-commit-message.md` and `status-report.md` exist.
- [x] DEC-037 and DEC-038 recorded in `specs/decisions.md`.
- [x] `sdd-status/evals/evals.json` contains 6 prompts.
- [x] `sdd-status/evals/train.json` contains ≥ 20 entries.
- [x] `sdd-status/eval-viewer/` directory exists.
- [x] `scripts/ci-validate.sh` references `sdd-status` (not `status-sdd`).
- [x] `specs/spec-index.md` updated with SPEC-120–SPEC-124 and SPEC-003 path corrected.
- [x] `v1.18.5` tag published and GitHub release visible.

---