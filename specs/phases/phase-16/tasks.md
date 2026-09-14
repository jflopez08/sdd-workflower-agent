# Current Tasks — SDD Workflow Skills

**Phase:** 16 — `task-commit` Skill Enhancement

**Version:** v1.15.0 → v1.16.0

**Target Release:** `v1.16.0`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> At Phase 16 close, this file will be snapshotted to
> `specs/phases/phase-16/tasks.md` before root rotation.
>
> **Phase 15 tasks** are archived in [`specs/phases/phase-15/tasks.md`](phases/phase-15/tasks.md).

---

## Phase 16 — `task-commit` Skill Enhancement

### Overview

Phase 16 slims `task-commit/SKILL.md` to ≤ 500 lines by extracting the commit message format guide
and PR body template into companion reference and template files, adds companion skill
cross-references, evaluates existing agent personas for reuse, and adds eval infrastructure so
`task-commit` participates in the CI eval gate.

**Workstreams:**
- **A**: SKILL.md Rewrite — 1 task
- **B**: Reference Files — 4 tasks
- **C**: Templates — 2 tasks
- **D**: Agent Personas — 2 tasks
- **E**: Eval Infrastructure — 5 tasks
- **F**: SDD Docs Phase 16 — 6 tasks

### Task Index

Tasks are ordered by dependency depth: no-dependency tasks first, then tasks grouped by increasing
number of internal dependencies.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T16-01 | Create `task-commit/references/commit-message-guide.md` | B | — | [x] |
| T16-02 | Create `task-commit/references/pr-creation-guide.md` | B | — | [x] |
| T16-03 | Create `task-commit/references/companion-skills.md` | B | — | [x] |
| T16-04 | Create `task-commit/references/troubleshooting.md` | B | — | [x] |
| T16-05 | Create `task-commit/templates/pr-body.md` | C | — | [x] |
| T16-06 | Create `task-commit/evals/train.json` (≥ 20 entries) | E | — | [x] |
| T16-07 | Copy shared `eval-viewer/` pattern into `task-commit/eval-viewer/` | E | — | [x] |
| T16-08 | Create `task-commit/scripts/validate_skill.py` | E | — | [x] |
| T16-09 | Update `specs/tasks.md` (this file) | F | — | [x] |
| T16-10 | Record DEC-030 in `specs/decisions.md` | F | — | [x] |
| T16-11 | Create `task-commit/templates/commit-message.md` | C | T16-01 | [x] |
| T16-12 | Evaluate existing personas for `task-commit` reuse (DEC-030) | D | T16-10 | [x] |
| T16-13 | Update `specs/validation.md` with Phase 16 gates | F | T16-09 | [x] |
| T16-14 | Rewrite `task-commit/SKILL.md` (≤ 500 lines, v1.16.0) | A | T16-01, T16-02, T16-03, T16-04 | [x] |
| T16-15 | Create `task-commit/evals/evals.json` (6 prompts) | E | T16-14 | [x] |
| T16-16 | Author `agents/task-commit-agent.yaml` (if DEC-030 warrants) | D | T16-12 | N/A |
| T16-17 | Update `scripts/ci-validate.sh` to include `task-commit` | E | T16-06, T16-08, T16-15 | [x] |
| T16-18 | Update `specs/spec-index.md` (SPEC-085 – SPEC-089) | F | T16-01 – T16-17 | [x] |
| T16-19 | Snapshot Phase 16 → `specs/phases/phase-16/` and cut v1.16.0 | F | All | [ ] |

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 16**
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
| Phase 17 | `task-implement` Skill Enhancement | v1.17.0 |
| Phase 18 | `task-verify` Skill Enhancement | v1.18.0 |

---

## Workstream B — Reference Files

### T16-01 — Create `task-commit/references/commit-message-guide.md`

**Workstream:** B
**Depends on:** `git-workflows/reference/commits.md` must exist (delivered in Phase 13)

**Description:**
Document the conventional commit format reference used by `task-commit`. Create
`task-commit/references/` directory if it does not exist. Include:

- Type taxonomy: `feat`, `fix`, `chore`, `docs`, `refactor`, `test`, `perf`, `ci`, `build`
- Scope guidelines: when to include a scope, how to format it
- Subject-line rules: 50-character limit, imperative mood, no trailing period
- Body and footer conventions: when to add a body, `BREAKING CHANGE`, issue references
- Cross-reference to `git-workflows/reference/commits.md` as the upstream authoritative source
  (do not duplicate — link instead)

**Acceptance criteria:**
- `task-commit/references/commit-message-guide.md` exists and is non-empty
- Type taxonomy section is present: `grep -i "feat\|fix\|chore" task-commit/references/commit-message-guide.md` matches
- Subject-line rules section present (50-char limit mentioned)
- `grep -i "git-workflows" task-commit/references/commit-message-guide.md` matches (cross-reference present)

---

### T16-02 — Create `task-commit/references/pr-creation-guide.md`

**Workstream:** B
**Depends on:** —

**Description:**
Document the PR creation process used in the `task-commit` pipeline. Include:

- PR body structure: title, task ID, goal, summary of changes, verification status link
- Base branch detection: `git branch -r | grep -E 'origin/main|origin/master'`
- `create_pull_request` tool usage (primary path) vs. `gh pr create` fallback
- Cross-reference to `github-cli` skill for extended PR operations

**Acceptance criteria:**
- `task-commit/references/pr-creation-guide.md` exists and is non-empty
- `grep -i "create_pull_request\|gh pr create" task-commit/references/pr-creation-guide.md` matches
- Base branch detection command is present
- `grep -i "github-cli" task-commit/references/pr-creation-guide.md` matches (cross-reference present)

---

### T16-03 — Create `task-commit/references/companion-skills.md`

**Workstream:** B
**Depends on:** —

**Description:**
Catalogue all companion skills, when to invoke each, which pipeline step they serve, and example
invocation patterns. Write concise entries for all seven companions: `git-workflows`, `github-cli`,
`qa-go`, `qa-rust`, `qa-python`, `release-prepare`, `release-publish`.

**Acceptance criteria:**
- `task-commit/references/companion-skills.md` exists and is non-empty
- All seven companions present: `grep -c "git-workflows\|github-cli\|qa-go\|qa-rust\|qa-python\|release-prepare\|release-publish" task-commit/references/companion-skills.md` → ≥ 7
- Each entry covers: when to invoke, which pipeline step it serves, and an example invocation pattern

---

### T16-04 — Create `task-commit/references/troubleshooting.md`

**Workstream:** B
**Depends on:** —

**Description:**
Document common failure patterns encountered during the `task-commit` pipeline. Write entries for
all four failure patterns, each covering symptom, root cause, and resolution:

1. No upstream set — push rejected (`fatal: The current branch has no upstream branch`)
2. Non-fast-forward push rejection (remote diverged)
3. `create_pull_request` tool unavailable — fall back to `gh pr create`
4. Unexpected files in diff — untracked or unrelated changes staged

**Acceptance criteria:**
- `task-commit/references/troubleshooting.md` exists and is non-empty
- Contains all four failure sections: heading count ≥ 4
- Each entry includes symptom, root cause, and resolution
- `grep -i "upstream\|no upstream" task-commit/references/troubleshooting.md` matches

---

## Workstream C — Templates

### T16-05 — Create `task-commit/templates/pr-body.md`

**Workstream:** C
**Depends on:** —

**Description:**
Provide a template for the pull request body generated during the `task-commit` pipeline. The
template must include all required fields: task ID, goal, summary of changes, and verification
status link.

**Acceptance criteria:**
- `task-commit/templates/pr-body.md` exists and is non-empty
- `grep -i "task.*ID\|goal\|summary" task-commit/templates/pr-body.md` matches
- Verification status field is present
- All four required fields are present

---

### T16-11 — Create `task-commit/templates/commit-message.md`

**Workstream:** C
**Depends on:** T16-01 (commit-message-guide.md for context)

**Description:**
Provide an annotated commit message template aligned with the conventional commits format. Create
`task-commit/templates/` directory if it does not exist. The template must include:

- Type/scope/subject line with inline annotation
- Optional body section with annotation
- Optional footer section with annotation (BREAKING CHANGE, issue references)
- Cross-reference to `git-workflows/templates/commit-message.txt` as upstream source

**Acceptance criteria:**
- `task-commit/templates/commit-message.md` exists and is non-empty
- Annotated type/scope/subject line present
- `grep -i "git-workflows" task-commit/templates/commit-message.md` matches (upstream cross-reference present)
- BREAKING CHANGE footer annotation is included

---

## Workstream E — Eval Infrastructure

### T16-06 — Create `task-commit/evals/train.json` (≥ 20 entries)

**Workstream:** E
**Depends on:** —

**Description:**
Create trigger-training eval set covering `task-commit` vocabulary. Write ≥ 20 entries covering
trigger phrases: "commit the task", "push and open a PR", "create a pull request for T16-xx",
"git commit for this task", "stage and commit", and variants. Include both positive (should trigger)
and negative (should not trigger) examples.

**Acceptance criteria:**
- `task-commit/evals/train.json` exists and is valid JSON
- ≥ 20 entries: `python -c "import json; d=json.load(open('task-commit/evals/train.json')); assert len(d)>=20"`
- Both positive and negative examples are present

---

### T16-07 — Copy shared `eval-viewer/` pattern into `task-commit/eval-viewer/`

**Workstream:** E
**Depends on:** —

**Description:**
Add the shared eval-viewer to `task-commit` for local result inspection. Identify the canonical
eval-viewer source (e.g., `go-qa/eval-viewer/` or `git-workflows/eval-viewer/`) and copy the
directory into `task-commit/eval-viewer/`.

**Acceptance criteria:**
- `task-commit/eval-viewer/` directory exists
- Contains the same files as the source eval-viewer

---

### T16-08 — Create `task-commit/scripts/validate_skill.py`

**Workstream:** E
**Depends on:** —

**Description:**
Add a per-skill validation wrapper for `task-commit`. Create `task-commit/scripts/` directory if it
does not exist. Copy and adapt `validate_skill.py` from another skill (e.g.,
`git-workflows/scripts/validate_skill.py`), updating all skill name references to `task-commit`.
Use stdlib only — no third-party imports, no venv required.

**Acceptance criteria:**
- `task-commit/scripts/validate_skill.py` exists
- `python -m py_compile task-commit/scripts/validate_skill.py` exits 0 (no syntax errors)
- `python3 task-commit/scripts/validate_skill.py` exits 0 without any venv activation

---

### T16-15 — Create `task-commit/evals/evals.json` (6 prompts)

**Workstream:** E
**Depends on:** T16-14 (SKILL.md must be final)

**Description:**
Add 6 execution-quality eval prompts for the `task-commit` pipeline. Create `task-commit/evals/`
directory if it does not exist. Follow the eval schema from `external-references/` /
`scripts/eval-schemas.md`. Cover all six required scenarios:

1. Commit and push on a clean feature branch
2. Flag unexpected files in the diff and wait for user input
3. Create a PR via `create_pull_request` tool
4. Fall back to `gh pr create` when the tool is unavailable
5. Detect that `task-verify` has not been run and stop
6. Handle a push rejection (no upstream set) by retrying with `--set-upstream`

**Acceptance criteria:**
- `task-commit/evals/evals.json` exists and is valid JSON
- Contains exactly 6 prompts: `python -c "import json; d=json.load(open('task-commit/evals/evals.json')); assert len(d)==6"`
- All six required scenarios are covered (one entry per scenario listed above)

---

### T16-17 — Update `scripts/ci-validate.sh` to include `task-commit`

**Workstream:** E
**Depends on:** T16-06, T16-08, T16-15

**Description:**
Ensure `task-commit` participates in the CI eval gate. Add `task-commit` to the skill list iterated
in `scripts/ci-validate.sh`. Run `./scripts/ci-validate.sh` locally to confirm it exits 0 with
`task-commit` included.

**Acceptance criteria:**
- `grep "task-commit" scripts/ci-validate.sh` returns a match
- `./scripts/ci-validate.sh` exits 0

---

## Workstream D — Agent Personas

### T16-10 — Record DEC-030 in `specs/decisions.md`

**Workstream:** F
**Depends on:** — (placeholder must exist before T16-12 executes)

**Description:**
Add the DEC-030 placeholder entry to `specs/decisions.md` (to be finalized during T16-12
execution). The entry must state the go/no-go verdict for T16-16.

**Acceptance criteria:**
- `grep "DEC-030" specs/decisions.md` matches
- Go/no-go verdict for T16-16 is explicitly stated in the entry

---

### T16-12 — Evaluate existing personas for `task-commit` reuse (DEC-030)

**Workstream:** D
**Depends on:** T16-10 (placeholder entry must exist); must precede T16-16

**Description:**
Assess the two candidate personas in `agents/` for potential reuse in the commit or PR creation
steps:

- `agents/quick-commit-agent.yaml` — headless commit + push delegate
- `agents/git-workflows-runner.yaml` — local Git hygiene

Apply the three-criterion framework (isolation benefit, context savings, idempotency) from DEC-017.
Determine whether `task-commit` can delegate its commit + push steps to `quick-commit-agent` or
`git-workflows-runner` without duplication, or whether a new `task-commit`-specific persona is
needed (e.g., one that handles the full nine-step workflow including PR creation). Record the
assessment and a clear go/no-go verdict in `specs/decisions.md` as **DEC-030**. The verdict
determines whether T16-16 is executed or marked N/A.

**Acceptance criteria:**
- `grep "DEC-030" specs/decisions.md` matches
- Both candidate personas (`quick-commit-agent`, `git-workflows-runner`) are assessed in DEC-030
- A clear go/no-go verdict for T16-16 is explicitly stated in DEC-030

---

### T16-16 — Author `agents/task-commit-agent.yaml` (if DEC-030 warrants)

**Workstream:** D
**Depends on:** T16-12 (DEC-030 must confirm go verdict)
**Skill consultation:** Activate `persona-creator` before starting (§7.6)

**Description:**
If DEC-030 concludes that a `task-commit`-specific persona provides meaningful value, create
`agents/task-commit-agent.yaml`. The persona must:

- Accept a task ID and branch name as inputs
- Execute the full nine-step commit workflow including staging, committing, pushing, and PR creation
- Confirm all required steps with the user before any destructive git operation
- Never push without verifying task-verify has been run first

Define canonical output schema covering: task_id, branch, commit_sha, pr_url, pr_number,
verification_status, and next_step.

**Acceptance criteria:**
- `agents/task-commit-agent.yaml` exists (if DEC-030 = go)
- Output schema covers all seven required fields
- System prompt enforces the hard boundary: never push without prior verification confirmation
- `python scripts/validate_agent.py agents/task-commit-agent.yaml` exits 0

---

## Workstream A — SKILL.md Rewrite

### T16-14 — Rewrite `task-commit/SKILL.md` (≤ 500 lines, v1.16.0)

**Workstream:** A
**Depends on:** T16-01, T16-02, T16-03, T16-04 (reference files must exist first)
**Skill consultation:** Activate `skill-creator` before starting (§7.5)

**Description:**
Rewrite `task-commit/SKILL.md` to ≤ 500 lines by extracting the commit message format guide and PR
body template into `task-commit/references/` and `task-commit/templates/` files. Keep the nine
workflow steps lean and cross-reference companion files for additional detail.

Add a **Companion Skills** section listing:

- `git-workflows` — commit message conventions, branch strategy, push troubleshooting
- `github-cli` — PR creation, base branch detection, PR body construction
- `qa-go` / `qa-rust` / `qa-python` — re-confirming verification passed before commit
- `release-prepare` / `release-publish` — when the commit feeds a release

Bump frontmatter `metadata.version` to `"1.16.0"`.

**Acceptance criteria:**
- `wc -l task-commit/SKILL.md` → ≤ 500
- `grep 'version:.*1.16.0' task-commit/SKILL.md` matches
- `grep -i "Companion Skills" task-commit/SKILL.md` matches
- All seven companion skills (`git-workflows`, `github-cli`, `qa-go`, `qa-rust`, `qa-python`, `release-prepare`, `release-publish`) present in the Companion Skills section
- `./scripts/ci-validate.sh` exits 0

---

## Workstream F — SDD Docs Phase 16

### T16-09 — Update `specs/tasks.md` (this file)

**Workstream:** F
**Depends on:** —

**Description:**
Populate Phase 16 tasks (this file is the deliverable). Ensure all T16-01 through T16-19 tasks are
present with correct workstream assignments, dependencies, and acceptance criteria.

**Acceptance criteria:**
- `specs/tasks.md` contains T16-01 through T16-19
- All task IDs present with workstream, dependencies, and acceptance criteria

---

### T16-13 — Update `specs/validation.md` with Phase 16 gates

**Workstream:** F
**Depends on:** T16-09

**Description:**
Replace the placeholder validation gates with concrete Phase 16 acceptance criteria. Ensure all
Phase 16 exit criteria from `plan.md §Phase 16` have a corresponding validation gate row.

**Acceptance criteria:**
- All Phase 16 exit criteria from `plan.md §Phase 16` have a corresponding gate row
- Every required gate has a machine-checkable evidence command

---

### T16-18 — Update `specs/spec-index.md` (SPEC-085 – SPEC-089)

**Workstream:** F
**Depends on:** T16-01 through T16-17

**Description:**
Confirm SPEC-085 through SPEC-089 entries are accurate and reflect the delivered state. Verify each
row matches the actual deliverable and update status from `Planned` to `Implemented` for each
delivered spec.

**Acceptance criteria:**
- `grep "SPEC-08[5-9]" specs/spec-index.md` returns 5 rows
- All five rows show `Implemented`

---

### T16-19 — Snapshot Phase 16 → `specs/phases/phase-16/` and cut v1.16.0

**Workstream:** F
**Depends on:** All other T16-xx tasks complete and passing

**Description:**
Freeze Phase 16 execution artifacts and tag the v1.16.0 release:

0. **Preflight:** Verify `specs/phases/phase-15/` exists and contains `plan.md`, `tasks.md`,
   `validation.md`, and `notes.md`. If any file is missing, complete the Phase 15 snapshot
   before proceeding.
1. Create `specs/phases/phase-16/` containing `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.
2. Update `specs/phases/README.md` with a Phase 16 row marked frozen.
3. Rotate root `tasks.md` to a Phase 17 stub.
4. Rotate root `validation.md` to a fresh Phase 17 stub.
5. Update root `plan.md` Phase 16 status to 🔒 Frozen / Complete.
6. Run `./scripts/ci-validate.sh` — must exit 0.
7. Activate `release-run` to version, changelog, tag, and publish `v1.16.0`.

**Acceptance criteria:**
- `test -d specs/phases/phase-15` passes and the directory contains `plan.md`, `tasks.md`, `validation.md`, and `notes.md`
- `test -d specs/phases/phase-16` passes
- `specs/phases/phase-16/` contains `plan.md`, `tasks.md`, `validation.md`, and `notes.md`
- Root `tasks.md` rotated to Phase 17 stub
- Root `validation.md` rotated to Phase 17 stub
- `git tag | grep v1.16.0` returns the tag
- GitHub release visible for `v1.16.0`
