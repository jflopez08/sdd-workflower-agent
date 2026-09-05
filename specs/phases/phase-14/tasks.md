# Current Tasks — SDD Workflow Skills

**Phase:** 14 — `task-run` Skill Enhancement

**Version:** v1.13.0 → v1.14.0

**Target Release:** `v1.14.0`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> **At Phase 14 close:** This file will be snapshotted verbatim to `specs/phases/phase-14/tasks.md`
> before any changes are made to the root file.
>
> **Phase 13 tasks** are archived in [`specs/phases/phase-13/tasks.md`](phases/phase-13/tasks.md).

---

## Phase 14 — `task-run` Skill Enhancement

### Overview

Phase 14 slims `task-run/SKILL.md` to ≤ 500 lines by extracting heavy procedural content into
companion reference and template files, adds companion skill cross-references, evaluates existing
agent personas for reuse, and adds eval infrastructure so `task-run` participates in the CI eval
gate.

**Workstreams:**
- **A**: SKILL.md Rewrite — 1 task
- **B**: Reference Files — 4 tasks
- **C**: Templates — 2 tasks
- **D**: Agent Personas — 2 tasks
- **E**: Eval Infrastructure — 5 tasks
- **F**: SDD Docs Phase 14 — 5 tasks

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|------------|--------|
| T14-01 | Rewrite `task-run/SKILL.md` (≤ 500 lines, v1.14.0) | A | [x] |
| T14-02 | Create `task-run/references/pipeline-overview.md` | B | [x] |
| T14-03 | Create `task-run/references/companion-skills.md` | B | [x] |
| T14-04 | Create `task-run/references/verify-phase-guide.md` | B | [x] |
| T14-05 | Create `task-run/references/troubleshooting.md` | B | [x] |
| T14-06 | Create `task-run/templates/confirmation-pause.md` | C | [x] |
| T14-07 | Create `task-run/templates/final-report.md` | C | [x] |
| T14-08 | Evaluate existing personas for `task-run` reuse (DEC-028) | D | [x] |
| T14-09 | Author `agents/task-run-orchestrator.yaml` (if DEC-028 warrants) | D | N/A |
| T14-10 | Create `task-run/evals/evals.json` (6 prompts) | E | [x] |
| T14-11 | Create `task-run/evals/train.json` (≥ 20 entries) | E | [x] |
| T14-12 | Copy shared `eval-viewer/` pattern into `task-run/eval-viewer/` | E | [x] |
| T14-13 | Create `task-run/scripts/validate_skill.py` | E | [x] |
| T14-14 | Update `scripts/ci-validate.sh` to include `task-run` | E | [x] |
| T14-15 | Update `specs/spec-index.md` (SPEC-075 – SPEC-079) | F | [x] |
| T14-16 | Update `specs/tasks.md` (this file) | F | [x] |
| T14-17 | Update `specs/validation.md` with Phase 14 gates | F | [x] |
| T14-18 | Record DEC-028 in `specs/decisions.md` | F | [x] |
| T14-19 | Snapshot Phase 13 → `specs/phases/phase-13/` and cut v1.14.0 | F | [x] |

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 14**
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
| Phase 15 | `task-merge` Skill Enhancement | v1.15.0 |
| Phase 16 | `task-commit` Skill Enhancement | v1.16.0 |
| Phase 17 | `task-implement` Skill Enhancement | v1.17.0 |
| Phase 18 | `task-verify` Skill Enhancement | v1.18.0 |

---

## Workstream A — SKILL.md Rewrite

### T14-01 — Rewrite `task-run/SKILL.md` (≤ 500 lines, v1.14.0)

**Workstream:** A
**Depends on:** T14-02, T14-03, T14-04, T14-05 (reference files must exist first)
**Skill consultation:** Activate `skill-creator` before starting (§7.5)

**Description:**
Rewrite `task-run/SKILL.md` to ≤ 500 lines by extracting verbose procedural content into
`task-run/references/` files. Move verbose pipeline command examples into `pipeline-overview.md`.
Add a **Companion Skills** section near the top listing:

- `git-workflows` — branching, commit conventions, pre-merge hygiene
- `github-cli` — PR creation, CI status, review operations
- `qa-go` / `qa-rust` / `qa-python` — language-specific verify-phase test runners
- `release-prepare` / `release-publish` — when the completed task triggers a release

Bump frontmatter `metadata.version` to `"1.14.0"`.

**Acceptance criteria:**
- `wc -l task-run/SKILL.md` → ≤ 500
- `grep 'version:.*1.14.0' task-run/SKILL.md` matches
- `grep -i "Companion Skills" task-run/SKILL.md` matches
- All seven companion skills (`git-workflows`, `github-cli`, `qa-go`, `qa-rust`, `qa-python`, `release-prepare`, `release-publish`) present in the Companion Skills section
- `./scripts/ci-validate.sh` exits 0

---

## Workstream B — Reference Files

### T14-02 — Create `task-run/references/pipeline-overview.md`

**Workstream:** B
**Depends on:** —

**Description:**
Document the four pipeline phases (branch, implement, verify, commit), data flow between phases,
the Confirmation Pause contract, and stop/restart semantics. Create `task-run/references/` directory
if it does not exist. Include:

- Narrative for each phase: Phase 1 (Branch), Phase 2 (Implement), Phase 3 (Verify), Phase 4 (Commit)
- Data flow diagram (text/ASCII) showing inputs and outputs between phases
- Confirmation Pause contract: what triggers it, valid responses (yes / no / edit message), and the abort path
- Stop/restart semantics: how to resume after an abort
- Decision table for standalone vs. orchestrated invocation of `task-implement`, `task-verify`, `task-commit`

**Acceptance criteria:**
- `task-run/references/pipeline-overview.md` exists and is non-empty
- `grep -i "Confirmation Pause" task-run/references/pipeline-overview.md` matches
- Decision table for standalone vs. orchestrated invocation is present

---

### T14-03 — Create `task-run/references/companion-skills.md`

**Workstream:** B
**Depends on:** —

**Description:**
Catalogue all companion skills, when to invoke each, which pipeline phase they serve, and example
invocation patterns. Write concise entries for all seven companions: `git-workflows`, `github-cli`,
`qa-go`, `qa-rust`, `qa-python`, `release-prepare`, `release-publish`.

**Acceptance criteria:**
- `task-run/references/companion-skills.md` exists and is non-empty
- All seven companions present: `grep -c "git-workflows\|github-cli\|qa-go\|qa-rust\|qa-python\|release-prepare\|release-publish" task-run/references/companion-skills.md` → ≥ 7
- Each entry covers: when to invoke, which pipeline phase it serves, and an example invocation pattern

---

### T14-04 — Create `task-run/references/verify-phase-guide.md`

**Workstream:** B
**Depends on:** —

**Description:**
Expand on Phase 2 (Verify) with parallel subagent strategy, toolchain detection heuristics, and
known edge cases. Cover:

- Parallel subagent strategy for multi-suite projects
- Toolchain detection heuristics: `Makefile`, `package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`
- Known edge cases: missing toolchain, flaky tests, partial failure in parallel runs

**Acceptance criteria:**
- `task-run/references/verify-phase-guide.md` exists and is non-empty
- `grep -i "go.mod\|Cargo.toml\|pyproject" task-run/references/verify-phase-guide.md` matches
- All three edge cases (missing toolchain, flaky tests, partial failure) are addressed

---

### T14-05 — Create `task-run/references/troubleshooting.md`

**Workstream:** B
**Depends on:** —

**Description:**
Document common failure patterns encountered during the `task-run` pipeline. Write entries for all
six failure patterns, each covering symptom, root cause, and resolution:

1. Dirty working tree on branch creation
2. Task ID ambiguity
3. Dependency task incomplete
4. Test suite flakiness
5. Push rejection
6. PR creation unavailable

**Acceptance criteria:**
- `task-run/references/troubleshooting.md` exists and is non-empty
- Contains all six failure sections: heading count ≥ 6
- Each entry includes symptom, root cause, and resolution

---

## Workstream C — Templates

### T14-06 — Create `task-run/templates/confirmation-pause.md`

**Workstream:** C
**Depends on:** T14-02 (pipeline-overview.md for context)

**Description:**
Provide a structured template for the Confirmation Pause message with annotated decision rules.
Create `task-run/templates/` directory if it does not exist. Template must include fields for:
files changed, proposed commit message, and proceed prompt. Annotate with decision rules for all
three responses: yes (proceed), no (abort), edit message (revise commit text).

**Acceptance criteria:**
- `task-run/templates/confirmation-pause.md` exists and is non-empty
- All three decision rule markers present (yes / no / edit message or equivalent)
- Fields for files changed, proposed commit message, and proceed prompt are included

---

### T14-07 — Create `task-run/templates/final-report.md`

**Workstream:** C
**Depends on:** —

**Description:**
Provide a template for the Final Report output at pipeline completion. Template must include all
required fields: task ID + goal, files changed, verification results summary, commit SHA, PR URL,
and next task suggestion.

**Acceptance criteria:**
- `task-run/templates/final-report.md` exists and is non-empty
- `grep -i "commit SHA" task-run/templates/final-report.md` matches
- `grep -i "PR URL" task-run/templates/final-report.md` matches
- All six required fields are present

---

## Workstream D — Agent Personas

### T14-08 — Evaluate existing personas for `task-run` reuse (DEC-028)

**Workstream:** D
**Depends on:** — (must precede T14-09)

**Description:**
Assess all six candidate personas in `agents/` for potential reuse in Phase 2 (Verify) or Phase 3
(Commit) of the pipeline:

- `agents/git-workflows-runner.yaml`
- `agents/gh-workflows-runner.yaml`
- `agents/quick-commit-agent.yaml`
- `agents/go-qa-runner.yaml`
- `agents/rust-qa-runner.yaml`
- `agents/python-qa-runner.yaml`

Apply the three-criterion framework (isolation benefit, context savings, idempotency) from DEC-017.
Record the assessment and a clear go/no-go verdict in `specs/decisions.md` as **DEC-028**. The
verdict determines whether T14-09 is executed or marked N/A.

**Acceptance criteria:**
- `grep "DEC-028" specs/decisions.md` matches
- All six candidate personas are assessed in DEC-028
- A clear go/no-go verdict for T14-09 is explicitly stated in DEC-028

---

### T14-09 — Author `agents/task-run-orchestrator.yaml` (if DEC-028 warrants)

**Workstream:** D
**Depends on:** T14-08 (DEC-028 must confirm go verdict)
**Skill consultation:** Activate `persona-creator` before starting (§7.6)

**Description:**
If DEC-028 concludes a `task-run` orchestrator persona provides meaningful value, create
`agents/task-run-orchestrator.yaml`. Define canonical output schema covering: task result,
files changed, verification status, commit SHA, PR URL, blocking issues. Enforce hard boundaries:
no force-push, no direct push to `main`, no auto-merge without explicit user confirmation.

**Acceptance criteria:**
- `agents/task-run-orchestrator.yaml` exists (if DEC-028 = go)
- Output schema covers all six required fields
- System prompt enforces all three hard boundary rules
- `python scripts/validate_agent.py agents/task-run-orchestrator.yaml` exits 0

---

## Workstream E — Eval Infrastructure

### T14-10 — Create `task-run/evals/evals.json` (6 prompts)

**Workstream:** E
**Depends on:** T14-01 (SKILL.md must be final)

**Description:**
Add 6 execution-quality eval prompts for the `task-run` pipeline. Create `task-run/evals/`
directory if it does not exist. Follow the eval schema from `external-references/` /
`scripts/eval-schemas.md`. Cover all six required scenarios:

1. Simple Go task end-to-end run
2. Stop at failing verify step with correct error report
3. Present Confirmation Pause and honor a user "no" response
4. Open a PR after a successful run
5. Handle a dependency task not yet complete
6. Delegate verify to a parallel subagent for a multi-suite project

**Acceptance criteria:**
- `task-run/evals/evals.json` exists and is valid JSON
- Contains exactly 6 prompts: `python -c "import json; d=json.load(open('task-run/evals/evals.json')); assert len(d)==6"`
- All six required scenarios are covered (one entry per scenario listed above)

---

### T14-11 — Create `task-run/evals/train.json` (≥ 20 entries)

**Workstream:** E
**Depends on:** —

**Description:**
Create trigger-training eval set covering `task-run` vocabulary. Write ≥ 20 entries covering
trigger phrases: "run task", "execute task", "task-run", "complete this task", "do the full
workflow", "run T14-xx", and variants. Include both positive (should trigger) and negative (should
not trigger) examples.

**Acceptance criteria:**
- `task-run/evals/train.json` exists and is valid JSON
- ≥ 20 entries: `python -c "import json; d=json.load(open('task-run/evals/train.json')); assert len(d)>=20"`
- Both positive and negative examples are present

---

### T14-12 — Copy shared `eval-viewer/` pattern into `task-run/eval-viewer/`

**Workstream:** E
**Depends on:** —

**Description:**
Add the shared eval-viewer to `task-run` for local result inspection. Identify the canonical
eval-viewer source (e.g., `go-qa/eval-viewer/` or `git-workflows/eval-viewer/`) and copy the
directory into `task-run/eval-viewer/`.

**Acceptance criteria:**
- `task-run/eval-viewer/` directory exists
- Contains the same files as the source eval-viewer

---

### T14-13 — Create `task-run/scripts/validate_skill.py`

**Workstream:** E
**Depends on:** —

**Description:**
Add a per-skill validation wrapper for `task-run`. Create `task-run/scripts/` directory if it does
not exist. Copy and adapt `validate_skill.py` from another skill (e.g.,
`git-workflows/scripts/validate_skill.py`), updating all skill name references to `task-run`.
Use stdlib only — no third-party imports, no venv required.

**Acceptance criteria:**
- `task-run/scripts/validate_skill.py` exists
- `python -m py_compile task-run/scripts/validate_skill.py` exits 0 (no syntax errors)
- `python3 task-run/scripts/validate_skill.py` exits 0 without any venv activation

---

### T14-14 — Update `scripts/ci-validate.sh` to include `task-run`

**Workstream:** E
**Depends on:** T14-10, T14-11, T14-13

**Description:**
Ensure `task-run` participates in the CI eval gate. Add `task-run` to the skill list iterated in
`scripts/ci-validate.sh`. Run `./scripts/ci-validate.sh` locally to confirm it exits 0 with
`task-run` included.

**Acceptance criteria:**
- `grep "task-run" scripts/ci-validate.sh` returns a match
- `./scripts/ci-validate.sh` exits 0

---

## Workstream F — SDD Docs Phase 14

### T14-15 — Update `specs/spec-index.md` (SPEC-075 – SPEC-079)

**Workstream:** F
**Depends on:** T14-01 through T14-14

**Description:**
Confirm SPEC-075 through SPEC-079 entries are accurate and reflect the delivered state. Verify each
row matches the actual deliverable and update status from `Planned` to `Implemented` for each
delivered spec.

**Acceptance criteria:**
- `grep "SPEC-07[5-9]" specs/spec-index.md` returns 5 rows
- All five rows show `Implemented`

---

### T14-16 — Update `specs/tasks.md` (this file)

**Workstream:** F
**Depends on:** —

**Description:**
Populate Phase 14 tasks (this file is the deliverable). Ensure all T14-01 through T14-19 tasks are
present with correct workstream assignments, dependencies, and acceptance criteria.

**Acceptance criteria:**
- `specs/tasks.md` contains T14-01 through T14-19
- All task IDs present with workstream, dependencies, and acceptance criteria

---

### T14-17 — Update `specs/validation.md` with Phase 14 gates

**Workstream:** F
**Depends on:** T14-16

**Description:**
Replace the placeholder validation gates with concrete Phase 14 acceptance criteria. Ensure all
Phase 14 exit criteria from `plan.md §Phase 14` have a corresponding validation gate row. Ensure
G14-20 (`CHANGELOG.md` updated) is explicitly covered.

**Acceptance criteria:**
- All Phase 14 exit criteria from `plan.md §Phase 14` have a corresponding gate row
- Every required gate has a machine-checkable evidence command
- G14-20 (`CHANGELOG.md` updated with Phase 14 entries) is present

---

### T14-18 — Record DEC-028 in `specs/decisions.md`

**Workstream:** F
**Depends on:** T14-08

**Description:**
Add the DEC-028 placeholder entry to `specs/decisions.md` (to be finalized during T14-08
execution). The entry must state the go/no-go verdict for T14-09.

**Acceptance criteria:**
- `grep "DEC-028" specs/decisions.md` matches
- Go/no-go verdict for T14-09 is explicitly stated in the entry

---

### T14-19 — Snapshot Phase 13 → `specs/phases/phase-13/` and cut v1.14.0

**Workstream:** F
**Depends on:** All other T14-xx tasks complete and passing

**Description:**
Freeze Phase 13 execution artifacts and tag the v1.14.0 release:

1. Verify `specs/phases/phase-13/` snapshot already exists (done at Phase 13 close); create it now
   if missing, containing `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.
2. Update `specs/phases/README.md` with a Phase 13 row marked frozen.
3. Rotate root `tasks.md` to a Phase 15 stub (after snapshot).
4. Rotate root `validation.md` to a fresh Phase 15 stub.
5. Update root `plan.md` Phase 13 status to 🔒 Frozen / Complete.
6. Run `./scripts/ci-validate.sh` — must exit 0.
7. Activate `release-prepare` and confirm next version is `v1.14.0`.
8. Update `CHANGELOG.md` with Phase 14 entries.
9. Activate `release-publish` to tag and publish.

**Acceptance criteria:**
- `test -d specs/phases/phase-13` passes
- `specs/phases/phase-13/` contains `plan.md`, `tasks.md`, `validation.md`, and `notes.md`
- Root `tasks.md` rotated to Phase 15 stub
- Root `validation.md` rotated to Phase 15 stub
- `CHANGELOG.md` updated with Phase 14 entries
- `git tag | grep v1.14.0` returns the tag
- GitHub release visible for `v1.14.0`
