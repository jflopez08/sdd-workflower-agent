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

## Phase 13 — `git-workflows` Skill Enhancement

**Target Release:** v1.13.0
**Status:** ✅ Complete 
**Depends On:** Phase 12 complete (v1.12.0 released)

### Objectives

- Slim `git-workflows/SKILL.md` to ≤ 500 lines by extracting heavy reference material
  into companion files under `references/` and `templates/`.
- Align the `git-workflows/` directory structure with the established pattern used by
  `external-references/github-cli/` — i.e., a top-level `README.md`, `SKILL.md`, and a
  `reference/` sub-directory of granular topic files.
- Provide Git-specific scaffolding scripts for branch management, commit validation,
  and pre-commit hook setup.
- Introduce a headless `git-workflows-runner` agent persona for automated Git hygiene
  enforcement in CI-style pipelines.
- Add eval infrastructure so `git-workflows` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Rewrite `git-workflows/SKILL.md` (activate `skill-creator` first — §7.5) to
  ≤ 500 lines. Move full workflow command blocks (branch cleanup, interactive rebase,
  cherry-pick, stash, history, tag management, troubleshooting) to reference files.
  Version bumped to `"1.13.0"` in frontmatter; run `scripts/sync-skill-versions.sh` at
  release time.

#### Workstream B — Reference Files

Directory: `git-workflows/reference/` (mirrors `external-references/github-cli/reference/`)

- **B1** — `git-workflows/reference/branching.md` — comprehensive branching strategy
  reference: naming conventions (`feature/`, `fix/`, `hotfix/`, `refactor/`, `docs/`,
  `test/`, `chore/`), trunk-based development vs. GitFlow trade-offs, branch lifetime
  policies, stale-branch detection, and local/remote cleanup patterns with annotated
  `git branch` and `git push origin --delete` examples.
- **B2** — `git-workflows/reference/commits.md` — full Conventional Commits reference:
  type taxonomy, scope guidelines, subject-line rules, body/footer conventions, multi-
  commit squash strategies, `git commit --amend` patterns, interactive rebase workflows
  (`reword`, `squash`, `fixup`, `drop`), and `git log` query recipes.
- **B3** — `git-workflows/reference/pull-requests.md` — pull request lifecycle from
  branch push to merge: PR title format, description templates, review etiquette,
  `--force-with-lease` vs `--force`, rebase vs merge vs squash merge trade-offs, draft
  PRs, and post-merge cleanup.
- **B4** — `git-workflows/reference/troubleshooting.md` — common failure patterns with
  their resolution commands: detached HEAD recovery, undo commit (`--soft` / `--hard`),
  reflog-based branch recovery, conflict resolution during rebase and merge, lost stash
  recovery, and submodule sync issues.

#### Workstream C — Templates

- **C1** — `git-workflows/templates/commit-message.txt` — annotated Conventional Commits
  template with inline comments explaining each section and type/scope selection guide;
  suitable for use as a `git commit --template` target.
- **C2** — `git-workflows/templates/pr-description.md` — pull request description
  template with sections: Summary, Motivation & Context, Changes Made, Testing Done,
  Commits (list of commit SHAs and subjects contributing to this PR, generated via
  `git log <base>..<head> --oneline`), Checklist (tests pass, no secrets, branch up
  to date, self-reviewed diff).
- **C3** — `git-workflows/templates/.gitmessage` — minimal one-file commit message
  template for teams who prefer `git config commit.template`.

#### Workstream D — Scripts

- **D1** — `git-workflows/scripts/setup_hooks.sh` — idempotent script that installs a
  `commit-msg` pre-commit hook validating Conventional Commits format; writes hooks to
  `.git/hooks/` (or the configured `core.hooksPath`); supports `--dry-run` and `--force`.
  Must work on macOS and Linux.
- **D2** — `git-workflows/scripts/validate_commit.sh` — standalone Conventional Commits
  validator (non-git-hook entry point); reads message from stdin or a file argument;
  exits non-zero on malformed messages with a human-readable explanation and a corrected
  suggestion. Compatible with CI commit-lint pipelines.
- **D3** — `git-workflows/scripts/clean_branches.sh` — identifies and optionally deletes
  local branches already merged into `main` (or `master`); lists stale branches not
  updated in the last N days (configurable via `--stale-days`); supports `--dry-run`.

#### Workstream E — Agent Persona

Two focused personas with a hard boundary between local Git operations and GitHub remote
operations. Rationale recorded in `specs/decisions.md` as **DEC-025**.

- **E1** — `agents/git-workflows-runner.yaml` — headless agent scoped exclusively to
  local Git operations (no `gh` dependency). Accepts a repository path and a scope
  (`commit-lint` / `branch-audit` / `pre-merge` / `all`); invokes the scripts from
  Workstream D; returns a structured report with sections: Commit Lint Results,
  Branch Hygiene, Pre-Merge Checklist, Blocking Issues, and Recommendations.
  Activates the `git-workflows` skill only.

- **E2** — `agents/gh-workflows-runner.yaml` — headless agent scoped exclusively to
  GitHub remote operations (no raw `git` dependency). Accepts a repository
  (`owner/repo`) and a scope (`pr-status` / `issue-audit` / `workflow-run` /
  `release-check` / `all`); delegates all operations to the `github-cli` skill via
  `external-references/github-cli/` reference material; returns a structured report
  with sections: Open PRs, Failing Workflows, Issue Backlog Health, Release Readiness,
  Blocking Issues, and Recommendations. Activates the `github-cli` skill only.

**Boundary rule** (enforced in both persona system prompts):
- `git-workflows-runner` must never invoke `gh` commands.
- `gh-workflows-runner` must never invoke raw `git` commands.
- When a task requires both layers (e.g. rebase locally then open a PR), the caller
  invokes the two personas in sequence.

Activate `persona-creator` skill before authoring either YAML file (§7.6). Disposition
recorded in `specs/decisions.md` as DEC-025.

#### Workstream F — Eval Infrastructure

- **F1** — `git-workflows/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) create a feature branch and write a Conventional Commit message,
  (2) rebase a feature branch onto main and resolve a mock conflict,
  (3) set up the `commit-msg` pre-commit hook from scratch,
  (4) identify and clean up merged local branches,
  (5) cherry-pick a specific commit onto a hotfix branch,
  (6) recover a deleted branch from the reflog.
- **F2** — `git-workflows/evals/train.json` — trigger-training eval set (≥ 20 entries)
  covering Git operation vocabulary (`rebase`, `stash`, `cherry-pick`, `branch`, `merge
  conflict`, `commit conventions`, etc.).
- **F3** — `git-workflows/eval-viewer/` — copy shared eval-viewer pattern.
- **F4** — `git-workflows/scripts/validate_skill.py` — per-skill validation wrapper.
- **F5** — Update `scripts/ci-validate.sh` to include `git-workflows` in the eval pass.

#### Workstream G — SDD Docs Phase 13

- Update `specs/spec-index.md` with SPEC-068–SPEC-074.
- Update `specs/tasks.md` with Phase 13 tasks.
- Update `specs/validation.md` with Phase 13 validation gates.
- Update `specs/decisions.md` with DEC-025 (persona architecture decision: two focused
  personas — `git-workflows-runner` for local Git, `gh-workflows-runner` for GitHub remote;
  include rationale) and DEC-026 (`quick-commit` delegation strategy — which persona(s)
  and which skill assets it delegates to for each operation type).
- Update `specs/risk-register.md` with risks R-17, R-18, and R-19 (see Risks below).
- Snapshot Phase 12 → `specs/phases/phase-12/` and rotate root files.
- Cut `v1.13.0` release.

#### Workstream H — `quick-commit` Integration

Update `quick-commit/` to delegate Git and GitHub operations to the new shared assets
introduced in this phase rather than duplicating logic inline.

##### H1 — SKILL.md cross-references

- Update `quick-commit/SKILL.md` to reference `git-workflows` skill assets where the
  skill currently inlines Git guidance. Specifically:
  - Step 2 (branch detection & advisory) → cross-reference
    `git-workflows/reference/branching.md` for the full branch-strategy rules instead of
    repeating them inline.
  - Step 4 (commit message authoring) → cross-reference
    `git-workflows/reference/commits.md` as the canonical Conventional Commits reference,
    superseding the current inline type list. The existing
    `quick-commit/references/conventional-commits.md` becomes a thin adapter that defers
    to `git-workflows/reference/commits.md` for the full specification.
  - Step 6 (push) → cross-reference `git-workflows/reference/troubleshooting.md` for
    the non-fast-forward and no-upstream-set recovery patterns instead of duplicating them.

##### H2 — Commit validation script alignment

- Align `quick-commit/scripts/validate_commit.py` with `git-workflows/scripts/validate_commit.sh`
  on type taxonomy and subject-line rules so both validators accept the same set of valid
  messages. Document the alignment in a shared note inside
  `quick-commit/references/conventional-commits.md`.
- If the shell validator in Workstream D2 covers all cases handled by the Python script,
  add a note to `quick-commit/references/conventional-commits.md` pointing callers to the
  shell validator as the canonical lint tool; the Python script is retained for CI
  environments without bash.

##### H3 — Template cross-references

- Update `quick-commit/templates/commit-message.md` to explicitly reference
  `git-workflows/templates/commit-message.txt` and `git-workflows/templates/.gitmessage`
  as the upstream source of truth for the commit message format, so teams that adopt the
  `git-workflows` templates automatically get consistent guidance in `quick-commit` too.

##### H4 — Subagent guide updates (E1 and E2 delegation)

- Update `quick-commit/references/subagent-guide.md` to document how parent skills may
  delegate commit-and-push operations via the new agent personas from Workstream E:
  - **For local Git operations** (stage, commit, push on any branch): delegate to
    `agents/git-workflows-runner.yaml` (E1) with scope `pre-merge` or `commit-lint` as
    appropriate, instead of spawning `quick-commit-agent` directly when a richer Git
    hygiene check is needed alongside the commit.
  - **For post-push GitHub operations** (open a PR, check workflow run status after push):
    delegate to `agents/gh-workflows-runner.yaml` (E2) with scope `pr-status` or
    `workflow-run`.
  - **Boundary rule** (re-stated for `quick-commit` callers): `quick-commit` itself remains
    a local-Git-only skill — it must never invoke `gh` commands. When a caller needs
    both a commit and a subsequent GitHub action, it sequences `quick-commit` (or E1) first,
    then E2.
  - Add a delegation decision table to `subagent-guide.md`:

    | User intent | Delegate to | Scope |
    |---|---|---|
    | Stage + commit + push on a feature branch | `quick-commit` skill or E1 | `pre-merge` |
    | Validate commit message only | `git-workflows/scripts/validate_commit.sh` (D2) or `validate_commit.py` | — |
    | Check branch hygiene before committing | E1 | `branch-audit` |
    | Open a PR after push | E2 | `pr-status` |
    | Check CI status after push | E2 | `workflow-run` |

### Target Directory Structure

At phase close, `git-workflows/` must match the layout established by
`external-references/github-cli/`:

```text
git-workflows/
├── README.md                          # human-facing skill overview (existing, may need update)
├── SKILL.md                           # LLM-facing instructions, ≤ 500 lines (rewritten)
├── reference/
│   ├── branching.md                   # B1
│   ├── commits.md                     # B2
│   ├── pull-requests.md               # B3
│   └── troubleshooting.md             # B4
├── templates/
│   ├── commit-message.txt             # C1
│   ├── pr-description.md              # C2
│   └── .gitmessage                    # C3
├── scripts/
│   ├── setup_hooks.sh                 # D1
│   ├── validate_commit.sh             # D2
│   └── clean_branches.sh             # D3
├── evals/
│   ├── evals.json                     # F1
│   └── train.json                     # F2
├── eval-viewer/                       # F3 (shared pattern copy)
└── scripts/
    └── validate_skill.py              # F4 (note: merged into scripts/ above)
```

> **Note:** `scripts/validate_skill.py` (F4) lives alongside the shell scripts in
> `git-workflows/scripts/`; the directory is not duplicated.

### Interfaces

#### `git-workflows/scripts/setup_hooks.sh` Interface

```bash
# Usage
bash git-workflows/scripts/setup_hooks.sh [--repo-dir <path>] [--dry-run] [--force]

# Exit codes
0   Hooks installed (or already up-to-date)
1   Not inside a Git repository at <repo-dir>
2   Write to hooks directory failed (permissions)

# Dry-run output format
[DRY RUN] Would install commit-msg hook at: <repo-dir>/.git/hooks/commit-msg
[SKIP] commit-msg hook already exists — use --force to overwrite
```

#### `git-workflows/scripts/validate_commit.sh` Interface

```bash
# Usage
bash git-workflows/scripts/validate_commit.sh [<message-file>]
echo "feat: add login" | bash git-workflows/scripts/validate_commit.sh

# Exit codes
0   Message is valid Conventional Commits format
1   Message does not conform — error printed to stderr with suggestion

# Error output format
ERROR: Commit message does not follow Conventional Commits format.
  Got:    "wip stuff"
  Expect: "<type>(<scope>): <subject>"  e.g. "feat(auth): add login endpoint"
```

#### `git-workflows/scripts/clean_branches.sh` Interface

```bash
# Usage
bash git-workflows/scripts/clean_branches.sh [--base <branch>] [--stale-days <n>] [--dry-run] [--delete]

# Exit codes
0   No merged/stale branches found, or deletion completed successfully
1   <base> branch does not exist or git is not available

# Dry-run output format
[DRY RUN] Would delete merged branch: feature/old-thing
[STALE]   Branch docs/old-readme not updated in 45 days
```

### Failure Modes

| Scenario | Behaviour |
|----------|-----------|
| `setup_hooks.sh` run outside a Git repository | Exits 1 with: `ERROR: No Git repository found at <path>` |
| `setup_hooks.sh` detects existing `commit-msg` hook not written by this script | Prints `[SKIP]` and advises `--force`; never silently overwrites a user hook |
| `validate_commit.sh` receives an empty message | Exits 1 with: `ERROR: Commit message is empty` |
| `clean_branches.sh` run with `--delete` but no merged branches found | Exits 0 with: `No merged branches to delete` |
| `clean_branches.sh` attempts to delete the currently checked-out branch | Skips it with a `[PROTECTED]` message; never deletes HEAD |

### Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-17 | `setup_hooks.sh` overwrites an existing `commit-msg` hook authored by another tool (e.g. commitlint, Husky) | M | M | Script reads the first line of the existing hook; if it does not contain a managed-by marker, it skips and prints `[SKIP]` unless `--force` is passed |
| R-18 | `validate_commit.sh` regex is too strict and rejects valid team-local commit conventions (e.g. `WIP:` prefix) | L | M | Validator accepts an optional `--allow-pattern <regex>` flag to whitelist additional formats; documents the escape hatch in `reference/commits.md` |
| R-19 | `quick-commit/scripts/validate_commit.py` and `git-workflows/scripts/validate_commit.sh` drift out of sync after Phase 13, causing the two validators to disagree on the same message | M | M | H2 documents a single canonical type list in `quick-commit/references/conventional-commits.md` that both validators reference; a CI test asserts agreement between them on a shared fixture set |

### Non-Goals for Phase 13

- Do **not** add GitLab CI or Azure DevOps integration — Git operations only.
- Do **not** add GitHub API / `gh` CLI commands — those belong in `external-references/github-cli/`.
- Do **not** add GUI or IDE-specific Git instructions (VS Code Git, SourceTree, etc.).
- Do **not** change the skill's frontmatter `name` field.
- Do **not** add `git-lfs`, `git-annex`, or large-file handling patterns in this phase.

### Dependencies

- Phase 12 must be complete.
- `skill-creator` must be activated before modifying `git-workflows/SKILL.md` or
  `quick-commit/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring either agent YAML (§7.6).
- Workstream E (both agent personas) must be complete before Workstream H4 is written,
  as H4 references E1 and E2 by name.
- Workstream B and D must be complete before Workstream H1–H3 are written, as they
  reference `git-workflows/reference/` and `git-workflows/scripts/` assets.
- `scripts/ci-validate.sh` must be passing for `git-workflows` before adding it to the CI eval gate.
- `external-references/github-cli/` reference material must be present (already exists) for
  `gh-workflows-runner` to reference `gh` operations correctly.

### Exit Criteria

- [x] `git-workflows/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [x] `git-workflows/reference/branching.md`, `commits.md`, `pull-requests.md`, and `troubleshooting.md` exist.
- [x] `git-workflows/templates/commit-message.txt`, `pr-description.md`, and `.gitmessage` exist.
- [x] `git-workflows/scripts/setup_hooks.sh` exits 0 on a fresh repository and skips existing hooks.
- [x] `git-workflows/scripts/validate_commit.sh` exits 0 on a valid Conventional Commits message and non-zero on malformed messages.
- [x] `git-workflows/scripts/clean_branches.sh` exits 0 in dry-run mode and lists merged branches correctly.
- [x] `agents/git-workflows-runner.yaml` (local Git only) exists and passes `scripts/validate_agent.py`.
- [x] `agents/gh-workflows-runner.yaml` (GitHub `gh` only) exists and passes `scripts/validate_agent.py`.
- [x] `git-workflows/evals/evals.json` contains 6 prompts and all pass the grader.
- [x] `git-workflows/evals/train.json` contains ≥ 20 entries.
- [x] `scripts/ci-validate.sh` includes `git-workflows` in its eval pass.
- [x] `quick-commit/SKILL.md` cross-references `git-workflows/reference/branching.md`, `commits.md`, and `troubleshooting.md` (H1).
- [x] `quick-commit/scripts/validate_commit.py` type taxonomy matches `git-workflows/scripts/validate_commit.sh` (H2).
- [x] `quick-commit/templates/commit-message.md` references `git-workflows/templates/` as upstream source (H3).
- [x] `quick-commit/references/subagent-guide.md` documents E1/E2 delegation patterns and delegation decision table (H4).
- [x] `quick-commit/references/conventional-commits.md` defers to `git-workflows/reference/commits.md` for the full spec (H1/H2).
- [x] `specs/decisions.md` contains DEC-025 and DEC-026.
- [x] `specs/risk-register.md` contains R-17, R-18, and R-19.
- [x] `specs/spec-index.md` updated with SPEC-068–SPEC-074.
- [x] `v1.13.0` tag published and GitHub release visible.

---