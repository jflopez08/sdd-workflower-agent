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
| Phase 24 | `rotate-phase-sdd` → `sdd-rotate-phase` Rename & Enhancement | ✅ Complete | v1.18.5 → v1.18.6 |
| Phase 25 | Repository Restructure, Architecture Documentation & `sdd-workflower` Mode | ✅ Complete | v1.18.6 → v1.19.0 |
| Phase 26 | `sdd-workflower` Agent Alignment, Mode Enhancement & Rule Extraction | ✅ Complete | v1.19.0 → v1.20.0 |
| Phase 27 | Agent Persona Markdown Migration and Skill Subagent Guidance Standardization | 🔵 In Progress | v1.20.0 → v1.21.0 |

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
- Phase 24 depends on Phase 23: Phase 23 must be complete (v1.18.5 released) before Phase 24
  work begins.
- Phase 25 depends on Phase 24: Phase 24 must be complete (v1.18.6 released) before Phase 25
  work begins. Within Phase 25, Goal 1 (repo rename) and Goal 2 (agent_personas rename) are
  independent of each other but must both complete before Goal 3 (skills consolidation), which
  must complete before Goal 4 (architecture documentation), which must complete before Goal 5
  (`sdd-workflower` mode creation), which must complete before Goal 6 (skill deprecation).
- Phase 26 depends on Phase 25: Phase 25 must be complete (v1.19.0 released) before Phase 26
  work begins. Within Phase 26, the initial repo identity alignment (Goal 1), scope generalization (Goal 2),
  and version reconciliation (Goal 3) are prerequisites for architecture reconciliation (Goal 4) and custom mode comparative analysis (Goal 5).
  These must complete before rule extraction (Goal 6) and tool-group addition (Goal 7), which must complete before the final repository consistency pass (Goal 8).
- Phase 27 depends on Phase 26: Phase 26 must be complete (v1.20.0 released) before Phase 27
  work begins. Within Phase 27, inventory workstreams A (archived validation) and B (persona
  file inventory) are independent entry points. B must complete before C (reference audit) can
  identify which paths to update. D (SKILL.md audit) and E-F-G (documentation normalization)
  share a prerequisite that canonical structures (E1, F2) are derived first. All of A–G must
  complete before H (integrated validation and release preparation) begins.

---

## Architecture Overview

### System Components

**Current layout (pre-Phase 25):**

```
sdd-workflower-agent/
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

**Target layout (post-Phase 25):**

```
sdd-workflower-agent/
├── VERSION                 # Single source of version truth
├── CHANGELOG.md            # Keep a Changelog format; updated per release
├── skills/                 # [Phase 25] All skill directories consolidated here
│   ├── git-workflows/
│   ├── go-qa/
│   ├── python-qa/
│   ├── quick-commit/
│   ├── release-prepare/
│   ├── release-publish/
│   ├── sdd-docs/
│   ├── sdd-plan-next-phase/
│   ├── sdd-populate-tasks/
│   ├── sdd-rotate-phase/
│   ├── sdd-status/
│   ├── sdd-validate/
│   ├── rust-qa/
│   ├── task-commit/
│   ├── task-implement/
│   ├── task-merge/
│   └── task-verify/
│   # NOTE: task-run/ and release-run/ removed in Phase 25 Goal 6
├── agent_personas/         # [Phase 25] Renamed from agents/
│   │                       # [Phase 27] All persona files renamed from .yaml to .md
│   ├── gh-workflows-runner.md      # renamed from .yaml in Phase 27
│   ├── git-workflows-runner.md     # renamed from .yaml in Phase 27
│   ├── go-qa-runner.md             # renamed from .yaml in Phase 27
│   ├── python-qa-runner.md         # renamed from .yaml in Phase 27
│   ├── quick-commit-agent.md       # renamed from .yaml in Phase 27
│   ├── release-changelog-validator.md  # renamed from .yaml in Phase 27
│   ├── release-qa-reviewer.md      # renamed from .yaml in Phase 27
│   ├── rust-qa-runner.md           # renamed from .yaml in Phase 27
│   ├── sdd-snapshot-agent.md       # renamed from .yaml in Phase 27
│   └── sdd-status-analyzer.md      # renamed from .yaml in Phase 27
├── modes/                  # [Phase 25] Bob mode YAML files
│   └── sdd-workflower.yaml
├── scripts/
│   ├── sync-skill-versions.sh
│   ├── ci-lint.sh
│   └── ci-release.sh
├── install.sh              # macOS/Linux skill + agent installer
├── install.ps1             # Windows skill + agent installer
├── docs/
│   ├── INSTALL.md
│   └── ARCHITECTURE.md     # [Phase 25] Complete workflow documentation
├── .github/
│   └── workflows/
│       ├── skill-lint.yml
│       └── release.yml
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
| `skills/release-prepare` | Analyzes git log, proposes version bump, writes RELEASE_NOTES.md |
| `skills/release-publish` | Tags the repo, runs build/release scripts |
| `modes/sdd-workflower.yaml` | Bob mode that orchestrates the end-to-end SDD task and release pipelines (replaces deprecated `task-run` and `release-run` skills) |
| `agent_personas/` directory | Holds persona Markdown files (`.md`) for skills that use subagents; governed by DEC-008 (migrated to `.md` in Phase 27) |

> **Note:** `skills/task-run` and `skills/release-run` have been deprecated and removed in Phase 25 (DEC-043); their orchestrations are superseded by the `sdd-workflower` mode (`modes/sdd-workflower.yaml`).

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
Copies agent_personas/  →  ~/.bob/agents/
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

## Phase 27 — Agent Persona Markdown Migration and Skill Subagent Guidance Standardization

**Target Release:** v1.21.0
**Status:** 🔵 In Progress
**Depends On:** Phase 26 complete (v1.20.0 released)

### Objectives

1. Normalize validation gates in all archived phase validation records under `specs/phases/` to completed status.
2. Migrate agent-persona filenames from the `.yaml` extension to `.md` under `agent_personas/`.
3. Replace active documentation and specification references that instruct users or automation to create, update, or enhance `.yaml` agent-persona files.
4. Remove explicit agent-persona usage instructions from `skills/*/SKILL.md` files.
5. Standardize the `Companion Skills and Agent Personas` section across all applicable `SKILL.md` files.
6. Move detailed subagent usage instructions into per-skill `subagent-guide.md` reference files.
7. Ensure `companion-skills.md` files discuss skills only and contain no subagent or agent-persona guidance.
8. Standardize the required subagent-spawning opener across all `subagent-guide.md` files.
9. Ensure every `SKILL.md` remains at or below 500 lines.
10. Prepare all planned changes for Git tag release target `1.21.0`.

### Current State and Assumptions

**Verified current state (inspected during planning):**

- `agent_personas/` contains exactly 10 files, all with `.yaml` extension:
  `gh-workflows-runner.yaml`, `git-workflows-runner.yaml`, `go-qa-runner.yaml`,
  `python-qa-runner.yaml`, `quick-commit-agent.yaml`, `release-changelog-validator.yaml`,
  `release-qa-reviewer.yaml`, `rust-qa-runner.yaml`, `sdd-snapshot-agent.yaml`,
  `sdd-status-analyzer.yaml`
- All 26 archived phase `validation.md` files under `specs/phases/` already use
  `[x]` checkboxes exclusively — no `[ ]` incomplete gates were found. Workstream A scope
  is therefore confirmation and documentation, not remediation.
- `scripts/validate_agent.py` checks that persona files carry `.yaml` or `.yml` suffixes
  and emits a **warning** (not error) if the extension differs. It also validates that the
  `name` field matches the filename stem. The script must be updated in Phase 27 to accept
  `.md` in addition to `.yaml`/`.yml`, or updated to treat `.md` as the new convention.
  This is a **blocking dependency** for persona renames.
- `install.sh` and `install.ps1` copy the entire `agent_personas/` directory by glob; they
  do not hard-code `.yaml` extensions. No installer update is required for the rename.
- `.github/workflows/` does not reference persona filenames or `.yaml` extensions for personas.
- `README.md` contains 10 Markdown links pointing to `agent_personas/*.yaml` paths —
  all must be updated to `.md` (Workstream C).
- `specs/spec-index.md` contains 5 rows referencing `agents/*.yaml` paths using old path
  convention (pre-Phase 25 path prefix `agents/` instead of `agent_personas/`) — these
  must be updated to `agent_personas/*.md` (Workstream C).
- `specs/decisions.md` contains numerous references to `agent_personas/*.yaml` paths —
  classified as historical decision records; references to the file paths in these decisions
  describe the state at the time the decision was made and should be updated where they
  instruct future creation or file usage, but preserved where they are historical records.
- `specs/tasks.md` contains one reference: `` `agents/*.yaml` `` in a governance tip —
  must be updated to reflect `agent_personas/*.md` (Workstream C).
- Only `skills/sdd-docs/SKILL.md` has the full three-subsection `## Companion Skills and
  Agent Personas` section with `### Companion Skills`, `### Delegatable Agent Personas`, and
  `### Subagent Usage Patterns`. No other `SKILL.md` has the complete canonical structure.
- Skills with existing `companion-skills.md`: `sdd-docs`, `sdd-plan-next-phase`,
  `sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`, `task-commit`,
  `task-implement`, `task-merge`, `task-verify`.
- Skills with existing `subagent-guide.md`: `quick-commit`, `release-prepare`, `sdd-docs`,
  `sdd-rotate-phase`, `sdd-status`.
- Skills that use subagents (verified from SKILL.md content): `sdd-docs` (`sdd-snapshot-agent`,
  `sdd-status-analyzer`, `git-workflows-runner`, `gh-workflows-runner`), `sdd-rotate-phase`
  (`sdd-snapshot-agent`, `git-workflows-runner`, `gh-workflows-runner`), `sdd-status`
  (`sdd-status-analyzer`), `sdd-populate-tasks` (headless runners), `release-prepare`
  (`release-changelog-validator`), `release-publish` (parallel subagents), `task-verify`
  (parallel subagents for independent test suites), `quick-commit` (`quick-commit-agent`).
- No `SKILL.md` currently exceeds 500 lines. `rust-qa/SKILL.md` is the longest at 450 lines.
  All files are under the limit today; line-count compliance must be verified after Phase 27
  edits are applied.
- No `Act as the <agent_persona> agent persona ...` opener was found in any current file.
  The canonical opener is **new** to this repository and must be introduced by Phase 27.
- `sdd-populate-tasks/SKILL.md` contains a `### Companion Skills` and
  `### Delegatable Agent Personas` subsection under an unlabeled section (not under the
  canonical `## Companion Skills and Agent Personas` parent heading) — requires normalization.
- `sdd-rotate-phase/SKILL.md` and `sdd-status/SKILL.md` contain `## Companion Skills` and
  `## Subagent Usage` sections using level-2 headings (not the canonical three-subsection
  structure under `## Companion Skills and Agent Personas`) — require normalization.

**Assumptions (unverified; must be confirmed during implementation):**

- ASSUMPTION-01: No external tool, workflow, or consumer outside this repository reads
  `agent_personas/*.yaml` by exact extension. Evidence: install scripts copy by directory
  glob; CI workflows do not reference persona filenames.
- ASSUMPTION-02: Bob's `spawn_subagent` mechanism uses the `description` parameter to locate
  agents, not the filesystem path of the persona file. Persona renames therefore do not break
  delegation at runtime.
- ASSUMPTION-03: `scripts/validate_agent.py` will be updated alongside or immediately before
  the file renames so that post-rename validation does not produce spurious warnings.
- ASSUMPTION-04: No `companion-skills.md` file currently contains subagent spawning
  invocation patterns or agent-persona prompt openers. This requires per-file inspection.

### Deliverables

#### Workstream A — Archived Validation Gate Normalization

- **A1** — Inventory all 26 archived phase validation files, document gate formats used.
- **A2** — Confirm all gates are `[x]` completed; document any exceptions found.
- **A3** — Record inventory and confirmation results in planning records; no file changes required if all gates are already completed.

#### Workstream B — Agent Persona File Extension Migration

- **B1** — Confirmed inventory of 10 persona files (see Current State above); rename map documented.
- **B2** — Explicit rename map from `.yaml` to `.md` for all 10 files.
- **B3** — Rename all 10 `agent_personas/*.yaml` files to `agent_personas/*.md`; update
  `scripts/validate_agent.py` to accept `.md` as a valid persona extension (or update its
  convention check to require `.md`).
- **B4** — Validate: no `.yaml` files remain in `agent_personas/`; no broken links to renamed files.

#### Workstream C — Active Specification and Documentation Reference Audit

- **C1** — Audit `specs/**` (excluding `specs/phases/**`), `docs/**`, `README.md` for `.yaml`
  persona references; classify each reference.
- **C2** — Update `README.md` links from `agent_personas/*.yaml` to `agent_personas/*.md`.
- **C3** — Update `specs/spec-index.md` rows referencing old `agents/*.yaml` paths.
- **C4** — Update `specs/tasks.md` governance tip: ``agents/*.yaml`` → ``agent_personas/*.md``.
- **C5** — Update `specs/decisions.md` references that instruct future creation or usage of
  `.yaml` persona files; preserve historical decision records describing past state.
- **C6** — Validate: no in-scope active file instructs creation of a `.yaml` persona file;
  unrelated YAML references remain unchanged.

#### Workstream D — `SKILL.md` Agent Persona Guidance Audit

- **D1** — Inventory all 17 `skills/*/SKILL.md` files; record current line count and whether
  detailed persona/subagent instructions are present.
- **D2** — Identify and categorize content to relocate: persona usage procedures, spawn invocation
  blocks, persona prompt templates, `.yaml`-path references.
- **D3** — Remove or relocate detailed persona/subagent instructions from each affected `SKILL.md`
  while retaining concise routing pointers to `subagent-guide.md`.
- **D4** — Verify every `SKILL.md` is ≤ 500 lines and remains coherent and actionable.

#### Workstream E — Standardized Companion Skills and Agent Personas Sections

- **E1** — Derive canonical section pattern from `skills/sdd-docs/SKILL.md` (already has the
  reference implementation).
- **E2** — For each of the 17 skills, determine whether `## Companion Skills and Agent Personas`
  with the three required subsections exists, needs normalization, or must be created.
- **E3** — Add or normalize the section and three subsections across all applicable skills:
  - `skills/sdd-docs/SKILL.md` — already compliant; verify unchanged.
  - `skills/sdd-populate-tasks/SKILL.md` — normalize to canonical parent heading.
  - `skills/sdd-rotate-phase/SKILL.md` — restructure existing companion/subagent sections.
  - `skills/sdd-status/SKILL.md` — restructure existing companion/subagent sections.
  - `skills/sdd-plan-next-phase/SKILL.md` — add or complete missing subsections.
  - `skills/release-prepare/SKILL.md` — add the section with applicable personas.
  - `skills/release-publish/SKILL.md` — add the section with applicable personas.
  - `skills/quick-commit/SKILL.md` — add the section with `quick-commit-agent` persona.
  - `skills/task-verify/SKILL.md` — add the section; note parallel subagent usage pattern.
  - `skills/sdd-validate/SKILL.md` — add the section with `git-workflows-runner` persona.
  - `skills/git-workflows/SKILL.md` — add the section; if no subagent is used, document N/A.
  - `skills/go-qa/SKILL.md` — add the section with `go-qa-runner` persona.
  - `skills/rust-qa/SKILL.md` — add the section with `rust-qa-runner` persona.
  - `skills/python-qa/SKILL.md` — add the section with `python-qa-runner` persona.
  - `skills/task-implement/SKILL.md` — add the section; note no dedicated subagent used.
  - `skills/task-commit/SKILL.md` — add the section; note no dedicated subagent used.
  - `skills/task-merge/SKILL.md` — add the section; note no dedicated subagent used.
- **E4** — Validate: all applicable `SKILL.md` files have exactly the canonical section structure;
  no empty, invented, or misleading persona relationships; all files ≤ 500 lines.

#### Workstream F — Per-Skill Subagent Guides

- **F1** — Identified skills using subagents (see Current State above).
- **F2** — Derive canonical `subagent-guide.md` structure from `skills/sdd-docs/references/subagent-guide.md`.
- **F3** — Create or update `subagent-guide.md` for skills missing one:
  - `skills/sdd-populate-tasks/references/subagent-guide.md` — create (uses headless runners).
  - `skills/release-publish/references/subagent-guide.md` — create (spawns parallel subagents).
  - `skills/go-qa/references/subagent-guide.md` — create (`go-qa-runner` delegation).
  - `skills/rust-qa/references/subagent-guide.md` — create (`rust-qa-runner` delegation).
  - `skills/python-qa/references/subagent-guide.md` — create (`python-qa-runner` delegation).
  - `skills/task-verify/references/subagent-guide.md` — create (parallel suite subagents).
  - `skills/sdd-validate/references/subagent-guide.md` — create (`git-workflows-runner` delegation).
  - `skills/git-workflows/references/subagent-guide.md` — create if `git-workflows` proxies subagents; otherwise document N/A.
  - Existing guides (`quick-commit`, `release-prepare`, `sdd-docs`, `sdd-rotate-phase`, `sdd-status`) — review and update for canonical opener.
- **F4** — Standardize all subagent-spawning examples to begin with:
  `**Act as the <agent_persona> agent persona ... **`
  replacing any equivalent but non-canonical openers.
- **F5** — Verify each `SKILL.md` contains a concise pointer to its `subagent-guide.md`; detailed
  invocation content lives only in the guide.

#### Workstream G — Companion Skill Documentation Separation

- **G1** — Inventory all 10 existing `companion-skills.md` files; inspect for mixed subagent content.
- **G2** — Remove subagent or agent-persona usage instructions from any `companion-skills.md` that
  contains them; plan relocation to the applicable `subagent-guide.md`.
- **G3** — Create missing `companion-skills.md` for skills that have meaningful companion-skill
  relationships but no file yet: `go-qa`, `rust-qa`, `python-qa`, `release-prepare`,
  `release-publish`, `git-workflows`, `quick-commit` (inspect each to confirm need).
- **G4** — Validate: every `companion-skills.md` covers skill relationships only; no spawning
  instructions, persona openers, or delegation procedures remain.

#### Workstream H — Repository-Wide Validation and Release Preparation

- **H1** — Static validation: no `.yaml` file remains in `agent_personas/`; no in-scope active
  file instructs `.yaml` persona creation; `scripts/validate_agent.py` exits 0 for all
  renamed `.md` persona files.
- **H2** — Link validation: all Markdown links from `README.md`, `specs/`, and `skills/*/SKILL.md`
  to persona files resolve to `.md` targets.
- **H3** — Line-count compliance: `wc -l skills/*/SKILL.md` confirms all files ≤ 500 lines.
- **H4** — Migration completeness: grep confirms no stale `agent_personas/*.yaml` references
  remain in `README.md`, `specs/**` (active files), `docs/**`, or `skills/*/SKILL.md`.
- **H5** — Release readiness: `VERSION` file, `CHANGELOG.md`, and all release metadata
  consistently reference target `1.21.0`; `scripts/ci-lint.sh` and `scripts/ci-validate.sh`
  exit 0.

### Cross-Reference and Impact Analysis

**Files requiring changes (direct Phase 27 implementation targets):**

| File | Workstream | Change Type |
|------|-----------|-------------|
| `agent_personas/gh-workflows-runner.yaml` | B | Rename to `.md` |
| `agent_personas/git-workflows-runner.yaml` | B | Rename to `.md` |
| `agent_personas/go-qa-runner.yaml` | B | Rename to `.md` |
| `agent_personas/python-qa-runner.yaml` | B | Rename to `.md` |
| `agent_personas/quick-commit-agent.yaml` | B | Rename to `.md` |
| `agent_personas/release-changelog-validator.yaml` | B | Rename to `.md` |
| `agent_personas/release-qa-reviewer.yaml` | B | Rename to `.md` |
| `agent_personas/rust-qa-runner.yaml` | B | Rename to `.md` |
| `agent_personas/sdd-snapshot-agent.yaml` | B | Rename to `.md` |
| `agent_personas/sdd-status-analyzer.yaml` | B | Rename to `.md` |
| `scripts/validate_agent.py` | B | Accept `.md` as valid extension |
| `README.md` | C | Update 10 persona links from `.yaml` to `.md` |
| `specs/spec-index.md` | C | Update 5 rows: `agents/*.yaml` → `agent_personas/*.md` |
| `specs/tasks.md` | C | Update governance tip: `agents/*.yaml` → `agent_personas/*.md` |
| `specs/decisions.md` | C | Update future-instruction references; preserve historical records |
| `skills/*/SKILL.md` (all 17) | D, E | Audit; remove/relocate detailed persona instructions; add/normalize section |
| `skills/quick-commit/references/subagent-guide.md` | F | Update for canonical opener |
| `skills/release-prepare/references/subagent-guide.md` | F | Update for canonical opener |
| `skills/sdd-docs/references/subagent-guide.md` | F | Update for canonical opener |
| `skills/sdd-rotate-phase/references/subagent-guide.md` | F | Update for canonical opener |
| `skills/sdd-status/references/subagent-guide.md` | F | Update for canonical opener |
| `skills/sdd-populate-tasks/references/subagent-guide.md` | F | Create |
| `skills/release-publish/references/subagent-guide.md` | F | Create |
| `skills/go-qa/references/subagent-guide.md` | F | Create |
| `skills/rust-qa/references/subagent-guide.md` | F | Create |
| `skills/python-qa/references/subagent-guide.md` | F | Create |
| `skills/task-verify/references/subagent-guide.md` | F | Create |
| `skills/sdd-validate/references/subagent-guide.md` | F | Create |
| `skills/*/references/companion-skills.md` (existing 10) | G | Inspect; remove mixed subagent content |
| `skills/{go-qa,rust-qa,python-qa,release-prepare,release-publish,git-workflows,quick-commit}/references/companion-skills.md` | G | Create if applicable |

**Files that may require changes pending inspection:**

| File | Reason |
|------|--------|
| `docs/ARCHITECTURE.md` | References persona files; may use `.yaml` extension in table |
| `specs/decisions.md` | ~30 historical entries reference `.yaml` paths; classification needed per entry |
| `skills/git-workflows/references/subagent-guide.md` | Need to confirm if `git-workflows` skill itself spawns subagents |

**Files inspected and determined unaffected:**

| File | Reason |
|------|--------|
| `install.sh` | Copies `agent_personas/` by directory glob; no `.yaml` hard-coding |
| `install.ps1` | Same as `install.sh` |
| `.github/workflows/skill-lint.yml` | Does not reference persona filenames |
| `.github/workflows/release.yml` | Does not reference persona filenames |
| `scripts/ci-lint.sh` | No persona path references |
| `scripts/ci-release.sh` | No persona path references |
| `scripts/sync-skill-versions.sh` | No persona path references |
| All `specs/phases/**/validation.md` | All gates already `[x]`; no remediation needed |

**Files to be created:**

`skills/sdd-populate-tasks/references/subagent-guide.md`,
`skills/release-publish/references/subagent-guide.md`,
`skills/go-qa/references/subagent-guide.md`,
`skills/rust-qa/references/subagent-guide.md`,
`skills/python-qa/references/subagent-guide.md`,
`skills/task-verify/references/subagent-guide.md`,
`skills/sdd-validate/references/subagent-guide.md`,
and up to 7 new `companion-skills.md` files after per-skill inspection.

**Files to be renamed:**

All 10 `agent_personas/*.yaml` files → `agent_personas/*.md`.

**Generated or external artifacts that must not be modified directly:**

`skills/*/evals/evals.json`, `skills/*/evals/train.json`,
`skills/*/eval-viewer/viewer.html`, `skills/*/eval-viewer/generate_review.py`.

### Non-Goals for Phase 27

- **Not redesigning agent-persona behavior or responsibilities.** Persona content is unchanged;
  only filenames and documentation references are migrated. Future phases may address content evolution.
- **Not renaming agent-persona basenames beyond `.yaml` → `.md`.** `sdd-snapshot-agent` remains
  `sdd-snapshot-agent`; only the extension changes. No exceptions unless a verified collision requires it.
- **Not adding invented companion-skill relationships.** Every relationship documented must reflect
  a real current usage pattern verified in repository content.
- **Not adding invented delegatable personas.** Only personas used by a skill (verified from
  `SKILL.md` or `subagent-guide.md`) may be listed.
- **Not creating subagent guides for skills that do not use subagents.** If `git-workflows` does
  not spawn subagents, its guide is not created. A `references/README.md` "not applicable" note
  may be added only if the repository already uses such a pattern.
- **Not changing unrelated YAML files.** Mode YAML, skill frontmatter YAML, CI YAML, template
  YAML, and `pre-commit-config.yaml` are all unaffected.
- **Not rewriting archived phase history.** Archived `validation.md` files are already normalized;
  no content changes are required.
- **Not changing runtime behavior unrelated to documentation consistency.** Skill logic, eval
  infrastructure, and script behavior are unchanged (except `validate_agent.py` extension check).
- **Not creating the `1.21.0` Git tag during this planning request.** The tag is gated on
  completed Phase 27 implementation, not on planning.
- **Not producing release artifacts during this planning request.**

### Dependencies

**Phase-level prerequisite:**
Phase 26 must be complete (v1.20.0 released and tagged) before Phase 27 implementation begins.
No verified dependency on any phase earlier than Phase 26 was found for Phase 27 scope.

**Dependency on `sdd-docs` reference implementation:**
`skills/sdd-docs/SKILL.md` is the canonical reference for the `## Companion Skills and Agent Personas` section structure (Workstream E1, F2). Its current content must not be changed in ways that invalidate its reference status.
`skills/sdd-docs/references/subagent-guide.md` is the canonical reference for `subagent-guide.md` structure (Workstream F2). It must be updated for the canonical opener but must remain the structural reference.

**Workstream dependency ordering:**

1. **A1** inventories archived validation files → **A2** confirms gate status (sequential).
2. **B1** confirms persona inventory → **B2** defines rename map (sequential).
3. **B2** defines rename map → **B3** executes renames and updates `validate_agent.py` (sequential).
4. **B2** and **B3** complete before **C** reference auditing can finalize updated paths.
5. **E1** and **F2** derive canonical structures before Workstreams E3, F3–F5, and G normalize individual files.
6. **F2** defines subagent-guide destinations before **D3** removes guidance from `SKILL.md`.
7. **G2** defines relocation or removal treatment before **G2** rewrites mixed `companion-skills.md` files.
8. **D1–D2** complete before **D3** removes or relocates content; **E3**, **F3–F5**, and **G3** can proceed in parallel after their respective canonical structures are defined.
9. Workstreams A–G all complete before **H** performs integrated validation.
10. All Phase 27 exit criteria satisfied before Git tag `1.21.0` is created.

**Parallelizable groups:**
- A (archived validation inventory) and B1 (persona inventory) can run concurrently.
- C (active reference audit) can proceed concurrently with D1–D2 (SKILL.md inventory) after B2 confirms the rename map.
- After E1 and F2 establish canonical structures, individual skill updates across E3, F3, and G3 are independent per skill and can be batched or parallelized.

**Dependency on validation tooling:**
`scripts/validate_agent.py` must be updated (Workstream B3) before persona renames are committed; otherwise the script will warn on all renamed files.
`scripts/ci-lint.sh` and `scripts/ci-validate.sh` must exit 0 at Workstream H5.

**Unresolved decisions to record before implementation:**
- **DECISION-NEEDED-01:** Determine whether `scripts/validate_agent.py` should (a) accept both `.yaml` and `.md`, (b) accept only `.md` going forward, or (c) accept `.md` only after a deprecation period. Record as a new decision in `specs/decisions.md` during implementation.
- **DECISION-NEEDED-02:** Determine whether `docs/ARCHITECTURE.md` persona table column "(without `.yaml`)" requires renaming to "(without extension)" or similar. Record inline during C-scope audit.

### Risks and Migration Considerations

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-P27-01 | `validate_agent.py` extension check warns on `.md` files before script update | M | H | Update script before or atomically with file renames |
| R-P27-02 | Stale links to `.yaml` persona paths in `decisions.md` historical entries misidentified as update targets | M | M | Classify each reference; only update forward-instruction references, not historical records |
| R-P27-03 | `SKILL.md` content removal causes line count to drop below the actionable minimum without sufficient routing pointers | L | L | Verify each SKILL.md remains actionable after removal; retain concise routing to reference docs |
| R-P27-04 | Invented companion-skill or persona relationships introduced during normalization | M | L | Require every listed relationship to trace to verified repository content |
| R-P27-05 | `companion-skills.md` subagent content removed but not relocated to `subagent-guide.md` | M | M | Plan relocation destination before removal; verify subagent guide is updated atomically |
| R-P27-06 | File extension collision (`.md` target already exists) | H | L | Pre-flight rename map verification; no `.md` persona files exist today |
| R-P27-07 | `SKILL.md` line count exceeds 500 after new section additions | L | L | Measure line count before and after; condense or relocate content to stay within limit |
| R-P27-08 | Canonical subagent opener introduces Markdown formatting inconsistencies across guides | L | M | Standardize bold-emphasis syntax in opener definition: `**Act as the <persona> agent persona ... **` |
| R-P27-09 | Release blocked by a SKILL.md failing CI lint after content changes | M | L | Run `scripts/ci-lint.sh` after every SKILL.md batch; fix before proceeding to H |

**Rollback considerations:**
- Persona renames are Git-tracked; rollback is `git mv` in reverse.
- `validate_agent.py` change is isolated to the extension check; rollback restores prior logic.
- SKILL.md content removals are reversible from git history if needed.
- No schema or runtime behavior change makes rollback complex.

**Compatibility:**
- Bob's `spawn_subagent` uses agent descriptions, not file paths, for persona lookup; renames do not affect runtime delegation.
- `install.sh` copies `agent_personas/` by directory; the installer is extension-agnostic.
- No external dependency on `.yaml` persona filenames was found in CI, scripts, or workflows.

### Non-Goals for Phase 27

See [Non-Goals for Phase 27](#non-goals-for-phase-27) above.

### Exit Criteria

- [ ] All 26 archived phase validation gates in `specs/phases/` are confirmed completed (`grep -r "- \[ \]" specs/phases/` returns no output).
- [ ] All 10 agent-persona files under `agent_personas/` are renamed from `.yaml` to `.md` (`ls agent_personas/*.yaml` returns no matches).
- [ ] `scripts/validate_agent.py` accepts `.md` as a valid persona extension and exits 0 for every renamed file.
- [ ] No active in-scope file instructs creation, update, or enhancement of a `.yaml` agent-persona file (`grep -r "agent_personas.*\.yaml\|agents.*\.yaml" README.md docs/ specs/ skills/` returns no results for active files).
- [ ] All persona links in `README.md` resolve to `.md` targets (`grep -n "agent_personas.*\.yaml" README.md` returns no output).
- [ ] All `specs/spec-index.md` and `specs/tasks.md` persona path references use `agent_personas/*.md`.
- [ ] Historical decision records in `specs/decisions.md` are preserved; only forward-instruction references to `.yaml` persona files are updated.
- [ ] Every `SKILL.md` has been audited and contains no detailed persona-usage or subagent-spawning instructions that belong in a `subagent-guide.md`.
- [ ] Every applicable `SKILL.md` contains the canonical `## Companion Skills and Agent Personas` section with `### Companion Skills`, `### Delegatable Agent Personas`, and `### Subagent Usage Patterns` subsections.
- [ ] Every `SKILL.md` is no longer than 500 lines (`wc -l skills/*/SKILL.md` — all files ≤ 500).
- [ ] Every skill that uses subagents has a compliant `subagent-guide.md` in its `references/` directory.
- [ ] Every subagent-spawning pattern across all `subagent-guide.md` files uses the canonical opener `**Act as the <agent_persona> agent persona ... **`.
- [ ] Every applicable skill has a `companion-skills.md` that covers skill relationships only and contains no subagent or agent-persona usage instructions.
- [ ] All internal links among `SKILL.md`, `companion-skills.md`, `subagent-guide.md`, and renamed persona files resolve correctly.
- [ ] `scripts/ci-lint.sh` and `scripts/ci-validate.sh` pass with 0 errors.
- [ ] Phase 27 snapshot is committed to `specs/phases/phase-27/`.
- [ ] `CHANGELOG.md` updated with Phase 27 entries.
- [ ] `v1.21.0` tag published and GitHub release visible.
