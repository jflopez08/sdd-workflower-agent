# Current Tasks — SDD Workflow Skills

**Phase:** 15 — `task-merge` Skill Enhancement

**Version:** v1.14.0 → v1.15.0

**Target Release:** `v1.15.0`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> At Phase 15 close, this file will be snapshotted to
> `specs/phases/phase-15/tasks.md` before root rotation.
>
> **Phase 14 tasks** are archived in [`specs/phases/phase-14/tasks.md`](phases/phase-14/tasks.md).

---

## Phase 15 — `task-merge` Skill Enhancement

### Overview

Phase 15 slims `task-merge/SKILL.md` to ≤ 500 lines by extracting heavy procedural content into
companion reference and template files, fixes the post-merge branch cleanup sequence, adds companion
skill cross-references, evaluates existing agent personas for reuse, and adds eval infrastructure so
`task-merge` participates in the CI eval gate.

**Workstreams:**
- **A**: SKILL.md Rewrite — 2 tasks
- **B**: Reference Files — 4 tasks
- **C**: Templates — 2 tasks
- **D**: Agent Personas — 2 tasks
- **E**: Eval Infrastructure — 5 tasks
- **F**: SDD Docs Phase 15 — 6 tasks

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|------------|--------|
| T15-01 | Create `task-merge/references/review-checklist.md` | B | [x] |
| T15-02 | Create `task-merge/references/merge-strategies.md` | B | [x] |
| T15-03 | Create `task-merge/references/companion-skills.md` | B | [x] |
| T15-04 | Create `task-merge/references/troubleshooting.md` | B | [x] |
| T15-05 | Apply post-merge branch cleanup fix (A2) to `task-merge/SKILL.md` | A | [x] |
| T15-06 | Rewrite `task-merge/SKILL.md` (≤ 500 lines, v1.15.0) | A | [x] |
| T15-07 | Create `task-merge/templates/review-report.md` | C | [x] |
| T15-08 | Create `task-merge/templates/final-report.md` | C | [x] |
| T15-09 | Evaluate existing personas for `task-merge` reuse (DEC-029) | D | [x] |
| T15-10 | Author `agents/task-merge-reviewer.yaml` (if DEC-029 warrants) | D | N/A |
| T15-11 | Create `task-merge/evals/evals.json` (6 prompts) | E | [x] |
| T15-12 | Create `task-merge/evals/train.json` (≥ 20 entries) | E | [x] |
| T15-13 | Copy shared `eval-viewer/` pattern into `task-merge/eval-viewer/` | E | [x] |
| T15-14 | Create `task-merge/scripts/validate_skill.py` | E | [x] |
| T15-15 | Update `scripts/ci-validate.sh` to include `task-merge` | E | [x] |
| T15-16 | Update `specs/spec-index.md` (SPEC-080 – SPEC-084) | F | [x] |
| T15-17 | Update `specs/tasks.md` (this file) | F | [x] |
| T15-18 | Update `specs/validation.md` with Phase 15 gates | F | [x] |
| T15-19 | Record DEC-029 in `specs/decisions.md` | F | [x] |
| T15-20 | Snapshot Phase 14 → `specs/phases/phase-14/` and cut v1.15.0 | F | [x] |

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 15**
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
| Phase 16 | `task-commit` Skill Enhancement | v1.16.0 |
| Phase 17 | `task-implement` Skill Enhancement | v1.17.0 |
| Phase 18 | `task-verify` Skill Enhancement | v1.18.0 |

---

## Workstream A — SKILL.md Rewrite

### T15-05 — Apply post-merge branch cleanup fix (A2) to `task-merge/SKILL.md`

**Workstream:** A
**Depends on:** — (can be applied before Workstream B completes)
**Skill consultation:** Activate `skill-creator` before starting (§7.5)

**Description:**
Fix the Phase 4 Step 6 branch cleanup sequence in `task-merge/SKILL.md`. Replace the current
unconditional delete:

```bash
git branch -d <branch>
```

with the safe two-step existence check:

```bash
# Check whether the local branch still exists before attempting deletion
git branch --list <branch>
# Only delete if the branch is present locally (non-empty output from above)
git branch -d <branch>
```

Add the inline comment: "The remote branch was already removed by `--delete-branch`; the local
copy may or may not exist — check first to avoid a fatal error." Remove the old unconditional
`git branch -d` line entirely.

**Acceptance criteria:**
- `grep "branch --list" task-merge/SKILL.md` matches
- `grep "avoid a fatal error" task-merge/SKILL.md` matches (or equivalent inline comment)
- Old unconditional `git branch -d <branch>` is no longer present without a preceding `--list` guard

---

### T15-06 — Rewrite `task-merge/SKILL.md` (≤ 500 lines, v1.15.0)

**Workstream:** A
**Depends on:** T15-01, T15-02, T15-03, T15-04, T15-05 (reference files and the A2 fix must exist first)
**Skill consultation:** Activate `skill-creator` before starting (§7.5)

**Description:**
Rewrite `task-merge/SKILL.md` to ≤ 500 lines by extracting verbose procedural content into
`task-merge/references/` files. Move the full five-dimension code review checklist into
`review-checklist.md` and the manual `gh`-unavailable fallback sequence into `merge-strategies.md`.
Add a **Companion Skills** section listing:

- `git-workflows` — local rebase, branch hygiene, force-with-lease patterns
- `github-cli` — PR status, review operations, merge strategy guidance
- `qa-go` / `qa-rust` / `qa-python` — re-running the test suite during Phase 2 review
- `release-prepare` / `release-publish` — when a merge triggers a release workflow

Ensure the A2 post-merge branch cleanup fix (from T15-05) is incorporated. Bump frontmatter
`metadata.version` to `"1.15.0"`.

**Acceptance criteria:**
- `wc -l task-merge/SKILL.md` → ≤ 500
- `grep 'version:.*1.15.0' task-merge/SKILL.md` matches
- `grep -i "Companion Skills" task-merge/SKILL.md` matches
- All seven companion skills (`git-workflows`, `github-cli`, `qa-go`, `qa-rust`, `qa-python`, `release-prepare`, `release-publish`) present in the Companion Skills section
- `grep "branch --list" task-merge/SKILL.md` matches (A2 fix retained)
- `grep "avoid a fatal error" task-merge/SKILL.md` matches (A2 inline comment retained)
- `./scripts/ci-validate.sh` exits 0

---

## Workstream B — Reference Files

### T15-01 — Create `task-merge/references/review-checklist.md`

**Workstream:** B
**Depends on:** —

**Description:**
Document the complete five-dimension code review checklist with scoring guide and blocking rules.
Create `task-merge/references/` directory if it does not exist. Include:

- All five review dimensions: Correctness, Tests, Naming & Style, Security, Architecture & Alignment
- Scoring guide: ✅ (pass), ⚠️ (warn), ❌ (block) with criteria for each verdict
- Blocking rules: which dimensions and conditions trigger a hard block on merge
- Example findings for each dimension (one concrete example per dimension)

**Acceptance criteria:**
- `task-merge/references/review-checklist.md` exists and is non-empty
- All five dimensions present: `grep -c "Correctness\|Tests\|Naming\|Security\|Architecture" task-merge/references/review-checklist.md` → ≥ 5
- Scoring guide (✅ / ⚠️ / ❌) is present
- Blocking rules section is present

---

### T15-02 — Create `task-merge/references/merge-strategies.md`

**Workstream:** B
**Depends on:** —

**Description:**
Document merge strategy trade-offs, force-with-lease guidance, GitHub Enterprise semantics, and the
manual fallback sequence for when `gh` is unavailable. Include:

- Rebase vs. merge vs. squash trade-offs: when each is appropriate
- When to use `--force-with-lease` vs. `--force` and why
- GitHub Enterprise merge recording semantics (how GHE records a PR as merged vs. closed)
- Manual fallback sequence for when `gh` CLI is unavailable (step-by-step Git commands)

**Acceptance criteria:**
- `task-merge/references/merge-strategies.md` exists and is non-empty
- `grep -i "force-with-lease" task-merge/references/merge-strategies.md` matches
- `grep -i "unavailable\|fallback" task-merge/references/merge-strategies.md` matches
- Manual fallback sequence (step-by-step) is present

---

### T15-03 — Create `task-merge/references/companion-skills.md`

**Workstream:** B
**Depends on:** —

**Description:**
Catalogue all companion skills, when to invoke each, which pipeline phase they serve, and example
invocation patterns. Write concise entries for all seven companions: `git-workflows`, `github-cli`,
`qa-go`, `qa-rust`, `qa-python`, `release-prepare`, `release-publish`.

**Acceptance criteria:**
- `task-merge/references/companion-skills.md` exists and is non-empty
- All seven companions present: `grep -c "git-workflows\|github-cli\|qa-go\|qa-rust\|qa-python\|release-prepare\|release-publish" task-merge/references/companion-skills.md` → ≥ 7
- Each entry covers: when to invoke, which pipeline phase it serves, and an example invocation pattern

---

### T15-04 — Create `task-merge/references/troubleshooting.md`

**Workstream:** B
**Depends on:** —

**Description:**
Document common failure patterns encountered during the `task-merge` pipeline. Write entries for all
six failure patterns, each covering symptom, root cause, and resolution:

1. Rebase conflicts during Phase 3 rebase
2. `--force-with-lease` rejection (remote diverged)
3. `gh` CLI unavailable — PR create/merge blocked
4. Local branch already deleted before Step 6 cleanup
5. PR not found by `gh pr view`
6. GitHub Enterprise records PR as closed vs. merged

**Acceptance criteria:**
- `task-merge/references/troubleshooting.md` exists and is non-empty
- Contains all six failure sections: heading count ≥ 6
- Each entry includes symptom, root cause, and resolution

---

## Workstream C — Templates

### T15-07 — Create `task-merge/templates/review-report.md`

**Workstream:** C
**Depends on:** T15-01 (review-checklist.md for context)

**Description:**
Provide a structured template for the Phase 3 review report output. Create `task-merge/templates/`
directory if it does not exist. Template must include:

- Five-dimension results table (one row per dimension with score and findings)
- Overall verdict field: APPROVED / NEEDS-CHANGES / BLOCKED
- Proceed prompt for user confirmation before advancing to Phase 4 (merge execution)

**Acceptance criteria:**
- `task-merge/templates/review-report.md` exists and is non-empty
- All five dimensions present in the template
- `grep -i "APPROVED\|NEEDS-CHANGES\|BLOCKED" task-merge/templates/review-report.md` matches
- Proceed prompt field is included

---

### T15-08 — Create `task-merge/templates/final-report.md`

**Workstream:** C
**Depends on:** —

**Description:**
Provide a template for the Phase 5 final report output at pipeline completion. Template must include
all required fields: branch merged, merge strategy used, PR status, commits landed, branch cleanup
result, and next step suggestion.

**Acceptance criteria:**
- `task-merge/templates/final-report.md` exists and is non-empty
- `grep -i "branch.*merged\|merge strategy" task-merge/templates/final-report.md` matches
- `grep -i "PR status\|commits landed" task-merge/templates/final-report.md` matches
- All six required fields are present

---

## Workstream D — Agent Personas

### T15-09 — Evaluate existing personas for `task-merge` reuse (DEC-029)

**Workstream:** D
**Depends on:** T15-19 (placeholder entry must exist); must precede T15-10

**Description:**
Assess the two candidate personas in `agents/` for potential reuse in the merge review or merge
execution phases:

- `agents/git-workflows-runner.yaml` — local Git operations, pre-merge checks
- `agents/gh-workflows-runner.yaml` — GitHub remote ops, PR status

Apply the three-criterion framework (isolation benefit, context savings, idempotency) from DEC-017.
Record the assessment and a clear go/no-go verdict in `specs/decisions.md` as **DEC-029**. The
verdict determines whether T15-10 is executed or marked N/A.

**Acceptance criteria:**
- `grep "DEC-029" specs/decisions.md` matches
- Both candidate personas (`git-workflows-runner`, `gh-workflows-runner`) are assessed in DEC-029
- A clear go/no-go verdict for T15-10 is explicitly stated in DEC-029

---

### T15-10 — Author `agents/task-merge-reviewer.yaml` (if DEC-029 warrants)

**Workstream:** D
**Depends on:** T15-09 (DEC-029 must confirm go verdict)
**Skill consultation:** Activate `persona-creator` before starting (§7.6)

**Description:**
If DEC-029 concludes a `task-merge` reviewer persona provides meaningful value, create
`agents/task-merge-reviewer.yaml`. The persona must:

- Accept a branch name and PR number as inputs
- Run the five-dimension review (Correctness, Tests, Naming & Style, Security, Architecture & Alignment)
- Return a structured verdict: approved / needs-changes / blocked
- Never auto-merge — user confirmation is required before any merge step

Define canonical output schema covering: pr_number, branch, review_dimensions (array), verdict,
blocking_issues, and next_step.

**Acceptance criteria:**
- `agents/task-merge-reviewer.yaml` exists (if DEC-029 = go)
- Output schema covers all six required fields
- System prompt enforces the hard boundary: never auto-merge
- `python scripts/validate_agent.py agents/task-merge-reviewer.yaml` exits 0

---

## Workstream E — Eval Infrastructure

### T15-11 — Create `task-merge/evals/evals.json` (6 prompts)

**Workstream:** E
**Depends on:** T15-06 (SKILL.md must be final)

**Description:**
Add 6 execution-quality eval prompts for the `task-merge` pipeline. Create `task-merge/evals/`
directory if it does not exist. Follow the eval schema from `external-references/` /
`scripts/eval-schemas.md`. Cover all six required scenarios:

1. Review a clean diff and return APPROVED
2. Block merge due to a hardcoded secret found in Phase 2d (Security dimension)
3. Handle a rebase conflict correctly — stop, display conflicting files, wait for user
4. Succeed when the local branch was already deleted before Step 6 cleanup
5. Fall back to the manual sequence when `gh` is unavailable
6. Confirm PR state as Merged via `gh pr view` in Phase 5

**Acceptance criteria:**
- `task-merge/evals/evals.json` exists and is valid JSON
- Contains exactly 6 prompts: `python -c "import json; d=json.load(open('task-merge/evals/evals.json')); assert len(d)==6"`
- All six required scenarios are covered (one entry per scenario listed above)

---

### T15-12 — Create `task-merge/evals/train.json` (≥ 20 entries)

**Workstream:** E
**Depends on:** —

**Description:**
Create trigger-training eval set covering `task-merge` vocabulary. Write ≥ 20 entries covering
trigger phrases: "merge the PR", "review and merge", "task-merge", "merge the feature branch into
main", "approve and merge T15-xx", and variants. Include both positive (should trigger) and
negative (should not trigger) examples.

**Acceptance criteria:**
- `task-merge/evals/train.json` exists and is valid JSON
- ≥ 20 entries: `python -c "import json; d=json.load(open('task-merge/evals/train.json')); assert len(d)>=20"`
- Both positive and negative examples are present

---

### T15-13 — Copy shared `eval-viewer/` pattern into `task-merge/eval-viewer/`

**Workstream:** E
**Depends on:** —

**Description:**
Add the shared eval-viewer to `task-merge` for local result inspection. Identify the canonical
eval-viewer source (e.g., `go-qa/eval-viewer/` or `git-workflows/eval-viewer/`) and copy the
directory into `task-merge/eval-viewer/`.

**Acceptance criteria:**
- `task-merge/eval-viewer/` directory exists
- Contains the same files as the source eval-viewer

---

### T15-14 — Create `task-merge/scripts/validate_skill.py`

**Workstream:** E
**Depends on:** —

**Description:**
Add a per-skill validation wrapper for `task-merge`. Create `task-merge/scripts/` directory if it
does not exist. Copy and adapt `validate_skill.py` from another skill (e.g.,
`git-workflows/scripts/validate_skill.py`), updating all skill name references to `task-merge`.
Use stdlib only — no third-party imports, no venv required.

**Acceptance criteria:**
- `task-merge/scripts/validate_skill.py` exists
- `python -m py_compile task-merge/scripts/validate_skill.py` exits 0 (no syntax errors)
- `python3 task-merge/scripts/validate_skill.py` exits 0 without any venv activation

---

### T15-15 — Update `scripts/ci-validate.sh` to include `task-merge`

**Workstream:** E
**Depends on:** T15-11, T15-12, T15-14

**Description:**
Ensure `task-merge` participates in the CI eval gate. Add `task-merge` to the skill list iterated
in `scripts/ci-validate.sh`. Run `./scripts/ci-validate.sh` locally to confirm it exits 0 with
`task-merge` included.

**Acceptance criteria:**
- `grep "task-merge" scripts/ci-validate.sh` returns a match
- `./scripts/ci-validate.sh` exits 0

---

## Workstream F — SDD Docs Phase 15

### T15-16 — Update `specs/spec-index.md` (SPEC-080 – SPEC-084)

**Workstream:** F
**Depends on:** T15-01 through T15-15

**Description:**
Confirm SPEC-080 through SPEC-084 entries are accurate and reflect the delivered state. Verify each
row matches the actual deliverable and update status from `Planned` to `Implemented` for each
delivered spec.

**Acceptance criteria:**
- `grep "SPEC-08[0-4]" specs/spec-index.md` returns 5 rows
- All five rows show `Implemented`

---

### T15-17 — Update `specs/tasks.md` (this file)

**Workstream:** F
**Depends on:** —

**Description:**
Populate Phase 15 tasks (this file is the deliverable). Ensure all T15-01 through T15-20 tasks are
present with correct workstream assignments, dependencies, and acceptance criteria.

**Acceptance criteria:**
- `specs/tasks.md` contains T15-01 through T15-20
- All task IDs present with workstream, dependencies, and acceptance criteria

---

### T15-18 — Update `specs/validation.md` with Phase 15 gates

**Workstream:** F
**Depends on:** T15-17

**Description:**
Replace the placeholder validation gates with concrete Phase 15 acceptance criteria. Ensure all
Phase 15 exit criteria from `plan.md §Phase 15` have a corresponding validation gate row.

**Acceptance criteria:**
- All Phase 15 exit criteria from `plan.md §Phase 15` have a corresponding gate row
- Every required gate has a machine-checkable evidence command

---

### T15-19 — Record DEC-029 in `specs/decisions.md`

**Workstream:** F
**Depends on:** — (placeholder must exist before T15-09 executes)

**Description:**
Add the DEC-029 placeholder entry to `specs/decisions.md` (to be finalized during T15-09
execution). The entry must state the go/no-go verdict for T15-10.

**Acceptance criteria:**
- `grep "DEC-029" specs/decisions.md` matches
- Go/no-go verdict for T15-10 is explicitly stated in the entry

---

### T15-20 — Snapshot Phase 14 → `specs/phases/phase-14/` and cut v1.15.0

**Workstream:** F
**Depends on:** All other T15-xx tasks complete and passing

**Description:**
Freeze Phase 14 execution artifacts and tag the v1.15.0 release:

1. Verify `specs/phases/phase-14/` snapshot already exists (done at Phase 14 close); create it now
   if missing, containing `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.
2. Update `specs/phases/README.md` with a Phase 14 row marked frozen.
3. Rotate root `tasks.md` to a Phase 16 stub (after snapshot).
4. Rotate root `validation.md` to a fresh Phase 16 stub.
5. Update root `plan.md` Phase 14 status to 🔒 Frozen / Complete.
6. Run `./scripts/ci-validate.sh` — must exit 0.
7. Activate `release-run` to version, changelog, tag, and publish `v1.15.0`.

**Acceptance criteria:**
- `test -d specs/phases/phase-14` passes
- `specs/phases/phase-14/` contains `plan.md`, `tasks.md`, `validation.md`, and `notes.md`
- Root `tasks.md` rotated to Phase 16 stub
- Root `validation.md` rotated to Phase 16 stub
- `git tag | grep v1.15.0` returns the tag
- GitHub release visible for `v1.15.0`
