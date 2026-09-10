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
| Phase 18 | `task-verify` Skill Enhancement | 🔲 Planned | v1.17.0 → v1.18.0 |
| Phase 19 | `sdd-docs` Skill Enhancement | 🔲 Planned | v1.18.0 → v1.18.1 |
| Phase 20 | `sdd-plan-next-phase` Skill Enhancement | 🔲 Planned | v1.18.1 → v1.18.2 |
| Phase 21 | `sdd-populate-tasks` Skill Enhancement | 🔲 Planned | v1.18.2 → v1.18.3 |
| Phase 22 | `sdd-validate` Skill Enhancement | 🔲 Planned | v1.18.3 → v1.18.4 |
| Phase 23 | `status-sdd` → `sdd-status` Rename & Enhancement | 🔲 Planned | v1.18.4 → v1.18.5 |
| Phase 24 | `rotate-phase-sdd` → `sdd-rotate-phase` Rename & Enhancement | 🔲 Planned | v1.18.5 → v1.18.6 |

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

## Phase 18 — `task-verify` Skill Enhancement

**Target Release:** v1.18.0
**Status:** 🔲 Planned
**Depends On:** Phase 17 complete (v1.17.0 released)

### Objectives

- Slim `task-verify/SKILL.md` to ≤ 500 lines by extracting supporting content into
  companion reference files, following the `external-references/persona-creator/` directory
  pattern.
- Add companion skills cross-references to `qa-go`, `qa-rust`, `qa-python`, `git-workflows`,
  `github-cli`, `release-publish`, and `release-prepare`.
- Evaluate agent personas from `agents/` for reuse; author new personas (via `persona-creator`)
  if a subagent role would meaningfully improve the verification workflow. The language-specific
  QA runner personas (`go-qa-runner`, `rust-qa-runner`, `python-qa-runner`) are prime candidates
  for delegation from the verify phase.
- Add eval infrastructure so `task-verify` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Activate `skill-creator` before modifying (per DEC-007 and §7.5). Rewrite
  `task-verify/SKILL.md` to ≤ 500 lines. Move the toolchain detection heuristics and
  verbose command examples into reference files.
  Add a **Companion Skills** section listing:
  - `qa-go` — delegate Go test and vet runs; spawn `go-qa-runner` for parallel execution
  - `qa-rust` — delegate Cargo test and Clippy runs; spawn `rust-qa-runner`
  - `qa-python` — delegate pytest and ruff runs; spawn `python-qa-runner`
  - `git-workflows` — pre-merge hygiene checks alongside verify
  - `github-cli` — check CI workflow run status as a verify gate
  - `release-prepare` / `release-publish` — when verify is a release pre-flight
  Version bumped to `"1.18.0"` in frontmatter.

#### Workstream B — Reference Files

Directory: `task-verify/references/`

- **B1** — `task-verify/references/toolchain-detection.md` — heuristics for identifying
  the project's test toolchain: Makefile targets, `package.json` scripts, `pyproject.toml`
  tool sections, `go.mod` presence, `Cargo.toml` presence, fallback order, and how to
  report ambiguity.
- **B2** — `task-verify/references/parallel-verification.md` — strategy for spawning
  independent test suites as parallel subagents: which test targets can safely run in
  parallel, how to collect results, fail-fast semantics, and integration with QA runner
  agents (`go-qa-runner`, `rust-qa-runner`, `python-qa-runner`).
- **B3** — `task-verify/references/companion-skills.md` — catalogue of companion skills
  with invocation patterns: when to invoke each QA runner agent, when to use `github-cli`
  for CI status, and when `release-prepare` verification applies.
- **B4** — `task-verify/references/troubleshooting.md` — common failures: missing expected
  files, test command not found, flaky tests, partial test suite failure, coverage delta
  reporting, lint/vet failures vs. test failures.

#### Workstream C — Templates

- **C1** — `task-verify/templates/verification-report.md` — template for the Step 5
  verification report (per-command ✅ / ❌, full suite result, lint result, failure
  details with file path and line number, coverage delta, readiness conclusion).

#### Workstream D — Agent Personas

- **D1 — Evaluation:** Assess whether the existing language-specific QA runner personas
  (`agents/go-qa-runner.yaml`, `agents/rust-qa-runner.yaml`, `agents/python-qa-runner.yaml`)
  can be directly delegated to from the `task-verify` Phase 4 step (Broader Test Suite).
  Also assess `agents/git-workflows-runner.yaml` for pre-verify branch hygiene.
  Record in `specs/decisions.md` as **DEC-032**.

- **D2 — New Persona (if warranted):** If DEC-032 concludes that a language-agnostic
  verification coordinator persona would provide value — one that detects the toolchain
  and dispatches to the appropriate QA runner — activate `persona-creator` and author
  `agents/task-verify-coordinator.yaml`. The persona must accept a repository path,
  detect the active toolchain, delegate to the appropriate QA runner agent, and return
  a consolidated structured verification report.

#### Workstream E — Eval Infrastructure

- **E1** — `task-verify/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) verify a Go task with passing tests,
  (2) detect a missing expected file and stop with a clear report,
  (3) run a task verification command that fails and diagnose the error,
  (4) detect the toolchain from `pyproject.toml` and run the correct commands,
  (5) spawn parallel subagents for independent test suites,
  (6) report a coverage delta when the test runner provides it.
- **E2** — `task-verify/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **E3** — `task-verify/eval-viewer/` — copy shared eval-viewer pattern.
- **E4** — `task-verify/scripts/validate_skill.py` — per-skill validation wrapper.
- **E5** — Update `scripts/ci-validate.sh` to include `task-verify` in the eval pass.

#### Workstream F — SDD Docs Phase 18

- Update `specs/spec-index.md` with SPEC-095–SPEC-099.
- Update `specs/tasks.md` with Phase 18 tasks.
- Update `specs/validation.md` with Phase 18 validation gates.
- Update `specs/decisions.md` with DEC-032 (persona evaluation for `task-verify`).
- Snapshot Phase 17 → `specs/phases/phase-17/` and rotate root files.
- Cut `v1.18.0` release.

### Target Directory Structure

```text
task-verify/
├── SKILL.md                              # LLM-facing instructions, ≤ 500 lines (rewritten)
├── references/
│   ├── toolchain-detection.md            # B1
│   ├── parallel-verification.md          # B2
│   ├── companion-skills.md               # B3
│   └── troubleshooting.md                # B4
├── templates/
│   └── verification-report.md            # C1
├── evals/
│   ├── evals.json                        # E1
│   └── train.json                        # E2
├── eval-viewer/                          # E3 (shared pattern copy)
└── scripts/
    └── validate_skill.py                 # E4
```

### Non-Goals for Phase 18

- Do **not** change the five-step verification workflow structure.
- Do **not** add language-specific QA logic inline — delegate to QA skill companions instead.
- Do **not** integrate a CI runner specific to `task-verify`.
- Do **not** change the skill's frontmatter `name` field.

### Dependencies

- Phase 17 must be complete.
- `skill-creator` must be activated before modifying `task-verify/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring any new agent YAML (§7.6).
- DEC-032 (persona evaluation) must be recorded before D2 is authored.
- Phase 10, 11, and 12 QA runner agents (`go-qa-runner.yaml`, `rust-qa-runner.yaml`,
  `python-qa-runner.yaml`) must exist (already delivered) for D1 evaluation and D2 authoring.

### Exit Criteria

- [ ] `task-verify/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [ ] `task-verify/references/toolchain-detection.md`, `parallel-verification.md`, `companion-skills.md`, and `troubleshooting.md` exist.
- [ ] `task-verify/templates/verification-report.md` exists.
- [ ] Companion skills cross-references (`qa-go`, `qa-rust`, `qa-python`, `git-workflows`, `github-cli`, `release-prepare`, `release-publish`) are present in `task-verify/SKILL.md`.
- [ ] DEC-032 recorded in `specs/decisions.md`.
- [ ] If a new persona was created: `agents/task-verify-coordinator.yaml` exists and passes `scripts/validate_agent.py`.
- [ ] `task-verify/evals/evals.json` contains 6 prompts.
- [ ] `task-verify/evals/train.json` contains ≥ 20 entries.
- [ ] `scripts/ci-validate.sh` includes `task-verify` in its eval pass.
- [ ] `specs/decisions.md` contains DEC-032.
- [ ] `specs/spec-index.md` updated with SPEC-095–SPEC-099.
- [ ] `v1.18.0` tag published and GitHub release visible.

---

## Phase 19 — `sdd-docs` Skill Enhancement

**Target Release:** v1.18.1
**Status:** 🔲 Planned
**Depends On:** Phase 18 complete (v1.18.0 released)

### Objectives

- Enrich `sdd-docs/SKILL.md` with supporting files and directories following the
  `external-references/persona-creator/` pattern (references, templates, evals, scripts,
  eval-viewer).
- Add a **Companion Skills** section to `sdd-docs/SKILL.md` listing `git-workflows` and
  `github-cli` as companion skills, plus the agent personas `git-workflows-runner` and
  `gh-workflows-runner` as delegatable subagents.
- Enforce a **dependency-order rule** in `sdd-docs/SKILL.md`: when generating a `tasks.md`,
  tasks must always be ordered from the one with the fewest dependencies to the one with
  the most, so that no task is listed before all of its prerequisites.
- Activate `skill-creator` before any SKILL.md modification (per DEC-007 and §7.5).
- Evaluate existing agent personas from `agents/` for reuse in the SDD docs workflow;
  author new personas via `persona-creator` only if a new subagent role would add value.
- Add eval infrastructure so `sdd-docs` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Activate `skill-creator` before modifying (per DEC-007 and §7.5). Update
  `sdd-docs/SKILL.md` to:
  - Add a **Companion Skills** section listing:
    - `git-workflows` — branching, commit conventions, pre-merge hygiene relevant to SDD
      phase commits
    - `github-cli` — PR creation and CI status checks for phase-close releases
    - Agent personas: `git-workflows-runner` (local Git delegate) and `gh-workflows-runner`
      (GitHub remote ops delegate)
  - Add a **Task Ordering Rule** section stating: tasks generated for `tasks.md` must
    always be ordered from least dependencies to most dependencies. A task with no
    prerequisites is listed first; a task that depends on N other tasks in the same phase
    is listed after all of them.
  - Cross-reference new reference files under `sdd-docs/references/`.
  - Version bumped to `"1.18.1"` in frontmatter.

#### Workstream B — Reference Files

Directory: `sdd-docs/references/` (already partially populated; extend as needed)

- **B1** — `sdd-docs/references/task-ordering-guide.md` — authoritative explanation of
  the dependency-order rule for task generation: what "dependency" means in a `tasks.md`
  context, topological ordering algorithm description (leveled BFS), worked examples
  showing a before/after reordering, and edge cases (cycles detected → error, no
  dependencies → alphabetical within tier).
- **B2** — `sdd-docs/references/companion-skills.md` — concise catalogue of companion
  skills and personas: `git-workflows`, `github-cli`, `git-workflows-runner`,
  `gh-workflows-runner` — when each is relevant to SDD docs workflows and example
  invocation patterns.
- **B3** — `sdd-docs/references/troubleshooting.md` — common failures: missing `specs/`
  folder, constitution.md not found, circular task dependency detected, plan.md phase
  section incomplete, rotation attempted before snapshot.

#### Workstream C — Templates

- **C1** — `sdd-docs/templates/tasks-ordered.md` — annotated template showing a correctly
  dependency-ordered `tasks.md` block: tasks sorted tier-by-tier (T0 = no deps, T1 = deps
  on T0 tasks only, T2 = deps on T1 tasks, …), with comments explaining the ordering rule.
- **C2** — `sdd-docs/templates/phase-notes.md` — template for `phases/phase-xx/notes.md`
  capturing deviations, lessons learned, risks discovered, and follow-ups.

#### Workstream D — Agent Personas

- **D1 — Evaluation:** Review `agents/sdd-snapshot-agent.yaml` and
  `agents/sdd-status-analyzer.yaml` (if present). Assess whether either persona can be
  reused or referenced from `sdd-docs` workflows without modification. Also evaluate
  `agents/git-workflows-runner.yaml` and `agents/gh-workflows-runner.yaml` for phase-close
  commit and PR delegation. Record assessment in `specs/decisions.md` as **DEC-033**.

- **D2 — New Persona (if warranted):** If DEC-033 concludes that a dedicated `sdd-docs`
  orchestrator persona adds meaningful value, activate `persona-creator` and author the
  appropriate YAML under `agents/`. The persona must define a strict canonical output
  schema and hard boundaries on what it may and may not do.

#### Workstream E — Eval Infrastructure

- **E1** — `sdd-docs/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) initialize a full `specs/` folder for a new project,
  (2) generate a `tasks.md` with tasks correctly ordered by dependency (least to most),
  (3) detect a circular dependency in a proposed task list and report an error,
  (4) perform a phase snapshot and rotate root files correctly,
  (5) invoke `git-workflows-runner` to commit the SDD snapshot,
  (6) refuse to rotate before the snapshot is complete.
- **E2** — `sdd-docs/evals/train.json` — trigger-training eval set (≥ 20 entries) covering
  SDD docs vocabulary.
- **E3** — `sdd-docs/eval-viewer/` — copy shared eval-viewer pattern.
- **E4** — `sdd-docs/scripts/validate_skill.py` — per-skill validation wrapper.
- **E5** — Update `scripts/ci-validate.sh` to include `sdd-docs` in the eval pass.

#### Workstream F — SDD Docs Phase 19

- Update `specs/spec-index.md` with SPEC-100–SPEC-104.
- Update `specs/tasks.md` with Phase 19 tasks.
- Update `specs/validation.md` with Phase 19 validation gates.
- Update `specs/decisions.md` with DEC-033 (persona evaluation for `sdd-docs`).
- Snapshot Phase 18 → `specs/phases/phase-18/` and rotate root files.
- Cut `v1.18.1` release.

### Target Directory Structure

```text
sdd-docs/
├── SKILL.md                              # LLM-facing instructions (rewritten, A1)
├── README.md                             # existing — no change
├── references/
│   ├── doc-conventions.md                # existing — no change
│   ├── cross-skill-map.md                # existing — no change
│   ├── task-ordering-guide.md            # B1 (new)
│   ├── companion-skills.md               # B2 (new)
│   └── troubleshooting.md                # B3 (new)
├── templates/
│   ├── tasks-ordered.md                  # C1 (new)
│   └── phase-notes.md                    # C2 (new)
├── evals/
│   ├── evals.json                        # E1
│   └── train.json                        # E2
├── eval-viewer/                          # E3 (shared pattern copy)
└── scripts/
    └── validate_skill.py                 # E4
```

### Non-Goals for Phase 19

- Do **not** change the fundamental five-document SDD layout.
- Do **not** add language-specific toolchain detection — `sdd-docs` remains tool-agnostic.
- Do **not** integrate a CI runner specific to `sdd-docs`.
- Do **not** change the skill's frontmatter `name` field.
- Do **not** retroactively reorder tasks in existing phase snapshots.

### Dependencies

- Phase 18 must be complete.
- `skill-creator` must be activated before modifying `sdd-docs/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring any new agent YAML (§7.6).
- DEC-033 (persona evaluation) must be recorded before D2 is authored.
- Workstream B must be complete before Workstream A, as A1 cross-references the new
  reference files.

### Exit Criteria

- [ ] `sdd-docs/SKILL.md` passes `./scripts/ci-validate.sh`.
- [ ] `sdd-docs/SKILL.md` contains a **Companion Skills** section listing `git-workflows`,
      `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`.
- [ ] `sdd-docs/SKILL.md` contains a **Task Ordering Rule** section (least deps → most deps).
- [ ] `sdd-docs/references/task-ordering-guide.md`, `companion-skills.md`, and
      `troubleshooting.md` exist.
- [ ] `sdd-docs/templates/tasks-ordered.md` and `phase-notes.md` exist.
- [ ] DEC-033 recorded in `specs/decisions.md`.
- [ ] `sdd-docs/evals/evals.json` contains 6 prompts including a circular-dependency scenario.
- [ ] `sdd-docs/evals/train.json` contains ≥ 20 entries.
- [ ] `sdd-docs/eval-viewer/` directory exists and mirrors the shared eval-viewer pattern.
- [ ] `scripts/ci-validate.sh` includes `sdd-docs` in its eval pass.
- [ ] `specs/spec-index.md` updated with SPEC-100–SPEC-104.
- [ ] `v1.18.1` tag published and GitHub release visible.

---

## Phase 20 — `sdd-plan-next-phase` Skill Enhancement

**Target Release:** v1.18.2
**Status:** 🔲 Planned
**Depends On:** Phase 19 complete (v1.18.1 released)

### Objectives

- Enrich `sdd-plan-next-phase/SKILL.md` with supporting files and directories following the
  `external-references/persona-creator/` pattern (references, templates, evals, scripts,
  eval-viewer).
- Add a **Companion Skills** section to `sdd-plan-next-phase/SKILL.md` listing `git-workflows`
  and `github-cli` as companion skills, plus the agent personas `git-workflows-runner` and
  `gh-workflows-runner` as delegatable subagents.
- Activate `skill-creator` before any SKILL.md modification (per DEC-007 and §7.5).
- Evaluate existing agent personas from `agents/` for reuse in the plan-next-phase workflow;
  author new personas via `persona-creator` only if a new subagent role would add value.
- Add eval infrastructure so `sdd-plan-next-phase` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Activate `skill-creator` before modifying (per DEC-007 and §7.5). Update
  `sdd-plan-next-phase/SKILL.md` to:
  - Add a **Companion Skills** section listing:
    - `git-workflows` — branching and commit conventions for plan.md changes
    - `github-cli` — PR creation for plan.md phase additions
    - Agent personas: `git-workflows-runner` (local Git delegate) and `gh-workflows-runner`
      (GitHub remote ops delegate)
  - Cross-reference new reference files under `sdd-plan-next-phase/references/`.
  - Version bumped to `"1.18.2"` in frontmatter.

#### Workstream B — Reference Files

Directory: `sdd-plan-next-phase/references/` (already partially populated; extend as needed)

- **B1** — `sdd-plan-next-phase/references/companion-skills.md` — concise catalogue of
  companion skills and personas: `git-workflows`, `github-cli`, `git-workflows-runner`,
  `gh-workflows-runner` — when each is relevant to plan-next-phase workflows and example
  invocation patterns.
- **B2** — `sdd-plan-next-phase/references/phase-structure-guide.md` — authoritative guide
  to the required phase section structure inside `plan.md`: all mandatory headings
  (Objectives, Deliverables, Non-Goals, Dependencies, Exit Criteria), what belongs in each,
  common omissions, and quality checklist.
- **B3** — `sdd-plan-next-phase/references/troubleshooting.md` — common failures: plan.md
  not found, current phase exit criteria incomplete, deferred tasks missing from next phase,
  conflicting version numbers between plan.md and VERSION file.

#### Workstream C — Templates

- **C1** — `sdd-plan-next-phase/templates/phase-section.md` — annotated template for a
  complete `plan.md` phase section, with all required headings and inline guidance on what
  each field should contain.
- **C2** — `sdd-plan-next-phase/templates/exit-criteria-checklist.md` — template for the
  Exit Criteria block: checkbox format, traceability back to deliverables and spec IDs,
  and merge-readiness gates.

#### Workstream D — Agent Personas

- **D1 — Evaluation:** Review existing `agents/` personas for relevance to the
  plan-next-phase workflow. Specifically assess whether `agents/git-workflows-runner.yaml`
  or `agents/gh-workflows-runner.yaml` could be delegated to for committing and pushing
  the updated `plan.md`. Record assessment in `specs/decisions.md` as **DEC-034**.

- **D2 — New Persona (if warranted):** If DEC-034 concludes that a plan-phase-drafter
  persona would add value, activate `persona-creator` and author the appropriate YAML
  under `agents/`. The persona must define a strict canonical output schema.

#### Workstream E — Eval Infrastructure

- **E1** — `sdd-plan-next-phase/evals/evals.json` — 6 execution-quality eval prompts
  covering:
  (1) draft a complete phase section for Phase N+1 given a completed Phase N,
  (2) carry forward all open deferred tasks from the previous phase,
  (3) refuse to draft when Phase N exit criteria are still incomplete,
  (4) produce a phase section with all required headings present,
  (5) delegate the plan.md commit to `git-workflows-runner`,
  (6) increment the version number correctly in the new phase header.
- **E2** — `sdd-plan-next-phase/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **E3** — `sdd-plan-next-phase/eval-viewer/` — copy shared eval-viewer pattern.
- **E4** — `sdd-plan-next-phase/scripts/validate_skill.py` — per-skill validation wrapper.
- **E5** — Update `scripts/ci-validate.sh` to include `sdd-plan-next-phase` in the eval pass.

#### Workstream F — SDD Docs Phase 20

- Update `specs/spec-index.md` with SPEC-105–SPEC-109.
- Update `specs/tasks.md` with Phase 20 tasks.
- Update `specs/validation.md` with Phase 20 validation gates.
- Update `specs/decisions.md` with DEC-034 (persona evaluation for `sdd-plan-next-phase`).
- Snapshot Phase 19 → `specs/phases/phase-19/` and rotate root files.
- Cut `v1.18.2` release.

### Target Directory Structure

```text
sdd-plan-next-phase/
├── SKILL.md                              # LLM-facing instructions (rewritten, A1)
├── references/
│   ├── <existing files>                  # unchanged
│   ├── companion-skills.md               # B1 (new)
│   ├── phase-structure-guide.md          # B2 (new)
│   └── troubleshooting.md                # B3 (new)
├── templates/
│   ├── phase-section.md                  # C1 (new)
│   └── exit-criteria-checklist.md        # C2 (new)
├── evals/
│   ├── evals.json                        # E1
│   └── train.json                        # E2
├── eval-viewer/                          # E3 (shared pattern copy)
└── scripts/
    └── validate_skill.py                 # E4
```

### Non-Goals for Phase 20

- Do **not** change the required plan.md phase section structure.
- Do **not** add automated version-bump logic inside the skill — that remains in release scripts.
- Do **not** integrate a CI runner specific to `sdd-plan-next-phase`.
- Do **not** change the skill's frontmatter `name` field.

### Dependencies

- Phase 19 must be complete.
- `skill-creator` must be activated before modifying `sdd-plan-next-phase/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring any new agent YAML (§7.6).
- DEC-034 (persona evaluation) must be recorded before D2 is authored.
- Workstream B must be complete before Workstream A, as A1 cross-references the new
  reference files.

### Exit Criteria

- [ ] `sdd-plan-next-phase/SKILL.md` passes `./scripts/ci-validate.sh`.
- [ ] `sdd-plan-next-phase/SKILL.md` contains a **Companion Skills** section listing
      `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`.
- [ ] `sdd-plan-next-phase/references/companion-skills.md`, `phase-structure-guide.md`,
      and `troubleshooting.md` exist.
- [ ] `sdd-plan-next-phase/templates/phase-section.md` and
      `exit-criteria-checklist.md` exist.
- [ ] DEC-034 recorded in `specs/decisions.md`.
- [ ] `sdd-plan-next-phase/evals/evals.json` contains 6 prompts.
- [ ] `sdd-plan-next-phase/evals/train.json` contains ≥ 20 entries.
- [ ] `sdd-plan-next-phase/eval-viewer/` directory exists.
- [ ] `scripts/ci-validate.sh` includes `sdd-plan-next-phase` in the eval pass.
- [ ] `specs/spec-index.md` updated with SPEC-105–SPEC-109.
- [ ] `v1.18.2` tag published and GitHub release visible.

---

## Phase 21 — `sdd-populate-tasks` Skill Enhancement

**Target Release:** v1.18.3
**Status:** 🔲 Planned
**Depends On:** Phase 20 complete (v1.18.2 released)

### Objectives

- Enrich `sdd-populate-tasks/SKILL.md` with supporting files and directories following the
  `external-references/persona-creator/` pattern (references, templates, evals, scripts,
  eval-viewer).
- Add a **Companion Skills** section to `sdd-populate-tasks/SKILL.md` listing `git-workflows`
  and `github-cli` as companion skills, plus the agent personas `git-workflows-runner` and
  `gh-workflows-runner`.
- Enforce a **dependency-order rule** in `sdd-populate-tasks/SKILL.md`: when populating
  `tasks.md`, tasks must always be ordered from the one with the fewest dependencies to the
  one with the most, so that no task is listed before all of its prerequisites.
- Activate `skill-creator` before any SKILL.md modification (per DEC-007 and §7.5).
- Evaluate existing agent personas from `agents/` for reuse in the populate-tasks workflow;
  author new personas via `persona-creator` only if a new subagent role would add value.
- Add eval infrastructure so `sdd-populate-tasks` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Activate `skill-creator` before modifying (per DEC-007 and §7.5). Update
  `sdd-populate-tasks/SKILL.md` to:
  - Add a **Companion Skills** section listing:
    - `git-workflows` — branching and commit conventions for tasks.md changes
    - `github-cli` — PR creation for populated tasks.md
    - Agent personas: `git-workflows-runner` and `gh-workflows-runner`
  - Add a **Task Ordering Rule** section (matching Phase 19's rule): tasks in the generated
    `tasks.md` must be ordered from least dependencies to most dependencies. This rule is
    the normative ordering contract for all generated task lists.
  - Cross-reference new reference files under `sdd-populate-tasks/references/`.
  - Version bumped to `"1.18.3"` in frontmatter.

#### Workstream B — Reference Files

Directory: `sdd-populate-tasks/references/` (already partially populated; extend as needed)

- **B1** — `sdd-populate-tasks/references/task-ordering-guide.md` — mirrors and references
  `sdd-docs/references/task-ordering-guide.md`; explains the dependency-order algorithm in
  the context of task generation from a plan.md phase section. Includes worked examples
  showing deliverable → task mapping with explicit dependency edges and the resulting
  topological sort.
- **B2** — `sdd-populate-tasks/references/companion-skills.md` — concise catalogue of
  companion skills and personas: `git-workflows`, `github-cli`, `git-workflows-runner`,
  `gh-workflows-runner` — when each is relevant to populate-tasks workflows.
- **B3** — `sdd-populate-tasks/references/troubleshooting.md` — common failures: plan.md
  phase section not found, deliverable without a clear owner, ambiguous dependency chain,
  task ID collision, verification step missing from a generated task.

#### Workstream C — Templates

- **C1** — `sdd-populate-tasks/templates/task-block.md` — annotated template for a single
  `tasks.md` task block: ID, Goal, Links, Expected Changes, Steps, Verification, Dependencies
  — with inline guidance and a dependency-order annotation showing where this task sits in
  the tier ordering.
- **C2** — `sdd-populate-tasks/templates/tasks-populated.md` — full annotated example of
  a populated `tasks.md` for a hypothetical phase, showing correct tier-ordered task
  sequence (T0 → T1 → T2), with comments explaining each tier boundary.

#### Workstream D — Agent Personas

- **D1 — Evaluation:** Review existing `agents/` personas for relevance to the
  populate-tasks workflow. Specifically assess whether `agents/git-workflows-runner.yaml`
  or `agents/gh-workflows-runner.yaml` could commit and push the populated `tasks.md`.
  Record assessment in `specs/decisions.md` as **DEC-035**.

- **D2 — New Persona (if warranted):** If DEC-035 concludes that a tasks-populator persona
  would add value, activate `persona-creator` and author the appropriate YAML under
  `agents/`. The persona must define a strict canonical output schema.

#### Workstream E — Eval Infrastructure

- **E1** — `sdd-populate-tasks/evals/evals.json` — 6 execution-quality eval prompts
  covering:
  (1) translate a plan.md phase section into a fully populated `tasks.md`,
  (2) produce tasks ordered correctly from least to most dependencies,
  (3) detect a missing verification step and add one before finalizing,
  (4) assign task IDs without collision from the existing `tasks.md`,
  (5) delegate the tasks.md commit to `git-workflows-runner`,
  (6) refuse to generate tasks when the plan.md phase section is incomplete.
- **E2** — `sdd-populate-tasks/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **E3** — `sdd-populate-tasks/eval-viewer/` — copy shared eval-viewer pattern.
- **E4** — `sdd-populate-tasks/scripts/validate_skill.py` — per-skill validation wrapper.
- **E5** — Update `scripts/ci-validate.sh` to include `sdd-populate-tasks` in the eval pass.

#### Workstream F — SDD Docs Phase 21

- Update `specs/spec-index.md` with SPEC-110–SPEC-114.
- Update `specs/tasks.md` with Phase 21 tasks.
- Update `specs/validation.md` with Phase 21 validation gates.
- Update `specs/decisions.md` with DEC-035 (persona evaluation for `sdd-populate-tasks`).
- Snapshot Phase 20 → `specs/phases/phase-20/` and rotate root files.
- Cut `v1.18.3` release.

### Target Directory Structure

```text
sdd-populate-tasks/
├── SKILL.md                              # LLM-facing instructions (rewritten, A1)
├── references/
│   ├── <existing files>                  # unchanged
│   ├── task-ordering-guide.md            # B1 (new)
│   ├── companion-skills.md               # B2 (new)
│   └── troubleshooting.md                # B3 (new)
├── templates/
│   ├── task-block.md                     # C1 (new)
│   └── tasks-populated.md                # C2 (new)
├── evals/
│   ├── evals.json                        # E1
│   └── train.json                        # E2
├── eval-viewer/                          # E3 (shared pattern copy)
└── scripts/
    └── validate_skill.py                 # E4
```

### Non-Goals for Phase 21

- Do **not** change the task block schema (ID, Goal, Links, Steps, Verification, Dependencies).
- Do **not** add language-specific scaffolding logic — `sdd-populate-tasks` remains
  tool-agnostic.
- Do **not** integrate a CI runner specific to `sdd-populate-tasks`.
- Do **not** change the skill's frontmatter `name` field.
- Do **not** retroactively reorder tasks in existing phase snapshots.

### Dependencies

- Phase 20 must be complete.
- `skill-creator` must be activated before modifying `sdd-populate-tasks/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring any new agent YAML (§7.6).
- DEC-035 (persona evaluation) must be recorded before D2 is authored.
- Phase 19's `sdd-docs/references/task-ordering-guide.md` must exist (delivered in Phase 19)
  before B1 is written, as B1 mirrors and cross-references it.
- Workstream B must be complete before Workstream A, as A1 cross-references the new
  reference files.

### Exit Criteria

- [ ] `sdd-populate-tasks/SKILL.md` passes `./scripts/ci-validate.sh`.
- [ ] `sdd-populate-tasks/SKILL.md` contains a **Companion Skills** section listing
      `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`.
- [ ] `sdd-populate-tasks/SKILL.md` contains a **Task Ordering Rule** section (least deps → most deps).
- [ ] `sdd-populate-tasks/references/task-ordering-guide.md`, `companion-skills.md`, and
      `troubleshooting.md` exist.
- [ ] `sdd-populate-tasks/templates/task-block.md` and `tasks-populated.md` exist.
- [ ] DEC-035 recorded in `specs/decisions.md`.
- [ ] `sdd-populate-tasks/evals/evals.json` contains 6 prompts including a task-ordering scenario.
- [ ] `sdd-populate-tasks/evals/train.json` contains ≥ 20 entries.
- [ ] `sdd-populate-tasks/eval-viewer/` directory exists.
- [ ] `scripts/ci-validate.sh` includes `sdd-populate-tasks` in the eval pass.
- [ ] `specs/spec-index.md` updated with SPEC-110–SPEC-114.
- [ ] `v1.18.3` tag published and GitHub release visible.

---

## Phase 22 — `sdd-validate` Skill Enhancement

**Target Release:** v1.18.4
**Status:** 🔲 Planned
**Depends On:** Phase 21 complete (v1.18.3 released)

### Objectives

- Enrich `sdd-validate/SKILL.md` with supporting files and directories following the
  `external-references/persona-creator/` pattern (references, templates, evals, scripts,
  eval-viewer).
- Add a **Companion Skills** section to `sdd-validate/SKILL.md` listing `git-workflows`
  and `github-cli` as companion skills, plus the agent personas `git-workflows-runner` and
  `gh-workflows-runner` as delegatable subagents.
- Activate `skill-creator` before any SKILL.md modification (per DEC-007 and §7.5).
- Evaluate existing agent personas from `agents/` for reuse in the sdd-validate workflow;
  author new personas via `persona-creator` only if a new subagent role would add value.
- Add eval infrastructure so `sdd-validate` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Activate `skill-creator` before modifying (per DEC-007 and §7.5). Update
  `sdd-validate/SKILL.md` to:
  - Add a **Companion Skills** section listing:
    - `git-workflows` — commit conventions for doc-fix commits following a validation failure
    - `github-cli` — checking CI status as part of merge-readiness validation
    - Agent personas: `git-workflows-runner` (local Git delegate) and `gh-workflows-runner`
      (GitHub remote ops delegate)
  - Cross-reference new reference files under `sdd-validate/references/`.
  - Version bumped to `"1.18.4"` in frontmatter.

#### Workstream B — Reference Files

Directory: `sdd-validate/references/` (already partially populated; extend as needed)

- **B1** — `sdd-validate/references/companion-skills.md` — concise catalogue of companion
  skills and personas: `git-workflows`, `github-cli`, `git-workflows-runner`,
  `gh-workflows-runner` — when each is relevant to validation workflows and example
  invocation patterns.
- **B2** — `sdd-validate/references/validation-rules.md` — normative listing of all
  structural validation rules applied to each SDD document (required sections, field
  presence, rotation policy checks, exit-criteria completeness), mapped to the
  corresponding constitution.md rule.
- **B3** — `sdd-validate/references/troubleshooting.md` — common failures: constitution.md
  not found, unknown document type, rule-match false positive, partial `specs/` folder
  (missing documents), validation run on a snapshot folder instead of root.

#### Workstream C — Templates

- **C1** — `sdd-validate/templates/validation-report.md` — structured template for the
  validation output: per-document results, rule ID, status (✅ / ⚠️ / ❌), finding
  description, and recommended fix.
- **C2** — `sdd-validate/templates/fix-checklist.md` — template for tracking validation
  findings to resolution: one row per ❌ or ⚠️ finding, with columns for finding ID,
  document, rule, fix applied, and verification.

#### Workstream D — Agent Personas

- **D1 — Evaluation:** Review existing `agents/` personas for relevance to the
  sdd-validate workflow. Assess whether `agents/git-workflows-runner.yaml` could commit
  doc fixes after a validation run. Record assessment in `specs/decisions.md` as **DEC-036**.

- **D2 — New Persona (if warranted):** If DEC-036 concludes that a validation-reporter
  persona adds meaningful value, activate `persona-creator` and author the appropriate
  YAML under `agents/`.

#### Workstream E — Eval Infrastructure

- **E1** — `sdd-validate/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) validate a fully correct `specs/` folder and report no findings,
  (2) detect a missing required section in `requirements.md` and report with rule ID,
  (3) detect a `tasks.md` that has not been rotated when the phase is marked complete,
  (4) detect a `constitution.md` violation and recommend the correct fix,
  (5) produce a structured validation report in the template format,
  (6) refuse to validate when `constitution.md` is missing.
- **E2** — `sdd-validate/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **E3** — `sdd-validate/eval-viewer/` — copy shared eval-viewer pattern.
- **E4** — `sdd-validate/scripts/validate_skill.py` — per-skill validation wrapper.
- **E5** — Update `scripts/ci-validate.sh` to include `sdd-validate` in the eval pass.

#### Workstream F — SDD Docs Phase 22

- Update `specs/spec-index.md` with SPEC-115–SPEC-119.
- Update `specs/tasks.md` with Phase 22 tasks.
- Update `specs/validation.md` with Phase 22 validation gates.
- Update `specs/decisions.md` with DEC-036 (persona evaluation for `sdd-validate`).
- Snapshot Phase 21 → `specs/phases/phase-21/` and rotate root files.
- Cut `v1.18.4` release.

### Target Directory Structure

```text
sdd-validate/
├── SKILL.md                              # LLM-facing instructions (rewritten, A1)
├── references/
│   ├── <existing files>                  # unchanged
│   ├── companion-skills.md               # B1 (new)
│   ├── validation-rules.md               # B2 (new)
│   └── troubleshooting.md                # B3 (new)
├── templates/
│   ├── validation-report.md              # C1 (new)
│   └── fix-checklist.md                  # C2 (new)
├── evals/
│   ├── evals.json                        # E1
│   └── train.json                        # E2
├── eval-viewer/                          # E3 (shared pattern copy)
└── scripts/
    └── validate_skill.py                 # E4
```

### Non-Goals for Phase 22

- Do **not** change the structural validation rules themselves — only document and reference them.
- Do **not** add automated CI lint integration specific to `sdd-validate`.
- Do **not** change the skill's frontmatter `name` field.

### Dependencies

- Phase 21 must be complete.
- `skill-creator` must be activated before modifying `sdd-validate/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring any new agent YAML (§7.6).
- DEC-036 (persona evaluation) must be recorded before D2 is authored.
- Workstream B must be complete before Workstream A, as A1 cross-references the new
  reference files.

### Exit Criteria

- [ ] `sdd-validate/SKILL.md` passes `./scripts/ci-validate.sh`.
- [ ] `sdd-validate/SKILL.md` contains a **Companion Skills** section listing
      `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`.
- [ ] `sdd-validate/references/companion-skills.md`, `validation-rules.md`, and
      `troubleshooting.md` exist.
- [ ] `sdd-validate/templates/validation-report.md` and `fix-checklist.md` exist.
- [ ] DEC-036 recorded in `specs/decisions.md`.
- [ ] `sdd-validate/evals/evals.json` contains 6 prompts.
- [ ] `sdd-validate/evals/train.json` contains ≥ 20 entries.
- [ ] `sdd-validate/eval-viewer/` directory exists.
- [ ] `scripts/ci-validate.sh` includes `sdd-validate` in the eval pass.
- [ ] `specs/spec-index.md` updated with SPEC-115–SPEC-119.
- [ ] `v1.18.4` tag published and GitHub release visible.

---

## Phase 23 — `status-sdd` → `sdd-status` Rename & Enhancement

**Target Release:** v1.18.5
**Status:** 🔲 Planned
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
- Snapshot Phase 22 → `specs/phases/phase-22/` and rotate root files.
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

- [ ] `status-sdd/` directory no longer exists; `sdd-status/` directory exists with all
      content migrated.
- [ ] `sdd-status/SKILL.md` `name` field is `sdd-status`; trigger phrase `/sdd-status` is present.
- [ ] `sdd-status/SKILL.md` passes `./scripts/ci-validate.sh`.
- [ ] `sdd-status/SKILL.md` contains a **Companion Skills** section listing `git-workflows`,
      `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`.
- [ ] All cross-references to `status-sdd` have been updated to `sdd-status` across the
      repository (spec-index, plan, constitution, install scripts, README, CONTRIBUTING).
- [ ] `sdd-status/references/companion-skills.md`, `status-commit-guide.md`, and
      `troubleshooting.md` exist.
- [ ] `sdd-status/templates/status-commit-message.md` and `status-report.md` exist.
- [ ] DEC-037 and DEC-038 recorded in `specs/decisions.md`.
- [ ] `sdd-status/evals/evals.json` contains 6 prompts.
- [ ] `sdd-status/evals/train.json` contains ≥ 20 entries.
- [ ] `sdd-status/eval-viewer/` directory exists.
- [ ] `scripts/ci-validate.sh` references `sdd-status` (not `status-sdd`).
- [ ] `specs/spec-index.md` updated with SPEC-120–SPEC-124 and SPEC-003 path corrected.
- [ ] `v1.18.5` tag published and GitHub release visible.

---

## Phase 24 — `rotate-phase-sdd` → `sdd-rotate-phase` Rename & Enhancement

**Target Release:** v1.18.6
**Status:** 🔲 Planned
**Depends On:** Phase 23 complete (v1.18.5 released)

### Objectives

- **Cosmetic rename:** Rename the skill directory from `rotate-phase-sdd/` to
  `sdd-rotate-phase/` and update the `name` field in `SKILL.md` from `rotate-phase-sdd`
  to `sdd-rotate-phase`. Update all cross-references across the repository.
- Enrich `sdd-rotate-phase/SKILL.md` with supporting files and directories following the
  `external-references/persona-creator/` pattern (references, templates, evals, scripts,
  eval-viewer).
- Add a **Companion Skills** section to `sdd-rotate-phase/SKILL.md` listing `git-workflows`
  and `github-cli` as companion skills, plus the agent personas `git-workflows-runner` and
  `gh-workflows-runner` as delegatable subagents.
- Activate `skill-creator` before any SKILL.md modification (per DEC-007 and §7.5).
- Evaluate existing agent personas from `agents/` for reuse in the sdd-rotate-phase
  workflow; author new personas via `persona-creator` only if a new subagent role would add value.
- Add eval infrastructure so `sdd-rotate-phase` participates in the CI eval gate.
- **Phase plan.md snapshot format:** During rotation, the file written to
  `specs/phases/phase-XX/plan.md` must follow the format established in
  `specs/phases/phase-17/plan.md`: the full Roadmap Overview table (completed phases only,
  no future phases), the full Architecture/Data Model/Interfaces/Failure Modes/Security/
  Observability/Risks sections, and then only the detail section of the phase being
  snapshotted — not all phases.
- **Root `specs/plan.md` trimming:** During rotation, the root `specs/plan.md` must be
  pruned so that completed phase detail sections are removed, keeping only the Roadmap
  Overview table (all rows, completed and planned), the Phase Dependencies list, the
  Architecture/Data Model/Interfaces/Failure Modes/Security/Observability/Risks sections,
  and the detail sections of any phases that are not yet complete. This keeps root
  `specs/plan.md` fresh and readable as the project grows.

### Deliverables

#### Workstream A — Rename

- **A0** — Rename `rotate-phase-sdd/` directory to `sdd-rotate-phase/`. Update the `name`
  field in `sdd-rotate-phase/SKILL.md` from `rotate-phase-sdd` to `sdd-rotate-phase`.
  Update the `description` field's trigger phrases (replace `"/rotate-phase-sdd"` with
  `"/sdd-rotate-phase"`).
  Grep the entire repository for references to `rotate-phase-sdd` and update all occurrences:
  - `specs/spec-index.md` (SPEC-002 path and display name)
  - `specs/plan.md` (Roadmap Overview table, any inline references)
  - `specs/decisions.md` (any references)
  - `specs/constitution.md` (any references)
  - `install.sh` / `install.ps1` (skill directory listings)
  - Any other cross-reference files (README.md, CONTRIBUTING.md, etc.)
  Record the rename decision in `specs/decisions.md` as **DEC-039**.

#### Workstream B — SKILL.md Rewrite

- **B1** — Activate `skill-creator` before modifying (per DEC-007 and §7.5). Update
  `sdd-rotate-phase/SKILL.md` to:
  - Add a **Companion Skills** section listing:
    - `git-workflows` — commit conventions for snapshot and rotation commits
    - `github-cli` — PR creation and CI status after phase rotation
    - Agent personas: `git-workflows-runner` (local Git delegate) and `gh-workflows-runner`
      (GitHub remote ops delegate)
  - Add a **Phase plan.md Snapshot Format Rule** section stating: the file written to
    `specs/phases/phase-XX/plan.md` must contain (a) the Roadmap Overview table showing
    all completed phases up to and including the phase being snapshotted — no future or
    planned phases, (b) all Architecture/Data Model/Interfaces/Failure Modes/Security/
    Observability/Risks sections verbatim from root `specs/plan.md`, and (c) only the
    detail section (Objectives through Exit Criteria) of the phase being snapshotted. The
    canonical format reference is `specs/phases/phase-17/plan.md`.
  - Add a **Root plan.md Trimming Rule** section stating: after snapshotting, remove the
    completed phase's detail section from root `specs/plan.md`. The root file must always
    contain the full Roadmap Overview table (all phases, completed and planned), the Phase
    Dependencies list, the Architecture/Data Model/Interfaces/Failure Modes/Security/
    Observability/Risks sections, and only the detail sections of phases not yet complete
    (status is 🔲 Planned or 🔵 In Progress). Detail sections of ✅ Complete phases must
    not appear in root `specs/plan.md` after rotation.
  - Cross-reference new reference files under `sdd-rotate-phase/references/`.
  - Version bumped to `"1.18.6"` in frontmatter.

- **B2** — Update `sdd-rotate-phase/SKILL.md` Step 2 (Update Progress Documents) to add an
  explicit sub-step: after marking the phase `✅ Complete` in the Roadmap Overview table,
  remove the completed phase's detail section (from its `## Phase XX —` heading down to and
  including its trailing `---` separator) from root `specs/plan.md`. Confirm the root file
  retains only non-complete phase sections and the shared Architecture sections.

- **B3** — Update `sdd-rotate-phase/SKILL.md` Step 3 (Create Phase Snapshot) to add an
  explicit sub-step: build the `specs/phases/phase-XX/plan.md` snapshot file by composing
  (1) the Roadmap Overview table filtered to completed phases only, (2) the Phase
  Dependencies list filtered to the same set, (3) the Architecture/Data Model/Interfaces/
  Failure Modes/Security/Observability/Risks sections copied verbatim, and (4) the executed
  phase's detail section. Cross-reference `sdd-rotate-phase/references/plan-md-trimming-guide.md`
  and `sdd-rotate-phase/templates/plan-snapshot.md` for the canonical format.

#### Workstream C — Reference Files

Directory: `sdd-rotate-phase/references/` (migrated from `rotate-phase-sdd/references/`; extend)

- **C1** — `sdd-rotate-phase/references/companion-skills.md` — concise catalogue of
  companion skills and personas: `git-workflows`, `github-cli`, `git-workflows-runner`,
  `gh-workflows-runner` — when each is relevant to phase rotation workflows.
- **C2** — `sdd-rotate-phase/references/rotation-checklist.md` — normative step-by-step
  rotation checklist: what must be snapshotted, what must be rotated, what must remain,
  how to verify the snapshot is complete before clearing root files, how to build the
  phase plan.md snapshot in the correct format, and how to trim the root plan.md.
- **C3** — `sdd-rotate-phase/references/troubleshooting.md` — common failures: snapshot
  folder already exists, root tasks.md not yet completed, exit criteria unchecked before
  rotation, plan.md phase status not updated, VERSION file not incremented, root plan.md
  not trimmed (completed section still present after rotation).
- **C4** — `sdd-rotate-phase/references/plan-md-trimming-guide.md` — authoritative guide
  for both the snapshot and trimming operations on `specs/plan.md`:
  - **Snapshot format:** how to compose `specs/phases/phase-XX/plan.md` — Roadmap Overview
    filtered to completed phases, Phase Dependencies filtered to the same set, full
    Architecture sections verbatim, executed phase detail only. Canonical reference:
    `specs/phases/phase-17/plan.md`.
  - **Root trimming:** which sections to keep vs. remove from root `specs/plan.md` at
    rotation. Rule: keep Roadmap Overview table (all rows), Phase Dependencies (all entries),
    Architecture sections (all), and detail sections for 🔲 Planned / 🔵 In Progress phases
    only. Remove detail sections for all ✅ Complete phases.
  - **Idempotency check:** how to verify after trimming that no `✅ Complete` phase detail
    remains in root `specs/plan.md` and no future phase rows appear in the snapshot.
  - **Edge cases:** what to do if a phase was partially completed, if the Architecture
    section is missing, or if the phase detail section boundary is ambiguous.

#### Workstream D — Templates

Migrate from `rotate-phase-sdd/templates/` (if present); extend as needed.

- **D1** — `sdd-rotate-phase/templates/rotation-commit-message.md` — annotated template
  for the phase-rotation commit message: conventional commit format (`chore(sdd): snapshot
  phase-XX and rotate root docs`), body listing what was snapshotted and what was rotated.
- **D2** — `sdd-rotate-phase/templates/phase-snapshot-manifest.md` — template for the
  `phases/phase-xx/notes.md` entry generated at rotation: deviations, lessons learned,
  risks discovered, follow-ups for the next phase.
- **D3** — `sdd-rotate-phase/templates/plan-snapshot.md` — annotated template showing the
  exact structure of a correctly composed `specs/phases/phase-XX/plan.md` snapshot, using
  a placeholder phase as the example. Sections present: Roadmap Overview (completed-only
  rows, placeholder row for the snapshotted phase marked ✅ Complete), Phase Dependencies
  (matching rows), full Architecture/Data Model/Interfaces/Failure Modes/Security/
  Observability/Risks sections (copied verbatim, annotated to confirm no edits), and the
  executed phase detail section (Objectives through Exit Criteria, all checkboxes marked
  `[x]`). Annotated comments explain what to include and exclude.

#### Workstream E — Agent Personas

- **E1 — Evaluation:** Review existing `agents/` personas for relevance to the
  sdd-rotate-phase workflow. Assess whether `agents/git-workflows-runner.yaml` and
  `agents/gh-workflows-runner.yaml` can be delegated to for the snapshot commit and PR
  steps. Record assessment in `specs/decisions.md` as **DEC-040**.

- **E2 — New Persona (if warranted):** If DEC-040 concludes that a phase-rotation agent
  adds value, activate `persona-creator` and author the appropriate YAML under `agents/`.

#### Workstream F — Eval Infrastructure

- **F1** — `sdd-rotate-phase/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) snapshot the current phase and rotate root files correctly,
  (2) refuse to rotate when exit criteria still have unchecked items,
  (3) update plan.md phase status to ✅ Complete after snapshot,
  (4) delegate the rotation commit to `git-workflows-runner`,
  (5) detect that a snapshot folder already exists and stop with an error,
  (6) produce a `phases/phase-xx/notes.md` using the phase-snapshot-manifest template.
- **F2** — `sdd-rotate-phase/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **F3** — `sdd-rotate-phase/eval-viewer/` — copy shared eval-viewer pattern (migrating
  existing `rotate-phase-sdd/evals/` content if present).
- **F4** — `sdd-rotate-phase/scripts/validate_skill.py` — per-skill validation wrapper
  (migrating from `rotate-phase-sdd/scripts/` if present).
- **F5** — Update `scripts/ci-validate.sh` to reference `sdd-rotate-phase`
  (replacing `rotate-phase-sdd`).

#### Workstream G — SDD Docs Phase 24

- Update `specs/spec-index.md` with SPEC-125–SPEC-129; update SPEC-002 path reference.
- Update `specs/tasks.md` with Phase 24 tasks.
- Update `specs/validation.md` with Phase 24 validation gates.
- Update `specs/decisions.md` with DEC-039 (rename decision) and DEC-040 (persona evaluation).
- Snapshot Phase 23 → `specs/phases/phase-23/` and rotate root files.
- Cut `v1.18.6` release.

### Target Directory Structure

```text
sdd-rotate-phase/                         # renamed from rotate-phase-sdd/
├── SKILL.md                              # name: sdd-rotate-phase (updated, B1–B3)
├── references/
│   ├── <migrated existing files>         # unchanged content, migrated path
│   ├── companion-skills.md               # C1 (new)
│   ├── rotation-checklist.md             # C2 (new)
│   ├── troubleshooting.md                # C3 (new)
│   └── plan-md-trimming-guide.md         # C4 (new)
├── templates/
│   ├── <migrated existing templates>     # unchanged content, migrated path
│   ├── rotation-commit-message.md        # D1 (new)
│   ├── phase-snapshot-manifest.md        # D2 (new)
│   └── plan-snapshot.md                  # D3 (new)
├── evals/
│   ├── evals.json                        # F1
│   └── train.json                        # F2
├── eval-viewer/                          # F3 (shared pattern copy)
└── scripts/
    └── validate_skill.py                 # F4
```

### Non-Goals for Phase 24

- Do **not** change the high-level step structure of the phase rotation workflow (Steps 0–6
  remain); only add sub-steps within Steps 2 and 3 for plan.md snapshot format and trimming.
- Do **not** retroactively trim existing phase snapshot files in `specs/phases/` — only
  apply the new snapshot format to phases rotated from this point forward.
- Do **not** retroactively remove completed phase detail sections from the current root
  `specs/plan.md` as part of this phase — that trimming begins at Phase 24's own rotation.
- Do **not** integrate a CI runner specific to `sdd-rotate-phase`.

### Dependencies

- Phase 23 must be complete.
- `skill-creator` must be activated before modifying `sdd-rotate-phase/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring any new agent YAML (§7.6).
- Workstream A (rename) must be complete before all other workstreams.
- DEC-039 (rename decision) must be recorded before A0 is executed.
- DEC-040 (persona evaluation) must be recorded before E2 is authored.
- Workstream C (especially C4) must be complete before Workstream B, as B1–B3 cross-reference
  the new reference files and templates.
- Workstream D (especially D3) must be complete before B3 is written, as B3 references the
  plan-snapshot template.
- `specs/phases/phase-17/plan.md` serves as the canonical format reference for C4 and D3;
  it must be read and understood before authoring those deliverables.

### Exit Criteria

- [ ] `rotate-phase-sdd/` directory no longer exists; `sdd-rotate-phase/` directory exists
      with all content migrated.
- [ ] `sdd-rotate-phase/SKILL.md` `name` field is `sdd-rotate-phase`; trigger phrase
      `/sdd-rotate-phase` is present.
- [ ] `sdd-rotate-phase/SKILL.md` passes `./scripts/ci-validate.sh`.
- [ ] `sdd-rotate-phase/SKILL.md` contains a **Companion Skills** section listing
      `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`.
- [ ] `sdd-rotate-phase/SKILL.md` contains a **Phase plan.md Snapshot Format Rule** section
      describing the required snapshot composition (completed-phases-only overview + arch
      sections + executed phase detail only).
- [ ] `sdd-rotate-phase/SKILL.md` contains a **Root plan.md Trimming Rule** section
      describing the pruning of completed phase detail sections from root `specs/plan.md`
      after rotation.
- [ ] `sdd-rotate-phase/SKILL.md` Step 2 contains an explicit sub-step to remove the
      completed phase's detail section from root `specs/plan.md`.
- [ ] `sdd-rotate-phase/SKILL.md` Step 3 contains an explicit sub-step to compose the
      phase snapshot plan.md in the correct format.
- [ ] All cross-references to `rotate-phase-sdd` have been updated to `sdd-rotate-phase`
      across the repository (spec-index, plan, constitution, install scripts, README, CONTRIBUTING).
- [ ] `sdd-rotate-phase/references/companion-skills.md`, `rotation-checklist.md`,
      `troubleshooting.md`, and `plan-md-trimming-guide.md` exist.
- [ ] `sdd-rotate-phase/references/plan-md-trimming-guide.md` covers both snapshot
      composition format and root plan.md trimming rules, with idempotency checks and edge cases.
- [ ] `sdd-rotate-phase/templates/rotation-commit-message.md`, `phase-snapshot-manifest.md`,
      and `plan-snapshot.md` exist.
- [ ] `sdd-rotate-phase/templates/plan-snapshot.md` matches the `phase-17/plan.md` format
      (completed-phases-only overview, arch sections, executed phase detail, all `[x]`).
- [ ] DEC-039 and DEC-040 recorded in `specs/decisions.md`.
- [ ] `sdd-rotate-phase/evals/evals.json` contains 6 prompts including at least one that
      verifies correct snapshot plan.md format and one that verifies root plan.md trimming.
- [ ] `sdd-rotate-phase/evals/train.json` contains ≥ 20 entries.
- [ ] `sdd-rotate-phase/eval-viewer/` directory exists.
- [ ] `scripts/ci-validate.sh` references `sdd-rotate-phase` (not `rotate-phase-sdd`).
- [ ] `specs/spec-index.md` updated with SPEC-125–SPEC-129 and SPEC-002 path corrected.
- [ ] `v1.18.6` tag published and GitHub release visible.
