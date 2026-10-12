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
| Phase 27 | Agent Persona Markdown Migration and Skill Subagent Guidance Standardization | ✅ Complete | v1.20.0 → v1.21.0 |
| Phase 28 | Rule File Ordering, Skill Metadata & Companion Skills Normalization, CI Enforcement, Installer Redesign, and AGENT.md Scaffolding | ✅ Complete | v1.21.0 → v1.22.0 |

> **Post-Phase-28 patch releases:** v1.22.1 (installer and `sdd-populate-tasks` fixes, removal of `external-references/`) and v1.22.2 (corrected numbered rule filenames in `modes/sdd-workflower.yaml`). Neither introduced a new phase.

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
- Phase 28 depends on Phase 27: Phase 27 must be complete (v1.21.0 released) before Phase 28
  work begins. Within Phase 28, rule-file renaming (WS-A), companion-skills normalization
  (WS-C), missing README authoring (WS-F), agent-persona mode section (WS-G), and AGENT.md
  generation (WS-L) are independent entry points that can proceed in parallel. WS-D
  (`uses_subagents` flag) must complete before WS-E (CI opener enforcement), as the
  `validate-skill.sh` update covers both. WS-A must complete before WS-B (convention
  documentation) so canonical prefixed names are known. WS-H (mode opener docs) can proceed
  alongside WS-G. WS-I (installer redesign) is independent and the longest workstream.
  All of WS-A through WS-I and WS-K and WS-L must complete before WS-J (release rotation)
  begins.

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

## Phase 28 — Rule File Ordering, Skill Metadata & Companion Skills Normalization, CI Enforcement, Installer Redesign, and AGENT.md Scaffolding

**Target Release:** v1.22.0
**Status:** ✅ Complete
**Depends On:** Phase 27 complete (v1.21.0 released)

### Objectives

1. Rename all rule files in `rules/` to carry zero-padded numeric load-order prefixes.
2. Document the rule naming convention in `specs/constitution.md`, `docs/ARCHITECTURE.md`, and `README.md`.
3. Normalize all `SKILL.md` Companion Skills table cells to plain skill names only (no Markdown links, no inline-code formatting).
4. Add a `uses_subagents` YAML boolean to every `SKILL.md` frontmatter `metadata` block.
5. Add a CI check enforcing the canonical subagent opener in every `subagent-guide.md`.
6. Add missing `README.md` files for the 12 skills currently lacking one.
7. Add a **SDD LIFECYCLE AGENT PERSONAS** section to `modes/sdd-workflower.yaml` `roleDefinition`.
8. Document the canonical subagent-spawn opener explicitly in `customInstructions` of `modes/sdd-workflower.yaml`.
9. Redesign `install.sh` and `install.ps1` with dynamic artifact discovery, YAML-aware mode installation, and version-selection UX.
10. Complete release rotation for `1.22.0`.
11. Refresh `docs/` and `README.md` to reflect the post-Phase-28 state.
12. Generate scoped `AGENT.md` files via the `/init` skill.

### Current State and Assumptions

**Verified current state (inspected during planning):**

- `rules/` contains exactly 4 files, none with numeric prefixes: `critical.md`, `code-style.md`,
  `testing.md`, `documentation.md`. Load order is documented by name in `modes/sdd-workflower.yaml`
  `customInstructions` rule 11.
- `skills/` contains 17 skill directories. 5 have `README.md` (`git-workflows`, `go-qa`, `python-qa`,
  `rust-qa`, `sdd-docs`). 12 are missing `README.md`.
- All 17 `skills/*/references/subagent-guide.md` files exist (including the "Not applicable" stub
  for `git-workflows`).
- Two `subagent-guide.md` files use non-canonical openers:
  - `skills/quick-commit/references/subagent-guide.md` — no opener found; description opens with plain prose.
  - `skills/sdd-plan-next-phase/references/subagent-guide.md` — uses `"You are git-workflows-runner."`.
  - All other 12 guides (excluding the N/A stub) already use `**Act as the <persona> agent persona.**`.
- No `SKILL.md` currently contains a `uses_subagents` field.
- `modes/sdd-workflower.yaml` `roleDefinition` contains a **SDD LIFECYCLE SKILLS** section but no
  **SDD LIFECYCLE AGENT PERSONAS** section.
- `modes/sdd-workflower.yaml` `customInstructions` does not explicitly document the canonical
  subagent-spawn opener.
- `install.sh` and `install.ps1` both hard-code `SKILL_DIRS` arrays; neither installs the mode into
  `~/.bob/settings/custom_modes.yaml`; neither supports `--help`, `--dry-run`, or `--clean` flags.
- `agent_personas/` contains 10 `.md` persona files. `release-publish/references/subagent-guide.md`
  references three persona names (`release-preflight-clean-tree`, `release-preflight-tag-check`,
  `release-preflight-test-suite`) absent from `agent_personas/` — a discrepancy that must be resolved
  as a decision task during implementation before the opener-compliance CI check can pass for that file.
- No `AGENT.md` files exist anywhere in the repository.

**Assumptions (to be confirmed during implementation):**

- ASSUMPTION-P28-01: The `external-references/custom_modes.yaml` file was treated as read-only
  reference material and was not modified by the installer. The merge target was exclusively
  `~/.bob/settings/custom_modes.yaml`. (`external-references/` removed in v1.22.1.)
- ASSUMPTION-P28-02: `python3` is available on all supported install platforms for the YAML-aware
  mode merge. If absent, the installer skips mode installation and prints a clear manual-merge guide.
- ASSUMPTION-P28-03: No `AGENT.md` file already exists at any scope in the repository; generation
  via `/init` creates new files only.

### Deliverables

#### Workstream A — Ordered Rule-File Naming

Intended canonical load order (from `modes/sdd-workflower.yaml` `customInstructions` rule 11):

**Rename map:**

| Old filename | New filename |
|---|---|
| `rules/critical.md` | `rules/01-critical.md` |
| `rules/code-style.md` | `rules/02-code-style.md` |
| `rules/testing.md` | `rules/03-testing.md` |
| `rules/documentation.md` | `rules/04-documentation.md` |

Reference updates required in active files: `modes/sdd-workflower.yaml` (rule 11 filenames),
`docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `README.md`, and `specs/constitution.md`.
`install.sh` and `install.ps1` use glob discovery (`find ... -name "*.md"`) and require no
filename-specific change for the rename itself.

Stale-artifact handling: the installer `--clean` flag removes unordered filenames
(`critical.md`, `code-style.md`, `testing.md`, `documentation.md`) from the destination
`~/.bob/rules-sdd-workflower/` after copying the new prefixed files. Without `--clean`, a
warning is printed listing stale filenames.

Validation:
```bash
ls rules/*.md | grep -vE 'rules/[0-9]{2}-'   # no output = all prefixed
ls rules/*.md | sed 's|rules/\([0-9]*\)-.*|\1|' | sort | uniq -d   # no output = no dup prefixes
grep -rn "rules/critical\|rules/code-style\|rules/testing\|rules/documentation" \
  modes/ docs/ README.md specs/ --include="*.yaml" --include="*.md" | grep -v specs/phases/ \
  | grep -v specs/t26-18 | grep -v specs/plan.md | grep -v specs/tasks.md   # no output = no stale references
```

#### Workstream B — Rule Naming Convention Documentation

- Add a subsection to `specs/constitution.md` (under the rules/governance section) documenting:
  the zero-padded two-digit prefix format, how load order is determined, how new files are
  inserted, renumbering compatibility implications, and CI validation.
- Update `docs/ARCHITECTURE.md` rule files table to show prefixed names and describe ordering.
- Update `README.md` rule-file path references to use prefixed names.

#### Workstream C — Normalize Companion Skills References

Each Companion Skills table cell must contain the plain skill name only — no Markdown links,
no inline-code backtick formatting, no version annotations. Audit all 17 `skills/*/SKILL.md`
files. Schema established in `specs/t27-09-companion-section-template.md`.

Validation:
```bash
grep -n "\[.*\](.*SKILL\.md)" skills/*/SKILL.md     # no output = no Markdown links
grep -n "| \`[a-z-]*\` |" skills/*/SKILL.md          # no output = no inline-code cells
```

#### Workstream D — `uses_subagents` Frontmatter Metadata

Add `uses_subagents: true` or `uses_subagents: false` (native YAML boolean) to the `metadata`
block of every `SKILL.md`, immediately after `example_prompts`.

Expected values:

| Skill | `uses_subagents` |
|---|---|
| `git-workflows` | `false` |
| `go-qa` | `true` |
| `python-qa` | `true` |
| `quick-commit` | `true` |
| `release-prepare` | `true` |
| `release-publish` | `true` |
| `rust-qa` | `true` |
| `sdd-docs` | `true` |
| `sdd-plan-next-phase` | `true` |
| `sdd-populate-tasks` | `true` |
| `sdd-rotate-phase` | `true` |
| `sdd-status` | `true` |
| `sdd-validate` | `true` |
| `task-commit` | `false` |
| `task-implement` | `false` |
| `task-merge` | `false` |
| `task-verify` | `true` |

Update `scripts/validate-skill.sh` to enforce: field present; value is a native YAML boolean
(not a quoted string `"true"` / `"false"`); if `uses_subagents: true`, a `spawn_subagent` block
must exist in `references/subagent-guide.md`; if `uses_subagents: false`, no `spawn_subagent`
call appears in the SKILL.md body (grep for `spawn_subagent` in the body text below the
frontmatter fence — warn if found, as this indicates a mismatch between the declared value and
actual skill instructions).

Validation:
```bash
grep -L "uses_subagents" skills/*/SKILL.md          # no output = all files have the field
grep -n 'uses_subagents: "' skills/*/SKILL.md        # no output = no quoted string values
# Consistency: skills with uses_subagents: false must not reference spawn_subagent in body
for f in skills/*/SKILL.md; do
  val=$(awk '/^---$/{n++} n==2{print} n>2{exit}' "$f" | grep "uses_subagents:" | awk '{print $2}')
  if [ "$val" = "false" ] && grep -q "spawn_subagent" "$f"; then
    echo "MISMATCH: $f declares uses_subagents: false but contains spawn_subagent"
  fi
done   # no output = no mismatches
```

#### Workstream E — Enforce Canonical Subagent Opener in CI

Create `scripts/ci-validate-openers.sh`. For each `skills/*/references/subagent-guide.md`,
skip "Not applicable" stubs; for each `spawn_subagent` description block, verify the first
non-blank line matches one of the two accepted forms:

**Bold form (preferred):**
```
^\s*\*\*Act as the [a-z][a-z0-9-]+ agent persona\.\*\*\s*$
```

**Unbolded form (fully compliant, not a downgrade):**
```
^\s*Act as the [a-z][a-z0-9-]+ agent persona\.\s*$
```

**Case-sensitivity:** The match is case-sensitive. Any capitalized variant (e.g.,
`act as the`, `ACT AS THE`, `Act As The`) is a CI failure, not a warning.
Both accepted forms must use exactly the casing shown above.

Additionally validate that the persona name (the `[a-z][a-z0-9-]+` capture group) matches
a file stem in `agent_personas/` (i.e., `agent_personas/<name>.md` must exist).

**Actionable failure output format:** On a failing file the script must emit:
```
FAIL: <path>: expected opener "Act as the <persona> agent persona." on first
non-blank line of spawn_subagent description block, got: "<actual line>"
```
Exit code is non-zero if any file fails. Each failing file produces exactly one FAIL line.

**Test fixtures** — create as part of this workstream:
- `scripts/tests/fixtures/opener-valid-bold.md` — a minimal description block whose first
  non-blank line is `**Act as the sdd-docs-agent agent persona.**` (must pass).
- `scripts/tests/fixtures/opener-valid-unbolded.md` — same with no bold markers (must pass).
- `scripts/tests/fixtures/opener-wrong-wording.md` — first non-blank line is
  `"You are the sdd-docs-agent."` (must fail).
- `scripts/tests/fixtures/opener-wrong-persona.md` — persona name absent from
  `agent_personas/` (must fail).
- `scripts/tests/fixtures/opener-wrong-case.md` — first non-blank line is
  `"act as the sdd-docs-agent agent persona."` (must fail — case mismatch).
- `scripts/tests/fixtures/opener-not-applicable.md` — file body contains only
  `Not applicable` (must be skipped, script exits 0 for this file).

Add a `--self-test` flag to `ci-validate-openers.sh` that runs the script against the six
fixture files and verifies expected pass/fail outcomes. Include this as a CI step
(before the main validation sweep) to ensure the script's own logic is sound.

Canonical opener fixes required:
- `skills/quick-commit/references/subagent-guide.md` — add `**Act as the quick-commit-agent agent persona.**` as first line of description.
- `skills/sdd-plan-next-phase/references/subagent-guide.md` — replace `"You are git-workflows-runner."` with `**Act as the git-workflows-runner agent persona.**`.

Add the check as a new step in `.github/workflows/skill-lint.yml`. Local parity: add an
equivalent check to `scripts/validate-skill.sh`.

Blocking dependency: the three `release-preflight-*` persona names referenced in
`skills/release-publish/references/subagent-guide.md` must be resolved (DEC-NEEDED-P28-01)
before the CI check can pass for that file.

#### Workstream F — Add Missing Skill READMEs

Create `README.md` for each of the 12 skills currently missing one, using
`skills/sdd-docs/README.md` as the structural benchmark. Required sections per file:
skill name (H1), what it does, how to invoke, example output, workflow/structure,
companion skills (where applicable), subagent usage (consistent with `uses_subagents`),
see-also link to `SKILL.md`.

Skills: `quick-commit`, `release-prepare`, `release-publish`, `sdd-plan-next-phase`,
`sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`, `task-commit`,
`task-implement`, `task-merge`, `task-verify`.

Validation:
```bash
for d in skills/*/; do [ -f "${d}README.md" ] || echo "MISSING: $d"; done   # no output
```

#### Workstream G — SDD Lifecycle Agent Personas in Mode `roleDefinition`

Add a **SDD LIFECYCLE AGENT PERSONAS:** bullet-list section to `roleDefinition` in
`modes/sdd-workflower.yaml`, immediately after the **SDD LIFECYCLE SKILLS:** section.
One entry per persona (10 total) with a one-line delegation-purpose summary. Format
mirrors the existing skills section.

Validation: persona count in added section equals `ls agent_personas/*.md | wc -l`; no
duplicate entries; YAML parses cleanly with `yaml.safe_load`.

#### Workstream H — Document Canonical Subagent Opener in Mode `customInstructions`

Within `SUBAGENT DELEGATION` in `customInstructions` of `modes/sdd-workflower.yaml`,
add an explicit **SUBAGENT OPENER — MANDATORY** note stating that every `spawn_subagent`
description must begin with:

```
Act as the <agent_persona_name> agent persona.
```

The wording must align exactly with the CI rule in Workstream E and with every
`subagent-guide.md`.

#### Workstream I — Redesign Installation and Version Selection

**Key changes to both `install.sh` and `install.ps1`:**

1. **Dynamic skill discovery** — replace hard-coded `SKILL_DIRS` array; discover all
   subdirectories of `skills/` containing a `SKILL.md` file.
2. **Mode installation** — new function `install_mode()`: YAML-aware merge of
   `modes/sdd-workflower.yaml` entry into `~/.bob/settings/custom_modes.yaml`.
   Strategy: python3 venv → parse → replace-or-append → validate → atomic write.
   Backup before modification; restore on failure. Skip with WARN if `python3` absent.
3. **New flags** — `--version <tag>` / `-Version`, `--help` / `-Help`,
   `--dry-run` / `-DryRun`, `--clean` / `-Clean`.
4. **Stale-artifact cleanup** (`--clean`) — removes old unordered rule filenames and
   warns about orphaned skill directories not present in the installed version.
5. **Colorized output** — INFO/SUCCESS/WARN/ERROR levels; color disabled when
   `NO_COLOR` is set or stdout is not a tty.
6. **Upgrade / downgrade** — same install procedure for any valid tag; stale artifacts
   warned (removed only with `--clean`); backup semantics for mode merge.
7. **Offline / local-clone behavior** — running either script without `--version` installs
   directly from the working tree (the default and baseline behavior). The `--version <tag>`
   flag is an additional capability that downloads the specified release tarball from GitHub
   Releases; offline use with a local clone is fully supported by simply omitting `--version`.
   Document this distinction in `--help` output and in `docs/INSTALL.md`.
8. **Tag validation and failure behavior** — when `--version <tag>` is specified:
   (a) the script queries the GitHub Releases API to confirm the tag exists before downloading;
   (b) if the tag is not found (HTTP 404 or empty release list), the script prints
   `ERROR: tag <tag> not found in GitHub releases` and exits non-zero without modifying any
   destination files; (c) on download error (network failure, partial download), the script
   aborts and leaves all destinations unchanged.
9. **Trusted download handling** — downloaded release tarballs are extracted to a temporary
   directory first; files are then copied from the temp directory to their destinations.
   The installer never pipes a remote download directly to a shell interpreter (`curl … | sh`).
   Integrity is delegated to GitHub Releases HTTPS; no additional checksum/signature step is
   planned (documented as R-P28-08 — accepted risk for the current release cycle).

Installer YAML merge algorithm (pseudocode):
```
read source mode entry from modes/sdd-workflower.yaml
backup custom_modes.yaml → custom_modes.yaml.bak.<timestamp>
parse existing custom_modes.yaml (empty doc if missing)
if slug 'sdd-workflower' found: replace entry; else: append entry
write to .tmp file → yaml.safe_load validate → os.replace to real path
on any failure: restore backup
```

Validation scenarios (all documented in `validation.md`): fresh install; reinstall same
version; upgrade; downgrade; latest-version resolution; invalid tag; paths with spaces;
missing dest dirs; existing unrelated custom modes; existing same-slug mode; malformed
`custom_modes.yaml`; interrupted install; no-color/noninteractive; dynamic skill discovery;
Linux/macOS and Windows parity.

#### Workstream J — Release Rotation for `1.22.0`

At phase close: update `VERSION` → `1.22.0`; run `sync-skill-versions.sh`; update
`CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`; update `specs/plan.md` Phase 28 status
→ `✅ Complete`; verify CI clean; create phase snapshot `specs/phases/phase-28/`; tag
`v1.22.0`; publish GitHub release.

#### Workstream K — Refresh Codebase-Status Documentation

| File | Change |
|---|---|
| `README.md` | Prefixed rule file names; `uses_subagents` mention; mode install step; version `1.22.0` |
| `docs/ARCHITECTURE.md` | Rule files table → prefixed names + ordering; agent personas section; installer destinations (add mode) |
| `docs/INSTALL.md` | Mode installation step; new flags (`--version`, `--help`, `--dry-run`, `--clean`); stale-artifact upgrade note |
| `specs/constitution.md` | Rule naming convention subsection; `uses_subagents` as required frontmatter field |
| `specs/spec-index.md` | Register any new specs artifacts from Phase 28 |

#### Workstream L — AGENT.md via `/init`

Generate `AGENT.md` at six scopes using the `/init` skill:

| Scope | Path | Purpose |
|---|---|---|
| Repository root | `./AGENT.md` | Repository identity, key files, entry points, conventions |
| Skills | `./skills/AGENT.md` | SKILL.md schema, validate-skill.sh checks, reference layout |
| Agent personas | `./agent_personas/AGENT.md` | `.md` extension convention, frontmatter requirements |
| Rules | `./rules/AGENT.md` | Numeric prefix convention, load-order determination |
| Specs | `./specs/AGENT.md` | Document types, rotation policy, frozen vs. active distinction |
| Scripts | `./scripts/AGENT.md` | Shebang, `set -euo pipefail`, exit codes, `--dry-run` requirement |

After generation: review each file against `specs/constitution.md`; record contradictions as
follow-up tasks; do not duplicate constitution content verbatim. Add a governance rule to
`specs/constitution.md` §9 requiring `AGENT.md` updates in the same PR as structural changes.

### Cross-Reference and Impact Analysis

**Files to rename:**

| Old path | New path |
|---|---|
| `rules/critical.md` | `rules/01-critical.md` |
| `rules/code-style.md` | `rules/02-code-style.md` |
| `rules/testing.md` | `rules/03-testing.md` |
| `rules/documentation.md` | `rules/04-documentation.md` |

**Files to create:**

`skills/quick-commit/README.md`, `skills/release-prepare/README.md`,
`skills/release-publish/README.md`, `skills/sdd-plan-next-phase/README.md`,
`skills/sdd-populate-tasks/README.md`, `skills/sdd-rotate-phase/README.md`,
`skills/sdd-status/README.md`, `skills/sdd-validate/README.md`,
`skills/task-commit/README.md`, `skills/task-implement/README.md`,
`skills/task-merge/README.md`, `skills/task-verify/README.md`,
`scripts/ci-validate-openers.sh`,
`scripts/tests/fixtures/opener-valid-bold.md`,
`scripts/tests/fixtures/opener-valid-unbolded.md`,
`scripts/tests/fixtures/opener-wrong-wording.md`,
`scripts/tests/fixtures/opener-wrong-persona.md`,
`scripts/tests/fixtures/opener-wrong-case.md`,
`scripts/tests/fixtures/opener-not-applicable.md`,
`AGENT.md`, `skills/AGENT.md`, `agent_personas/AGENT.md`, `rules/AGENT.md`,
`specs/AGENT.md`, `scripts/AGENT.md`.

**Files to modify:**

`modes/sdd-workflower.yaml` (WS-A, WS-G, WS-H); `specs/constitution.md` (WS-B, WS-D);
`docs/ARCHITECTURE.md` (WS-B, WS-K); `docs/INSTALL.md` (WS-I, WS-K);
`README.md` (WS-A, WS-K); `specs/decisions.md` (WS-A forward-instruction refs);
`specs/spec-index.md` (WS-K); all 17 `skills/*/SKILL.md` (WS-C, WS-D);
`skills/quick-commit/references/subagent-guide.md` (WS-E);
`skills/sdd-plan-next-phase/references/subagent-guide.md` (WS-E);
`scripts/validate-skill.sh` (WS-D, WS-E);
`.github/workflows/skill-lint.yml` (WS-E);
`install.sh`, `install.ps1` (WS-I);
`VERSION`, `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md`, `specs/plan.md` (WS-J).

**Files inspected and determined unaffected:**

`install.sh` / `install.ps1` rule-glob logic (rename is extension-agnostic);
`scripts/validate_agent.py` (no Phase 28 scope);
`scripts/sync-skill-versions.sh` (no rule or persona refs);
`scripts/ci-lint.sh` (no rule paths; opener check is a new separate script);
all `specs/phases/**/` frozen snapshots;
`specs/t26-18-rule-inventory.md` (historical record; preserved unchanged);
`external-references/` (removed in v1.22.1 — no longer part of the repository layout).

**Discrepancy requiring a decision task during implementation:**

`release-publish/references/subagent-guide.md` references persona names
`release-preflight-clean-tree`, `release-preflight-tag-check`,
`release-preflight-test-suite` — not present in `agent_personas/`. Must be resolved
(DEC-NEEDED-P28-01) before WS-E CI check can pass for that file. Recommended default:
create the three missing persona `.md` files.

### Non-Goals for Phase 28

- Not redesigning agent persona content.
- Not adding new skills or deprecating existing ones.
- Not removing the 500-line SKILL.md cap (deferred; follow-up from Phase 27).
- Not rewriting archived phase history.
- Not modifying eval infrastructure.
- Not creating the `1.22.0` Git tag during planning.

### Dependencies

**Phase-level prerequisite:** Phase 27 complete (v1.21.0 released). ✅ Confirmed.

**Workstream dependency ordering:**

1. WS-A (rule renames) can begin immediately; must complete before WS-B.
2. WS-C, WS-F, WS-G, WS-L are independent entry points; parallelizable.
3. WS-D must complete before WS-E (`validate-skill.sh` updated together).
4. WS-H can proceed alongside WS-G (both in `modes/sdd-workflower.yaml`).
5. WS-I is independent; longest workstream.
6. WS-K can begin after WS-A, WS-D, WS-I finalize their schemas.
7. WS-J is terminal — all other workstreams must complete first.

### Risks and Migration Considerations

| ID | Risk | Severity | Probability | Mitigation |
|---|---|---|---|---|
| R-P28-01 | Rule renames break existing user installs that reference unordered names | M | H | `--clean` removes stale files; warning printed without `--clean`; constitution documents migration |
| R-P28-02 | YAML-aware mode merge corrupts `custom_modes.yaml` | H | L | Backup + atomic write + parse-validate; restore on failure |
| R-P28-03 | `release-publish` guide references non-existent personas; CI opener check fails | H | H | Decision task DEC-NEEDED-P28-01 must be resolved before enabling the CI check |
| R-P28-04 | `uses_subagents` added as string `"true"` instead of boolean | M | M | `validate-skill.sh` enforces YAML boolean type |
| R-P28-05 | `python3` absent on user system blocks mode installation | M | M | Installer skips mode install with WARN and prints manual-merge instructions |
| R-P28-06 | Dynamic skill discovery picks up `.gitkeep` or non-skill dirs | L | L | Filter by presence of `SKILL.md` in discovered directory |
| R-P28-07 | `/init` generates AGENT.md content contradicting `specs/constitution.md` | M | M | Review each generated file; record contradictions as follow-up tasks |
| R-P28-08 | Release tarball downloaded without checksum verification; MITM or tampered artifact possible | L | L | Accepted risk: integrity delegated to GitHub Releases HTTPS; no `curl \| sh` pattern used; tarball extracted to temp dir before any copy |

**Rollback considerations:**
- Rule renames are `git mv`; reversible.
- SKILL.md frontmatter additions are isolated fields; removable.
- AGENT.md files are new additions with no side effects; removable.
- Installer changes are isolated to `install.sh` / `install.ps1`; reversible from git history.
- Mode YAML changes are reversible from git history.

### Exit Criteria

- [x] All four rule files in `rules/` carry zero-padded numeric prefixes (`01-`–`04-`).
- [x] All references to old unordered rule filenames in active files are replaced.
- [x] Rule naming convention documented in `specs/constitution.md` and `docs/ARCHITECTURE.md`.
- [x] All 17 `SKILL.md` Companion Skills tables use plain skill names only.
- [x] All 17 `SKILL.md` files contain `uses_subagents` as a native YAML boolean.
- [x] `scripts/validate-skill.sh` enforces `uses_subagents` field presence and type.
- [x] `scripts/ci-validate-openers.sh` exists and exits 0 for all compliant `subagent-guide.md` files.
- [x] `.github/workflows/skill-lint.yml` includes the opener-compliance step.
- [x] `skills/quick-commit/references/subagent-guide.md` and `skills/sdd-plan-next-phase/references/subagent-guide.md` updated to canonical opener form.
- [x] All 12 missing skill `README.md` files created and conforming to `sdd-docs/README.md` structure.
- [x] `modes/sdd-workflower.yaml` `roleDefinition` contains a **SDD LIFECYCLE AGENT PERSONAS** section listing all 10 personas.
- [x] `modes/sdd-workflower.yaml` `customInstructions` explicitly documents the mandatory subagent opener.
- [x] `install.sh` and `install.ps1` use dynamic discovery, install the mode via YAML merge, and support `--version`/`--help`/`--dry-run`/`--clean`.
- [x] All installer validation scenarios pass (see `validation.md`).
- [x] All 6 scoped `AGENT.md` files generated and reviewed.
- [x] `docs/` and `README.md` reflect the post-Phase-28 state.
- [x] `scripts/ci-lint.sh` and `scripts/ci-validate.sh` exit 0.
- [x] Phase 28 snapshot committed to `specs/phases/phase-28/`.
- [x] `CHANGELOG.md` updated with Phase 28 entries.
- [x] `VERSION` → `1.22.0`; all SKILL.md files synced.
- [x] `v1.22.0` tag published and GitHub release visible.
- [x] Phase 28 status set to `✅ Complete` only after all above gates pass with evidence.
