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

## Phase 25 — Repository Restructure, Architecture Documentation & `sdd-workflower` Mode

**Target Release:** v1.19.0
**Status:** ✅ Complete
**Depends On:** Phase 24 complete (v1.18.6 released)

### Objectives

1. Rename the repository to `sdd-workflower-agent`.
2. Rename the `agents/` directory to `agent_personas/`.
3. Consolidate all skill directories under a root `skills/` directory.
4. Document the complete repository architecture in `docs/ARCHITECTURE.md`.
5. Create a `sdd-workflower` Bob mode YAML in a root `modes/` directory.
6. Deprecate and remove `task-run` and `release-run` skills once the new mode fully covers their workflows.

### Deliverables

| # | Deliverable | Goal |
|---|-------------|------|
| D-25-01 | Repository renamed on GitHub and locally (`sdd-workflower-agent`) | Goal 1 |
| D-25-02 | All in-repo name references updated (`sdd-workflower-agent`) | Goal 1 |
| D-25-03 | `agents/` renamed to `agent_personas/`; all references updated | Goal 2 |
| D-25-04 | Root `skills/` directory created; 19 skill dirs moved inside it | Goal 3 |
| D-25-05 | All path references to skill dirs updated across specs, docs, scripts, install scripts | Goal 3 |
| D-25-06 | `docs/ARCHITECTURE.md` authored and committed | Goal 4 |
| D-25-07 | `modes/sdd-workflower.yaml` authored and committed | Goal 5 |
| D-25-08 | `task-run` and `release-run` removed; references migrated | Goal 6 |
| D-25-09 | Phase 25 snapshot committed to `specs/phases/phase-25/` | SDD governance |
| D-25-10 | `v1.19.0` tag published as GitHub release | Release |

### Non-Goals for This Phase

- Changing the skill content (SKILL.md bodies) of any skill other than path-reference updates.
- Introducing new skills or agent personas beyond any persona that may arise from the `sdd-workflower` mode creation.
- Modifying the CI/CD workflow beyond path updates required by the directory restructuring.
- Changing the eval infrastructure beyond updating paths.

### Dependencies

| Dependency | Required By |
|------------|-------------|
| Phase 24 complete (v1.18.6 released) | All goals |
| GitHub CLI (`gh`) available | Goal 1 (remote rename) |
| `create-mode` skill available in Bob | Goal 5 |
| `docs/ARCHITECTURE.md` committed | Goal 5 |
| Goal 1 + Goal 2 complete | Goal 3 |
| Goal 3 complete | Goal 4 |
| Goal 4 complete | Goal 5 |
| Goal 5 complete and validated | Goal 6 |

### Exit Criteria

- [x] Repository is accessible at `https://github.ibm.com/jfls/sdd-workflower-agent`.
- [x] `git remote -v` shows origin pointing to `sdd-workflower-agent`.
- [x] `agent_personas/` exists; `agents/` does not.
- [x] `skills/` exists containing all 17 skill directories (post-Goal-6); no skill directories remain at repo root.
- [x] All `SKILL.md` files pass `scripts/ci-lint.sh` and `scripts/ci-validate.sh`.
- [x] `docs/ARCHITECTURE.md` exists and describes the complete workflow.
- [x] `modes/sdd-workflower.yaml` exists and is valid YAML.
- [x] `skills/task-run/` and `skills/release-run/` do not exist.
- [x] `install.sh` and `install.ps1` install from `skills/` paths correctly.
- [x] Phase 25 snapshot committed to `specs/phases/phase-25/`.
- [x] `v1.19.0` tag published as GitHub release.

### Goal 1 — Rename the Repository (`sdd-workflower-agent`)

#### Scope

Rename the GitHub repository and update the local git remote to point to the new name. Identify and update every file in the repository that references the old name.

#### Files expected to reference repository name

| File | Type of reference |
|------|-------------------|
| `README.md` | Repository name, clone URL, badge URLs |
| `CONTRIBUTING.md` | Repository name, clone URL |
| `docs/INSTALL.md` | Repository name, install URL, clone URL |
| `install.sh` | Log messages, comments |
| `install.ps1` | Log messages, comments |
| `specs/plan.md` | Architecture Overview section, comments |
| `specs/spec-index.md` | Header description, repository name |
| `specs/decisions.md` | Header description |
| `specs/constitution.md` | Repository name references |
| `specs/requirements.md` | Repository name references |
| `scripts/ci-release.sh` | Repository name in release notes |
| `.github/workflows/release.yml` | Repository references |
| `.github/workflows/skill-lint.yml` | Repository references |
| Any `phases/*/` snapshot files | Historical references (do not rewrite; add a note) |

#### Ordered tasks

1. Record DEC-041: repository rename decision (rationale, old name, new name, scope).
2. Run `gh repo rename sdd-workflower-agent` to rename the GitHub remote.
3. Update local git remote: `git remote set-url origin <new-url>`.
4. Audit all files for repository string references.
5. Update identified files (exclude `specs/phases/` frozen snapshots; add note in `phases/README.md` explaining the rename).
6. Run `scripts/ci-lint.sh` and `scripts/ci-validate.sh` to confirm no breakage.
7. Commit: `chore: rename repository to sdd-workflower-agent`.

#### Acceptance criteria

- `git remote -v` shows `sdd-workflower-agent` in origin URL.
- `grep -r "sdd-workflow" . --include="*.md" --include="*.sh" --include="*.yaml" --include="*.yml" --include="*.ps1" | grep -v "specs/phases/"` returns no matches.
- `scripts/ci-lint.sh` passes with no new warnings.

#### Risks & migration

- GitHub automatically redirects the old URL for a period; dependent users should update their remotes.
- Any external CI badges or links will break immediately; README badge URLs must be updated.
- The frozen `specs/phases/` snapshots intentionally retain the old name — document this in `phases/README.md`.

---

### Goal 2 — Rename the Agent Personas Directory (`agents/` → `agent_personas/`)

#### Scope

Rename the `agents/` directory to `agent_personas/`. Identify and update every reference to `agents/` in install scripts, documentation, specs, CI scripts, and SKILL.md files.

#### Files expected to reference `agents/`

| File | Type of reference |
|------|-------------------|
| `install.sh` | Directory copy logic (`agents/` → `~/.bob/agents/`) |
| `install.ps1` | Directory copy logic |
| `docs/INSTALL.md` | Description of agents install path |
| `specs/plan.md` | Architecture Overview component table |
| `specs/spec-index.md` | SPEC-023 (persona-creator consultation for `agents/`) |
| `specs/decisions.md` | DEC-008 (persona-creator rule), DEC-017–DEC-040 (per-persona decisions) |
| `specs/constitution.md` | §7.6 governing rule |
| `scripts/validate_agent.py` | Path references if hardcoded |
| SKILL.md files referencing `agents/` directory | Cross-references in companion files |
| `agents/*.yaml` files themselves | Internal self-references if any |
| `.github/workflows/release.yml` | If it uploads agents directory |

#### Ordered tasks

1. Record DEC-042: `agents/` → `agent_personas/` rename decision (rationale, impact).
2. `git mv agents agent_personas` — rename the directory.
3. Audit all files for `agents/` references (excluding frozen `specs/phases/` snapshots):
   `grep -r "agents/" . --include="*.md" --include="*.sh" --include="*.yaml" --include="*.yml" --include="*.ps1" | grep -v "specs/phases/"`.
4. Update `install.sh` and `install.ps1`: change source path from `agents/` to `agent_personas/`; keep destination `~/.bob/agents/` (the Bob install target is unchanged).
5. Update `specs/plan.md` Architecture Overview.
6. Update `specs/spec-index.md` SPEC-023 description and managed-directories list.
7. Update `specs/decisions.md` DEC-008 and any subsequent decisions that reference `agents/`.
8. Update `specs/constitution.md` §7.6.
9. Update `docs/INSTALL.md`.
10. Update any SKILL.md companion files that cross-reference `agents/`.
11. Run `scripts/ci-lint.sh` and `scripts/ci-validate.sh`.
12. Commit: `chore: rename agents/ → agent_personas/`.

#### Acceptance criteria

- `test -d agent_personas` passes.
- `test ! -d agents` passes.
- `grep -r "agents/" . --include="*.md" --include="*.sh" --include="*.yaml" --include="*.yml" --include="*.ps1" | grep -v "specs/phases/" | grep -v "~/.bob/agents"` returns no matches.
- `install.sh` dry-run copies from `agent_personas/` correctly.
- `scripts/ci-lint.sh` passes with no new warnings.

#### Risks & migration

- Users who have pinned scripts pointing to `agents/` in the repository will need to update.
- The Bob install target (`~/.bob/agents/`) is deliberately unchanged — this is install target, not source directory.

---

### Goal 3 — Consolidate Skills Under a Root `skills/` Directory

#### Scope

Create a `skills/` directory at repository root and move the following 19 skill directories into it:

```
git-workflows, release-prepare, sdd-docs, task-run, sdd-rotate-phase,
quick-commit, sdd-validate, python-qa, go-qa, release-run, release-publish,
task-merge, sdd-plan-next-phase, rust-qa, task-verify, sdd-populate-tasks,
task-implement, sdd-status, task-commit
```

Update every path reference across specs, docs, scripts, and install scripts.

#### Files and patterns expected to require updates

| File / Pattern | What changes |
|----------------|--------------|
| `install.sh` `SKILL_DIRS` array | Entry paths remain bare names; install logic must prepend `skills/` source path |
| `install.ps1` | Same as `install.sh` |
| `docs/INSTALL.md` | Repository layout description |
| `specs/plan.md` | Architecture Overview component tree (system components block) |
| `specs/spec-index.md` | All `Primary Docs` links that reference `../git-workflows/`, `../task-run/`, etc. |
| `specs/constitution.md` | Managed-directories list (§7.5 and elsewhere) |
| `specs/decisions.md` | Any decision that includes a relative path to a skill directory |
| `scripts/ci-lint.sh` | Path globs for SKILL.md discovery (e.g. `*/SKILL.md` may need to become `skills/*/SKILL.md`) |
| `scripts/ci-validate.sh` | Per-skill path invocations |
| `scripts/ci-release.sh` | Any skill-path references |
| `scripts/sync-skill-versions.sh` | Glob for SKILL.md discovery |
| `.github/workflows/skill-lint.yml` | Paths for SKILL.md discovery |
| `.github/workflows/release.yml` | Paths for skill dir copying |
| `README.md` | Repository layout diagram |
| SKILL.md files that cross-reference sibling skills | Relative paths to companion skills |

#### Ordered tasks

1. Create `skills/` directory.
2. `git mv` each of the 19 skill directories into `skills/`:
   `git mv git-workflows skills/git-workflows` (repeat for each).
3. Audit all files for bare skill-directory references:
   `grep -rn "git-workflows\|release-prepare\|sdd-docs\|task-run\|sdd-rotate-phase\|quick-commit\|sdd-validate\|python-qa\|go-qa\|release-run\|release-publish\|task-merge\|sdd-plan-next-phase\|rust-qa\|task-verify\|sdd-populate-tasks\|task-implement\|sdd-status\|task-commit" . --include="*.md" --include="*.sh" --include="*.yaml" --include="*.yml" --include="*.ps1" | grep -v "specs/phases/"`.
4. Update `install.sh`: change the source directory prefix from repo root to `skills/`; keep the destination paths unchanged (`~/.bob/skills/<skill-name>/`).
5. Update `install.ps1` equivalently.
6. Update `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, `scripts/sync-skill-versions.sh` to discover SKILL.md files under `skills/*/SKILL.md`.
7. Update `.github/workflows/skill-lint.yml` and `.github/workflows/release.yml`.
8. Update `specs/plan.md` Architecture Overview component tree.
9. Update `specs/spec-index.md` `Primary Docs` links (≈ 129 rows).
10. Update `specs/constitution.md` managed-directories list.
11. Update `specs/decisions.md` for decisions that contain relative skill-dir paths.
12. Update `README.md` repository layout section.
13. Update `docs/INSTALL.md`.
14. Run `bash scripts/ci-lint.sh` and `bash scripts/ci-validate.sh`.
15. Commit: `chore: consolidate skill directories under skills/`.

#### Acceptance criteria

- `test -d skills/git-workflows` passes (and equivalently for all 19 skills).
- No skill directories remain at repository root (only `skills/`, `agent_personas/`, `scripts/`, `docs/`, `specs/`, `.github/`, etc.).
- `bash scripts/ci-lint.sh` passes with no new warnings.
- `bash scripts/ci-validate.sh` passes with no new warnings.
- `bash install.sh --dry-run` (or equivalent) shows correct source paths under `skills/`.
- `grep -rn "^git-workflows\|^release-prepare\|^sdd-docs" . --include="*.sh" | grep -v "skills/"` returns no matches.

#### Risks & migration

- High blast radius: ~129 `spec-index.md` links plus every `companion-skills.md` relative path in every skill. A scripted bulk update followed by manual diff review is recommended.
- CI scripts that use shell globs like `*/SKILL.md` must be updated to `skills/*/SKILL.md` or they will silently find zero files.
- install.ps1 Windows path handling must be tested after update.

---

### Goal 4 — Document the Repository Architecture (`docs/ARCHITECTURE.md`)

#### Scope

Analyze the complete workflow of all skills in `skills/` and all agent personas in `agent_personas/`. Produce `docs/ARCHITECTURE.md` describing the system end-to-end.

#### Required content for `docs/ARCHITECTURE.md`

- **Overview**: Purpose of the repository; what problems it solves.
- **Skill inventory**: Table listing all skills, their trigger phrases, and a one-sentence description.
- **Agent persona inventory**: Table listing all personas in `agent_personas/`, what skill uses them, and their delegation role.
- **Workflow diagrams** (Mermaid or ASCII): at minimum —
  - Task execution pipeline: `sdd-docs` → `sdd-plan-next-phase` → `sdd-populate-tasks` → `task-implement` → `task-verify` → `task-commit` → `task-merge` → `sdd-status` → `sdd-rotate-phase`
  - Release pipeline: `release-prepare` → `release-publish` (`release-run` orchestrates)
  - Language QA pipelines: `go-qa`, `python-qa`, `rust-qa`
  - Git workflow skill: `git-workflows`, `quick-commit`
  - Validation skill: `sdd-validate`
- **Interactions**: Which skills call each other or share personas.
- **Directory layout**: Updated post-Phase-25 layout showing `skills/`, `agent_personas/`, `scripts/`, `docs/`, `specs/`, `modes/`.
- **Governance**: Reference to `specs/constitution.md` and `specs/decisions.md`.

#### Ordered tasks

1. Read all SKILL.md files in `skills/` (one pass per skill; focus on description, trigger phrases, workflow steps).
2. Read all persona YAML files in `agent_personas/`.
3. Author `docs/ARCHITECTURE.md` following the required content outline above.
4. Have the author (or a reviewer) verify that every skill and every persona is mentioned.
5. Commit: `docs: add ARCHITECTURE.md`.

#### Acceptance criteria

- `test -f docs/ARCHITECTURE.md` passes.
- File contains sections for each of: overview, skill inventory, agent persona inventory, at least one workflow diagram, directory layout.
- All 19 skills appear in the skill inventory table.
- All 10 agent personas appear in the persona inventory table.
- File passes `scripts/ci-lint.sh` (no broken relative links checked by lint).

#### Risks

- Content drift: if skills are added or personas are added in a future phase, `ARCHITECTURE.md` must be updated. Add a maintenance rule to `constitution.md` specifying that `ARCHITECTURE.md` must be updated when skills or personas are added/removed.

---

### Goal 5 — Create the `sdd-workflower` Mode

#### Scope

Using `docs/ARCHITECTURE.md` and the `create-mode` skill, create `modes/sdd-workflower.yaml` — a Bob mode that orchestrates the full SDD workflow and incorporates the pipelines currently handled by `task-run` and `release-run`.

#### Proposed YAML file

- **Filename:** `sdd-workflower.yaml`
- **Root-level path:** `modes/sdd-workflower.yaml`

#### Mode responsibilities

The `sdd-workflower` mode must:

1. Guide users through the full SDD project lifecycle: constitution → requirements → planning → task generation → task execution → validation → phase rotation → release.
2. Know how to invoke each skill in the correct order, passing appropriate context.
3. Incorporate the `task-run` pipeline (implement → verify → commit → merge) as an internal workflow step.
4. Incorporate the `release-run` pipeline (release-prepare → release-publish) as an internal workflow step.
5. Provide an explicit approval gate — implemented via `ask_followup_question` — before any destructive or irreversible action. This includes, but is not limited to: committing changes, opening a PR, merging a PR, tagging a release, pushing to a remote, and running the release pipeline. The agent must never proceed with these actions until the user has explicitly confirmed via `ask_followup_question`.
6. Use the globally installed `github-cli` skill for all GitHub-side version control operations: opening pull requests, managing branches, tagging releases, and linking commits to issues.
7. Surface the companion agent personas from `agent_personas/` as available delegates.
8. Utilize `spawn_subagent` and `start_subtask` tools when needed to isolate focused subtasks, execute specialized helper routines, or manage task context cleanly. When dispatching subagents via `spawn_subagent`, the spawned subagents must always be of `general` type (`name: "general"`).
9. Always take into account the use of the `date` command whenever new content associated with a timestamp or date must be added to a file (such as `RELEASE_NOTES.md` entries, release date headings in `CHANGELOG.md`, snapshot notes, etc.) to ensure accurate real-time timestamps instead of guessing or hardcoding dates.
10. Enforce the constitutional rules in `specs/constitution.md` (minimal diffs, no broad refactors, test updates required).

#### How the mode coordinates skills and personas

```
sdd-workflower mode
│
├── SDD Document Management
│   ├── sdd-docs (create/maintain specs/)
│   ├── sdd-plan-next-phase (draft next plan.md phase)
│   ├── sdd-populate-tasks (populate tasks.md)
│   ├── sdd-validate (validate specs/)
│   └── sdd-rotate-phase (snapshot + rotate phase)
│
├── Task Execution Pipeline  [replaces task-run]
│   ├── task-implement
│   ├── task-verify
│   ├── task-commit
│   └── task-merge
│
├── Release Pipeline  [replaces release-run]
│   ├── release-prepare
│   └── release-publish
│
├── Language QA
│   ├── go-qa
│   ├── python-qa
│   └── rust-qa
│
├── Version Control
│   ├── git-workflows
│   ├── quick-commit
│   └── github-cli  [globally installed skill — PR creation, branch management, release tagging, issue linking]
│
└── Status & Monitoring
    └── sdd-status
```

Agent personas available as delegates:
- `sdd-snapshot-agent` (used by `sdd-rotate-phase`)
- `sdd-status-analyzer` (used by `sdd-status`)
- `git-workflows-runner` (used by `git-workflows`)
- `gh-workflows-runner` (used by `git-workflows`)
- `go-qa-runner` (used by `go-qa`)
- `python-qa-runner` (used by `python-qa`)
- `rust-qa-runner` (used by `rust-qa`)
- `quick-commit-agent` (used by `quick-commit`)
- `release-qa-reviewer` (used by `release-prepare`/`release-publish`)
- `release-changelog-validator` (used by `release-prepare`/`release-publish`)

When delegating tasks or running self-contained side work, the mode uses `spawn_subagent` (configured always with `name: "general"`) to run isolated tasks and return summaries, and `start_subtask` when a dedicated task instance with structured instructions and breadcrumb tracking is required.

#### Implementation process

The `sdd-workflower` mode YAML must be authored using the `create-mode` skill. The author must:
1. Activate `create-mode` skill.
2. Read `docs/ARCHITECTURE.md` to understand the full skill/persona inventory.
3. Read `external-references/custom_modes.yaml` for the mode YAML schema.
4. Read `external-references/spec-driven-dev-spec-kit.yaml` for a reference example.
5. Write `modes/sdd-workflower.yaml` following the schema.

#### Ordered tasks

1. Create `modes/` directory.
2. Activate `create-mode` skill; read `docs/ARCHITECTURE.md`, the schema reference, and the example mode.
3. Author `modes/sdd-workflower.yaml`.
4. Validate the YAML with `python3 -c "import yaml; yaml.safe_load(open('modes/sdd-workflower.yaml'))"`.
5. Use `ask_followup_question` to present the authored YAML to the user and confirm before committing.
6. Commit: `feat: add sdd-workflower mode`.
7. Update `README.md` to document the new mode.

#### Acceptance criteria

- `test -f modes/sdd-workflower.yaml` passes.
- `python3 -c "import yaml; yaml.safe_load(open('modes/sdd-workflower.yaml'))"` exits 0.
- Mode YAML contains a `slug` of `sdd-workflower`.
- Mode YAML contains `roleDefinition` referencing the SDD workflow.
- Mode YAML contains `whenToUse` documenting the task-run and release-run replacements.
- Mode `roleDefinition` or system prompt explicitly instructs the agent to call `ask_followup_question` before any destructive action (commit, PR, merge, release, tag).
- Mode `roleDefinition` or system prompt documents the use of `spawn_subagent` and `start_subtask` when needed, specifying that spawned subagents must always use `name: "general"`.
- Mode `roleDefinition` or system prompt explicitly mandates executing the `date` command whenever new content associated with a timestamp is added to a file (e.g., `RELEASE_NOTES.md`, `CHANGELOG.md` release headers).
- `README.md` documents the mode.

#### Risks

- Mode YAML schema may evolve; pin to the schema version found in `external-references/custom_modes.yaml`.
- The mode description must be detailed enough to trigger Bob reliably — include trigger phrases matching the combined trigger sets of `task-run` and `release-run`.

---

### Goal 6 — Deprecate and Remove `task-run` and `release-run`

#### Scope

Remove `skills/task-run/` and `skills/release-run/` after the `sdd-workflower` mode has been validated as a full functional replacement. Migrate all references and update all documentation.

#### Validation criteria proving functional coverage (must pass before removal)

| Coverage check | Evidence required |
|----------------|-------------------|
| Task execution pipeline (`task-implement` → `task-verify` → `task-commit` → `task-merge`) covered by `sdd-workflower` mode | Mode YAML contains explicit step definitions for each sub-skill |
| Release pipeline (`release-prepare` → `release-publish`) covered by `sdd-workflower` mode | Mode YAML contains explicit release pipeline steps |
| `task-run` trigger phrases are present in `sdd-workflower` `whenToUse` | `grep` check on `modes/sdd-workflower.yaml` |
| `release-run` trigger phrases are present in `sdd-workflower` `whenToUse` | `grep` check on `modes/sdd-workflower.yaml` |

#### Migration of references and dependencies

| File | Change |
|------|--------|
| `specs/plan.md` | Update Architecture Overview component table: mark `task-run` / `release-run` as removed; note `sdd-workflower` mode as replacement |
| `specs/spec-index.md` | Update SPEC-008 (`task-run`) and SPEC-011 (`release-run`) to status **Removed** |
| `specs/decisions.md` | Record DEC-043: rationale for deprecation, coverage proof, removal date |
| `specs/constitution.md` | Remove `task-run` and `release-run` from managed-directories list |
| `install.sh` / `install.ps1` | Remove `task-run` and `release-run` from `SKILL_DIRS` array |
| `scripts/ci-validate.sh` | Remove `task-run` and `release-run` validation entries |
| `README.md` | Remove or redirect references |
| `docs/INSTALL.md` | Remove or redirect references |
| Any companion-skills.md that references `task-run` or `release-run` | Update to reference `sdd-workflower` mode |

#### Removal procedure

1. Record DEC-043: deprecation decision.
2. Confirm functional coverage gates all pass (table above).
3. `git rm -r skills/task-run skills/release-run`.
4. Update all reference files (see migration table).
5. Run `bash scripts/ci-lint.sh` and `bash scripts/ci-validate.sh`.
6. Commit: `chore: remove task-run and release-run (superseded by sdd-workflower mode)`.

#### Ordered tasks

1. Verify `sdd-workflower` mode coverage — run all four coverage checks.
2. Record DEC-043.
3. `git rm -r skills/task-run skills/release-run`.
4. Remove from `install.sh` `SKILL_DIRS`.
5. Remove from `install.ps1`.
6. Remove from `scripts/ci-validate.sh`.
7. Update `specs/plan.md` Architecture Overview.
8. Update `specs/spec-index.md` SPEC-008 and SPEC-011.
9. Update `specs/constitution.md` managed-directories list.
10. Update all `companion-skills.md` files that cross-reference `task-run` or `release-run`.
11. Update `README.md` and `docs/INSTALL.md`.
12. Run `bash scripts/ci-lint.sh` and `bash scripts/ci-validate.sh`.
13. Commit.

#### Acceptance criteria

- `test ! -d skills/task-run` passes.
- `test ! -d skills/release-run` passes.
- `grep -r "task-run\|release-run" . --include="*.sh" --include="*.yaml" --include="*.yml" --include="*.ps1" | grep -v "specs/phases/" | grep -v "DEC-043" | grep -v "sdd-workflower"` returns no matches.
- `bash scripts/ci-lint.sh` passes with no new warnings.
- SPEC-008 and SPEC-011 in `specs/spec-index.md` show status **Removed**.

#### Backward-compatibility

- The old `task-run` and `release-run` SKILL.md trigger phrases must be captured in the `sdd-workflower` mode `whenToUse` field so existing Bob invocations continue to route correctly.
- GitHub release notes for v1.19.0 must explicitly call out the removal and the migration path.

---

### Risks & Tradeoffs

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-25-01 | Large blast radius for Goal 3 path updates (≈ 129 spec-index links + companion files) | H | H | Scripted bulk update + manual diff review before commit |
| R-25-02 | CI scripts that glob `*/SKILL.md` silently find zero files after move | H | M | Explicitly test CI scripts after path update; verify output counts |
| R-25-03 | `sdd-workflower` mode YAML schema mismatch with Bob | M | M | Validate YAML against `custom_modes.yaml` schema; load-test in Bob before removing `task-run`/`release-run` |
| R-25-04 | `task-run` / `release-run` removal breaks users who have not updated | M | L | Grace period in v1.18.x minor releases; clear migration notes in CHANGELOG and README |
| R-25-05 | `docs/ARCHITECTURE.md` becomes stale on next skill addition | L | H | Add maintenance rule to `constitution.md` |
| R-25-06 | GitHub repo rename invalidates third-party CI badge URLs | L | M | Update badge URLs in README as part of Goal 1 |
| R-25-07 | `agent_personas/` path change breaks users who reference `agents/` in local scripts | M | L | Document migration in CHANGELOG; Bob install target (`~/.bob/agents/`) is unchanged |
