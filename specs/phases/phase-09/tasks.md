# Current Tasks — SDD Workflow Skills

**Phase:** 9 — `quick-commit` Skill Enhancement

**Version:** v1.8.0 → v1.9.0

**Target Release:** `v1.9.0`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> **At Phase 9 close:** This file will be snapshotted verbatim to `specs/phases/phase-09/tasks.md`
> before any changes are made to the root file.
>
> **Phase 8 tasks** are archived in [`specs/phases/phase-08/tasks.md`](phases/phase-08/tasks.md).

---

## Phase 9 — `quick-commit` Skill Enhancement

### Overview

Phase 9 elevates `quick-commit` from a single-branch (main-only) utility to a general-purpose
commit-and-push skill that works on any branch. Workstream A rewrites `SKILL.md` with
branch auto-detection and an advisory main-branch guard (DEC-021). Workstream B adds
reference files (`branch-strategy.md`, `conventional-commits.md`). Workstream C adds the
fill-in-the-blank commit message template. Workstream D creates `validate_commit.py`, a
stdlib-only commit message validator. Workstream E creates the `quick-commit-agent.yaml`
headless persona (DEC-022). Workstream F adds full eval infrastructure. Workstream G
closes the phase with SDD docs updates and the v1.9.0 release.

**Workstreams:**
- **A**: SKILL.md Rewrite — 1 task
- **B**: Reference Files — 2 tasks
- **C**: Templates — 1 task
- **D**: Scripts — 1 task
- **E**: Agent Persona — 1 task
- **F**: Eval Infrastructure — 5 tasks
- **G**: SDD Docs & Phase Close — 2 tasks

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|------------|--------|
| T9-01 | Rewrite `quick-commit/SKILL.md` (any-branch, advisory guard) | A | [x] |
| T9-02 | Create `quick-commit/references/branch-strategy.md` | B | [x] |
| T9-03 | Create `quick-commit/references/conventional-commits.md` | B | [x] |
| T9-04 | Create `quick-commit/templates/commit-message.md` | C | [x] |
| T9-05 | Create `quick-commit/scripts/validate_commit.py` | D | [x] |
| T9-06 | Create `agents/quick-commit-agent.yaml` | E | [x] |
| T9-07 | Create `quick-commit/evals/evals.json` | F | [x] |
| T9-08 | Create `quick-commit/evals/train.json` | F | [x] |
| T9-09 | Copy eval-viewer into `quick-commit/eval-viewer/` | F | [x] |
| T9-10 | Create `quick-commit/scripts/validate_skill.py` | F | [x] |
| T9-11 | Update `scripts/ci-validate.sh` to include `quick-commit` | F | [x] |
| T9-12 | Update SDD docs and spec-index | G | [x] |
| T9-13 | Cut Release `v1.9.0` | G | [x] |

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 9**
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
| Phase 10 | `go-qa` Skill Enhancement | **v1.10.0** |

> Phase 10 scope is defined in [`plan.md §Phase 10`](plan.md).

---

## Workstream A — SKILL.md Rewrite

### T9-01 — Rewrite `quick-commit/SKILL.md` (any-branch, advisory guard)

**Objective:** Replace the current main-only, hard-stop implementation with a general-purpose
commit-and-push skill that detects the current branch dynamically and applies an advisory
warning when pushing to a protected branch pattern.

**Phase:** 9 | **Workstream:** A | **SPEC:** SPEC-048 | **DEC:** DEC-021

**Expected changes:**
- `quick-commit/SKILL.md` — full rewrite

**Prerequisites:**
- Activate `skill-creator` before modifying `quick-commit/SKILL.md`.

**Steps:**
1. Activate `skill-creator` skill.
2. Read the current `quick-commit/SKILL.md` to understand existing logic.
3. Rewrite to:
   - Use `git branch --show-current` for branch auto-detection.
   - Treat detached HEAD (empty output) as a hard stop requiring explicit branch name.
   - Add advisory confirmation step when detected branch matches `main`, `master`, or
     `develop`.
   - Tighten conventional commit message rules; add `feat!` (breaking change) and `feat`
     examples.
   - Add `references/`, `templates/`, `scripts/` cross-references in the relevant steps.
4. Verify file is ≤ 500 lines: `wc -l quick-commit/SKILL.md`.
5. Run `./scripts/ci-validate.sh` and confirm `quick-commit/SKILL.md` passes.
6. Update frontmatter `version` to `"1.9.0"`.

**Verification:**
```bash
wc -l quick-commit/SKILL.md            # must be ≤ 500
./scripts/ci-validate.sh               # must pass for quick-commit/SKILL.md
grep 'version:' quick-commit/SKILL.md  # must show "1.9.0"
grep 'git branch --show-current' quick-commit/SKILL.md  # must be present
```

**Dependencies:** None (first task in workstream).

---

## Workstream B — Reference Files

### T9-02 — Create `quick-commit/references/branch-strategy.md`

**Objective:** Document safe-to-push-direct vs. PR-required branch patterns; explain the
advisory warning design from DEC-021; clarify that remote branch protection is the
authoritative gate.

**Phase:** 9 | **Workstream:** B | **SPEC:** SPEC-049 | **DEC:** DEC-021 | **Risk:** R-09

**Expected changes:**
- `quick-commit/references/branch-strategy.md` — new file

**Steps:**
1. Create `quick-commit/references/` directory if it does not exist.
2. Write `branch-strategy.md` including:
   - Section 1: Remote branch protection is the authoritative gate (first paragraph must
     contain this disclaimer to satisfy V-R09).
   - Section 2: Patterns treated as advisory-warning branches (`main`, `master`, `develop`).
   - Section 3: Patterns safe for direct push (feature branches, fix branches, release
     branches).
   - Section 4: Bypass guidance — how to override the advisory warning.
   - Section 5: Team convention notes — recommended policy for small vs. large teams.

**Verification:**
```bash
test -f quick-commit/references/branch-strategy.md && echo EXISTS
head -5 quick-commit/references/branch-strategy.md  # first paragraph must mention remote protection
```

**Dependencies:** T9-01 (to understand the advisory warning context).

---

### T9-03 — Create `quick-commit/references/conventional-commits.md`

**Objective:** Provide a complete conventional commit type/scope reference, breaking-change
syntax, multi-line body rules, and 10 annotated examples.

**Phase:** 9 | **Workstream:** B | **SPEC:** SPEC-049

**Expected changes:**
- `quick-commit/references/conventional-commits.md` — new file

**Steps:**
1. Write `conventional-commits.md` including:
   - Complete type list: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`,
     `ci`, `chore`, `revert`.
   - Scope syntax: optional `(<scope>)` after type; advisory-only validation rationale.
   - Breaking change syntax: `!` suffix and `BREAKING CHANGE:` footer.
   - Subject line rules: ≤ 72 chars, imperative mood, no trailing period.
   - Body rules: optional, blank line after subject, any length, wraps at 72.
   - Footer rules: `BREAKING CHANGE:`, `Fixes #<issue>`, `Co-authored-by:`.
   - 10 annotated examples covering: plain fix, feat with scope, breaking change, multi-line
     body, revert, docs update, ci change, chore release bump, perf fix, style cleanup.

**Verification:**
```bash
test -f quick-commit/references/conventional-commits.md && echo EXISTS
grep -c '### ' quick-commit/references/conventional-commits.md  # should be ≥ 5 sections
```

**Dependencies:** None (can be written in parallel with T9-02).

---

## Workstream C — Templates

### T9-04 — Create `quick-commit/templates/commit-message.md`

**Objective:** Provide a fill-in-the-blank template for the conventional commit format with
inline rules for quick reference.

**Phase:** 9 | **Workstream:** C | **SPEC:** SPEC-049

**Expected changes:**
- `quick-commit/templates/commit-message.md` — new file

**Steps:**
1. Create `quick-commit/templates/` directory if it does not exist.
2. Write `commit-message.md` with:
   - Template block showing `<type>(<scope>): <subject>` format.
   - Inline annotation for each field (type choices, scope optional, subject rules).
   - Optional body section placeholder with blank-line reminder.
   - Optional footer section placeholder with `BREAKING CHANGE:` and `Fixes #` examples.
   - Reference pointer to `references/conventional-commits.md` for the full guide.

**Verification:**
```bash
test -f quick-commit/templates/commit-message.md && echo EXISTS
grep 'conventional-commits.md' quick-commit/templates/commit-message.md
```

**Dependencies:** T9-03 (template references the conventional-commits reference file).

---

## Workstream D — Scripts

### T9-05 — Create `quick-commit/scripts/validate_commit.py`

**Objective:** Implement a cross-platform (macOS + Linux) conventional commit message
validator with no external dependencies; exits non-zero on violations; advisory-only for
unknown scopes.

**Phase:** 9 | **Workstream:** D | **SPEC:** SPEC-050 | **Risk:** R-08

**Expected changes:**
- `quick-commit/scripts/validate_commit.py` — new file
- `quick-commit/scripts/` directory created

**Steps:**
1. Create `quick-commit/scripts/` directory if it does not exist.
2. Implement `validate_commit.py` using only Python stdlib:
   - Accept positional `<subject>` argument OR `--file <path>` flag.
   - Parse the subject line against the conventional commit pattern:
     `^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([\w\-./]+\))?(!)?: .{1,72}$`
   - Exit 0 if valid.
   - Exit 1 with `ERROR:` message to stderr if invalid type or subject > 72 chars.
   - Exit 2 if `--file` path is not found or unreadable.
   - For unknown scope: write `WARNING:` to stderr but exit 0 (advisory only — satisfies R-08).
3. Add `#!/usr/bin/env python3` shebang and make executable.
4. Test locally against the cases in the interface spec.

**Verification:**
```bash
# Valid message — exit 0
python3 quick-commit/scripts/validate_commit.py "feat(api): add endpoint"
echo "Exit: $?"  # must be 0

# Invalid type — exit 1
python3 quick-commit/scripts/validate_commit.py "hotfix: something" 2>&1
echo "Exit: $?"  # must be 1

# File not found — exit 2
python3 quick-commit/scripts/validate_commit.py --file /nonexistent
echo "Exit: $?"  # must be 2

# Non-standard scope — exit 0 with warning
python3 quick-commit/scripts/validate_commit.py "feat(emoji🚀): add feature" 2>&1
echo "Exit: $?"  # must be 0 (advisory only)
```

**Dependencies:** T9-03 (commit rules must be finalized before implementing the validator).

---

## Workstream E — Agent Persona

### T9-06 — Create `agents/quick-commit-agent.yaml`

**Objective:** Author the `quick-commit-agent` headless persona that accepts branch, staged
file list, and change summary; generates a conventional commit message; runs `git commit` and
`git push`; returns a structured result.

**Phase:** 9 | **Workstream:** E | **SPEC:** SPEC-051 | **DEC:** DEC-022

**Expected changes:**
- `agents/quick-commit-agent.yaml` — new file

**Prerequisites:**
- Activate `persona-creator` skill before authoring the YAML (DEC-008, `constitution.md §7.6`).

**Steps:**
1. Activate `persona-creator` skill.
2. Author `agents/quick-commit-agent.yaml` with:
   - **Identity:** `quick-commit-agent` — headless commit-and-push delegate.
   - **Inputs:** `branch` (string), `staged_files` (list of strings), `change_summary`
     (string describing the change in plain language).
   - **Output schema:**
     ```json
     {
       "commit_sha": "<sha or null>",
       "pushed_branch": "<branch name>",
       "push_outcome": "success | failed",
       "error": "<error message or null>"
     }
     ```
   - **Behaviour:** If `branch` matches `main` or `master`, require an explicit
     `confirmed_main_push: true` flag in the input; otherwise refuse and return
     `push_outcome: failed` with a descriptive error.
   - **Tools:** Minimal — only tools needed for git operations.
   - **Constraints:** Never force-push; never amend a commit already pushed.
3. Run `python3 scripts/validate_agent.py agents/quick-commit-agent.yaml` (if script exists).
4. Create `quick-commit/references/subagent-guide.md` documenting how parent skills invoke
   this agent and handle the structured result.

**Verification:**
```bash
test -f agents/quick-commit-agent.yaml && echo EXISTS
test -f quick-commit/references/subagent-guide.md && echo EXISTS
# If validate_agent.py exists:
python3 scripts/validate_agent.py agents/quick-commit-agent.yaml
```

**Dependencies:** T9-01 (SKILL.md must be final so the persona mirrors its behaviour rules), T9-05 (persona should reference `validate_commit.py`).

---

## Workstream F — Eval Infrastructure

### T9-07 — Create `quick-commit/evals/evals.json`

**Objective:** Create 6 execution-quality eval prompts covering the key scenarios for the
enhanced `quick-commit` skill.

**Phase:** 9 | **Workstream:** F | **SPEC:** SPEC-052

**Expected changes:**
- `quick-commit/evals/evals.json` — new file
- `quick-commit/evals/` directory created

**Steps:**
1. Create `quick-commit/evals/` directory.
2. Write `evals.json` with exactly 6 prompt entries covering:
   1. Commit on a feature branch — happy path, no advisory.
   2. Commit on `main` with advisory prompt accepted — proceeds to commit and push.
   3. Commit on `main` with advisory prompt declined — exits cleanly without committing.
   4. Conventional commit validation failure — user provides an invalid type (`hotfix`);
      skill catches it via `validate_commit.py` and prompts correction.
   5. Non-fast-forward push failure — push rejected; skill prints remediation instructions
      and does not force-push.
   6. Staging specific files only — user specifies a subset of modified files; only those
      are staged.
3. Validate JSON syntax: `python3 -c "import json; json.load(open('quick-commit/evals/evals.json'))"`.

**Verification:**
```bash
python3 -c "import json; d=json.load(open('quick-commit/evals/evals.json')); assert len(d)==6, f'Expected 6, got {len(d)}'"
```

**Dependencies:** T9-01, T9-05 (evals exercise SKILL.md and validate_commit.py behaviour).

---

### T9-08 — Create `quick-commit/evals/train.json`

**Objective:** Create a trigger-training eval set with ≥ 20 entries covering diverse
invocation phrasings that should correctly trigger the `quick-commit` skill.

**Phase:** 9 | **Workstream:** F | **SPEC:** SPEC-052

**Expected changes:**
- `quick-commit/evals/train.json` — new file

**Steps:**
1. Write `train.json` with ≥ 20 entries.
2. Each entry must include a `prompt` and an `expected_skill` field set to `"quick-commit"`.
3. Cover varied phrasings: direct invocations (`/quick-commit`), task-adjacent phrases
   (`commit these unrelated changes`, `push this hotfix directly`, `commit and push to
   main`), and scoped-file phrases (`just commit these two files`).
4. Validate JSON syntax.

**Verification:**
```bash
python3 -c "import json; d=json.load(open('quick-commit/evals/train.json')); assert len(d)>=20, f'Expected ≥20, got {len(d)}'"
```

**Dependencies:** T9-01.

---

### T9-09 — Copy eval-viewer into `quick-commit/eval-viewer/`

**Objective:** Copy the shared eval-viewer pattern from `scripts/eval-viewer/` into
`quick-commit/eval-viewer/` following the DEC-019 decision (per-skill eval-viewer copies).

**Phase:** 9 | **Workstream:** F | **SPEC:** SPEC-052 | **DEC:** DEC-019

**Expected changes:**
- `quick-commit/eval-viewer/` — new directory with copied files

**Steps:**
1. Read `scripts/eval-viewer/` to understand the file list.
2. Copy all files from `scripts/eval-viewer/` to `quick-commit/eval-viewer/`.
3. Update any internal path references in the copied files to point at
   `quick-commit/evals/evals.json` and `quick-commit/evals/train.json`.

**Verification:**
```bash
test -d quick-commit/eval-viewer && echo EXISTS
diff <(ls scripts/eval-viewer/) <(ls quick-commit/eval-viewer/)  # should match (or show only path updates)
```

**Dependencies:** T9-07, T9-08.

---

### T9-10 — Create `quick-commit/scripts/validate_skill.py`

**Objective:** Create a per-skill validation wrapper matching the pattern in
`sdd-docs/scripts/validate_skill.py`.

**Phase:** 9 | **Workstream:** F | **SPEC:** SPEC-052

**Expected changes:**
- `quick-commit/scripts/validate_skill.py` — new file

**Steps:**
1. Read `sdd-docs/scripts/validate_skill.py` to understand the pattern.
2. Create `quick-commit/scripts/validate_skill.py` with the same structure, configured for
   `quick-commit/evals/evals.json` and `quick-commit/evals/train.json`.
3. Verify the script runs without error against the created eval files.

**Verification:**
```bash
python3 quick-commit/scripts/validate_skill.py
echo "Exit: $?"  # must be 0
```

**Dependencies:** T9-07, T9-08.

---

### T9-11 — Update `scripts/ci-validate.sh` to include `quick-commit`

**Objective:** Add `quick-commit` to the eval validation pass in `scripts/ci-validate.sh`
so it participates in the CI eval gate.

**Phase:** 9 | **Workstream:** F | **SPEC:** SPEC-052

**Expected changes:**
- `scripts/ci-validate.sh` — add `quick-commit` to the skill eval loop

**Steps:**
1. Read `scripts/ci-validate.sh` to locate the skill eval loop.
2. Add `quick-commit` to the list of skills included in the eval validation pass.
3. Run `./scripts/ci-validate.sh` locally to confirm the updated script passes.
4. Confirm `quick-commit/SKILL.md` is included in both the structural check and the eval
   validation pass.

**Verification:**
```bash
./scripts/ci-validate.sh
echo "Exit: $?"  # must be 0
grep 'quick-commit' scripts/ci-validate.sh  # must appear in the eval loop
```

**Dependencies:** T9-01, T9-10 (validate_skill.py must exist before wiring into CI).

---

## Workstream G — SDD Docs & Phase Close

### T9-12 — Update SDD docs and spec-index

**Objective:** Finalize all Phase 9 SDD documentation updates and verify cross-reference
completeness before cutting the release.

**Phase:** 9 | **Workstream:** G

**Expected changes:**
- `specs/spec-index.md` — verify SPEC-048–SPEC-052 entries are accurate
- `specs/decisions.md` — verify DEC-021 and DEC-022 are recorded
- `specs/risk-register.md` — verify R-08 and R-09 are recorded

**Steps:**
1. Confirm `specs/spec-index.md` contains SPEC-048 through SPEC-052 with correct primary doc
   links pointing at delivered artifacts.
2. Confirm `specs/decisions.md` contains DEC-021 (advisory warning design) and DEC-022
   (quick-commit-agent disposition).
3. Confirm `specs/risk-register.md` contains R-08 and R-09 with updated Evidence fields
   referencing the delivered artifacts.
4. Update R-08 and R-09 status in the Risk Index table if mitigations are verified.
5. Snapshot Phase 8 → `specs/phases/phase-08/` (if not already done by `rotate-phase-sdd`).
6. Confirm `specs/phases/phase-08/` contains `plan.md`, `tasks.md`, `validation.md`.

**Verification:**
```bash
grep 'SPEC-048' specs/spec-index.md && echo SPEC-048 OK
grep 'SPEC-052' specs/spec-index.md && echo SPEC-052 OK
grep 'DEC-021' specs/decisions.md && echo DEC-021 OK
grep 'DEC-022' specs/decisions.md && echo DEC-022 OK
grep 'R-08' specs/risk-register.md && echo R-08 OK
grep 'R-09' specs/risk-register.md && echo R-09 OK
test -d specs/phases/phase-08 && echo SNAPSHOT OK
```

**Dependencies:** All preceding tasks (T9-01 through T9-11).

---

### T9-13 — Cut Release `v1.9.0`

**Objective:** Bump the VERSION file to `1.9.0`, run the version sync script, commit all
Phase 9 work, tag `v1.9.0`, and publish the GitHub release.

**Phase:** 9 | **Workstream:** G

**Expected changes:**
- `VERSION` — updated to `1.9.0`
- All `SKILL.md` frontmatter versions updated via sync script
- `CHANGELOG.md` — Phase 9 entries added
- `v1.9.0` git tag and GitHub release

**Steps:**
1. Activate `release-publish` skill.
2. Bump `VERSION` to `1.9.0`.
3. Run `./scripts/sync-skill-versions.sh` to propagate version to all managed SKILL.md files.
4. Verify `quick-commit/SKILL.md` frontmatter shows `version: "1.9.0"`.
5. Update `CHANGELOG.md` with Phase 9 entries following Keep a Changelog format.
6. Commit all changes: `git add -A && git commit -m "chore(release): v1.9.0"`.
7. Tag: `git tag v1.9.0`.
8. Push: `git push && git push --tags`.
9. Publish GitHub release with release notes.

**Verification:**
```bash
git tag --list v1.9.0             # must return v1.9.0
cat VERSION                       # must show 1.9.0
grep 'version: "1.9.0"' quick-commit/SKILL.md
```

**Dependencies:** T9-12 (all docs must be finalized before cutting release).
