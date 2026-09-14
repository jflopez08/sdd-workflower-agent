# Current Tasks — SDD Workflow Skills

**Phase:** 19 — `sdd-docs` Skill Enhancement

**Version:** v1.18.0 → v1.18.1

**Target Release:** `v1.18.1`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> At Phase 19 close, this file will be snapshotted to
> `specs/phases/phase-19/tasks.md` before root rotation.
>
> **Phase 18 tasks** are archived in [`specs/phases/phase-18/tasks.md`](phases/phase-18/tasks.md).

---

## Phase 19 — `sdd-docs` Skill Enhancement

### Overview

Phase 19 enriches `sdd-docs/SKILL.md` with supporting files and directories following the
`external-references/persona-creator/` pattern, adds companion skills cross-references (`git-workflows`,
`github-cli`, `git-workflows-runner`, `gh-workflows-runner`), enforces the dependency-order rule
for task generation, and adds eval infrastructure so `sdd-docs` participates in the CI eval gate.

**Workstreams:**
- **A**: SKILL.md Rewrite — 1 task
- **B**: Reference Files — 3 tasks
- **C**: Templates — 2 tasks
- **D**: Agent Personas — 2 tasks
- **E**: Eval Infrastructure — 5 tasks
- **F**: SDD Docs Phase 19 — 6 tasks

### Task Index

Tasks are ordered by dependency depth: no-dependency tasks first, then tasks grouped by increasing
number of internal dependencies.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T19-01 | Create `sdd-docs/references/task-ordering-guide.md` | B | — | [x] |
| T19-02 | Create `sdd-docs/references/companion-skills.md` | B | — | [x] |
| T19-03 | Create `sdd-docs/references/troubleshooting.md` | B | — | [x] |
| T19-04 | Create `sdd-docs/templates/tasks-ordered.md` | C | — | [x] |
| T19-05 | Create `sdd-docs/templates/phase-notes.md` | C | — | [x] |
| T19-06 | Create `sdd-docs/evals/train.json` (≥ 20 entries) | E | — | [x] |
| T19-07 | Copy shared `eval-viewer/` pattern into `sdd-docs/eval-viewer/` | E | — | [x] |
| T19-08 | Create `sdd-docs/scripts/validate_skill.py` | E | — | [x] |
| T19-09 | Update `specs/tasks.md` (this file) | F | — | [x] |
| T19-10 | Record DEC-033 in `specs/decisions.md` | F | — | [x] |
| T19-11 | Evaluate existing personas for `sdd-docs` reuse (DEC-033) | D | T19-10 | [x] |
| T19-12 | Update `specs/validation.md` with Phase 19 gates | F | T19-09 | [x] |
| T19-13 | Rewrite `sdd-docs/SKILL.md` (v1.18.1) | A | T19-01, T19-02, T19-03 | [x] |
| T19-14 | Create `sdd-docs/evals/evals.json` (6 prompts) | E | T19-13 | [x] |
| T19-15 | Author `agents/sdd-docs-coordinator.yaml` (if DEC-033 warrants) | D | T19-11 | N/A |
| T19-16 | Update `scripts/ci-validate.sh` to include `sdd-docs` | E | T19-06, T19-08, T19-14 | [x] |
| T19-17 | Update `specs/spec-index.md` (SPEC-100 – SPEC-104) | F | T19-01 – T19-16 | [x] |
| T19-18 | Snapshot Phase 19 → `specs/phases/phase-19/` and cut `v1.18.1` release | F | T19-01 – T19-17 | [ ] |

---

## Detailed Task Specifications

### Workstream B — Reference Files

---

#### T19-01 — Create `sdd-docs/references/task-ordering-guide.md`

- **Task ID:** `T19-01`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `sdd-docs/references/task-ordering-guide.md`
- **Goal:** Provide the authoritative explanation of the dependency-order rule for task generation inside `tasks.md`.

**Context & requirements:**
- Define what "dependency" means in a `tasks.md` context (explicit `Deps` column references).
- Describe the topological ordering algorithm (leveled BFS): assign each task to the lowest tier whose all prerequisites are in lower tiers; tasks within the same tier may be ordered alphabetically or by convention.
- Provide a worked before/after reordering example demonstrating a task list that is out of order being corrected.
- Document edge cases: cycles detected → emit error and halt; no dependencies → alphabetical within Tier 0.

**Verification:**
- File exists at `sdd-docs/references/task-ordering-guide.md`.
- Content includes a section on the leveled BFS algorithm, a before/after example, and cycle-detection error handling.

---

#### T19-02 — Create `sdd-docs/references/companion-skills.md`

- **Task ID:** `T19-02`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `sdd-docs/references/companion-skills.md`
- **Goal:** Provide a concise catalogue of companion skills and personas relevant to SDD docs workflows.

**Context & requirements:**
- Document four entries: `git-workflows` (branching, commit conventions, pre-merge hygiene for phase commits), `github-cli` (PR creation and CI status checks for phase-close releases), `git-workflows-runner` (local Git delegate subagent), and `gh-workflows-runner` (GitHub remote ops delegate subagent).
- For each entry include: when it is relevant to SDD docs workflows and at least one example invocation pattern.

**Verification:**
- File exists at `sdd-docs/references/companion-skills.md`.
- Lists all four entries (`git-workflows`, `github-cli`, `git-workflows-runner`, `gh-workflows-runner`) with usage triggers and invocation examples.

---

#### T19-03 — Create `sdd-docs/references/troubleshooting.md`

- **Task ID:** `T19-03`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `sdd-docs/references/troubleshooting.md`
- **Goal:** Document common SDD docs failure modes, diagnostic steps, and remediation paths.

**Context & requirements:**
- Address the following failure modes: missing `specs/` folder, `constitution.md` not found, circular task dependency detected, `plan.md` phase section incomplete, rotation attempted before snapshot.
- Provide clear diagnostic steps and remediation actions for each failure mode.

**Verification:**
- File exists at `sdd-docs/references/troubleshooting.md`.
- Contains diagnostic steps for all 5 failure modes.

---

### Workstream C — Templates

---

#### T19-04 — Create `sdd-docs/templates/tasks-ordered.md`

- **Task ID:** `T19-04`
- **Workstream:** C (Templates)
- **Dependencies:** None
- **Files:** `sdd-docs/templates/tasks-ordered.md`
- **Goal:** Provide an annotated template showing a correctly dependency-ordered `tasks.md` block.

**Context & requirements:**
- Show tasks sorted tier-by-tier: Tier 0 (no deps), Tier 1 (deps on Tier 0 only), Tier 2 (deps on Tier 1 tasks), etc.
- Include inline comments explaining the ordering rule for each tier boundary.
- Demonstrate both the Task Index table and at least two Detailed Task Specification entries reflecting correct ordering.

**Verification:**
- File exists at `sdd-docs/templates/tasks-ordered.md`.
- Template includes tier-annotated Task Index and at least two specimen Detailed Task Specifications.

---

#### T19-05 — Create `sdd-docs/templates/phase-notes.md`

- **Task ID:** `T19-05`
- **Workstream:** C (Templates)
- **Dependencies:** None
- **Files:** `sdd-docs/templates/phase-notes.md`
- **Goal:** Provide a standard template for `phases/phase-xx/notes.md` capturing end-of-phase retrospective data.

**Context & requirements:**
- Include structured sections: Deviations from Plan, Lessons Learned, Risks Discovered, and Follow-ups for Next Phase.
- Each section should contain brief guidance text and placeholder prompts.

**Verification:**
- File exists at `sdd-docs/templates/phase-notes.md`.
- Includes all four required sections (Deviations, Lessons Learned, Risks Discovered, Follow-ups).

---

### Workstream E — Eval Infrastructure

---

#### T19-06 — Create `sdd-docs/evals/train.json` (≥ 20 entries)

- **Task ID:** `T19-06`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** None
- **Files:** `sdd-docs/evals/train.json`
- **Goal:** Build a trigger-training evaluation dataset for `sdd-docs` with at least 20 diverse prompt examples covering SDD docs vocabulary.

**Verification:**
- File exists at `sdd-docs/evals/train.json`.
- `python3 -c "import json; data=json.load(open('sdd-docs/evals/train.json')); assert len(data) >= 20"` passes.

---

#### T19-07 — Copy shared `eval-viewer/` pattern into `sdd-docs/eval-viewer/`

- **Task ID:** `T19-07`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** None
- **Files:** `sdd-docs/eval-viewer/index.html`, `sdd-docs/eval-viewer/viewer.js`, etc.
- **Goal:** Stand up the local web-based eval result viewer for `sdd-docs`.

**Verification:**
- Directory `sdd-docs/eval-viewer` exists and contains viewer files mirroring the shared pattern.

---

#### T19-08 — Create `sdd-docs/scripts/validate_skill.py`

- **Task ID:** `T19-08`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** None
- **Files:** `sdd-docs/scripts/validate_skill.py`
- **Goal:** Create a self-contained skill validator for `sdd-docs` verifying frontmatter, line count (≤ 500 lines), reference links, and eval file syntax.

**Verification:**
- File exists at `sdd-docs/scripts/validate_skill.py`.
- `python3 sdd-docs/scripts/validate_skill.py` executes and passes.

---

### Workstream F — SDD Docs Phase 19

---

#### T19-09 — Update `specs/tasks.md` (this file)

- **Task ID:** `T19-09`
- **Workstream:** F (SDD Docs Phase 19)
- **Dependencies:** None
- **Files:** `specs/tasks.md`
- **Goal:** Initialize `specs/tasks.md` with complete Phase 19 task table and detailed specifications.

**Verification:**
- `specs/tasks.md` contains T19-01 through T19-18.

---

#### T19-10 — Record DEC-033 in `specs/decisions.md`

- **Task ID:** `T19-10`
- **Workstream:** F (SDD Docs Phase 19)
- **Dependencies:** None
- **Files:** `specs/decisions.md`
- **Goal:** Record architecture decision DEC-033 evaluating agent persona reuse and determining the necessity of a dedicated `sdd-docs` orchestrator persona.

**Verification:**
- `specs/decisions.md` contains DEC-033 heading and content.

---

#### T19-11 — Evaluate existing personas for `sdd-docs` reuse (DEC-033)

- **Task ID:** `T19-11`
- **Workstream:** D (Agent Personas)
- **Dependencies:** T19-10
- **Files:** `specs/decisions.md`
- **Goal:** Review `agents/sdd-snapshot-agent.yaml`, `agents/sdd-status-analyzer.yaml` (if present), `agents/git-workflows-runner.yaml`, and `agents/gh-workflows-runner.yaml` under the DEC-017 three-criterion framework and record a go/no-go verdict for T19-15.

**Verification:**
- `specs/decisions.md` DEC-033 section details the evaluation for all candidate personas and issues a verdict on the `sdd-docs-coordinator` need.

---

#### T19-12 — Update `specs/validation.md` with Phase 19 gates

- **Task ID:** `T19-12`
- **Workstream:** F (SDD Docs Phase 19)
- **Dependencies:** T19-09
- **Files:** `specs/validation.md`
- **Goal:** Configure validation gates table for Phase 19 deliverables.

**Verification:**
- `specs/validation.md` contains Phase 19 validation gates and evidence commands.

---

### Workstream A — SKILL.md Rewrite

---

#### T19-13 — Rewrite `sdd-docs/SKILL.md` (v1.18.1)

- **Task ID:** `T19-13`
- **Workstream:** A (SKILL.md Rewrite)
- **Dependencies:** T19-01, T19-02, T19-03
- **Files:** `sdd-docs/SKILL.md`
- **Goal:** Rewrite `sdd-docs/SKILL.md` to be concise (≤ 500 lines), referencing companion files, containing Companion Skills and Task Ordering Rule sections, with version set to `"1.18.1"`.

**Context & requirements:**
- Activate `skill-creator` before any edits (per DEC-007 and §7.5).
- Add a **Companion Skills** section listing `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner` with descriptions of when each is relevant.
- Add a **Task Ordering Rule** section stating that tasks generated for `tasks.md` must be ordered from fewest dependencies to most dependencies (topological/leveled BFS order), cross-referencing `sdd-docs/references/task-ordering-guide.md`.
- Cross-reference `sdd-docs/references/companion-skills.md` and `sdd-docs/references/troubleshooting.md`.
- Bump frontmatter `version` to `"1.18.1"`.

**Verification:**
- `wc -l sdd-docs/SKILL.md` ≤ 500.
- `grep -q "Companion Skills" sdd-docs/SKILL.md` passes.
- `grep -q "Task Ordering Rule" sdd-docs/SKILL.md` passes.
- `./scripts/ci-validate.sh` passes.

---

### Workstream E (continued) & D (continued)

---

#### T19-14 — Create `sdd-docs/evals/evals.json` (6 prompts)

- **Task ID:** `T19-14`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** T19-13
- **Files:** `sdd-docs/evals/evals.json`
- **Goal:** Author 6 execution-quality evaluation test cases for `sdd-docs` covering the core skill scenarios.

**Context & requirements:**
- Prompts must cover all six scenarios from the plan:
  1. Initialize a full `specs/` folder for a new project.
  2. Generate a `tasks.md` with tasks correctly ordered by dependency (least to most).
  3. Detect a circular dependency in a proposed task list and report an error.
  4. Perform a phase snapshot and rotate root files correctly.
  5. Invoke `git-workflows-runner` to commit the SDD snapshot.
  6. Refuse to rotate before the snapshot is complete.

**Verification:**
- `sdd-docs/evals/evals.json` exists and contains exactly 6 prompt entries.

---

#### T19-15 — Author `agents/sdd-docs-coordinator.yaml` (if DEC-033 warrants)

- **Task ID:** `T19-15`
- **Workstream:** D (Agent Personas)
- **Dependencies:** T19-11
- **Files:** `agents/sdd-docs-coordinator.yaml` (conditional)
- **Goal:** If DEC-033 concludes a dedicated `sdd-docs` orchestrator persona adds meaningful value, activate `persona-creator` and author the YAML with strict canonical output schema and hard boundaries; otherwise mark N/A.

**Verification:**
- If warranted: `agents/sdd-docs-coordinator.yaml` exists and passes `persona-creator` schema checks.
- If not warranted: Task marked N/A with rationale recorded in DEC-033.

**Status: N/A.** DEC-033 (Phase 19, [`specs/decisions.md §DEC-033`](decisions.md)) issued a No-go verdict. All four candidate personas (`sdd-snapshot-agent`, `sdd-status-analyzer`, `git-workflows-runner`, `gh-workflows-runner`) pass the DEC-017 three-criterion framework for direct reuse; a dedicated `sdd-docs-coordinator` intermediate persona is not warranted. No file created.

---

#### T19-16 — Update `scripts/ci-validate.sh` to include `sdd-docs`

- **Task ID:** `T19-16`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** T19-06, T19-08, T19-14
- **Files:** `scripts/ci-validate.sh`
- **Goal:** Include `sdd-docs` in the list of validated skills in `ci-validate.sh`.

**Verification:**
- `grep -q "sdd-docs" scripts/ci-validate.sh` passes.
- `./scripts/ci-validate.sh` passes.

---

#### T19-17 — Update `specs/spec-index.md` (SPEC-100 – SPEC-104)

- **Task ID:** `T19-17`
- **Workstream:** F (SDD Docs Phase 19)
- **Dependencies:** T19-01 – T19-16
- **Files:** `specs/spec-index.md`
- **Goal:** Register specifications SPEC-100 through SPEC-104 covering Phase 19 deliverables and mark them Implemented.

**Verification:**
- `grep -c "SPEC-10[0-4]" specs/spec-index.md` equals 5.
- All five rows show `Implemented`.

---

### T19-18 — Snapshot Phase 19 → `specs/phases/phase-19/` and cut `v1.18.1` release

- **Task ID:** `T19-18`
- **Workstream:** F (SDD Docs Phase 19)
- **Dependencies:** T19-01 through T19-17
- **Pre-condition:** `specs/phases/phase-18/` already exists ✅ (confirmed — no blocking action required).

**Steps:**
1. Activate `rotate-phase-sdd`. Copy `plan.md`, `tasks.md`, `validation.md`, and `notes.md` into `specs/phases/phase-19/`. Rotate root spec files to Phase 20 stubs.
2. Activate and execute the **`release-run`** skill workflow. This skill drives: version bump, `CHANGELOG.md` update, `release-notes/RELEASE_NOTES.md` generation, git tag, and GitHub release publish. Do **not** manually edit `CHANGELOG.md` or create `release-notes/RELEASE_NOTES.md` before `release-run` has been executed — those files are outputs of the skill, not manual prerequisites.
3. Confirm the release is visible on GitHub.

**Acceptance criteria:**
- `specs/phases/phase-19/` contains `plan.md`, `tasks.md`, `validation.md`, `notes.md`.
- `release-run` skill completed without errors.
- `git tag | grep -q "^v1.18.1$"` exits 0.
- `gh release view v1.18.1 --json tagName -q .tagName` returns `v1.18.1`.

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 19**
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
