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

## Phase 14 — `task-run` Skill Enhancement

**Target Release:** v1.14.0
**Status:** ✅ Complete 
**Depends On:** Phase 13 complete (v1.13.0 released)

### Objectives

- Slim `task-run/SKILL.md` to ≤ 500 lines by extracting heavy procedural content into
  companion reference and template files, following the `external-references/persona-creator/`
  directory pattern.
- Add companion skills cross-references to `qa-go`, `qa-rust`, `qa-python`, `git-workflows`,
  `github-cli`, `release-publish`, and `release-prepare` where they are contextually relevant
  to the task pipeline.
- Evaluate agent personas from `agents/` for reuse; author new personas (via `persona-creator`)
  if a new subagent role would meaningfully improve orchestration.
- Add eval infrastructure so `task-run` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Activate `skill-creator` before modifying (per DEC-007 and §7.5). Rewrite
  `task-run/SKILL.md` to ≤ 500 lines. Move verbose command examples for the implement,
  verify, and commit sub-phases into reference files under `task-run/references/`.
  Add a **Companion Skills** section near the top listing:
  - `git-workflows` — branching, commit conventions, pre-merge hygiene
  - `github-cli` — PR creation, CI status, review operations
  - `qa-go` / `qa-rust` / `qa-python` — language-specific verify-phase test runners
  - `release-prepare` / `release-publish` — when the completed task triggers a release
  Version bumped to `"1.14.0"` in frontmatter.

#### Workstream B — Reference Files

Directory: `task-run/references/` (mirrors `external-references/persona-creator/references/`)

- **B1** — `task-run/references/pipeline-overview.md` — narrative description of the four
  phases (branch, implement, verify, commit), data flow between phases, confirmation pause
  contract, and stop/restart semantics. Includes decision table for when each sub-skill
  (`task-implement`, `task-verify`, `task-commit`) is invoked standalone vs. orchestrated.
- **B2** — `task-run/references/companion-skills.md` — concise catalogue of all companion
  skills: when to invoke each, which phase of the pipeline they serve, and example invocation
  patterns. Covers `git-workflows`, `github-cli`, `qa-go`, `qa-rust`, `qa-python`,
  `release-prepare`, `release-publish`.
- **B3** — `task-run/references/verify-phase-guide.md` — expand on Phase 2 (Verify):
  parallel subagent strategy for multi-suite projects, toolchain detection heuristics
  (Makefile, package.json, pyproject.toml, go.mod, Cargo.toml), and known edge cases.
- **B4** — `task-run/references/troubleshooting.md` — common failure patterns during the
  pipeline: dirty working tree on branch creation, task ID ambiguity, dependency task
  incomplete, test suite flakiness, push rejection, PR creation unavailable.

#### Workstream C — Templates

- **C1** — `task-run/templates/confirmation-pause.md` — structured template for the
  Confirmation Pause message (files changed, proposed commit, proceed prompt); annotated
  with the decision rules (yes / no / edit message).
- **C2** — `task-run/templates/final-report.md` — template for the Final Report output
  (task ID + goal, files, verification results, commit SHA, PR URL, next task).

#### Workstream D — Agent Personas

Evaluate existing agent personas in `agents/` for potential reuse in the `task-run` pipeline:

- **D1 — Evaluation:** Review `agents/git-workflows-runner.yaml` (local Git, pre-merge
  checks), `agents/gh-workflows-runner.yaml` (GitHub remote ops), `agents/quick-commit-agent.yaml`
  (commit + push delegate), and language-specific QA runners (`go-qa-runner.yaml`,
  `rust-qa-runner.yaml`, `python-qa-runner.yaml`). Assess whether any current persona
  can be delegated to during Phase 2 (Verify) or Phase 3 (Commit) without modification.
  Record assessment in `specs/decisions.md` as **DEC-028**.

- **D2 — New Persona (if warranted):** If DEC-028 concludes that a `task-run` orchestrator
  persona would provide meaningful value (e.g., a single entry-point agent that sequences
  implement → verify → commit delegation), activate `persona-creator` and author
  `agents/task-run-orchestrator.yaml`. The persona must define a strict canonical output
  schema (task result, files changed, verification status, commit SHA, PR URL, blocking
  issues) and a hard boundary on what it may and may not do (no force-push, no direct push
  to main, no auto-merge without user confirmation).

#### Workstream E — Eval Infrastructure

- **E1** — `task-run/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) run a simple Go task end-to-end,
  (2) stop at a failing verify step and report the error correctly,
  (3) present the Confirmation Pause and honor a user "no" response,
  (4) open a PR after a successful run,
  (5) handle a task with a dependency that is not yet complete,
  (6) delegate verify to a parallel subagent for a multi-suite project.
- **E2** — `task-run/evals/train.json` — trigger-training eval set (≥ 20 entries) covering
  task pipeline vocabulary.
- **E3** — `task-run/eval-viewer/` — copy shared eval-viewer pattern.
- **E4** — `task-run/scripts/validate_skill.py` — per-skill validation wrapper.
- **E5** — Update `scripts/ci-validate.sh` to include `task-run` in the eval pass.

#### Workstream F — SDD Docs Phase 14

- Update `specs/spec-index.md` with SPEC-075–SPEC-079.
- Update `specs/tasks.md` with Phase 14 tasks.
- Update `specs/validation.md` with Phase 14 validation gates.
- Update `specs/decisions.md` with DEC-028 (persona evaluation for `task-run`).
- Snapshot Phase 13 → `specs/phases/phase-13/` and rotate root files.
- Cut `v1.14.0` release.

### Target Directory Structure

```text
task-run/
├── SKILL.md                              # LLM-facing instructions, ≤ 500 lines (rewritten)
├── references/
│   ├── pipeline-overview.md              # B1
│   ├── companion-skills.md               # B2
│   ├── verify-phase-guide.md             # B3
│   └── troubleshooting.md                # B4
├── templates/
│   ├── confirmation-pause.md             # C1
│   └── final-report.md                   # C2
├── evals/
│   ├── evals.json                        # E1
│   └── train.json                        # E2
├── eval-viewer/                          # E3 (shared pattern copy)
└── scripts/
    └── validate_skill.py                 # E4
```

### Non-Goals for Phase 14

- Do **not** change the functional behavior of `task-run` — this is documentation and
  structure only.
- Do **not** add new pipeline phases or steps beyond what the current SKILL.md defines.
- Do **not** integrate a CI runner or GitHub Actions workflow specific to `task-run`.
- Do **not** change the skill's frontmatter `name` field.

### Dependencies

- Phase 13 must be complete.
- `skill-creator` must be activated before modifying `task-run/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring any new agent YAML (§7.6).
- DEC-028 (persona evaluation) must be recorded before D2 is authored.
- Workstream B must be complete before Workstream A is written, as A1 references
  the `task-run/references/` files.

### Exit Criteria

- [x] `task-run/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [x] `task-run/references/pipeline-overview.md`, `companion-skills.md`, `verify-phase-guide.md`, and `troubleshooting.md` exist.
- [x] `task-run/templates/confirmation-pause.md` and `final-report.md` exist.
- [x] Companion skills cross-references (`git-workflows`, `github-cli`, `qa-go`, `qa-rust`, `qa-python`, `release-prepare`, `release-publish`) are present in `task-run/SKILL.md`.
- [x] DEC-028 recorded in `specs/decisions.md` (persona evaluation result).
- [x] If a new persona was created: `agents/task-run-orchestrator.yaml` exists and passes `scripts/validate_agent.py`.
- [x] `task-run/evals/evals.json` contains 6 prompts.
- [x] `task-run/evals/train.json` contains ≥ 20 entries.
- [x] `scripts/ci-validate.sh` includes `task-run` in its eval pass.
- [x] `specs/decisions.md` contains DEC-028.
- [x] `specs/spec-index.md` updated with SPEC-075–SPEC-079.
- [x] `v1.14.0` tag published and GitHub release visible.

---