# Current Tasks — SDD Workflow Skills

**Phase:** 22 — `sdd-validate` Skill Enhancement

**Version:** v1.18.3 → v1.18.4

**Target Release:** `v1.18.4`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> At Phase 22 close, this file will be snapshotted to
> `specs/phases/phase-22/tasks.md` before root rotation.
>
> **Phase 21 tasks** are archived in [`specs/phases/phase-21/tasks.md`](phases/phase-21/tasks.md).

---

## Phase 22 — `sdd-validate` Skill Enhancement

### Overview

Phase 22 enriches `sdd-validate/SKILL.md` with supporting files and directories following the
`external-references/persona-creator/` pattern, adds a **Companion Skills** section
(`git-workflows`, `github-cli`, `git-workflows-runner`, `gh-workflows-runner`), adds normative
reference files (companion-skills, validation-rules, troubleshooting), structured templates
(validation-report, fix-checklist), and eval infrastructure so `sdd-validate` participates in
the CI eval gate.

**Workstreams:**
- **A**: SKILL.md Rewrite — 1 task
- **B**: Reference Files — 3 tasks
- **C**: Templates — 2 tasks
- **D**: Agent Personas — 2 tasks
- **E**: Eval Infrastructure — 5 tasks
- **F**: SDD Docs Phase 22 — 6 tasks

### Task Index

Tasks are ordered by dependency depth: no-dependency tasks first, then tasks grouped by increasing
number of internal dependencies.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T22-01 | Create `sdd-validate/references/companion-skills.md` | B | — | [x] |
| T22-02 | Create `sdd-validate/references/validation-rules.md` | B | — | [x] |
| T22-03 | Create `sdd-validate/references/troubleshooting.md` | B | — | [x] |
| T22-04 | Create `sdd-validate/templates/validation-report.md` | C | — | [x] |
| T22-05 | Create `sdd-validate/templates/fix-checklist.md` | C | — | [x] |
| T22-06 | Create `sdd-validate/evals/train.json` (≥ 20 entries) | E | — | [x] |
| T22-07 | Copy shared `eval-viewer/` pattern into `sdd-validate/eval-viewer/` | E | — | [x] |
| T22-08 | Create `sdd-validate/scripts/validate_skill.py` | E | — | [x] |
| T22-09 | Update `specs/tasks.md` (this file) | F | — | [x] <!-- self-completing: authoring this file is the task --> |
| T22-10 | Record DEC-036 in `specs/decisions.md` | F | — | [x] |
| T22-11 | Evaluate existing personas for `sdd-validate` reuse (DEC-036) | D | T22-10 | [x] |
| T22-12 | Update `specs/validation.md` with Phase 22 gates | F | T22-09 | [x] |
| T22-13 | Rewrite `sdd-validate/SKILL.md` (v1.18.4) | A | T22-01, T22-02, T22-03 | [x] |
| T22-14 | Create `sdd-validate/evals/evals.json` (6 prompts) | E | T22-13 | [x] |
| T22-15 | Author new validation-reporter persona (if DEC-036 warrants) | D | T22-11 | [N/A] |
| T22-16 | Update `scripts/ci-validate.sh` to include `sdd-validate` | E | T22-06, T22-08, T22-14 | [x] |
| T22-17 | Update `specs/spec-index.md` (SPEC-115 – SPEC-119) | F | T22-01 – T22-16 | [x] |
| T22-18 | Snapshot Phase 22 → `specs/phases/phase-22/` and cut `v1.18.4` release | F | T22-01 – T22-17 | [x] |

---

## Detailed Task Specifications

### Workstream B — Reference Files

---

#### T22-01 — Create `sdd-validate/references/companion-skills.md`

- **Task ID:** `T22-01`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `sdd-validate/references/companion-skills.md`
- **Goal:** Provide a concise catalogue of companion skills and personas relevant to
  sdd-validate workflows.

**Context & requirements:**
- Document four entries: `git-workflows` (commit conventions for doc-fix commits following a
  validation failure), `github-cli` (checking CI status as part of merge-readiness validation),
  `git-workflows-runner` (local Git delegate subagent for committing doc fixes after a validation
  run), and `gh-workflows-runner` (GitHub remote ops delegate subagent for pushing and opening PRs).
- For each entry include: when it is relevant to sdd-validate workflows and at least one example
  invocation pattern.

**Verification:**
- File exists at `sdd-validate/references/companion-skills.md`.
- Lists all four entries (`git-workflows`, `github-cli`, `git-workflows-runner`,
  `gh-workflows-runner`) with usage triggers and invocation examples.

---

#### T22-02 — Create `sdd-validate/references/validation-rules.md`

- **Task ID:** `T22-02`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `sdd-validate/references/validation-rules.md`
- **Goal:** Provide the normative listing of all structural validation rules applied to each SDD
  document, mapped to the corresponding `constitution.md` rule.

**Context & requirements:**
- Cover all five SDD documents: `requirements.md`, `plan.md`, `tasks.md`, `validation.md`,
  `constitution.md`.
- For each document, list rules covering: required sections, required field presence, rotation
  policy checks, and exit-criteria completeness checks.
- Each rule entry must include: rule ID, document, check description, and the corresponding
  `constitution.md` section.
- Use a consistent rule-ID scheme (e.g., `VR-REQ-01`, `VR-PLAN-01`, `VR-TASKS-01`, etc.).

**Verification:**
- File exists at `sdd-validate/references/validation-rules.md`.
- Contains rule entries for all five SDD documents with rule IDs and `constitution.md` mappings.

---

#### T22-03 — Create `sdd-validate/references/troubleshooting.md`

- **Task ID:** `T22-03`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `sdd-validate/references/troubleshooting.md`
- **Goal:** Document common `sdd-validate` failure modes, diagnostic steps, and remediation paths.

**Context & requirements:**
- Address the following failure modes: `constitution.md` not found, unknown document type,
  rule-match false positive, partial `specs/` folder (missing documents), validation run on a
  snapshot folder instead of root.
- Provide clear diagnostic steps and remediation actions for each failure mode.

**Verification:**
- File exists at `sdd-validate/references/troubleshooting.md`.
- Contains diagnostic steps for all 5 failure modes.

---

### Workstream C — Templates

---

#### T22-04 — Create `sdd-validate/templates/validation-report.md`

- **Task ID:** `T22-04`
- **Workstream:** C (Templates)
- **Dependencies:** None
- **Files:** `sdd-validate/templates/validation-report.md`
- **Goal:** Provide a structured template for the validation output with per-document results,
  rule IDs, statuses, finding descriptions, and recommended fixes.

**Context & requirements:**
- Include columns: document, rule ID, status (✅ / ⚠️ / ❌), finding description, and
  recommended fix.
- Add a summary section at the top: total findings, count by status, and overall pass/fail verdict.
- Use placeholder text and inline comments to guide correct authoring.
- The template must be compatible with the structured report format referenced in `sdd-validate/SKILL.md`.

**Verification:**
- File exists at `sdd-validate/templates/validation-report.md`.
- Template includes all required columns (document, rule ID, status, finding, fix) and a summary
  section.

---

#### T22-05 — Create `sdd-validate/templates/fix-checklist.md`

- **Task ID:** `T22-05`
- **Workstream:** C (Templates)
- **Dependencies:** None
- **Files:** `sdd-validate/templates/fix-checklist.md`
- **Goal:** Provide a template for tracking validation findings to resolution with one row per
  ❌ or ⚠️ finding.

**Context & requirements:**
- Include columns: finding ID, document, rule, fix applied, and verification.
- Designed to be filled in after a validation run to track remediation progress until all
  findings are resolved.
- Use placeholder rows and inline guidance comments.

**Verification:**
- File exists at `sdd-validate/templates/fix-checklist.md`.
- Template includes all five columns (finding ID, document, rule, fix applied, verification)
  with placeholder rows.

---

### Workstream E — Eval Infrastructure

---

#### T22-06 — Create `sdd-validate/evals/train.json` (≥ 20 entries)

- **Task ID:** `T22-06`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** None
- **Files:** `sdd-validate/evals/train.json`
- **Goal:** Build a trigger-training evaluation dataset for `sdd-validate` with at least
  20 diverse prompt examples covering sdd-validate vocabulary.

**Verification:**
- File exists at `sdd-validate/evals/train.json`.
- `python3 -c "import json; data=json.load(open('sdd-validate/evals/train.json')); assert len(data) >= 20"` passes.

---

#### T22-07 — Copy shared `eval-viewer/` pattern into `sdd-validate/eval-viewer/`

- **Task ID:** `T22-07`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** None
- **Files:** `sdd-validate/eval-viewer/index.html`, `sdd-validate/eval-viewer/viewer.js`, etc.
- **Goal:** Stand up the local web-based eval result viewer for `sdd-validate`.

**Verification:**
- Directory `sdd-validate/eval-viewer` exists and contains viewer files mirroring the
  shared pattern.

---

#### T22-08 — Create `sdd-validate/scripts/validate_skill.py`

- **Task ID:** `T22-08`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** None
- **Files:** `sdd-validate/scripts/validate_skill.py`
- **Goal:** Create a self-contained skill validator for `sdd-validate` verifying frontmatter,
  line count (≤ 500 lines), reference links, and eval file syntax.

**Verification:**
- File exists at `sdd-validate/scripts/validate_skill.py`.
- `python3 sdd-validate/scripts/validate_skill.py` executes and passes.

---

### Workstream F — SDD Docs Phase 22

---

#### T22-09 — Update `specs/tasks.md` (this file)

- **Task ID:** `T22-09`
- **Workstream:** F (SDD Docs Phase 22)
- **Dependencies:** None
- **Files:** `specs/tasks.md`
- **Goal:** Initialize `specs/tasks.md` with complete Phase 22 task table and detailed specifications.

**Verification:**
- `specs/tasks.md` contains T22-01 through T22-18.

---

#### T22-10 — Record DEC-036 in `specs/decisions.md`

- **Task ID:** `T22-10`
- **Workstream:** F (SDD Docs Phase 22)
- **Dependencies:** None
- **Files:** `specs/decisions.md`
- **Goal:** Record architecture decision DEC-036 evaluating agent persona reuse and determining
  the necessity of a dedicated validation-reporter persona for the `sdd-validate` workflow.

**Verification:**
- `specs/decisions.md` contains DEC-036 heading and content.

---

#### T22-11 — Evaluate existing personas for `sdd-validate` reuse (DEC-036)

- **Task ID:** `T22-11`
- **Workstream:** D (Agent Personas)
- **Dependencies:** T22-10
- **Files:** `specs/decisions.md`
- **Goal:** Review `agents/git-workflows-runner.yaml` and other relevant personas under the
  DEC-017 three-criterion framework and record a go/no-go verdict for T22-15.

**Context & requirements:**
- Specifically assess whether `agents/git-workflows-runner.yaml` could commit doc fixes after
  a validation run without a dedicated validation-reporter persona.
- Apply the DEC-017 three-criterion framework: distinct role, distinct tool set, distinct
  output schema.
- Record the evaluation and verdict in the DEC-036 section of `specs/decisions.md`.

**Verification:**
- `specs/decisions.md` DEC-036 section details the evaluation for all candidate personas and
  issues a verdict on the `sdd-validate` validation-reporter persona need.

---

#### T22-12 — Update `specs/validation.md` with Phase 22 gates

- **Task ID:** `T22-12`
- **Workstream:** F (SDD Docs Phase 22)
- **Dependencies:** T22-09
- **Files:** `specs/validation.md`
- **Goal:** Configure validation gates table for Phase 22 deliverables.

**Verification:**
- `specs/validation.md` contains Phase 22 validation gates and evidence commands.

---

### Workstream A — SKILL.md Rewrite

---

#### T22-13 — Rewrite `sdd-validate/SKILL.md` (v1.18.4)

- **Task ID:** `T22-13`
- **Workstream:** A (SKILL.md Rewrite)
- **Dependencies:** T22-01, T22-02, T22-03
- **Files:** `sdd-validate/SKILL.md`
- **Goal:** Rewrite `sdd-validate/SKILL.md` to be concise (≤ 500 lines), referencing companion
  files, containing a **Companion Skills** section, with version set to `"1.18.4"`.

**Context & requirements:**
- Activate `skill-creator` before any edits (per DEC-007 and §7.5).
- Add a **Companion Skills** section listing:
  - `git-workflows` — commit conventions for doc-fix commits following a validation failure.
  - `github-cli` — checking CI status as part of merge-readiness validation.
  - `git-workflows-runner` — local Git delegate subagent for committing doc fixes.
  - `gh-workflows-runner` — GitHub remote ops delegate subagent for pushing and opening PRs.
- Cross-reference `sdd-validate/references/companion-skills.md`,
  `sdd-validate/references/validation-rules.md`, and
  `sdd-validate/references/troubleshooting.md`.
- Bump frontmatter `version` to `"1.18.4"`.

**Verification:**
- `wc -l sdd-validate/SKILL.md` ≤ 500.
- `grep -q "Companion Skills" sdd-validate/SKILL.md` passes.
- `./scripts/ci-validate.sh` passes.

---

### Workstream E (continued) & D (continued)

---

#### T22-14 — Create `sdd-validate/evals/evals.json` (6 prompts)

- **Task ID:** `T22-14`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** T22-13
- **Files:** `sdd-validate/evals/evals.json`
- **Goal:** Author 6 execution-quality evaluation test cases for `sdd-validate` covering the
  core skill scenarios.

**Context & requirements:**
- Prompts must cover all six scenarios from the plan:
  1. Validate a fully correct `specs/` folder and report no findings.
  2. Detect a missing required section in `requirements.md` and report with rule ID.
  3. Detect a `tasks.md` that has not been rotated when the phase is marked complete.
  4. Detect a `constitution.md` violation and recommend the correct fix.
  5. Produce a structured validation report in the template format.
  6. Refuse to validate when `constitution.md` is missing.

**Verification:**
- `sdd-validate/evals/evals.json` exists and contains exactly 6 prompt entries.

---

#### T22-15 — Author new validation-reporter persona (if DEC-036 warrants)

- **Task ID:** `T22-15`
- **Workstream:** D (Agent Personas)
- **Dependencies:** T22-11
- **Files:** `agents/sdd-validate-reporter.yaml` (conditional)
- **Goal:** If DEC-036 concludes a dedicated validation-reporter persona adds meaningful value,
  activate `persona-creator` and author the YAML with strict canonical output schema and hard
  boundaries; otherwise mark N/A.

**Status: N/A** — DEC-036 concluded no-go on a dedicated validation-reporter persona (fails all
three DEC-017 criteria). Rationale recorded in `specs/decisions.md` § DEC-036.

**Verification:**
- If warranted: `agents/sdd-validate-reporter.yaml` exists and passes `persona-creator`
  schema checks.
- If not warranted: Task marked N/A with rationale recorded in DEC-036. ✅ **Done — N/A verdict
  confirmed by DEC-036.**

---

#### T22-16 — Update `scripts/ci-validate.sh` to include `sdd-validate`

- **Task ID:** `T22-16`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** T22-06, T22-08, T22-14
- **Files:** `scripts/ci-validate.sh`
- **Goal:** Include `sdd-validate` in the list of validated skills in `ci-validate.sh`.

**Verification:**
- `grep -q "sdd-validate" scripts/ci-validate.sh` passes.
- `./scripts/ci-validate.sh` passes.

---

#### T22-17 — Update `specs/spec-index.md` (SPEC-115 – SPEC-119)

- **Task ID:** `T22-17`
- **Workstream:** F (SDD Docs Phase 22)
- **Dependencies:** T22-01 – T22-16
- **Files:** `specs/spec-index.md`
- **Goal:** Mark specifications SPEC-115 through SPEC-119 as Implemented now that Phase 22
  deliverables are complete.

**Verification:**
- `grep -c "SPEC-11[5-9]" specs/spec-index.md` equals 5.
- All five rows show `Implemented`.

---

### T22-18 — Snapshot Phase 22 → `specs/phases/phase-22/` and cut `v1.18.4` release

- **Task ID:** `T22-18`
- **Workstream:** F (SDD Docs Phase 22)
- **Dependencies:** T22-01 through T22-17
- **Pre-condition:** `specs/phases/phase-21/` already exists ✅ (confirmed — no blocking action required).

**Steps:**
1. Activate `rotate-phase-sdd`. Copy `plan.md`, `tasks.md`, `validation.md`, and `notes.md` into
   `specs/phases/phase-22/`. Rotate root spec files to Phase 23 stubs.
2. Activate and execute the **`release-run`** skill workflow. This skill drives: version bump,
   `CHANGELOG.md` update, `release-notes/RELEASE_NOTES.md` generation, git tag, and GitHub release
   publish. Do **not** manually edit `CHANGELOG.md` or create `release-notes/RELEASE_NOTES.md`
   before `release-run` has been executed — those files are outputs of the skill, not manual prerequisites.
3. Confirm the release is visible on GitHub.

**Acceptance criteria:**
- `specs/phases/phase-22/` contains `plan.md`, `tasks.md`, `validation.md`, `notes.md`.
- `release-run` skill completed without errors.
- `git tag | grep -q "^v1.18.4$"` exits 0.
- `gh release view v1.18.4 --json tagName -q .tagName` returns `v1.18.4`.

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 22**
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
