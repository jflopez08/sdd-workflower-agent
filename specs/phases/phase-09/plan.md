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

## Phase 9 — `quick-commit` Skill Enhancement

**Target Release:** v1.9.0
**Status:** ✅ Complete
**Depends On:** Phase 8 complete (v1.8.0 released)

### Objectives

- Elevate `quick-commit` from a single-branch (main-only) utility to a general-purpose
  commit-and-push skill that works on any branch.
- Mirror the file-system structure of `persona-creator` — adding `references/`, `templates/`,
  and `scripts/` sub-directories so the skill is self-contained and extensible.
- Keep SKILL.md at or below 500 lines; move bulky reference material into companion files.
- Introduce a workspace-local agent persona (`quick-commit-agent.yaml`) that parent skills can
  delegate commit operations to headlessly.
- Add eval infrastructure (`evals/`, `eval-viewer/`, `scripts/validate_skill.py`) so the
  enhanced skill participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Rewrite `quick-commit/SKILL.md` (activate `skill-creator` first — §7.5) so that:
  - The target branch is auto-detected from `git branch --show-current` (no longer hard-coded
    to `main`).
  - Main-branch guard becomes an advisory warning, not a hard stop: the user is shown a prompt
    confirming they intend to push directly to a protected branch. Record the design rationale
    (warning vs. hard stop) in `specs/decisions.md` as DEC-020.
  - Conventional commit message rules are tightened; breaking changes (`!`) and `feat` are
    documented with examples.
  - File is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
  - Version bumped to `"1.9.0"` in frontmatter; run `scripts/sync-skill-versions.sh` at
    release time to propagate to all managed skill directories.

#### Workstream B — Reference Files

- **B1** — `quick-commit/references/branch-strategy.md` — describes safe-to-push-direct vs.
  PR-required branch patterns; includes bypass guidance and team convention notes.
- **B2** — `quick-commit/references/conventional-commits.md` — complete type/scope reference,
  breaking-change syntax, multi-line body rules, and 10 annotated examples.

#### Workstream C — Templates

- **C1** — `quick-commit/templates/commit-message.md` — fill-in-the-blank template for the
  conventional commit format with inline rules.

#### Workstream D — Scripts

- **D1** — `quick-commit/scripts/validate_commit.py` — validates a commit message string
  against conventional commit rules; exits non-zero with a human-readable error on failure.
  Must be cross-platform (macOS + Linux); no external dependencies beyond the Python stdlib.
  ```
  python quick-commit/scripts/validate_commit.py "feat(api): add endpoint"
  python quick-commit/scripts/validate_commit.py --file .git/COMMIT_EDITMSG
  ```

#### Workstream E — Agent Persona

- **E1** — `agents/quick-commit-agent.yaml` — headless agent that accepts a branch name,
  staged file list, and change summary; writes a conventional commit message; runs `git commit`
  and `git push`; returns a structured result (commit SHA, pushed branch, push outcome).
  Activate `persona-creator` skill before authoring (§7.6). Agent disposition recorded in
  `specs/decisions.md` as DEC-021.

#### Workstream F — Eval Infrastructure

- **F1** — `quick-commit/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) commit on a feature branch, (2) commit on `main` with advisory prompt accepted,
  (3) commit on `main` with advisory prompt declined, (4) conventional commit message
  validation failure (invalid type), (5) non-fast-forward push failure path,
  (6) staging specific files only.
- **F2** — `quick-commit/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **F3** — `quick-commit/eval-viewer/` — copy shared eval-viewer pattern from
  `scripts/eval-viewer/` (following the decision recorded for release skills in Phase 7).
- **F4** — `quick-commit/scripts/validate_skill.py` — per-skill validation wrapper
  matching the pattern in `sdd-docs/scripts/validate_skill.py`.
- **F5** — Update `scripts/ci-validate.sh` to include `quick-commit` in the eval
  validation pass.

#### Workstream G — SDD Docs Phase 9

- Update `specs/spec-index.md` with SPEC-048–SPEC-052.
- Update `specs/tasks.md` with Phase 9 tasks.
- Update `specs/validation.md` with Phase 9 validation gates.
- Update `specs/decisions.md` with DEC-020 (advisory warning design) and DEC-021
  (quick-commit-agent disposition).
- Update `specs/risk-register.md` with risks R-09 and R-10 (see Risks below).
- Snapshot Phase 8 → `specs/phases/phase-08/` and rotate root files.
- Cut `v1.9.0` release.

### Interfaces

#### `quick-commit/scripts/validate_commit.py` Interface

```bash
# Usage
python quick-commit/scripts/validate_commit.py "<subject>"
python quick-commit/scripts/validate_commit.py --file <path>

# Exit codes
0   Message is valid conventional commit
1   Message is invalid — error printed to stderr with line-level detail
2   Input file not found or unreadable

# Example output on failure
ERROR: subject line exceeds 72 characters (got 78)
ERROR: type "hotfix" is not a recognised conventional commit type
```

### Failure Modes

| Scenario | Behaviour |
|----------|-----------|
| `validate_commit.py` run on a non-standard but internally consistent commit message | Exits 1 with specific rule violation listed; never silently passes |
| `git push` fails non-fast-forward | Skill stops, prints remediation instructions; never force-pushes |
| `git branch --show-current` returns empty (detached HEAD) | Skill warns user and requires explicit branch name before proceeding |
| Bootstrap scripts attempt to overwrite an existing `.golangci.yml` | Script detects presence, skips write, prints `[SKIP] file already exists: <path>` |

### Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-09 | `validate_commit.py` rejects non-standard scopes used by the project | M | M | Scope validation is advisory only; tool reports but does not block on unknown scopes |
| R-10 | Advisory main-branch warning creates false sense of safety for teams using branch protection | L | L | `references/branch-strategy.md` documents that branch protection rules at the remote are the authoritative gate |

### Non-Goals for Phase 9

- Do **not** add PR creation to `quick-commit` — that belongs in `task-commit`.
- Do **not** add merge or rebase logic.
- Do **not** create a CI workflow for commit-message linting in this phase.

### Dependencies

- Phase 8 must be complete.
- `skill-creator` must be activated before modifying `quick-commit/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring `agents/quick-commit-agent.yaml` (§7.6).
- `scripts/ci-validate.sh` must be passing for `quick-commit` before adding it to the CI eval gate.

### Exit Criteria

- [x] `quick-commit/SKILL.md` supports any branch, is ≤ 500 lines, and passes `./scripts/ci-validate.sh`.
- [x] `quick-commit/references/branch-strategy.md` and `conventional-commits.md` exist.
- [x] `quick-commit/templates/commit-message.md` exists.
- [x] `quick-commit/scripts/validate_commit.py` exits 0 on valid messages and non-zero on invalid.
- [x] `agents/quick-commit-agent.yaml` exists and passes `scripts/validate_agent.py`.
- [x] `quick-commit/evals/evals.json` contains 6 prompts and all pass the grader.
- [x] `quick-commit/evals/train.json` contains ≥ 20 entries.
- [x] `scripts/ci-validate.sh` includes `quick-commit` in its eval pass.
- [x] `specs/decisions.md` contains DEC-020 and DEC-021.
- [x] `specs/risk-register.md` contains R-09 and R-10.
- [x] `specs/spec-index.md` updated with SPEC-048–SPEC-052.
- [x] `v1.9.0` tag published and GitHub release visible.

---