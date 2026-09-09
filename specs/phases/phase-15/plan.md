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

## Phase 15 — `task-merge` Skill Enhancement

**Target Release:** v1.15.0
**Status:** ✅ Complete 
**Depends On:** Phase 14 complete (v1.14.0 released)

### Objectives

- Slim `task-merge/SKILL.md` to ≤ 500 lines by extracting heavy procedural content into
  companion reference and template files, following the `external-references/persona-creator/`
  directory pattern.
- Add companion skills cross-references to `qa-go`, `qa-rust`, `qa-python`, `git-workflows`,
  `github-cli`, `release-publish`, and `release-prepare`.
- **Fix the post-merge branch cleanup sequence:** After `gh pr merge --rebase --delete-branch`
  succeeds, the next step must check whether the local feature branch still exists using
  `git branch --list <branch>` (not `git branch -d <branch>`). If the branch is found
  locally, it is then deleted with `git branch -d <branch>`. This prevents an error when
  the branch was already deleted or had not been checked out locally.
- Evaluate agent personas from `agents/` for reuse; author new personas (via `persona-creator`)
  if a new subagent role would meaningfully improve the review-and-merge workflow.
- Add eval infrastructure so `task-merge` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Activate `skill-creator` before modifying (per DEC-007 and §7.5). Rewrite
  `task-merge/SKILL.md` to ≤ 500 lines. Move the full five-dimension code review
  checklist and the manual gh-unavailable fallback sequence into reference files under
  `task-merge/references/`.
  Add a **Companion Skills** section listing:
  - `git-workflows` — local rebase, branch hygiene, force-with-lease patterns
  - `github-cli` — PR status, review operations, merge strategy guidance
  - `qa-go` / `qa-rust` / `qa-python` — re-running the test suite during Phase 2 review
  - `release-prepare` / `release-publish` — when a merge triggers a release workflow
  Version bumped to `"1.15.0"` in frontmatter.

- **A2 — Post-merge branch cleanup fix (Phase 4, Step 6):** Replace the current step:
  ```bash
  git branch -d <branch>
  ```
  with the safe two-step sequence:
  ```bash
  # Check whether the local branch still exists before attempting deletion
  git branch --list <branch>
  # Only delete if the branch is present locally (non-empty output from above)
  git branch -d <branch>
  ```
  Add an inline comment: "The remote branch was already removed by `--delete-branch`;
  the local copy may or may not exist — check first to avoid a fatal error."
  This change is the normative fix; the old unconditional `git branch -d` is removed.

#### Workstream B — Reference Files

Directory: `task-merge/references/`

- **B1** — `task-merge/references/review-checklist.md` — complete five-dimension code
  review checklist (Correctness, Tests, Naming & Style, Security, Architecture & Alignment)
  with scoring guide (✅ / ⚠️ / ❌), blocking rules, and example findings for each dimension.
- **B2** — `task-merge/references/merge-strategies.md` — rebase vs. merge vs. squash trade-offs,
  when to use `--force-with-lease`, GitHub Enterprise merge recording semantics, and the
  manual fallback sequence for when `gh` is unavailable.
- **B3** — `task-merge/references/companion-skills.md` — concise catalogue of companion
  skills: `git-workflows`, `github-cli`, `qa-go`, `qa-rust`, `qa-python`, `release-prepare`,
  `release-publish`, with usage patterns for each.
- **B4** — `task-merge/references/troubleshooting.md` — common failure patterns: rebase
  conflicts, `--force-with-lease` rejection, `gh` unavailable, local branch already deleted,
  PR not found, GHE records PR as closed vs. merged.

#### Workstream C — Templates

- **C1** — `task-merge/templates/review-report.md` — structured template for Phase 3
  review report output (five-dimension results, overall verdict, proceed prompt).
- **C2** — `task-merge/templates/final-report.md` — template for Phase 5 final report
  (branch merged, strategy, PR status, commits landed, branch cleanup, next step).

#### Workstream D — Agent Personas

- **D1 — Evaluation:** Review `agents/git-workflows-runner.yaml` (local Git, pre-merge
  checks) and `agents/gh-workflows-runner.yaml` (GitHub remote ops, PR status). Assess
  whether the merge review and/or merge execution steps can delegate to existing personas.
  Record assessment in `specs/decisions.md` as **DEC-029**.

- **D2 — New Persona (if warranted):** If DEC-029 concludes that a `task-merge` reviewer
  persona provides value, activate `persona-creator` and author
  `agents/task-merge-reviewer.yaml`. The persona must accept a branch name and PR number,
  run the five-dimension review, return a structured verdict (approved / needs-changes /
  blocked), and must never auto-merge.

#### Workstream E — Eval Infrastructure

- **E1** — `task-merge/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) review a clean diff and return APPROVED,
  (2) block merge due to a hardcoded secret found in Phase 2d (Security),
  (3) handle a rebase conflict correctly (stop, display files, wait),
  (4) succeed when the local branch was already deleted before step 6 cleanup,
  (5) fall back to the manual sequence when `gh` is unavailable,
  (6) confirm PR state as Merged via `gh pr view` in Phase 5.
- **E2** — `task-merge/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **E3** — `task-merge/eval-viewer/` — copy shared eval-viewer pattern.
- **E4** — `task-merge/scripts/validate_skill.py` — per-skill validation wrapper.
- **E5** — Update `scripts/ci-validate.sh` to include `task-merge` in the eval pass.

#### Workstream F — SDD Docs Phase 15

- Update `specs/spec-index.md` with SPEC-080–SPEC-084.
- Update `specs/tasks.md` with Phase 15 tasks.
- Update `specs/validation.md` with Phase 15 validation gates.
- Update `specs/decisions.md` with DEC-029 (persona evaluation for `task-merge`).
- Snapshot Phase 14 → `specs/phases/phase-14/` and rotate root files.
- Cut `v1.15.0` release.

### Target Directory Structure

```text
task-merge/
├── SKILL.md                              # LLM-facing instructions, ≤ 500 lines (rewritten)
├── references/
│   ├── review-checklist.md               # B1
│   ├── merge-strategies.md               # B2
│   ├── companion-skills.md               # B3
│   └── troubleshooting.md                # B4
├── templates/
│   ├── review-report.md                  # C1
│   └── final-report.md                   # C2
├── evals/
│   ├── evals.json                        # E1
│   └── train.json                        # E2
├── eval-viewer/                          # E3 (shared pattern copy)
└── scripts/
    └── validate_skill.py                 # E4
```

### Non-Goals for Phase 15

- Do **not** add support for squash-merge or fast-forward merge as defaults — rebase
  remains the mandated merge strategy.
- Do **not** add GitHub Actions CI integration specific to `task-merge`.
- Do **not** change the skill's frontmatter `name` field.
- Do **not** change the fundamental Phase 1–5 pipeline structure.

### Dependencies

- Phase 14 must be complete.
- `skill-creator` must be activated before modifying `task-merge/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring any new agent YAML (§7.6).
- DEC-029 (persona evaluation) must be recorded before D2 is authored.
- Workstream B and the A2 fix must both be complete before Workstream A (A1) finalises,
  as the rewrite must incorporate the branch-cleanup fix.

### Exit Criteria

- [x] `task-merge/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`. *(239 lines)*
- [x] Phase 4 Step 7 uses `git branch --list <branch>` to check existence before `git branch -d <branch>`.
- [x] `task-merge/references/review-checklist.md`, `merge-strategies.md`, `companion-skills.md`, and `troubleshooting.md` exist.
- [x] `task-merge/templates/review-report.md` and `final-report.md` exist.
- [x] Companion skills cross-references are present in `task-merge/SKILL.md`.
- [x] DEC-029 recorded in `specs/decisions.md`.
- [x] If a new persona was created: `agents/task-merge-reviewer.yaml` exists and passes `scripts/validate_agent.py`. *(N/A — DEC-029 concluded no new persona needed)*
- [x] `task-merge/evals/evals.json` contains 6 prompts including a local-branch-already-deleted scenario.
- [x] `task-merge/evals/train.json` contains ≥ 20 entries. *(30 entries)*
- [x] `scripts/ci-validate.sh` includes `task-merge` in its eval pass.
- [x] `specs/decisions.md` contains DEC-029.
- [x] `specs/spec-index.md` updated with SPEC-080–SPEC-084.
- [x] `v1.15.0` tag published and GitHub release visible.

---