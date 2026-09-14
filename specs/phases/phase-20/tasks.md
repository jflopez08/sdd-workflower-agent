# Current Tasks — SDD Workflow Skills

**Phase:** 20 — `sdd-plan-next-phase` Skill Enhancement

**Version:** v1.18.1 → v1.18.2

**Target Release:** `v1.18.2`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> At Phase 20 close, this file will be snapshotted to
> `specs/phases/phase-20/tasks.md` before root rotation.
>
> **Phase 19 tasks** are archived in [`specs/phases/phase-19/tasks.md`](phases/phase-19/tasks.md).

---

## Phase 20 — `sdd-plan-next-phase` Skill Enhancement

### Overview

Phase 20 enriches `sdd-plan-next-phase/SKILL.md` with supporting files and directories following the
`external-references/persona-creator/` pattern, adds companion skills cross-references (`git-workflows`,
`github-cli`, `git-workflows-runner`, `gh-workflows-runner`), and adds eval infrastructure so
`sdd-plan-next-phase` participates in the CI eval gate.

**Workstreams:**
- **A**: SKILL.md Rewrite — 1 task
- **B**: Reference Files — 3 tasks
- **C**: Templates — 2 tasks
- **D**: Agent Personas — 2 tasks
- **E**: Eval Infrastructure — 5 tasks
- **F**: SDD Docs Phase 20 — 6 tasks

### Task Index

Tasks are ordered by dependency depth: no-dependency tasks first, then tasks grouped by increasing
number of internal dependencies.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T20-01 | Create `sdd-plan-next-phase/references/companion-skills.md` | B | — | [x] |
| T20-02 | Create `sdd-plan-next-phase/references/phase-structure-guide.md` | B | — | [x] |
| T20-03 | Create `sdd-plan-next-phase/references/troubleshooting.md` | B | — | [x] |
| T20-04 | Create `sdd-plan-next-phase/templates/phase-section.md` | C | — | [x] |
| T20-05 | Create `sdd-plan-next-phase/templates/exit-criteria-checklist.md` | C | — | [x] |
| T20-06 | Create `sdd-plan-next-phase/evals/train.json` (≥ 20 entries) | E | — | [x] |
| T20-07 | Copy shared `eval-viewer/` pattern into `sdd-plan-next-phase/eval-viewer/` | E | — | [x] |
| T20-08 | Create `sdd-plan-next-phase/scripts/validate_skill.py` | E | — | [x] |
| T20-09 | Update `specs/tasks.md` (this file) | F | — | [x] |
| T20-10 | Record DEC-034 in `specs/decisions.md` | F | — | [x] |
| T20-11 | Evaluate existing personas for `sdd-plan-next-phase` reuse (DEC-034) | D | T20-10 | [x] |
| T20-12 | Update `specs/validation.md` with Phase 20 gates | F | T20-09 | [x] |
| T20-13 | Rewrite `sdd-plan-next-phase/SKILL.md` (v1.18.2) | A | T20-01, T20-02, T20-03 | [x] |
| T20-14 | Create `sdd-plan-next-phase/evals/evals.json` (6 prompts) | E | T20-13 | [x] |
| T20-15 | Author `agents/sdd-plan-next-phase-drafter.yaml` (if DEC-034 warrants) | D | T20-11 | [N/A] |
| T20-16 | Update `scripts/ci-validate.sh` to include `sdd-plan-next-phase` | E | T20-06, T20-08, T20-14 | [x] |
| T20-17 | Update `specs/spec-index.md` (SPEC-105 – SPEC-109) | F | T20-01 – T20-16 | [x] |
| T20-18 | Snapshot Phase 20 → `specs/phases/phase-20/` and cut `v1.18.2` release | F | T20-01 – T20-17 | [ ] |

---

## Detailed Task Specifications

### Workstream B — Reference Files

---

#### T20-01 — Create `sdd-plan-next-phase/references/companion-skills.md`

- **Task ID:** `T20-01`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `sdd-plan-next-phase/references/companion-skills.md`
- **Goal:** Provide a concise catalogue of companion skills and personas relevant to plan-next-phase workflows.

**Context & requirements:**
- Document four entries: `git-workflows` (branching and commit conventions for `plan.md` changes),
  `github-cli` (PR creation for `plan.md` phase additions and CI status checks), `git-workflows-runner`
  (local Git delegate subagent for committing updated `plan.md`), and `gh-workflows-runner`
  (GitHub remote ops delegate subagent for pushing and opening PRs).
- For each entry include: when it is relevant to plan-next-phase workflows and at least one example
  invocation pattern.

**Verification:**
- File exists at `sdd-plan-next-phase/references/companion-skills.md`.
- Lists all four entries (`git-workflows`, `github-cli`, `git-workflows-runner`, `gh-workflows-runner`)
  with usage triggers and invocation examples.

---

#### T20-02 — Create `sdd-plan-next-phase/references/phase-structure-guide.md`

- **Task ID:** `T20-02`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `sdd-plan-next-phase/references/phase-structure-guide.md`
- **Goal:** Provide the authoritative guide to the required phase section structure inside `plan.md`.

**Context & requirements:**
- Document all mandatory headings: Objectives, Deliverables, Non-Goals, Dependencies, and Exit Criteria.
- Describe what belongs in each heading: what to include, common omissions, and quality checklist.
- Provide a quality checklist that can be checked before finalising a new phase section.
- Include at least one example of a well-formed phase section excerpt illustrating correct usage.

**Verification:**
- File exists at `sdd-plan-next-phase/references/phase-structure-guide.md`.
- Content covers all five mandatory headings with guidance and a quality checklist.

---

#### T20-03 — Create `sdd-plan-next-phase/references/troubleshooting.md`

- **Task ID:** `T20-03`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `sdd-plan-next-phase/references/troubleshooting.md`
- **Goal:** Document common `sdd-plan-next-phase` failure modes, diagnostic steps, and remediation paths.

**Context & requirements:**
- Address the following failure modes: `plan.md` not found, current phase exit criteria incomplete,
  deferred tasks missing from next phase, conflicting version numbers between `plan.md` and `VERSION`
  file.
- Provide clear diagnostic steps and remediation actions for each failure mode.

**Verification:**
- File exists at `sdd-plan-next-phase/references/troubleshooting.md`.
- Contains diagnostic steps for all 4 failure modes.

---

### Workstream C — Templates

---

#### T20-04 — Create `sdd-plan-next-phase/templates/phase-section.md`

- **Task ID:** `T20-04`
- **Workstream:** C (Templates)
- **Dependencies:** None
- **Files:** `sdd-plan-next-phase/templates/phase-section.md`
- **Goal:** Provide an annotated template for a complete `plan.md` phase section with all required
  headings and inline guidance.

**Context & requirements:**
- Include all five required headings (Objectives, Deliverables, Non-Goals, Dependencies, Exit Criteria)
  with inline comments explaining what each field should contain.
- Use placeholder text to demonstrate the expected level of detail per field.
- Inline notes should distinguish "do / don't" guidance for common authoring mistakes.

**Verification:**
- File exists at `sdd-plan-next-phase/templates/phase-section.md`.
- Template includes all five required headings with inline guidance comments.

---

#### T20-05 — Create `sdd-plan-next-phase/templates/exit-criteria-checklist.md`

- **Task ID:** `T20-05`
- **Workstream:** C (Templates)
- **Dependencies:** None
- **Files:** `sdd-plan-next-phase/templates/exit-criteria-checklist.md`
- **Goal:** Provide a standard template for the Exit Criteria block in a `plan.md` phase section.

**Context & requirements:**
- Use checkbox format (`- [ ]` items) for each criterion.
- Demonstrate traceability back to deliverables and spec IDs (e.g., reference `SPEC-xxx` and
  workstream deliverable labels like `A1`, `B2`).
- Include merge-readiness gates (CI passing, docs updated, no secrets in logs).
- Include placeholder prompts guiding what evidence commands to provide for each criterion.

**Verification:**
- File exists at `sdd-plan-next-phase/templates/exit-criteria-checklist.md`.
- Includes checkbox format, traceability examples, and merge-readiness gates.

---

### Workstream E — Eval Infrastructure

---

#### T20-06 — Create `sdd-plan-next-phase/evals/train.json` (≥ 20 entries)

- **Task ID:** `T20-06`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** None
- **Files:** `sdd-plan-next-phase/evals/train.json`
- **Goal:** Build a trigger-training evaluation dataset for `sdd-plan-next-phase` with at least 20
  diverse prompt examples covering plan-next-phase vocabulary.

**Verification:**
- File exists at `sdd-plan-next-phase/evals/train.json`.
- `python3 -c "import json; data=json.load(open('sdd-plan-next-phase/evals/train.json')); assert len(data) >= 20"` passes.

---

#### T20-07 — Copy shared `eval-viewer/` pattern into `sdd-plan-next-phase/eval-viewer/`

- **Task ID:** `T20-07`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** None
- **Files:** `sdd-plan-next-phase/eval-viewer/index.html`, `sdd-plan-next-phase/eval-viewer/viewer.js`, etc.
- **Goal:** Stand up the local web-based eval result viewer for `sdd-plan-next-phase`.

**Verification:**
- Directory `sdd-plan-next-phase/eval-viewer` exists and contains viewer files mirroring the shared pattern.

---

#### T20-08 — Create `sdd-plan-next-phase/scripts/validate_skill.py`

- **Task ID:** `T20-08`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** None
- **Files:** `sdd-plan-next-phase/scripts/validate_skill.py`
- **Goal:** Create a self-contained skill validator for `sdd-plan-next-phase` verifying frontmatter,
  line count (≤ 500 lines), reference links, and eval file syntax.

**Verification:**
- File exists at `sdd-plan-next-phase/scripts/validate_skill.py`.
- `python3 sdd-plan-next-phase/scripts/validate_skill.py` executes and passes.

---

### Workstream F — SDD Docs Phase 20

---

#### T20-09 — Update `specs/tasks.md` (this file)

- **Task ID:** `T20-09`
- **Workstream:** F (SDD Docs Phase 20)
- **Dependencies:** None
- **Files:** `specs/tasks.md`
- **Goal:** Initialize `specs/tasks.md` with complete Phase 20 task table and detailed specifications.

**Verification:**
- `specs/tasks.md` contains T20-01 through T20-18.

---

#### T20-10 — Record DEC-034 in `specs/decisions.md`

- **Task ID:** `T20-10`
- **Workstream:** F (SDD Docs Phase 20)
- **Dependencies:** None
- **Files:** `specs/decisions.md`
- **Goal:** Record architecture decision DEC-034 evaluating agent persona reuse and determining the
  necessity of a dedicated `sdd-plan-next-phase` drafter persona.

**Verification:**
- `specs/decisions.md` contains DEC-034 heading and content.

---

#### T20-11 — Evaluate existing personas for `sdd-plan-next-phase` reuse (DEC-034)

- **Task ID:** `T20-11`
- **Workstream:** D (Agent Personas)
- **Dependencies:** T20-10
- **Files:** `specs/decisions.md`
- **Goal:** Review `agents/git-workflows-runner.yaml` and `agents/gh-workflows-runner.yaml` (and any
  other relevant personas) under the DEC-017 three-criterion framework and record a go/no-go verdict
  for T20-15.

**Verification:**
- `specs/decisions.md` DEC-034 section details the evaluation for all candidate personas and issues
  a verdict on the `sdd-plan-next-phase-drafter` need.

---

#### T20-12 — Update `specs/validation.md` with Phase 20 gates

- **Task ID:** `T20-12`
- **Workstream:** F (SDD Docs Phase 20)
- **Dependencies:** T20-09
- **Files:** `specs/validation.md`
- **Goal:** Configure validation gates table for Phase 20 deliverables.

**Verification:**
- `specs/validation.md` contains Phase 20 validation gates and evidence commands.

---

### Workstream A — SKILL.md Rewrite

---

#### T20-13 — Rewrite `sdd-plan-next-phase/SKILL.md` (v1.18.2)

- **Task ID:** `T20-13`
- **Workstream:** A (SKILL.md Rewrite)
- **Dependencies:** T20-01, T20-02, T20-03
- **Files:** `sdd-plan-next-phase/SKILL.md`
- **Goal:** Rewrite `sdd-plan-next-phase/SKILL.md` to be concise (≤ 500 lines), referencing companion
  files, containing a Companion Skills section, with version set to `"1.18.2"`.

**Context & requirements:**
- Activate `skill-creator` before any edits (per DEC-007 and §7.5).
- Add a **Companion Skills** section listing:
  - `git-workflows` — branching and commit conventions for `plan.md` changes.
  - `github-cli` — PR creation for `plan.md` phase additions and CI status checks.
  - `git-workflows-runner` — local Git delegate subagent for committing updated `plan.md`.
  - `gh-workflows-runner` — GitHub remote ops delegate subagent for pushing and opening PRs.
- Cross-reference `sdd-plan-next-phase/references/companion-skills.md`,
  `sdd-plan-next-phase/references/phase-structure-guide.md`, and
  `sdd-plan-next-phase/references/troubleshooting.md`.
- Bump frontmatter `version` to `"1.18.2"`.

**Verification:**
- `wc -l sdd-plan-next-phase/SKILL.md` ≤ 500.
- `grep -q "Companion Skills" sdd-plan-next-phase/SKILL.md` passes.
- `./scripts/ci-validate.sh` passes.

---

### Workstream E (continued) & D (continued)

---

#### T20-14 — Create `sdd-plan-next-phase/evals/evals.json` (6 prompts)

- **Task ID:** `T20-14`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** T20-13
- **Files:** `sdd-plan-next-phase/evals/evals.json`
- **Goal:** Author 6 execution-quality evaluation test cases for `sdd-plan-next-phase` covering the
  core skill scenarios.

**Context & requirements:**
- Prompts must cover all six scenarios from the plan:
  1. Draft a complete phase section for Phase N+1 given a completed Phase N.
  2. Carry forward all open deferred tasks from the previous phase.
  3. Refuse to draft when Phase N exit criteria are still incomplete.
  4. Produce a phase section with all required headings present.
  5. Delegate the `plan.md` commit to `git-workflows-runner`.
  6. Increment the version number correctly in the new phase header.

**Verification:**
- `sdd-plan-next-phase/evals/evals.json` exists and contains exactly 6 prompt entries.

---

#### T20-15 — Author `agents/sdd-plan-next-phase-drafter.yaml` (if DEC-034 warrants)

- **Task ID:** `T20-15`
- **Workstream:** D (Agent Personas)
- **Dependencies:** T20-11
- **Files:** `agents/sdd-plan-next-phase-drafter.yaml` (conditional)
- **Goal:** If DEC-034 concludes a dedicated plan-phase-drafter persona adds meaningful value,
  activate `persona-creator` and author the YAML with strict canonical output schema and hard
  boundaries; otherwise mark N/A.

**Verification:**
- If warranted: `agents/sdd-plan-next-phase-drafter.yaml` exists and passes `persona-creator`
  schema checks.
- If not warranted: Task marked N/A with rationale recorded in DEC-034.

---

#### T20-16 — Update `scripts/ci-validate.sh` to include `sdd-plan-next-phase`

- **Task ID:** `T20-16`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** T20-06, T20-08, T20-14
- **Files:** `scripts/ci-validate.sh`
- **Goal:** Include `sdd-plan-next-phase` in the list of validated skills in `ci-validate.sh`.

**Verification:**
- `grep -q "sdd-plan-next-phase" scripts/ci-validate.sh` passes.
- `./scripts/ci-validate.sh` passes.

---

#### T20-17 — Update `specs/spec-index.md` (SPEC-105 – SPEC-109)

- **Task ID:** `T20-17`
- **Workstream:** F (SDD Docs Phase 20)
- **Dependencies:** T20-01 – T20-16
- **Files:** `specs/spec-index.md`
- **Goal:** Register specifications SPEC-105 through SPEC-109 covering Phase 20 deliverables and
  mark them Implemented.

**Verification:**
- `grep -c "SPEC-10[5-9]" specs/spec-index.md` equals 5.
- All five rows show `Implemented`.

---

### T20-18 — Snapshot Phase 20 → `specs/phases/phase-20/` and cut `v1.18.2` release

- **Task ID:** `T20-18`
- **Workstream:** F (SDD Docs Phase 20)
- **Dependencies:** T20-01 through T20-17
- **Pre-condition:** `specs/phases/phase-19/` already exists ✅ (confirmed — no blocking action required).

**Steps:**
1. Activate `rotate-phase-sdd`. Copy `plan.md`, `tasks.md`, `validation.md`, and `notes.md` into
   `specs/phases/phase-20/`. Rotate root spec files to Phase 21 stubs.
2. Activate and execute the **`release-run`** skill workflow. This skill drives: version bump,
   `CHANGELOG.md` update, `release-notes/RELEASE_NOTES.md` generation, git tag, and GitHub release
   publish. Do **not** manually edit `CHANGELOG.md` or create `release-notes/RELEASE_NOTES.md`
   before `release-run` has been executed — those files are outputs of the skill, not manual prerequisites.
3. Confirm the release is visible on GitHub.

**Acceptance criteria:**
- `specs/phases/phase-20/` contains `plan.md`, `tasks.md`, `validation.md`, `notes.md`.
- `release-run` skill completed without errors.
- `git tag | grep -q "^v1.18.2$"` exits 0.
- `gh release view v1.18.2 --json tagName -q .tagName` returns `v1.18.2`.

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 20**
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
