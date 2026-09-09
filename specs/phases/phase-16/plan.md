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

## Phase 16 — `task-commit` Skill Enhancement

**Target Release:** v1.16.0
**Status:** ✅ Complete 
**Depends On:** Phase 15 complete (v1.15.0 released)

### Objectives

- Slim `task-commit/SKILL.md` to ≤ 500 lines by extracting supporting content into
  companion reference and template files, following the `external-references/persona-creator/`
  directory pattern.
- Add companion skills cross-references to `qa-go`, `qa-rust`, `qa-python`, `git-workflows`,
  `github-cli`, `release-publish`, and `release-prepare`.
- Evaluate agent personas from `agents/` for reuse; author new personas (via `persona-creator`)
  if a subagent role would meaningfully improve the commit workflow.
- Add eval infrastructure so `task-commit` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Activate `skill-creator` before modifying (per DEC-007 and §7.5). Rewrite
  `task-commit/SKILL.md` to ≤ 500 lines. Move the commit message format guide and PR
  body template into reference/template files. Keep the nine steps lean and
  cross-reference companion files for additional detail.
  Add a **Companion Skills** section listing:
  - `git-workflows` — commit message conventions, branch strategy, push troubleshooting
  - `github-cli` — PR creation, base branch detection, PR body construction
  - `qa-go` / `qa-rust` / `qa-python` — re-confirming verification passed before commit
  - `release-prepare` / `release-publish` — when the commit feeds a release
  Version bumped to `"1.16.0"` in frontmatter.

#### Workstream B — Reference Files

Directory: `task-commit/references/`

- **B1** — `task-commit/references/commit-message-guide.md` — conventional commit format
  reference: type taxonomy, scope guidelines, subject-line rules, body/footer conventions,
  cross-referencing `git-workflows/reference/commits.md` as the upstream authoritative source.
- **B2** — `task-commit/references/pr-creation-guide.md` — PR body structure, base branch
  detection (`git branch -r | grep -E 'origin/main|origin/master'`), `create_pull_request`
  tool vs. `gh pr create` fallback, and cross-reference to `github-cli` skill.
- **B3** — `task-commit/references/companion-skills.md` — concise catalogue of companion
  skills with invocation patterns.
- **B4** — `task-commit/references/troubleshooting.md` — common failures: no upstream set,
  non-fast-forward push rejection, PR creation unavailable, unexpected files in diff.

#### Workstream C — Templates

- **C1** — `task-commit/templates/commit-message.md` — annotated commit message template
  (cross-references `git-workflows/templates/commit-message.txt` as upstream source).
- **C2** — `task-commit/templates/pr-body.md` — template for the pull request body
  (task ID, goal, summary of changes, verification status link).

#### Workstream D — Agent Personas

- **D1 — Evaluation:** Review `agents/quick-commit-agent.yaml` (headless commit + push
  delegate) and `agents/git-workflows-runner.yaml` (local Git hygiene). Assess whether
  `task-commit` can delegate its commit + push steps to `quick-commit-agent` or
  `git-workflows-runner` without duplication. Record in `specs/decisions.md` as **DEC-030**.

- **D2 — New Persona (if warranted):** If DEC-030 concludes that a `task-commit` specific
  persona is needed (e.g., one that handles the full nine-step workflow including PR
  creation), activate `persona-creator` and author `agents/task-commit-agent.yaml`.

#### Workstream E — Eval Infrastructure

- **E1** — `task-commit/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) commit and push on a clean feature branch,
  (2) flag unexpected files in the diff and wait for user input,
  (3) create a PR via `create_pull_request` tool,
  (4) fall back to `gh pr create` when the tool is unavailable,
  (5) detect that `task-verify` has not been run and stop,
  (6) handle a push rejection (no upstream set) by retrying with `--set-upstream`.
- **E2** — `task-commit/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **E3** — `task-commit/eval-viewer/` — copy shared eval-viewer pattern.
- **E4** — `task-commit/scripts/validate_skill.py` — per-skill validation wrapper.
- **E5** — Update `scripts/ci-validate.sh` to include `task-commit` in the eval pass.

#### Workstream F — SDD Docs Phase 16

- Update `specs/spec-index.md` with SPEC-085–SPEC-089.
- Update `specs/tasks.md` with Phase 16 tasks.
- Update `specs/validation.md` with Phase 16 validation gates.
- Update `specs/decisions.md` with DEC-030 (persona evaluation for `task-commit`).
- Snapshot Phase 15 → `specs/phases/phase-15/` and rotate root files.
- Cut `v1.16.0` release.

### Target Directory Structure

```text
task-commit/
├── SKILL.md                              # LLM-facing instructions, ≤ 500 lines (rewritten)
├── references/
│   ├── commit-message-guide.md           # B1
│   ├── pr-creation-guide.md              # B2
│   ├── companion-skills.md               # B3
│   └── troubleshooting.md                # B4
├── templates/
│   ├── commit-message.md                 # C1
│   └── pr-body.md                        # C2
├── evals/
│   ├── evals.json                        # E1
│   └── train.json                        # E2
├── eval-viewer/                          # E3 (shared pattern copy)
└── scripts/
    └── validate_skill.py                 # E4
```

### Non-Goals for Phase 16

- Do **not** change the nine-step commit workflow structure.
- Do **not** integrate a CI runner specific to `task-commit`.
- Do **not** change the skill's frontmatter `name` field.
- Do **not** duplicate `git-workflows/reference/commits.md` — cross-reference it instead.

### Dependencies

- Phase 15 must be complete.
- `skill-creator` must be activated before modifying `task-commit/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring any new agent YAML (§7.6).
- DEC-030 (persona evaluation) must be recorded before D2 is authored.
- `git-workflows/reference/commits.md` must exist (delivered in Phase 13) before B1 is written.

### Exit Criteria

- [x] `task-commit/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [x] `task-commit/references/commit-message-guide.md`, `pr-creation-guide.md`, `companion-skills.md`, and `troubleshooting.md` exist.
- [x] `task-commit/templates/commit-message.md` and `pr-body.md` exist.
- [x] Companion skills cross-references are present in `task-commit/SKILL.md`.
- [x] DEC-030 recorded in `specs/decisions.md`.
- [x] If a new persona was created: `agents/task-commit-agent.yaml` exists and passes `scripts/validate_agent.py`. *(N/A — DEC-030 concluded no new persona needed)*
- [x] `task-commit/evals/evals.json` contains 6 prompts.
- [x] `task-commit/evals/train.json` contains ≥ 20 entries.
- [x] `task-commit/eval-viewer/` directory exists and mirrors the shared eval-viewer pattern.
- [x] `scripts/ci-validate.sh` includes `task-commit` in its eval pass.
- [x] `specs/decisions.md` contains DEC-030.
- [x] `specs/spec-index.md` updated with SPEC-085–SPEC-089.
- [x] `v1.16.0` tag published and GitHub release visible.

---