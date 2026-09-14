# Current Tasks — SDD Workflow Skills

**Phase:** 21 — `sdd-populate-tasks` Skill Enhancement

**Version:** v1.18.2 → v1.18.3

**Target Release:** `v1.18.3`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> At Phase 21 close, this file will be snapshotted to
> `specs/phases/phase-21/tasks.md` before root rotation.
>
> **Phase 20 tasks** are archived in [`specs/phases/phase-20/tasks.md`](phases/phase-20/tasks.md).

---

## Phase 21 — `sdd-populate-tasks` Skill Enhancement

### Overview

Phase 21 enriches `sdd-populate-tasks/SKILL.md` with supporting files and directories following the
`external-references/persona-creator/` pattern, adds a **Companion Skills** section
(`git-workflows`, `github-cli`, `git-workflows-runner`, `gh-workflows-runner`), enforces a
dependency-order rule for generated task lists, and adds eval infrastructure so
`sdd-populate-tasks` participates in the CI eval gate.

**Workstreams:**
- **A**: SKILL.md Rewrite — 1 task
- **B**: Reference Files — 3 tasks
- **C**: Templates — 2 tasks
- **D**: Agent Personas — 2 tasks
- **E**: Eval Infrastructure — 5 tasks
- **F**: SDD Docs Phase 21 — 6 tasks

### Task Index

Tasks are ordered by dependency depth: no-dependency tasks first, then tasks grouped by increasing
number of internal dependencies.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T21-01 | Create `sdd-populate-tasks/references/task-ordering-guide.md` | B | — | [x] |
| T21-02 | Create `sdd-populate-tasks/references/companion-skills.md` | B | — | [x] |
| T21-03 | Create `sdd-populate-tasks/references/troubleshooting.md` | B | — | [x] |
| T21-04 | Create `sdd-populate-tasks/templates/task-block.md` | C | — | [x] |
| T21-05 | Create `sdd-populate-tasks/templates/tasks-populated.md` | C | — | [x] |
| T21-06 | Create `sdd-populate-tasks/evals/train.json` (≥ 20 entries) | E | — | [x] |
| T21-07 | Copy shared `eval-viewer/` pattern into `sdd-populate-tasks/eval-viewer/` | E | — | [x] |
| T21-08 | Create `sdd-populate-tasks/scripts/validate_skill.py` | E | — | [x] |
| T21-09 | Update `specs/tasks.md` (this file) | F | — | [x] <!-- self-completing: authoring this file is the task --> |
| T21-10 | Record DEC-035 in `specs/decisions.md` | F | — | [x] |
| T21-11 | Evaluate existing personas for `sdd-populate-tasks` reuse (DEC-035) | D | T21-10 | [x] |
| T21-12 | Update `specs/validation.md` with Phase 21 gates | F | T21-09 | [x] |
| T21-13 | Rewrite `sdd-populate-tasks/SKILL.md` (v1.18.3) | A | T21-01, T21-02, T21-03 | [x] |
| T21-14 | Create `sdd-populate-tasks/evals/evals.json` (6 prompts) | E | T21-13 | [x] |
| T21-15 | Author `agents/sdd-populate-tasks-populator.yaml` (if DEC-035 warrants) | D | T21-11 | [x] <!-- N/A: DEC-035 No-go — no populator persona created --> |
| T21-16 | Update `scripts/ci-validate.sh` to include `sdd-populate-tasks` | E | T21-06, T21-08, T21-14 | [x] |
| T21-17 | Update `specs/spec-index.md` (SPEC-110 – SPEC-114) | F | T21-01 – T21-16 | [x] |
| T21-18 | Snapshot Phase 21 → `specs/phases/phase-21/` and cut `v1.18.3` release | F | T21-01 – T21-17 | [x] |

---

## Detailed Task Specifications

### Workstream B — Reference Files

---

#### T21-01 — Create `sdd-populate-tasks/references/task-ordering-guide.md`

- **Task ID:** `T21-01`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `sdd-populate-tasks/references/task-ordering-guide.md`
- **Goal:** Provide the authoritative guide to the dependency-order algorithm for task generation,
  mirroring and cross-referencing `sdd-docs/references/task-ordering-guide.md`.

**Context & requirements:**
- Mirror the structure of `sdd-docs/references/task-ordering-guide.md` (delivered in Phase 19),
  then extend it with context specific to generating tasks from a `plan.md` phase section.
- Explain the dependency-order algorithm: identify deliverable → task mapping, extract explicit
  dependency edges, apply a topological sort, and output tasks from least dependencies to most.
- Include worked examples showing at least two deliverables mapped to tasks, with explicit
  dependency edges drawn out and the resulting topologically sorted task list.
- Reference `sdd-docs/references/task-ordering-guide.md` as the canonical source for the
  algorithm; this file adds populate-tasks-specific context on top.

**Verification:**
- File exists at `sdd-populate-tasks/references/task-ordering-guide.md`.
- Content includes the dependency-order algorithm description and at least one worked example
  with explicit dependency edges and topological sort output.
- Cross-reference to `sdd-docs/references/task-ordering-guide.md` is present.

---

#### T21-02 — Create `sdd-populate-tasks/references/companion-skills.md`

- **Task ID:** `T21-02`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `sdd-populate-tasks/references/companion-skills.md`
- **Goal:** Provide a concise catalogue of companion skills and personas relevant to
  populate-tasks workflows.

**Context & requirements:**
- Document four entries: `git-workflows` (branching and commit conventions for `tasks.md`
  changes), `github-cli` (PR creation for populated `tasks.md`), `git-workflows-runner`
  (local Git delegate subagent for committing the populated `tasks.md`), and
  `gh-workflows-runner` (GitHub remote ops delegate subagent for pushing and opening PRs).
- For each entry include: when it is relevant to populate-tasks workflows and at least one
  example invocation pattern.

**Verification:**
- File exists at `sdd-populate-tasks/references/companion-skills.md`.
- Lists all four entries (`git-workflows`, `github-cli`, `git-workflows-runner`,
  `gh-workflows-runner`) with usage triggers and invocation examples.

---

#### T21-03 — Create `sdd-populate-tasks/references/troubleshooting.md`

- **Task ID:** `T21-03`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `sdd-populate-tasks/references/troubleshooting.md`
- **Goal:** Document common `sdd-populate-tasks` failure modes, diagnostic steps, and
  remediation paths.

**Context & requirements:**
- Address the following failure modes: `plan.md` phase section not found, deliverable without
  a clear owner, ambiguous dependency chain, task ID collision with existing `tasks.md` entries,
  verification step missing from a generated task.
- Provide clear diagnostic steps and remediation actions for each failure mode.

**Verification:**
- File exists at `sdd-populate-tasks/references/troubleshooting.md`.
- Contains diagnostic steps for all 5 failure modes.

---

### Workstream C — Templates

---

#### T21-04 — Create `sdd-populate-tasks/templates/task-block.md`

- **Task ID:** `T21-04`
- **Workstream:** C (Templates)
- **Dependencies:** None
- **Files:** `sdd-populate-tasks/templates/task-block.md`
- **Goal:** Provide an annotated template for a single `tasks.md` task block with all required
  fields and inline dependency-order guidance.

**Context & requirements:**
- Include all required fields: ID, Goal, Links (Phase and optional requirement/validation IDs),
  Expected Changes, Steps, Verification, and Dependencies.
- Add a dependency-order annotation showing where this task sits in the tier ordering (e.g.,
  `<!-- Tier: 0 — no dependencies -->`).
- Use placeholder text and inline comments (distinguishing "do / don't") to guide correct
  authoring.

**Verification:**
- File exists at `sdd-populate-tasks/templates/task-block.md`.
- Template includes all seven required fields (ID, Goal, Links, Expected Changes, Steps,
  Verification, Dependencies) with inline guidance.
- Dependency-order annotation is present.

---

#### T21-05 — Create `sdd-populate-tasks/templates/tasks-populated.md`

- **Task ID:** `T21-05`
- **Workstream:** C (Templates)
- **Dependencies:** None
- **Files:** `sdd-populate-tasks/templates/tasks-populated.md`
- **Goal:** Provide a full annotated example of a populated `tasks.md` for a hypothetical phase,
  demonstrating the correct tier-ordered task sequence.

**Context & requirements:**
- Show at least three tasks across two or more dependency tiers (T0 → T1 → T2), with comments
  explaining each tier boundary.
- Use a clearly hypothetical phase name and task IDs (e.g., `THypo-01`) to avoid confusion with
  real tasks.
- Annotate the task index table to show how dependency ordering is reflected in task numbering.

**Verification:**
- File exists at `sdd-populate-tasks/templates/tasks-populated.md`.
- Contains at least three tasks across two tiers, with tier-boundary comments.
- Task index table is present and shows correct dependency ordering.

---

### Workstream E — Eval Infrastructure

---

#### T21-06 — Create `sdd-populate-tasks/evals/train.json` (≥ 20 entries)

- **Task ID:** `T21-06`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** None
- **Files:** `sdd-populate-tasks/evals/train.json`
- **Goal:** Build a trigger-training evaluation dataset for `sdd-populate-tasks` with at least
  20 diverse prompt examples covering populate-tasks vocabulary.

**Verification:**
- File exists at `sdd-populate-tasks/evals/train.json`.
- `python3 -c "import json; data=json.load(open('sdd-populate-tasks/evals/train.json')); assert len(data) >= 20"` passes.

---

#### T21-07 — Copy shared `eval-viewer/` pattern into `sdd-populate-tasks/eval-viewer/`

- **Task ID:** `T21-07`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** None
- **Files:** `sdd-populate-tasks/eval-viewer/index.html`, `sdd-populate-tasks/eval-viewer/viewer.js`, etc.
- **Goal:** Stand up the local web-based eval result viewer for `sdd-populate-tasks`.

**Verification:**
- Directory `sdd-populate-tasks/eval-viewer` exists and contains viewer files mirroring the
  shared pattern.

---

#### T21-08 — Create `sdd-populate-tasks/scripts/validate_skill.py`

- **Task ID:** `T21-08`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** None
- **Files:** `sdd-populate-tasks/scripts/validate_skill.py`
- **Goal:** Create a self-contained skill validator for `sdd-populate-tasks` verifying frontmatter,
  line count (≤ 500 lines), reference links, and eval file syntax.

**Verification:**
- File exists at `sdd-populate-tasks/scripts/validate_skill.py`.
- `python3 sdd-populate-tasks/scripts/validate_skill.py` executes and passes.

---

### Workstream F — SDD Docs Phase 21

---

#### T21-09 — Update `specs/tasks.md` (this file)

- **Task ID:** `T21-09`
- **Workstream:** F (SDD Docs Phase 21)
- **Dependencies:** None
- **Files:** `specs/tasks.md`
- **Goal:** Initialize `specs/tasks.md` with complete Phase 21 task table and detailed specifications.

**Verification:**
- `specs/tasks.md` contains T21-01 through T21-18.

---

#### T21-10 — Record DEC-035 in `specs/decisions.md`

- **Task ID:** `T21-10`
- **Workstream:** F (SDD Docs Phase 21)
- **Dependencies:** None
- **Files:** `specs/decisions.md`
- **Goal:** Record architecture decision DEC-035 evaluating agent persona reuse and determining
  the necessity of a dedicated `sdd-populate-tasks` populator persona.

**Verification:**
- `specs/decisions.md` contains DEC-035 heading and content.

---

#### T21-11 — Evaluate existing personas for `sdd-populate-tasks` reuse (DEC-035)

- **Task ID:** `T21-11`
- **Workstream:** D (Agent Personas)
- **Dependencies:** T21-10
- **Files:** `specs/decisions.md`
- **Goal:** Review `agents/git-workflows-runner.yaml` and `agents/gh-workflows-runner.yaml` (and
  any other relevant personas) under the DEC-017 three-criterion framework and record a
  go/no-go verdict for T21-15.

**Context & requirements:**
- Specifically assess whether `agents/git-workflows-runner.yaml` or
  `agents/gh-workflows-runner.yaml` could commit and push the populated `tasks.md` without
  a dedicated populator persona.
- Apply the DEC-017 three-criterion framework: distinct role, distinct tool set, distinct
  output schema.
- Record the evaluation and verdict in the DEC-035 section of `specs/decisions.md`.

**Verification:**
- `specs/decisions.md` DEC-035 section details the evaluation for all candidate personas and
  issues a verdict on the `sdd-populate-tasks-populator` need.

---

#### T21-12 — Update `specs/validation.md` with Phase 21 gates

- **Task ID:** `T21-12`
- **Workstream:** F (SDD Docs Phase 21)
- **Dependencies:** T21-09
- **Files:** `specs/validation.md`
- **Goal:** Configure validation gates table for Phase 21 deliverables.

**Verification:**
- `specs/validation.md` contains Phase 21 validation gates and evidence commands.

---

### Workstream A — SKILL.md Rewrite

---

#### T21-13 — Rewrite `sdd-populate-tasks/SKILL.md` (v1.18.3)

- **Task ID:** `T21-13`
- **Workstream:** A (SKILL.md Rewrite)
- **Dependencies:** T21-01, T21-02, T21-03
- **Files:** `sdd-populate-tasks/SKILL.md`
- **Goal:** Rewrite `sdd-populate-tasks/SKILL.md` to be concise (≤ 500 lines), referencing
  companion files, containing a Companion Skills section and a Task Ordering Rule section,
  with version set to `"1.18.3"`.

**Context & requirements:**
- Activate `skill-creator` before any edits (per DEC-007 and §7.5).
- Add a **Companion Skills** section listing:
  - `git-workflows` — branching and commit conventions for `tasks.md` changes.
  - `github-cli` — PR creation for populated `tasks.md`.
  - `git-workflows-runner` — local Git delegate subagent for committing the populated `tasks.md`.
  - `gh-workflows-runner` — GitHub remote ops delegate subagent for pushing and opening PRs.
- Add a **Task Ordering Rule** section: tasks in the generated `tasks.md` must be ordered from
  least dependencies to most dependencies. This is the normative ordering contract for all
  generated task lists.
- Cross-reference `sdd-populate-tasks/references/task-ordering-guide.md`,
  `sdd-populate-tasks/references/companion-skills.md`, and
  `sdd-populate-tasks/references/troubleshooting.md`.
- Bump frontmatter `version` to `"1.18.3"`.

**Verification:**
- `wc -l sdd-populate-tasks/SKILL.md` ≤ 500.
- `grep -q "Companion Skills" sdd-populate-tasks/SKILL.md` passes.
- `grep -q "Task Ordering Rule" sdd-populate-tasks/SKILL.md` passes.
- `./scripts/ci-validate.sh` passes.

---

### Workstream E (continued) & D (continued)

---

#### T21-14 — Create `sdd-populate-tasks/evals/evals.json` (6 prompts)

- **Task ID:** `T21-14`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** T21-13
- **Files:** `sdd-populate-tasks/evals/evals.json`
- **Goal:** Author 6 execution-quality evaluation test cases for `sdd-populate-tasks` covering
  the core skill scenarios.

**Context & requirements:**
- Prompts must cover all six scenarios from the plan:
  1. Translate a `plan.md` phase section into a fully populated `tasks.md`.
  2. Produce tasks ordered correctly from least to most dependencies.
  3. Detect a missing verification step and add one before finalizing.
  4. Assign task IDs without collision from the existing `tasks.md`.
  5. Delegate the `tasks.md` commit to `git-workflows-runner`.
  6. Refuse to generate tasks when the `plan.md` phase section is incomplete.

**Verification:**
- `sdd-populate-tasks/evals/evals.json` exists and contains exactly 6 prompt entries.

---

#### T21-15 — Author `agents/sdd-populate-tasks-populator.yaml` (if DEC-035 warrants)

- **Task ID:** `T21-15`
- **Workstream:** D (Agent Personas)
- **Dependencies:** T21-11
- **Files:** `agents/sdd-populate-tasks-populator.yaml` (conditional)
- **Goal:** If DEC-035 concludes a dedicated populate-tasks persona adds meaningful value,
  activate `persona-creator` and author the YAML with strict canonical output schema and hard
  boundaries; otherwise mark N/A.

**Verification:**
- If warranted: `agents/sdd-populate-tasks-populator.yaml` exists and passes `persona-creator`
  schema checks.
- If not warranted: Task marked N/A with rationale recorded in DEC-035.

---

#### T21-16 — Update `scripts/ci-validate.sh` to include `sdd-populate-tasks`

- **Task ID:** `T21-16`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** T21-06, T21-08, T21-14
- **Files:** `scripts/ci-validate.sh`
- **Goal:** Include `sdd-populate-tasks` in the list of validated skills in `ci-validate.sh`.

**Verification:**
- `grep -q "sdd-populate-tasks" scripts/ci-validate.sh` passes.
- `./scripts/ci-validate.sh` passes.

---

#### T21-17 — Update `specs/spec-index.md` (SPEC-110 – SPEC-114)

- **Task ID:** `T21-17`
- **Workstream:** F (SDD Docs Phase 21)
- **Dependencies:** T21-01 – T21-16
- **Files:** `specs/spec-index.md`
- **Goal:** Mark specifications SPEC-110 through SPEC-114 as Implemented now that Phase 21
  deliverables are complete.

**Verification:**
- `grep -c "SPEC-11[0-4]" specs/spec-index.md` equals 5.
- All five rows show `Implemented`.

---

### T21-18 — Snapshot Phase 21 → `specs/phases/phase-21/` and cut `v1.18.3` release

- **Task ID:** `T21-18`
- **Workstream:** F (SDD Docs Phase 21)
- **Dependencies:** T21-01 through T21-17
- **Pre-condition:** `specs/phases/phase-20/` already exists ✅ (confirmed — no blocking action required).

**Steps:**
1. Activate `rotate-phase-sdd`. Copy `plan.md`, `tasks.md`, `validation.md`, and `notes.md` into
   `specs/phases/phase-21/`. Rotate root spec files to Phase 22 stubs.
2. Activate and execute the **`release-run`** skill workflow. This skill drives: version bump,
   `CHANGELOG.md` update, `release-notes/RELEASE_NOTES.md` generation, git tag, and GitHub release
   publish. Do **not** manually edit `CHANGELOG.md` or create `release-notes/RELEASE_NOTES.md`
   before `release-run` has been executed — those files are outputs of the skill, not manual prerequisites.
3. Confirm the release is visible on GitHub.

**Acceptance criteria:**
- `specs/phases/phase-21/` contains `plan.md`, `tasks.md`, `validation.md`, `notes.md`.
- `release-run` skill completed without errors.
- `git tag | grep -q "^v1.18.3$"` exits 0.
- `gh release view v1.18.3 --json tagName -q .tagName` returns `v1.18.3`.

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 21**
>
> These rules are codified in [`constitution.md §7.5`](constitution.md) and
> [`§7.6`](constitution.md) and enforced at PR review time (§6.2 checklist):
>
> 1. **Before modifying any `SKILL.md`:** You MUST activate the `skill-creator` skill.
>    Do not write or edit frontmatter or instructions without `skill-creator` active.
> 2. **Before authoring any agent persona (`agents/*.yaml`):** You MUST activate the
>    `persona-creator` skill. Follow its structured process: identity design, tool selection,
>    output schema, behavioral constraints.
>
> *Violating these rules violates project constitution and will block PR approval.*
