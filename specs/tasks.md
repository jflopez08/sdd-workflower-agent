# Current Tasks — SDD Workflow Skills

**Phase:** 17 — `task-implement` Skill Enhancement

**Version:** v1.16.0 → v1.17.0

**Target Release:** `v1.17.0`

**Status:** 🔲 Planned

---

> **Lifecycle notice**
>
> At Phase 17 close, this file will be snapshotted to
> `specs/phases/phase-17/tasks.md` before root rotation.
>
> **Phase 16 tasks** are archived in [`specs/phases/phase-16/tasks.md`](phases/phase-16/tasks.md).

---

## Phase 17 — `task-implement` Skill Enhancement

### Overview

Phase 17 slims `task-implement/SKILL.md` to ≤ 500 lines by extracting supporting content into
companion reference files, following the `external-references/persona-creator/` directory pattern,
adds companion skills cross-references, evaluates existing agent personas for reuse, and adds eval
infrastructure so `task-implement` participates in the CI eval gate.

**Workstreams:**
- **A**: SKILL.md Rewrite — 1 task
- **B**: Reference Files — 4 tasks
- **C**: Templates — 2 tasks
- **D**: Agent Personas — 2 tasks
- **E**: Eval Infrastructure — 5 tasks
- **F**: SDD Docs Phase 17 — 6 tasks

### Task Index

Tasks are ordered by dependency depth: no-dependency tasks first, then tasks grouped by increasing
number of internal dependencies.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T17-01 | Create `task-implement/references/implementation-guide.md` | B | — | [x] |
| T17-02 | Create `task-implement/references/dependency-checking.md` | B | — | [x] |
| T17-03 | Create `task-implement/references/companion-skills.md` | B | — | [x] |
| T17-04 | Create `task-implement/references/troubleshooting.md` | B | — | [x] |
| T17-05 | Create `task-implement/templates/todo-list.md` | C | — | [x] |
| T17-06 | Create `task-implement/evals/train.json` (≥ 20 entries) | E | — | [x] |
| T17-07 | Copy shared `eval-viewer/` pattern into `task-implement/eval-viewer/` | E | — | [x] |
| T17-08 | Create `task-implement/scripts/validate_skill.py` | E | — | [x] |
| T17-09 | Update `specs/tasks.md` (this file) | F | — | [x] |
| T17-10 | Record DEC-031 in `specs/decisions.md` | F | — | [x] |
| T17-11 | Create `task-implement/templates/completion-report.md` | C | T17-05 | [x] |
| T17-12 | Evaluate existing personas for `task-implement` reuse (DEC-031) | D | T17-10 | [x] |
| T17-13 | Update `specs/validation.md` with Phase 17 gates | F | T17-09 | [x] |
| T17-14 | Rewrite `task-implement/SKILL.md` (≤ 500 lines, v1.17.0) | A | T17-01, T17-02, T17-03, T17-04 | [x] |
| T17-15 | Create `task-implement/evals/evals.json` (6 prompts) | E | T17-14 | [x] |
| T17-16 | Author `agents/task-implement-assistant.yaml` (if DEC-031 warrants) | D | T17-12 | N/A |
| T17-17 | Update `scripts/ci-validate.sh` to include `task-implement` | E | T17-06, T17-08, T17-15 | [x] |
| T17-18 | Update `specs/spec-index.md` (SPEC-090 – SPEC-094) | F | T17-01 – T17-17 | [x] |
| T17-19 | Snapshot Phase 17 → `specs/phases/phase-17/` and cut `v1.17.0` release | F | T17-01 – T17-18 | [ ] |

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 17**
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
| Phase 18 | `task-verify` Skill Enhancement | v1.18.0 |

---

## Workstream B — Reference Files

### T17-01 — Create `task-implement/references/implementation-guide.md`

**Workstream:** B
**Depends on:** —

**Description:**
Document the tool-selection guide used during implementation. Create `task-implement/references/`
directory if it does not exist. Include:

- When to use `apply_diff` vs `search_and_replace` vs `write_file` (with decision heuristics)
- How to read context before writing (never overwrite blind — read the file first)
- Minimal-change discipline: only modify lines directly required by the task
- Deviation reporting: how and when to report when implementation diverges from the task spec

**Acceptance criteria:**
- `task-implement/references/implementation-guide.md` exists and is non-empty
- Tool-selection guidance present: `grep -i "apply_diff\|search_and_replace\|write_file" task-implement/references/implementation-guide.md` matches
- Minimal-change discipline section is present
- Deviation reporting section is present

---

### T17-02 — Create `task-implement/references/dependency-checking.md`

**Workstream:** B
**Depends on:** —

**Description:**
Document how to evaluate task Dependencies fields and detect incomplete predecessor tasks. Include:

- How to read the `Depends on:` field in a task block
- How to locate and verify the status of predecessor tasks in `tasks.md`
- How to detect that a predecessor is incomplete (e.g., `[ ]` or `[-]` status)
- Escalation paths: what to do when a blocking dependency is found (surface to user; do not proceed)

**Acceptance criteria:**
- `task-implement/references/dependency-checking.md` exists and is non-empty
- Dependency field parsing guidance is present: `grep -i "Depends on\|predecessor\|blocking" task-implement/references/dependency-checking.md` matches
- Escalation path section is present

---

### T17-03 — Create `task-implement/references/companion-skills.md`

**Workstream:** B
**Depends on:** —

**Description:**
Catalogue all companion skills, when to invoke each, which implementation phase they serve, and
example invocation patterns. Write concise entries for all seven companions: `git-workflows`,
`github-cli`, `qa-go`, `qa-rust`, `qa-python`, `release-prepare`, `release-publish`.

**Acceptance criteria:**
- `task-implement/references/companion-skills.md` exists and is non-empty
- All seven companions present: `grep -c "git-workflows\|github-cli\|qa-go\|qa-rust\|qa-python\|release-prepare\|release-publish" task-implement/references/companion-skills.md` → ≥ 7
- Each entry covers: when to invoke, which pipeline step it serves, and an example invocation pattern

---

### T17-04 — Create `task-implement/references/troubleshooting.md`

**Workstream:** B
**Depends on:** —

**Description:**
Document common failure patterns encountered during the `task-implement` workflow. Write entries for
all five failure patterns, each covering symptom, root cause, and resolution:

1. Task ID not found in `tasks.md` — mistyped ID or wrong file
2. Spec file missing (`tasks.md` not present in expected location)
3. Dependency task incomplete — predecessor still in `[ ]` or `[-]` state
4. Unexpected file state — target file does not match expected content before editing
5. Step verification failure — a verification command exits non-zero after implementation

**Acceptance criteria:**
- `task-implement/references/troubleshooting.md` exists and is non-empty
- Contains all five failure sections: heading count ≥ 5
- Each entry includes symptom, root cause, and resolution
- `grep -i "task ID\|not found\|dependency" task-implement/references/troubleshooting.md` matches

---

## Workstream C — Templates

### T17-05 — Create `task-implement/templates/todo-list.md`

**Workstream:** C
**Depends on:** —

**Description:**
Provide an annotated example of a task todo list structure used during implementation. The template
must illustrate:

- The `[-]` (in-progress) and `[x]` (completed) conventions
- One item per task step (matching the Steps section of the task block)
- A final `Run verification` item as the last entry
- Inline annotations explaining when to transition between `[ ]`, `[-]`, and `[x]`

**Acceptance criteria:**
- `task-implement/templates/todo-list.md` exists and is non-empty
- `grep -i "\[-\]\|\[x\]" task-implement/templates/todo-list.md` matches (both status markers present)
- "Run verification" item is present
- Inline annotations explaining status transitions are present

---

### T17-11 — Create `task-implement/templates/completion-report.md`

**Workstream:** C
**Depends on:** T17-05 (todo-list template for structural context)

**Description:**
Provide a template for the Step 6 completion report produced at the end of each task
implementation. The template must include all required sections:

- Files created and/or modified (with paths)
- Verification output (command run and observed result)
- Deviations from the task spec (if any; "None" if not applicable)
- Next step (e.g., "Run `task-verify T17-xx`")

**Acceptance criteria:**
- `task-implement/templates/completion-report.md` exists and is non-empty
- All four required sections present: `grep -i "files\|verification\|deviation\|next step" task-implement/templates/completion-report.md` matches
- "Next step" section includes a `task-verify` invocation example

---

## Workstream E — Eval Infrastructure

### T17-06 — Create `task-implement/evals/train.json` (≥ 20 entries)

**Workstream:** E
**Depends on:** —

**Description:**
Create trigger-training eval set covering `task-implement` vocabulary. Write ≥ 20 entries covering
trigger phrases: "implement T17-xx", "work on this task", "start the next task", "do task X from
tasks.md", "implement the task", and variants. Include both positive (should trigger) and negative
(should not trigger) examples.

**Acceptance criteria:**
- `task-implement/evals/train.json` exists and is valid JSON
- ≥ 20 entries: `python -c "import json; d=json.load(open('task-implement/evals/train.json')); assert len(d)>=20"`
- Both positive and negative examples are present

---

### T17-07 — Copy shared `eval-viewer/` pattern into `task-implement/eval-viewer/`

**Workstream:** E
**Depends on:** —

**Description:**
Add the shared eval-viewer to `task-implement` for local result inspection. Identify the canonical
eval-viewer source (e.g., `go-qa/eval-viewer/` or `git-workflows/eval-viewer/`) and copy the
directory into `task-implement/eval-viewer/`.

**Acceptance criteria:**
- `task-implement/eval-viewer/` directory exists
- Contains the same files as the source eval-viewer

---

### T17-08 — Create `task-implement/scripts/validate_skill.py`

**Workstream:** E
**Depends on:** —

**Description:**
Add a per-skill validation wrapper for `task-implement`. Create `task-implement/scripts/` directory
if it does not exist. Copy and adapt `validate_skill.py` from another skill (e.g.,
`git-workflows/scripts/validate_skill.py`), updating all skill name references to `task-implement`.
Use stdlib only — no third-party imports, no venv required.

**Acceptance criteria:**
- `task-implement/scripts/validate_skill.py` exists
- `python -m py_compile task-implement/scripts/validate_skill.py` exits 0 (no syntax errors)
- `python3 task-implement/scripts/validate_skill.py` exits 0 without any venv activation

---

### T17-15 — Create `task-implement/evals/evals.json` (6 prompts)

**Workstream:** E
**Depends on:** T17-14 (SKILL.md must be final)

**Description:**
Add 6 execution-quality eval prompts for the `task-implement` pipeline. Create
`task-implement/evals/` directory if it does not exist. Follow the eval schema from
`external-references/` / `scripts/eval-schemas.md`. Cover all six required scenarios:

1. Locate a task by ID and implement all steps
2. Stop when a dependency task is incomplete and name the blocking task
3. Read a target file before editing (never overwrite blind)
4. Apply a minimal change (no unrelated refactoring)
5. Mark each step `[-]` then `[x]` correctly in the todo list
6. Run verification commands and report a failure with diagnosis

**Acceptance criteria:**
- `task-implement/evals/evals.json` exists and is valid JSON
- Contains exactly 6 prompts: `python -c "import json; d=json.load(open('task-implement/evals/evals.json')); assert len(d)==6"`
- All six required scenarios are covered (one entry per scenario listed above)

---

### T17-17 — Update `scripts/ci-validate.sh` to include `task-implement`

**Workstream:** E
**Depends on:** T17-06, T17-08, T17-15

**Description:**
Ensure `task-implement` participates in the CI eval gate. Add `task-implement` to the skill list
iterated in `scripts/ci-validate.sh`. Run `./scripts/ci-validate.sh` locally to confirm it exits 0
with `task-implement` included.

**Acceptance criteria:**
- `grep "task-implement" scripts/ci-validate.sh` returns a match
- `./scripts/ci-validate.sh` exits 0

---

## Workstream F — SDD Docs Phase 17 (continued)

### T17-10 — Record DEC-031 in `specs/decisions.md`

**Workstream:** F
**Depends on:** — (placeholder must exist before T17-12 executes)

**Description:**
Add the DEC-031 placeholder entry to `specs/decisions.md` (to be finalized during T17-12
execution). The entry must state the go/no-go verdict for T17-16.

**Acceptance criteria:**
- `grep "DEC-031" specs/decisions.md` matches
- Go/no-go verdict for T17-16 is explicitly stated in the entry

---

## Workstream D — Agent Personas

### T17-12 — Evaluate existing personas for `task-implement` reuse (DEC-031)

**Workstream:** D
**Depends on:** T17-10 (placeholder entry must exist); must precede T17-16

**Description:**
Assess existing personas in `agents/` for potential reuse in the implementation workflow.
Specifically evaluate:

- `agents/sdd-snapshot-agent.yaml` — can it read task state or dependency status?
- `agents/sdd-status-analyzer.yaml` — can it determine whether predecessor tasks are complete?

Apply the three-criterion framework (isolation benefit, context savings, idempotency) from DEC-017.
Determine whether `task-implement` needs a new `task-implement-assistant` persona (e.g., one that
reads a task block and returns a structured implementation plan with file list, steps, and expected
verification commands), or whether existing personas suffice. Record the assessment and a clear
go/no-go verdict in `specs/decisions.md` as **DEC-031**. The verdict determines whether T17-16 is
executed or marked N/A.

**Acceptance criteria:**
- `grep "DEC-031" specs/decisions.md` matches
- Both candidate personas (`sdd-snapshot-agent`, `sdd-status-analyzer`) are assessed in DEC-031
- A clear go/no-go verdict for T17-16 is explicitly stated in DEC-031

---

### T17-16 — Author `agents/task-implement-assistant.yaml` (if DEC-031 warrants)

**Workstream:** D
**Depends on:** T17-12 (DEC-031 must confirm go verdict)
**Skill consultation:** Activate `persona-creator` before starting (§7.6)

**Description:**
If DEC-031 concludes that an implementation assistant persona provides meaningful value, create
`agents/task-implement-assistant.yaml`. The persona must:

- Accept a task ID and `tasks.md` path as inputs
- Read the specified task block and return a structured implementation plan: file list, ordered
  steps, and expected verification commands
- Never edit files directly — its output is a plan consumed by the main agent
- Refuse to produce a plan if any dependency task is not `[x]` complete

Define canonical output schema covering: task_id, files_to_modify, steps, verification_commands,
blocking_dependency (null if none), and confidence.

**Acceptance criteria:**
- `agents/task-implement-assistant.yaml` exists (if DEC-031 = go)
- Output schema covers all six required fields
- System prompt enforces the hard boundary: never edit files; output plan only
- `python scripts/validate_agent.py agents/task-implement-assistant.yaml` exits 0

---

## Workstream A — SKILL.md Rewrite

### T17-14 — Rewrite `task-implement/SKILL.md` (≤ 500 lines, v1.17.0)

**Workstream:** A
**Depends on:** T17-01, T17-02, T17-03, T17-04 (reference files must exist first)
**Skill consultation:** Activate `skill-creator` before starting (§7.5)

**Description:**
Rewrite `task-implement/SKILL.md` to ≤ 500 lines by moving the detailed tool-selection guide and
dependency checking heuristics to `task-implement/references/` files. Keep the six-step
implementation workflow steps lean and cross-reference companion files for additional detail.

Add a **Companion Skills** section listing:

- `git-workflows` — branch strategy, commit conventions (referenced at report time)
- `github-cli` — PR context for dependency look-up
- `qa-go` / `qa-rust` / `qa-python` — running per-step verification commands
- `release-prepare` / `release-publish` — when the implemented task feeds a release

Bump frontmatter `metadata.version` to `"1.17.0"`.

**Acceptance criteria:**
- `wc -l task-implement/SKILL.md` → ≤ 500
- `grep 'version:.*1.17.0' task-implement/SKILL.md` matches
- `grep -i "Companion Skills" task-implement/SKILL.md` matches
- All seven companion skills (`git-workflows`, `github-cli`, `qa-go`, `qa-rust`, `qa-python`, `release-prepare`, `release-publish`) present in the Companion Skills section
- `./scripts/ci-validate.sh` exits 0

---

## Workstream F — SDD Docs Phase 17

### T17-09 — Update `specs/tasks.md` (this file)

**Workstream:** F
**Depends on:** —

**Description:**
Populate Phase 17 tasks (this file is the deliverable). Ensure all T17-01 through T17-18 tasks are
present with correct workstream assignments, dependencies, and acceptance criteria.

**Acceptance criteria:**
- `specs/tasks.md` contains T17-01 through T17-18
- All task IDs present with workstream, dependencies, and acceptance criteria

---

### T17-13 — Update `specs/validation.md` with Phase 17 gates

**Workstream:** F
**Depends on:** T17-09

**Description:**
Replace the placeholder validation gates with concrete Phase 17 acceptance criteria. Ensure all
Phase 17 exit criteria from `plan.md §Phase 17` have a corresponding validation gate row.

**Acceptance criteria:**
- All Phase 17 exit criteria from `plan.md §Phase 17` have a corresponding gate row
- Every required gate has a machine-checkable evidence command

---

### T17-18 — Update `specs/spec-index.md` (SPEC-090 – SPEC-094)

**Workstream:** F
**Depends on:** T17-01 through T17-17

**Description:**
Confirm SPEC-090 through SPEC-094 entries are accurate and reflect the delivered state. Verify each
row matches the actual deliverable and update status from `Planned` to `Implemented` for each
delivered spec.

**Acceptance criteria:**
- `grep "SPEC-09[0-4]" specs/spec-index.md` returns 5 rows
- All five rows show `Implemented`


### T17-19 — Snapshot Phase 17 → `specs/phases/phase-17/` and cut `v1.17.0` release

**Workstream:** F
**Depends on:** T17-01 through T17-18

**Description:**
Activate `rotate-phase-sdd`. Copy `plan.md`, `tasks.md`, `validation.md`, and `notes.md` into
`specs/phases/phase-17/`. Rotate the root spec files to Phase 18 stubs. Update `CHANGELOG.md`
with Phase 17 entries. Tag `v1.17.0` and publish the GitHub release.

**Acceptance criteria:**
- `specs/phases/phase-17/` contains `plan.md`, `tasks.md`, `validation.md`, `notes.md`
- `git tag | grep -q "^v1.17.0$"` exits 0
- `gh release view v1.17.0 --json tagName -q .tagName` returns `v1.17.0`
