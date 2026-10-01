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
| Phase 26 | `sdd-workflower` Agent Alignment, Mode Enhancement & Rule Extraction | 🔵 In Progress | v1.19.0 → v1.20.0 |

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
│   ├── gh-workflows-runner.yaml
│   ├── git-workflows-runner.yaml
│   ├── go-qa-runner.yaml
│   ├── python-qa-runner.yaml
│   ├── quick-commit-agent.yaml
│   ├── release-changelog-validator.yaml
│   ├── release-qa-reviewer.yaml
│   ├── rust-qa-runner.yaml
│   ├── sdd-snapshot-agent.yaml
│   └── sdd-status-analyzer.yaml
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
| `agent_personas/` directory | Holds persona YAML files for skills that use subagents; governed by DEC-008 |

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

## Phase 26 — `sdd-workflower` Agent Alignment, Mode Enhancement & Rule Extraction

**Target Release:** v1.20.0
**Status:** 🔵 In Progress
**Depends On:** Phase 25 complete (v1.19.0 released)

### Objectives

- Mature and generalize the `sdd-workflower` agent so that Bob acts as an expert spec-driven development (SDD) orchestrator for any software development project, eliminating repository-limiting scope, repo-specific path constraints, and hardcoded technology stack assumptions (languages, frameworks, build systems, test runners, deployment models).
- Align repository identity, terminology, architecture explanations, examples, and installation scripts across all active files to consistently present the repository as the **sdd-workflower agent for Bob** (a coherent bundle of custom mode, skills collection, and agent personas for subagents).
- Distinguish between mode-package-specific references (describing the `sdd-workflower` distribution/package) and target-project-specific references (the codebase Bob operates on), ensuring target-project context is dynamically derived from workspace specs.
- Reconcile `docs/ARCHITECTURE.md` by evidence-based removal of deleted skills (`task-run`, `release-run`) and rewriting execution and release pipelines as mode-level orchestrations; enforce continuous architecture doc synchronization with a specific, actionable maintenance rule in `specs/constitution.md`.
- Conduct a whole-file comparative analysis of `modes/sdd-workflower.yaml` and `external-references/custom_modes.yaml` to extract advanced workflow patterns, stage structuring, entry/exit criteria, inputs/outputs, handoff points, and decision boundaries while strictly excluding SRE-oriented vocabulary, infrastructure management, container orchestration, and incident operations.
- Extract concrete, actionable, objectively verifiable operational rules into a dedicated `rules/` directory with 4 topic-based files (`critical.md`, `code-style.md`, `testing.md`, `documentation.md`) following strict one-heading flat-list formatting, with conflict resolution, precedence definitions, and custom instructions prompting Bob to read relevant rules.
- Configure `modes/sdd-workflower.yaml` with the complete 10-item tool-groups list (`read`, `edit`, `browser`, `execute`, `mcp`, `skill`, `todo`, `subtask`, `subagent`, `mode`) matching Bob's custom mode schema.
- Synchronize all version metadata to target `v1.20.0` (keeping current state as `v1.19.0` until release) and execute repository-wide consistency, cross-reference, and schema validation.

### Deliverables

#### Workstream A — Repository Identity & Terminology Alignment

- **A1 — Legacy String Audit & Classification:** Grep active files for `sdd-workflow`, `sdd-workflow-agent`, and historical names. Classify findings into editable active files and frozen snapshots under `specs/phases/`. Record repository identity alignment decision in `specs/decisions.md` as **DEC-044**.
- **A2 — README Bundle Identity Update:** Update `README.md` to introduce the standardized bundle identity (agent mode, skills collection, and agent personas for subagents) with a project-neutral description and clear distinction from standalone skill sets.
- **A3 — Installation Scripts & Guide Alignment:** Update `docs/INSTALL.md`, `install.sh`, and `install.ps1` to reflect the bundle name "sdd-workflower agent for Bob", updating installation paths, logging banners, help text, and installation verification steps.
- **A4 — Specification Terminology Standardization:** Update active specs (`specs/spec-index.md`, `specs/requirements.md`, `specs/constitution.md`) with standardized identity terminology, eliminating descriptions that present the repo as only a skill collection or isolated mode.

#### Workstream B — Custom Mode Scope Generalization & Context Dynamic Derivation

- **B1 — Mode Scope & Assumption Audit:** Perform full audit of `modes/sdd-workflower.yaml` for repo-limiting clauses (`for the sdd-workflower-agent project`), hardcoded directory paths, and tech stack assumptions (Rust, Python, Go, Make, Ruff). Classify each occurrence as mode-package-specific, target-project-specific, example-specific, or ambiguous.
- **B2 — Project-Neutral Identity Statement:** Replace the identity clause with: `"You are Bob, an expert spec-driven development (SDD) orchestrator for software development projects."`
- **B3 — Dynamic Context Instruction Set:** Update mode instructions so Bob derives project context dynamically from the active repository's specs (`requirements.md`, `plan.md`, `tasks.md`, `validation.md`, `constitution.md`), avoiding assumed toolchains while preserving all SDD governance and verification gates.

#### Workstream C — Version, Status & Release Synchronization

- **C1 — Version Reference Inventory:** Inventory all occurrences of current version (`1.19.0`), previous tags (`1.18.6`), badges, and examples across `README.md`, `docs/INSTALL.md`, and active documentation. Distinguish between present state, development state, and post-release target (`1.20.0`).
- **C2 — README Status & Metrics Synchronization:** Update `README.md` badges, capabilities matrix, and status indicators to reflect version `1.19.0` in progress, targeting `1.20.0`.
- **C3 — Release Target Alignment & Changelog Preparation:** Update installation snippets, command examples, and prepare draft release notes header in `CHANGELOG.md` for `v1.20.0`, ensuring tag creation is gated on complete phase validation.

#### Workstream D — Architecture Reconciliation & Constitution Governance

- **D1 — Skill Inventory & Evidence Verification:** Audit `skills/` against `docs/ARCHITECTURE.md`; confirm deletion status of `task-run` and `release-run` (verifying they were deleted rather than renamed or moved).
- **D2 — Architecture Doc Pipeline Rewrite:** Remove `task-run` and `release-run` from Directory Layout and Skill Inventory in `docs/ARCHITECTURE.md`. Rewrite Task Execution Pipeline and Release Pipeline sections to depict mode-orchestrated workflows coordinating constituent skills.
- **D3 — Constitution Architecture Maintenance Rule:** Add section `2.4 Architecture Documentation Maintenance` to `specs/constitution.md` mandating that `docs/ARCHITECTURE.md` be reviewed and updated whenever skills are added, removed, renamed, consolidated, or architecturally modified.

#### Workstream E — Whole-File Mode Analysis & SDD Workflow Enhancement

- **E1 — Whole-File Comparative Analysis & SRE Filtering:** Perform comprehensive, whole-file comparison between `modes/sdd-workflower.yaml` and `external-references/custom_modes.yaml`. Extract structured stage models, inputs/outputs, handoff points, and decision boundaries while rigorously filtering out SRE/infrastructure concepts (Kubernetes, Prometheus, on-call, incident triage, VMs).
- **E2 — Core SDD Workflow Block Integration:** Integrate 5 structured SDD workflow definitions into `modes/sdd-workflower.yaml`:
  - **SDD Documentation & Setup Workflow** (`sdd-docs`, `sdd-validate`)
  - **Task Planning & Population Workflow** (`sdd-plan-next-phase`, `sdd-populate-tasks`)
  - **Task Execution Pipeline Workflow** (`task-implement`, `task-verify`, `task-commit`, `task-merge`)
  - **Release Pipeline Workflow** (`release-prepare`, `release-publish`)
  - **Phase Cadence & Rotation Workflow** (`sdd-rotate-phase`, `sdd-status`)
- **E3 — Workflow Stages, Delegation & Error Boundaries:** Define explicit prerequisites, input requirements, delegation syntax (`use_skill`, subagents), error recovery/escalation behavior, validation handoffs, and completion criteria for each workflow block.

#### Workstream F — Actionable Rule Extraction, Categorization & Formatting

- **F1 — Rule Inventory & Evidence Grounding:** Inventory all explicit and implied rules across `modes/sdd-workflower.yaml`, active specs, and `specs/constitution.md`. Verify concrete repository evidence for every rule; rewrite vague guidance into specific, actionable, and objectively testable constraints.
- **F2 — Root Rules Directory & Topic Classification:** Create root `rules/` directory and populate 4 categorized rule files:
  - `rules/critical.md` — Mandatory safety gates, non-negotiable confirmation steps, and project invariants (placed here only if violation breaks core workflow integrity).
  - `rules/code-style.md` — Implementation conventions, file length limits, naming standards, and syntax constraints.
  - `rules/testing.md` — Test execution requirements, virtual environment isolation, regression test updates, and validation gates.
  - `rules/documentation.md` — Path boundaries, version synchronization rules, and architecture documentation maintenance.
- **F3 — Strict Single-Heading Flat-List Formatting:** Format each rule file to strictly contain exactly one level-one heading (`# <Topic>`) followed exclusively by a flat unordered list (`- ...`) of actionable rules, with no introductory text, subheadings, tables, or nested lists.
- **F4 — Rule Precedence & Conflict Resolution Strategy:** Define precedence rules (critical rules override topic rules), eliminate cross-file duplication by establishing single authoritative rule homes, and retain inline mode-specific workflow instructions where extraction would lose essential context.
- **F5 — Mode Rule-Reading Instruction Integration:** Add explicit instructions in `modes/sdd-workflower.yaml` prompting Bob to read applicable `rules/*.md` files before beginning workflow execution.

#### Workstream T — Tool Groups, Cross-Reference & Consistency Verification

- **T1 — Tool Groups Configuration:** Append the complete 10-item `groups:` list to `modes/sdd-workflower.yaml` (`read`, `edit`, `browser`, `execute`, `mcp`, `skill`, `todo`, `subtask`, `subagent`, `mode`), verifying indentation and schema conformance.
- **T2 — Cross-Reference & Impact Audit:** Conduct repository-wide consistency check across specs, docs, rules, skills, personas, tests, and configs. Verify no broken links, orphaned rule files, stale paths, or inconsistent version references exist.
- **T3 — CI/CD & Schema Validation Suite:** Execute validation suite (`scripts/ci-lint.sh`, `scripts/ci-validate.sh`, YAML syntax checks, and rule formatting validator).

#### Workstream G — SDD Governance, Snapshot & Release

- **G1 — SDD Tracking Document Maintenance:** Maintain and update `specs/tasks.md` and `specs/validation.md` for Phase 26 execution tracking.
- **G2 — Spec Structure & Acceptance Gate Validation:** Run spec-driven structure validation to verify all phase deliverables and acceptance criteria are satisfied with zero failures or warnings.
- **G3 — Phase Closeout, Snapshot & Tagging:** Snapshot Phase 26 to `specs/phases/phase-26/`, bump `VERSION` to `1.20.0`, run `scripts/sync-skill-versions.sh`, finalize `CHANGELOG.md`, and publish Git release tag `v1.20.0`.

### Non-Goals for Phase 26

- Implementing SRE, production operations, incident-response, infrastructure-management, or Kubernetes-specific tasks or workflows.
- Rewriting code of the 17 core skills beyond metadata updates or path fixes.
- Restructuring the `skills/` or `agent_personas/` folder layouts.
- Tagging or releasing `1.20.0` during the planning or early implementation phases.
- Modifying historical frozen snapshot files under `specs/phases/phase-01/` through `specs/phases/phase-25/`.
- Creating `rules/` files or implementing code changes outside `@specs/` during this planning phase.

### Dependencies

- Phase 25 complete (v1.19.0 released and tagged).
- Workstreams are sequenced in dependency order:
  - **Workstream A** (Identity Alignment) has no internal dependencies and establishes baseline naming.
  - **Workstream B** (Mode Generalization) depends on Workstream A.
  - **Workstream C** (Version Synchronization) depends on Workstream A.
  - **Workstream D** (Architecture Reconciliation) depends on Workstream A.
  - **Workstream E** (Mode Enhancement) depends on Workstream B.
  - **Workstream F** (Rule Extraction) depends on Workstream E and Workstream D.
  - **Workstream T** (Tool Groups & Consistency) depends on Workstreams A–F.
  - **Workstream G** (SDD Governance & Release) depends on Workstream T completion.
- Standard Bob custom mode YAML parser / environment.
- Strict exclusion of SRE-specific terms and responsibilities from all outputs.

### Exit Criteria

- [ ] Every active file and document consistently describes the repository as the **sdd-workflower agent for Bob** (comprising mode, skills collection, and personas for subagents).
- [ ] `modes/sdd-workflower.yaml` contains the project-neutral identity statement and contains no hardcoded assumption of target repository name, language, layout, or package manager.
- [ ] `docs/ARCHITECTURE.md` does not list or reference the deleted `task-run` or `release-run` skills as active components.
- [ ] `specs/constitution.md` contains section `2.4 Architecture Documentation Maintenance` with a specific, actionable, and verifiable rule.
- [ ] `modes/sdd-workflower.yaml` contains highly-detailed SDD workflows with explicit prerequisites, inputs, step-by-step delegation, error recovery, and output definitions.
- [ ] A root-level `rules/` directory exists containing `critical.md`, `code-style.md`, `testing.md`, and `documentation.md`.
- [ ] Every rule file has exactly one level-one heading and is followed only by a flat, unordered Markdown list of specific and actionable rules with zero introductory or explanatory prose.
- [ ] `modes/sdd-workflower.yaml` contains an instruction prompting Bob to manually read appropriate rules.
- [ ] `modes/sdd-workflower.yaml` contains the `groups` list with exactly 10 tool groups: `read`, `edit`, `browser`, `execute`, `mcp`, `skill`, `todo`, `subtask`, `subagent`, and `mode`.
- [ ] No SRE-specific terms (incident, on-call, Kubernetes, container, pod, Prometheus) are transferred from `external-references/custom_modes.yaml`.
- [ ] All active specifications, documentation, and configuration are consistent with zero broken links or stale paths.
- [ ] Validation suite (`scripts/ci-lint.sh`, `scripts/ci-validate.sh`, YAML check) passes with 0 errors.
- [ ] Phase 26 snapshot is committed to `specs/phases/phase-26/`.
- [ ] Version metadata and release target are updated to `1.20.0` (Git tag `v1.20.0` pushed).
