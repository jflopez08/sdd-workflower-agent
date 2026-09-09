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
- Phase 6 depends on Phase 5: new skills, agent personas and workflows must pass the eval infrastructure before enhancing the release skills.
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

## Phase 8 — Subagent Personas for Release Skills & Deferred Skill Candidates

**Target Release:** v1.8.0
**Status:** ✅ Complete 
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

---