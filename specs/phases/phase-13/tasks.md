# Current Tasks — SDD Workflow Skills

**Phase:** 13 — `git-workflows` Skill Enhancement

**Version:** v1.12.0 → v1.13.0

**Target Release:** `v1.13.0`

**Status:** ✅ Complete (T13-20 deferred to release task)

---

> **Lifecycle notice**
>
> **At Phase 13 close:** This file will be snapshotted verbatim to `specs/phases/phase-13/tasks.md`
> before any changes are made to the root file.
>
> **Phase 12 tasks** are archived in [`specs/phases/phase-12/tasks.md`](phases/phase-12/tasks.md).

---

## Phase 13 — `git-workflows` Skill Enhancement

### Overview

Phase 13 slims `git-workflows/SKILL.md` to ≤ 500 lines by extracting heavy reference content into
companion files under `reference/`, `templates/`, and `scripts/`. Workstream A rewrites `SKILL.md`
with version bumped to `"1.13.0"`. Workstream B adds four reference files (`branching.md`,
`commits.md`, `pull-requests.md`, `troubleshooting.md`). Workstream C adds three templates
(`commit-message.txt`, `pr-description.md`, `.gitmessage`). Workstream D creates three scripts
(`setup_hooks.sh`, `validate_commit.sh`, `clean_branches.sh`). Workstream E creates two headless
agent personas (`git-workflows-runner.yaml` for local Git, `gh-workflows-runner.yaml` for GitHub
remote) with a hard boundary between them. Workstream F adds full eval infrastructure. Workstream H
updates `quick-commit/` to delegate to the new shared assets instead of duplicating logic inline.
Workstream G closes the phase with SDD docs updates and the v1.13.0 release.

**Workstreams:**
- **A**: SKILL.md Rewrite — 1 task
- **B**: Reference Files — 4 tasks
- **C**: Templates — 1 task
- **D**: Scripts — 3 tasks
- **E**: Agent Personas — 2 tasks
- **F**: Eval Infrastructure — 2 tasks
- **H**: `quick-commit` Integration — 4 tasks
- **G**: SDD Docs & Phase Close — 4 tasks

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|------------|--------|
| T13-01 | Rewrite `git-workflows/SKILL.md` (≤ 500 lines, version 1.13.0) | A | [x] |
| T13-02 | Create `git-workflows/reference/branching.md` | B | [x] |
| T13-03 | Create `git-workflows/reference/commits.md` | B | [x] |
| T13-04 | Create `git-workflows/reference/pull-requests.md` | B | [x] |
| T13-05 | Create `git-workflows/reference/troubleshooting.md` | B | [x] |
| T13-06 | Create commit message and PR templates | C | [x] |
| T13-07 | Create `git-workflows/scripts/setup_hooks.sh` | D | [x] |
| T13-08 | Create `git-workflows/scripts/validate_commit.sh` | D | [x] |
| T13-09 | Create `git-workflows/scripts/clean_branches.sh` | D | [x] |
| T13-10 | Create `agents/git-workflows-runner.yaml` | E | [x] |
| T13-11 | Create `agents/gh-workflows-runner.yaml` | E | [x] |
| T13-12 | Create `git-workflows/evals/evals.json` and `train.json` | F | [x] |
| T13-13 | Add eval-viewer, `validate_skill.py`, and update `ci-validate.sh` | F | [x] |
| T13-14 | Update `quick-commit/SKILL.md` with cross-references (H1) | H | [x] |
| T13-15 | Align `validate_commit.py` with `validate_commit.sh` (H2) | H | [x] |
| T13-16 | Update `quick-commit/templates/commit-message.md` (H3) | H | [x] |
| T13-17 | Update `quick-commit/references/subagent-guide.md` (H4) | H | [x] |
| T13-18 | Update SDD docs (decisions, risks, validation, spec-index) | G | [x] |
| T13-19 | Snapshot Phase 12 and rotate root files | G | [x] |
| T13-20 | Cut Release `v1.13.0` | G | [ ] |

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 13**
>
> These rules are codified in [`constitution.md §7.5`](constitution.md) and
> [`§7.6`](constitution.md) and enforced at PR review time (§6.2 checklist):
>
> - **Any SKILL.md in a managed skill directory that is created or modified** — activate
>   `skill-creator` first:
>   ```
>   use_skill("skill-creator")
>   ```
>
> - **Any agent persona YAML file in `agents/` that is created or modified** — activate
>   `persona-creator` first:
>   ```
>   use_skill("persona-creator")
>   ```
>
> A task that modifies both a SKILL.md and an `agents/` file must activate **both** skills
> before proceeding.

---

## Upcoming Phases

| Phase | Title | Target Release |
|-------|-------|----------------|
| Phase 14 | TBD | TBD |

> Phase 14 scope has not yet been defined. It will be determined at Phase 13 close.

---

## Workstream A — SKILL.md Rewrite

### T13-01 — Rewrite `git-workflows/SKILL.md` (≤ 500 lines, version 1.13.0)

**Workstream:** A
**Depends on:** T13-02, T13-03, T13-04, T13-05 (reference files must exist so cross-references resolve)
**Skill consultation:** Activate `skill-creator` before starting (§7.5)

**Description:**
Rewrite `git-workflows/SKILL.md` to ≤ 500 lines. Move full command-block references (branch
cleanup, interactive rebase, cherry-pick, stash, history, tag management, troubleshooting) to the
reference files created in Workstream B. Keep the core decision logic, patterns, and essential
command reference inline. Replace extracted sections with short prose summaries and cross-references
to the appropriate `reference/` files. Bump frontmatter `version` to `"1.13.0"`.

**Acceptance criteria:**
- `git-workflows/SKILL.md` exists and `wc -l git-workflows/SKILL.md` ≤ 500
- Frontmatter `version` field is `"1.13.0"`
- `./scripts/ci-validate.sh` passes on `git-workflows/SKILL.md`
- File cross-references `reference/branching.md`, `reference/commits.md`, `reference/pull-requests.md`, and `reference/troubleshooting.md`

---

## Workstream B — Reference Files

### T13-02 — Create `git-workflows/reference/branching.md`

**Workstream:** B
**Depends on:** —

**Description:**
Create `git-workflows/reference/branching.md` covering comprehensive branching strategy content:
naming conventions (`feature/`, `fix/`, `hotfix/`, `refactor/`, `docs/`, `test/`, `chore/`),
trunk-based development vs. GitFlow trade-offs, branch lifetime policies, stale-branch detection,
and local/remote cleanup patterns with annotated `git branch` and `git push origin --delete`
examples.

**Acceptance criteria:**
- File exists and is non-empty
- Contains sections for naming conventions, trunk-based vs GitFlow, branch lifetime policies, stale-branch detection, and cleanup patterns
- Includes annotated `git branch` and `git push origin --delete` examples

---

### T13-03 — Create `git-workflows/reference/commits.md`

**Workstream:** B
**Depends on:** —

**Description:**
Create `git-workflows/reference/commits.md` as the full Conventional Commits reference: type
taxonomy, scope guidelines, subject-line rules, body/footer conventions, multi-commit squash
strategies, `git commit --amend` patterns, interactive rebase workflows (`reword`, `squash`,
`fixup`, `drop`), and `git log` query recipes.

**Acceptance criteria:**
- File exists and is non-empty
- Contains the full type taxonomy (feat, fix, chore, docs, refactor, test, ci, perf, build, style, revert)
- Contains interactive rebase workflow examples with all four verbs (`reword`, `squash`, `fixup`, `drop`)
- Contains `git log` query recipe examples

---

### T13-04 — Create `git-workflows/reference/pull-requests.md`

**Workstream:** B
**Depends on:** —

**Description:**
Create `git-workflows/reference/pull-requests.md` covering the pull request lifecycle from branch
push to merge: PR title format, description templates, review etiquette, `--force-with-lease` vs
`--force`, rebase vs merge vs squash merge trade-offs, draft PRs, and post-merge cleanup.

**Acceptance criteria:**
- File exists and is non-empty
- Contains sections for PR title format, review etiquette, force-push safety, merge strategy trade-offs, and post-merge cleanup
- Includes `--force-with-lease` vs `--force` guidance

---

### T13-05 — Create `git-workflows/reference/troubleshooting.md`

**Workstream:** B
**Depends on:** —

**Description:**
Create `git-workflows/reference/troubleshooting.md` covering common Git failure patterns with
resolution commands: detached HEAD recovery, undo commit (`--soft` / `--hard`), reflog-based
branch recovery, conflict resolution during rebase and merge, lost stash recovery, and submodule
sync issues.

**Acceptance criteria:**
- File exists and is non-empty
- Contains sections for detached HEAD, undo commit, reflog recovery, conflict resolution, lost stash, and submodule sync
- Includes runnable `git` commands for each resolution pattern

---

## Workstream C — Templates

### T13-06 — Create commit message and PR templates

**Workstream:** C
**Depends on:** —

**Description:**
Create three annotated templates under `git-workflows/templates/`:

- `commit-message.txt` — annotated Conventional Commits template with inline comments explaining
  each section and a type/scope selection guide; suitable for use as a `git commit --template`
  target.
- `pr-description.md` — pull request description template with sections: Summary, Motivation &
  Context, Changes Made, Testing Done, Commits (generated via `git log <base>..<head> --oneline`),
  Checklist (tests pass, no secrets, branch up to date, self-reviewed diff).
- `.gitmessage` — minimal one-file commit message template for teams who prefer
  `git config commit.template`.

**Acceptance criteria:**
- `git-workflows/templates/commit-message.txt` exists with inline section comments
- `git-workflows/templates/pr-description.md` exists with all five required sections (Summary, Motivation & Context, Changes Made, Testing Done, Checklist)
- `git-workflows/templates/.gitmessage` exists and is a minimal standalone template

---

## Workstream D — Scripts

### T13-07 — Create `git-workflows/scripts/setup_hooks.sh`

**Workstream:** D
**Depends on:** T13-08 (hook must call the validator)

**Description:**
Idempotent script that installs a `commit-msg` pre-commit hook validating Conventional Commits
format; writes hooks to `.git/hooks/` (or the configured `core.hooksPath`); supports `--dry-run`
and `--force`. Implements the interface defined in [`plan.md §setup_hooks.sh Interface`](plan.md).
Must work on macOS and Linux. The installed hook calls `validate_commit.sh` for the actual
validation. Before overwriting an existing hook, reads the first line; if no managed-by marker is
found, skips with `[SKIP]` unless `--force` is passed.

**Acceptance criteria:**
- File exists and is executable (`chmod +x`)
- Accepts `[--repo-dir <path>] [--dry-run] [--force]`
- Exits 0 on a fresh repository (hook installed or already up-to-date)
- Exits 1 with `ERROR: No Git repository found at <path>` when not inside a Git repo
- Exits 2 when write to hooks directory fails (permissions)
- Prints `[DRY RUN] Would install commit-msg hook at: <path>` when `--dry-run` is set; makes no changes
- Prints `[SKIP] commit-msg hook already exists — use --force to overwrite` when hook exists without managed-by marker and `--force` is absent

---

### T13-08 — Create `git-workflows/scripts/validate_commit.sh`

**Workstream:** D
**Depends on:** —

**Description:**
Standalone Conventional Commits validator (non-git-hook entry point); reads message from stdin or
a file argument; exits non-zero on malformed messages with a human-readable explanation and a
corrected suggestion. Compatible with CI commit-lint pipelines. Implements the interface defined
in [`plan.md §validate_commit.sh Interface`](plan.md). Accepts `--allow-pattern <regex>` to
whitelist additional commit formats (e.g. `WIP:` prefix) as documented in risk R-18.

**Acceptance criteria:**
- File exists and is executable
- Accepts an optional `[<message-file>]` argument; falls back to stdin
- Accepts `--allow-pattern <regex>` flag
- Exits 0 on a valid Conventional Commits message (e.g. `feat: add login`)
- Exits 1 on malformed message with stderr output:
  `ERROR: Commit message does not follow Conventional Commits format.` plus a `Got:` line and an `Expect:` example
- Exits 1 on empty message with `ERROR: Commit message is empty`

---

### T13-09 — Create `git-workflows/scripts/clean_branches.sh`

**Workstream:** D
**Depends on:** —

**Description:**
Identifies and optionally deletes local branches already merged into `main` (or `master`); lists
stale branches not updated in the last N days (configurable via `--stale-days`); supports
`--dry-run`. Implements the interface defined in [`plan.md §clean_branches.sh Interface`](plan.md).
Never deletes the currently checked-out branch.

**Acceptance criteria:**
- File exists and is executable
- Accepts `[--base <branch>] [--stale-days <n>] [--dry-run] [--delete]`
- Exits 0 in dry-run mode and lists merged/stale branches correctly
- Exits 0 with `No merged branches to delete` when none found
- Exits 1 when `<base>` branch does not exist or `git` is unavailable
- Prints `[DRY RUN] Would delete merged branch: <name>` for each candidate in dry-run mode
- Prints `[PROTECTED]` and skips the currently checked-out branch; never deletes HEAD

---

## Workstream E — Agent Personas

### T13-10 — Create `agents/git-workflows-runner.yaml`

**Workstream:** E
**Depends on:** T13-07, T13-08, T13-09
**Skill consultation:** Activate `persona-creator` before starting (§7.6)

**Description:**
Headless agent scoped exclusively to local Git operations (no `gh` dependency). Accepts a
repository path and a scope (`commit-lint` / `branch-audit` / `pre-merge` / `all`); invokes the
scripts from Workstream D; returns a structured report with sections: Commit Lint Results, Branch
Hygiene, Pre-Merge Checklist, Blocking Issues, and Recommendations. Activates the `git-workflows`
skill only. System prompt must enforce the boundary rule: must never invoke `gh` commands.
Record disposition in `specs/decisions.md` as **DEC-025**.

**Acceptance criteria:**
- `agents/git-workflows-runner.yaml` exists
- Input schema defines: `repository_path`, `scope`
- Output schema defines: `commit_lint_results`, `branch_hygiene`, `pre_merge_checklist`, `blocking_issues`, `recommendations`
- System prompt contains an explicit rule prohibiting `gh` commands
- `scripts/validate_agent.py` exits 0

---

### T13-11 — Create `agents/gh-workflows-runner.yaml`

**Workstream:** E
**Depends on:** T13-10 (DEC-025 must be started before finalization)
**Skill consultation:** Activate `persona-creator` before starting (§7.6)

**Description:**
Headless agent scoped exclusively to GitHub remote operations (no raw `git` dependency). Accepts
a repository (`owner/repo`) and a scope (`pr-status` / `issue-audit` / `workflow-run` /
`release-check` / `all`); delegates all operations to the `github-cli` skill via
`external-references/github-cli/` reference material; returns a structured report with sections:
Open PRs, Failing Workflows, Issue Backlog Health, Release Readiness, Blocking Issues, and
Recommendations. System prompt must enforce the boundary rule: must never invoke raw `git`
commands. Finalize the DEC-025 entry in `specs/decisions.md` to cover both personas. Record
DEC-026 (`quick-commit` delegation strategy) in `specs/decisions.md`.

**Acceptance criteria:**
- `agents/gh-workflows-runner.yaml` exists
- Input schema defines: `repository`, `scope`
- Output schema defines: `open_prs`, `failing_workflows`, `issue_backlog_health`, `release_readiness`, `blocking_issues`, `recommendations`
- System prompt contains an explicit rule prohibiting raw `git` commands
- System prompt (or `skills:` field) references `github-cli` as the activated skill
- `scripts/validate_agent.py` exits 0
- `specs/decisions.md` contains DEC-025 (both personas) and DEC-026

---

## Workstream F — Eval Infrastructure

### T13-12 — Create `git-workflows/evals/evals.json` and `train.json`

**Workstream:** F
**Depends on:** T13-01

**Description:**
Create the eval files for `git-workflows`:

- `evals.json` — 6 execution-quality eval prompts covering: (1) create a feature branch and write
  a Conventional Commit message, (2) rebase a feature branch onto main and resolve a mock conflict,
  (3) set up the `commit-msg` pre-commit hook from scratch, (4) identify and clean up merged local
  branches, (5) cherry-pick a specific commit onto a hotfix branch, (6) recover a deleted branch
  from the reflog.
- `train.json` — trigger-training eval set covering Git operation vocabulary: `rebase`, `stash`,
  `cherry-pick`, `branch`, `merge conflict`, `commit conventions`, etc.

**Acceptance criteria:**
- `git-workflows/evals/evals.json` exists, is valid JSON, and contains **exactly 6** prompt entries
- All 6 required scenarios are covered (one entry per scenario listed above)
- `git-workflows/evals/train.json` exists, is valid JSON, and contains **≥ 20 entries**

---

### T13-13 — Add eval-viewer, `validate_skill.py`, and update `ci-validate.sh`

**Workstream:** F
**Depends on:** T13-12

**Description:**
Complete the eval infrastructure for `git-workflows`:

- Copy the shared eval-viewer pattern (from an existing skill such as `quick-commit/eval-viewer/`)
  into `git-workflows/eval-viewer/`.
- Create `git-workflows/scripts/validate_skill.py` following the per-skill validation wrapper
  pattern used by other skills (stdlib only — no third-party imports, no venv required).
- Add `git-workflows` to the `sdd_skills` array in `scripts/ci-validate.sh` so it is included in
  the structure validation pass.

**Acceptance criteria:**
- `git-workflows/eval-viewer/` directory exists and contains the same files as the source eval-viewer
- `git-workflows/scripts/validate_skill.py` exists; `python3 git-workflows/scripts/validate_skill.py` exits 0 without any venv activation
- `git-workflows` appears in the `sdd_skills` array in `scripts/ci-validate.sh` (verify with `grep 'sdd_skills' -A 20 scripts/ci-validate.sh | grep 'git-workflows'`)
- `./scripts/ci-validate.sh` exits 0 after the update

---

## Workstream H — `quick-commit` Integration

### T13-14 — Update `quick-commit/SKILL.md` with cross-references (H1)

**Workstream:** H
**Depends on:** T13-02, T13-03, T13-05
**Skill consultation:** Activate `skill-creator` before starting (§7.5)

**Description:**
Replace inline Git guidance in `quick-commit/SKILL.md` with cross-references to the new
`git-workflows/reference/` files:

- Step 2 (branch detection & advisory) → reference `git-workflows/reference/branching.md` for the
  full branch-strategy rules instead of repeating them inline.
- Step 4 (commit message authoring) → reference `git-workflows/reference/commits.md` as the
  canonical Conventional Commits reference, superseding the current inline type list.
- Step 6 (push) → reference `git-workflows/reference/troubleshooting.md` for non-fast-forward and
  no-upstream-set recovery patterns instead of duplicating them.

Also update `quick-commit/references/conventional-commits.md` to be a thin adapter that defers to
`git-workflows/reference/commits.md` for the full specification.

**Acceptance criteria:**
- `quick-commit/SKILL.md` references `git-workflows/reference/branching.md` in the branch step
- `quick-commit/SKILL.md` references `git-workflows/reference/commits.md` in the commit step
- `quick-commit/SKILL.md` references `git-workflows/reference/troubleshooting.md` in the push step
- `quick-commit/references/conventional-commits.md` defers to `git-workflows/reference/commits.md` for the full spec

---

### T13-15 — Align `validate_commit.py` with `validate_commit.sh` (H2)

**Workstream:** H
**Depends on:** T13-08

**Description:**
Ensure `quick-commit/scripts/validate_commit.py` and `git-workflows/scripts/validate_commit.sh`
agree on the same type taxonomy and subject-line rules so both validators accept and reject the
same set of messages (risk R-19). Compare both validators, reconcile any differences, and
document the canonical shared type list inside `quick-commit/references/conventional-commits.md`.
If the shell validator covers all cases handled by the Python script, add a note pointing callers
to the shell validator as the canonical lint tool in bash environments; the Python script is
retained for CI environments without bash.

**Acceptance criteria:**
- Both validators accept `feat(auth): add login endpoint` and reject `wip stuff`
- `quick-commit/references/conventional-commits.md` documents the canonical type list shared by both validators
- `quick-commit/references/conventional-commits.md` notes which validator is canonical in bash environments

---

### T13-16 — Update `quick-commit/templates/commit-message.md` (H3)

**Workstream:** H
**Depends on:** T13-06

**Description:**
Update `quick-commit/templates/commit-message.md` to explicitly reference
`git-workflows/templates/commit-message.txt` and `git-workflows/templates/.gitmessage` as the
upstream source of truth for the commit message format, so teams that adopt the `git-workflows`
templates automatically get consistent guidance in `quick-commit` too.

**Acceptance criteria:**
- `quick-commit/templates/commit-message.md` references `git-workflows/templates/commit-message.txt`
- `quick-commit/templates/commit-message.md` references `git-workflows/templates/.gitmessage`

---

### T13-17 — Update `quick-commit/references/subagent-guide.md` (H4)

**Workstream:** H
**Depends on:** T13-10, T13-11

**Description:**
Update `quick-commit/references/subagent-guide.md` to document how parent skills may delegate
commit-and-push operations via the new agent personas from Workstream E. Include:

- For local Git operations (stage, commit, push on any branch): delegate to
  `agents/git-workflows-runner.yaml` (E1) with scope `pre-merge` or `commit-lint`.
- For post-push GitHub operations (open a PR, check workflow run status after push): delegate to
  `agents/gh-workflows-runner.yaml` (E2) with scope `pr-status` or `workflow-run`.
- Boundary rule: `quick-commit` remains a local-Git-only skill — it must never invoke `gh`
  commands. When a caller needs both a commit and a subsequent GitHub action, it sequences
  `quick-commit` (or E1) first, then E2.
- Delegation decision table:

  | User intent | Delegate to | Scope |
  |---|---|---|
  | Stage + commit + push on a feature branch | `quick-commit` skill or E1 | `pre-merge` |
  | Validate commit message only | `git-workflows/scripts/validate_commit.sh` (D2) or `validate_commit.py` | — |
  | Check branch hygiene before committing | E1 | `branch-audit` |
  | Open a PR after push | E2 | `pr-status` |
  | Check CI status after push | E2 | `workflow-run` |

**Acceptance criteria:**
- `quick-commit/references/subagent-guide.md` references `agents/git-workflows-runner.yaml` and `agents/gh-workflows-runner.yaml`
- The boundary rule (no `gh` in `quick-commit`) is stated explicitly
- The delegation decision table is present

---

## Workstream G — SDD Docs & Phase Close

### T13-18 — Update SDD docs (decisions, risks, validation, spec-index)

**Workstream:** G
**Depends on:** T13-01 through T13-17

**Description:**
Update all SDD documentation to reflect Phase 13 work:
- `specs/spec-index.md` — add SPEC-068 through SPEC-074
- `specs/decisions.md` — add DEC-025 (two focused agent personas: `git-workflows-runner` for
  local Git, `gh-workflows-runner` for GitHub remote; rationale for boundary rule) and DEC-026
  (`quick-commit` delegation strategy — which persona(s) and skill assets it delegates to for
  each operation type)
- `specs/risk-register.md` — add R-17 (hook overwrite), R-18 (validator too strict), R-19
  (validator drift)
- `specs/validation.md` — update with Phase 13 validation gates

**Acceptance criteria:**
- `specs/spec-index.md` contains SPEC-068 through SPEC-074
- `specs/decisions.md` contains DEC-025 and DEC-026
- `specs/risk-register.md` contains R-17, R-18, and R-19
- `specs/validation.md` reflects Phase 13 validation gates

---

### T13-19 — Snapshot Phase 12 and rotate root files

**Workstream:** G
**Depends on:** T13-18

**Description:**
Freeze Phase 12 execution artifacts into `specs/phases/phase-12/` and rotate root files for
Phase 13:
- Confirm `specs/phases/phase-12/` contains `plan.md`, `tasks.md`, `validation.md`, and `notes.md`
- Update `specs/phases/README.md` with a Phase 12 row marked frozen
- Rotate root `tasks.md` to a Phase 14 stub (this file will contain the Phase 13 archive notice)
- Rotate root `validation.md` to a fresh Phase 14 stub

**Acceptance criteria:**
- `specs/phases/phase-12/` contains `plan.md`, `tasks.md`, `validation.md`, and `notes.md`
- `specs/phases/README.md` has a row for Phase 12 marked frozen
- Root `tasks.md` is rotated to a Phase 14 stub after snapshot
- Root `validation.md` is rotated to a Phase 14 stub
- Root `plan.md` Phase 13 status updated to 🔒 Frozen / Complete

---

### T13-20 — Cut Release `v1.13.0`

**Workstream:** G
**Depends on:** T13-19

**Description:**
Cut the v1.13.0 release following the standard release workflow:
- Run `scripts/sync-skill-versions.sh` to propagate `"1.13.0"` to all managed skill frontmatter
- Update `VERSION` file to `1.13.0`
- Update `CHANGELOG.md` with Phase 13 entries
- Create and push git tag `v1.13.0`
- Publish GitHub release with release notes

**Acceptance criteria:**
- `git tag --list v1.13.0` returns `v1.13.0`
- GitHub release `v1.13.0` is published with release notes
- `cat VERSION` returns `1.13.0`
- `git-workflows/SKILL.md` frontmatter shows `version: "1.13.0"` after sync
