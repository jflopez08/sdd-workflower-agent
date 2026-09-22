# Current Tasks — SDD Workflow Skills

**Phase:** 24 — `rotate-phase-sdd` → `sdd-rotate-phase` Rename & Enhancement

**Version:** v1.18.5 → v1.18.6

**Target Release:** `v1.18.6`

**Status:** 🔵 In Progress

---

> **Lifecycle notice**
>
> At Phase 24 close, this file will be snapshotted to
> `specs/phases/phase-24/tasks.md` before root rotation.
>
> **Phase 23 tasks** are archived in [`specs/phases/phase-23/tasks.md`](phases/phase-23/tasks.md).

---

## Phase 24 — `rotate-phase-sdd` → `sdd-rotate-phase` Rename & Enhancement

### Overview

Phase 24 renames `rotate-phase-sdd/` to `sdd-rotate-phase/`, updates all repository cross-references,
and enriches the renamed skill using the `external-references/persona-creator/` pattern. It adds a
**Companion Skills** section, normative reference files (including a plan snapshot and trimming guide),
structured templates, persona reuse evaluation, and eval infrastructure so `sdd-rotate-phase`
participates in the CI eval gate. The phase also codifies the canonical phase plan snapshot format
(matching `specs/phases/phase-17/plan.md`) and the root `specs/plan.md` trimming rule for completed
phases.

**Workstreams:**
- **A**: Rename — 2 tasks
- **B**: SKILL.md Rewrite — 3 tasks
- **C**: Reference Files — 4 tasks
- **D**: Templates — 3 tasks
- **E**: Agent Personas — 2 tasks
- **F**: Eval Infrastructure — 5 tasks
- **G**: SDD Docs Phase 24 — 4 tasks

### Task Index

Tasks are ordered by dependency depth: no-dependency tasks first, then tasks grouped by increasing
number of internal dependencies.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T24-01 | Update `specs/tasks.md` (this file) | G | — | [x] <!-- self-completing: authoring this file is the task --> |
| T24-02 | Record DEC-039 rename decision | A | — | [x] |
| T24-03 | Evaluate personas and record DEC-040 | E | — | [x] |
| T24-04 | Update `specs/validation.md` with Phase 24 gates | G | T24-01 | [x] |
| T24-05 | Rename `rotate-phase-sdd/` to `sdd-rotate-phase/` and update cross-references | A | T24-02 | [x] |
| T24-06 | Create `sdd-rotate-phase/references/companion-skills.md` | C | T24-05 | [x] |
| T24-07 | Create `sdd-rotate-phase/references/rotation-checklist.md` | C | T24-05 | [x] |
| T24-08 | Create `sdd-rotate-phase/references/troubleshooting.md` | C | T24-05 | [x] |
| T24-09 | Create `sdd-rotate-phase/references/plan-md-trimming-guide.md` | C | T24-05 | [x] |
| T24-10 | Create `sdd-rotate-phase/templates/rotation-commit-message.md` | D | T24-05 | [x] |
| T24-11 | Create `sdd-rotate-phase/templates/phase-snapshot-manifest.md` | D | T24-05 | [x] |
| T24-12 | Create `sdd-rotate-phase/templates/plan-snapshot.md` | D | T24-05 | [x] |
| T24-13 | Create `sdd-rotate-phase/evals/train.json` (≥ 20 entries) | F | T24-05 | [x] |
| T24-14 | Copy shared eval viewer into `sdd-rotate-phase/eval-viewer/` | F | T24-05 | [x] |
| T24-15 | Create or migrate `sdd-rotate-phase/scripts/validate_skill.py` | F | T24-05 | [x] |
| T24-16 | Rewrite `sdd-rotate-phase/SKILL.md` (v1.18.6) | B | T24-05 – T24-12 | [x] |
| T24-17 | Create `sdd-rotate-phase/evals/evals.json` (6 prompts) | F | T24-16 | [x] |
| T24-18 | Author a phase-rotation persona if DEC-040 warrants | E | T24-03, T24-05 | [N/A] |
| T24-19 | Update `scripts/ci-validate.sh` for `sdd-rotate-phase` | F | T24-13, T24-15, T24-17 | [x] |
| T24-20 | Update `specs/spec-index.md` (SPEC-125–SPEC-129 and SPEC-002) | G | T24-05 – T24-19 | [x] |
| T24-21 | Snapshot Phase 24 and cut `v1.18.6` release | G | T24-01 – T24-20 | [ ] |

---

## Detailed Task Specifications

### Workstream G — SDD Docs Phase 24

---

#### T24-01 — Update `specs/tasks.md` (this file)

- **Task ID:** `T24-01`
- **Workstream:** G (SDD Docs Phase 24)
- **Dependencies:** None
- **Files:** `specs/tasks.md`
- **Goal:** Initialize `specs/tasks.md` with the complete Phase 24 task index and detailed task
  specifications.

**Verification:**
- `specs/tasks.md` contains T24-01 through T24-21.
- The phase, version transition, target release, workstreams, and dependencies match Phase 24 in
  `specs/plan.md`.

---

### Workstream A — Rename

---

#### T24-02 — Record DEC-039 rename decision

- **Task ID:** `T24-02`
- **Workstream:** A (Rename)
- **Dependencies:** None
- **Files:** `specs/decisions.md`
- **Goal:** Record the decision to rename the skill from `rotate-phase-sdd` to `sdd-rotate-phase`
  before the directory rename is executed.

**Context & requirements:**
- Record the motivation, scope, compatibility impact, rejected alternatives, and required
  repository-wide cross-reference updates.
- Identify the rename as cosmetic: the phase rotation workflow steps remain intact while sub-steps
  are added for plan snapshot format and root plan trimming.

**Verification:**
- `specs/decisions.md` contains a `DEC-039` heading and an accepted rename decision.
- DEC-039 explicitly maps `rotate-phase-sdd` to `sdd-rotate-phase` and documents the scope.

---

#### T24-05 — Rename `rotate-phase-sdd/` to `sdd-rotate-phase/` and update cross-references

- **Task ID:** `T24-05`
- **Workstream:** A (Rename)
- **Dependencies:** T24-02
- **Files:** `rotate-phase-sdd/`, `sdd-rotate-phase/`, `specs/spec-index.md`, `specs/plan.md`,
  `specs/decisions.md`, `specs/constitution.md`, `install.sh`, `install.ps1`, `README.md`,
  `CONTRIBUTING.md`, and any other file containing `rotate-phase-sdd`
- **Goal:** Rename the skill directory and identifiers while preserving all existing content and
  workflow behavior.

**Steps:**
1. Move `rotate-phase-sdd/` to `sdd-rotate-phase/` without dropping existing files.
2. Change the `SKILL.md` frontmatter `name` from `rotate-phase-sdd` to `sdd-rotate-phase` and
   replace the `/rotate-phase-sdd` trigger phrase with `/sdd-rotate-phase`.
3. Search the full repository for `rotate-phase-sdd` and update active cross-references to
   `sdd-rotate-phase`, including install scripts and SDD documents.
4. Preserve frozen historical snapshots where changing a reference would rewrite executed phase
   history; document any intentional historical occurrences.

**Verification:**
- `test -d sdd-rotate-phase && test ! -d rotate-phase-sdd` passes.
- `grep -q '^name: sdd-rotate-phase$' sdd-rotate-phase/SKILL.md` passes.
- `grep -q '/sdd-rotate-phase' sdd-rotate-phase/SKILL.md` passes.
- A repository search finds no stale active references to `rotate-phase-sdd`; any remaining matches
  are confined to frozen history or the Phase 24 rename record.
- Existing files from `rotate-phase-sdd/` are present under `sdd-rotate-phase/`.

---

### Workstream E — Agent Personas

---

#### T24-03 — Evaluate personas and record DEC-040

- **Task ID:** `T24-03`
- **Workstream:** E (Agent Personas)
- **Dependencies:** None
- **Files:** `agents/`, `specs/decisions.md`
- **Goal:** Determine whether existing personas can handle snapshot commit and PR creation steps in
  the `sdd-rotate-phase` workflow and whether a dedicated phase-rotation persona adds value.

**Context & requirements:**
- Review `agents/git-workflows-runner.yaml`, `agents/gh-workflows-runner.yaml`, and any other
  relevant personas.
- Assess direct delegation for rotation commits and PR operations using the DEC-017 criteria:
  distinct role, distinct tool set, and distinct output schema.
- Record the assessment and go/no-go verdict for T24-18 as DEC-040.

**Verification:**
- `specs/decisions.md` contains a `DEC-040` heading.
- DEC-040 assesses both named personas and gives an explicit verdict on a new persona.

---

#### T24-18 — Author a phase-rotation persona if DEC-040 warrants

- **Task ID:** `T24-18`
- **Workstream:** E (Agent Personas)
- **Dependencies:** T24-03, T24-05
- **Files:** `agents/` (conditional)
- **Goal:** Create a dedicated phase-rotation persona only when DEC-040 demonstrates a distinct role,
  tool set, and output schema; otherwise mark this task N/A.

**Context & requirements:**
- If warranted, activate `persona-creator` before authoring the YAML.
- Define strict responsibilities, tool boundaries, canonical output, and refusal behavior.
- If not warranted, do not create a redundant persona; record the N/A rationale against DEC-040.

**Verification:**
- If warranted, the new `agents/*.yaml` file passes the persona schema and repository validation.
- If not warranted, the task is marked N/A and DEC-040 contains the rationale.

**Status: N/A** — DEC-040 concluded no-go on a dedicated phase-rotation persona. The proposed
`agents/sdd-rotate-phase-agent.yaml` fails all three DEC-017 preconditions (distinct role, distinct
tool set, distinct output schema). `agents/quick-commit-agent.yaml` already covers the
stage + commit + push role for Steps 5.1–5.2–5.4. No new persona file created. ✅ Done — N/A
verdict recorded in [`specs/decisions.md §DEC-040`](decisions.md).

---

### Workstream C — Reference Files

---

#### T24-06 — Create `sdd-rotate-phase/references/companion-skills.md`

- **Task ID:** `T24-06`
- **Workstream:** C (Reference Files)
- **Dependencies:** T24-05
- **Files:** `sdd-rotate-phase/references/companion-skills.md`
- **Goal:** Catalogue the companion skills and delegatable personas used by phase rotation workflows.

**Context & requirements:**
- Cover `git-workflows` (commit conventions for snapshot and rotation commits), `github-cli` (PR
  creation and CI status after rotation), `git-workflows-runner` (local Git delegate), and
  `gh-workflows-runner` (remote GitHub ops delegate).
- For each entry, explain when it is relevant, whether it is activated or delegated, and provide an
  example invocation pattern.

**Verification:**
- The file exists and contains all four companion entries with usage guidance.

---

#### T24-07 — Create `sdd-rotate-phase/references/rotation-checklist.md`

- **Task ID:** `T24-07`
- **Workstream:** C (Reference Files)
- **Dependencies:** T24-05
- **Files:** `sdd-rotate-phase/references/rotation-checklist.md`
- **Goal:** Define the normative step-by-step rotation checklist for phase close.

**Context & requirements:**
- Specify what must be snapshotted (`plan.md`, `tasks.md`, `validation.md`, optional `notes.md`).
- Specify what must be rotated (fresh `tasks.md`, fresh `validation.md`, updated `plan.md`).
- Specify what must remain untouched (`requirements.md`, `constitution.md`).
- Explain how to verify the snapshot is complete before clearing root files.
- Detail how to build the phase `plan.md` snapshot in the canonical format and how to trim root
  `specs/plan.md`.

**Verification:**
- The checklist covers snapshot artifacts, rotation steps, invariant files, snapshot completeness
  verification, plan snapshot composition, and root plan trimming.

---

#### T24-08 — Create `sdd-rotate-phase/references/troubleshooting.md`

- **Task ID:** `T24-08`
- **Workstream:** C (Reference Files)
- **Dependencies:** T24-05
- **Files:** `sdd-rotate-phase/references/troubleshooting.md`
- **Goal:** Document diagnostics and remediation for common `sdd-rotate-phase` failures.

**Context & requirements:**
- Cover: snapshot folder already exists, root `tasks.md` not yet completed, exit criteria unchecked
  before rotation, `plan.md` phase status not updated, `VERSION` file not incremented, and root
  `plan.md` not trimmed (completed detail section still present after rotation).
- Include observable symptoms, likely cause, safe remediation, and a verification check for each.

**Verification:**
- The file exists and covers all six required failure modes.

**Status:** ✅ Complete (2025-01-15) — Implemented in PR #397

---

#### T24-09 — Create `sdd-rotate-phase/references/plan-md-trimming-guide.md`

- **Task ID:** `T24-09`
- **Workstream:** C (Reference Files)
- **Dependencies:** T24-05
- **Files:** `sdd-rotate-phase/references/plan-md-trimming-guide.md`
- **Goal:** Provide the authoritative guide for both snapshot composition and root trimming
  operations on `specs/plan.md`.

**Context & requirements:**
- **Snapshot format:** Document how to compose `specs/phases/phase-XX/plan.md`: Roadmap Overview
  filtered to completed phases (no future rows), Phase Dependencies filtered to the same set, full
  Architecture/Data Model/Interfaces/Failure Modes/Security/Observability/Risks sections verbatim,
  and only the executed phase detail section. Reference `specs/phases/phase-17/plan.md` as canonical.
- **Root trimming:** Specify which sections to keep vs. remove from root `specs/plan.md` at rotation.
  Keep Roadmap Overview (all rows), Phase Dependencies (all entries), Architecture sections (all),
  and detail sections for 🔲 Planned / 🔵 In Progress phases only. Remove detail sections for all
  ✅ Complete phases.
- **Idempotency check:** Provide verification checks to confirm no `✅ Complete` phase detail remains
  in root `specs/plan.md` and no future phase rows appear in the snapshot.
- **Edge cases:** Address partial phase completion, missing Architecture sections, and ambiguous
  section boundaries.

**Verification:**
- The guide covers snapshot composition, root trimming rules, idempotency checks, and edge cases.
- Canonical structure matches `specs/phases/phase-17/plan.md`.

---

### Workstream D — Templates

---

#### T24-10 — Create `sdd-rotate-phase/templates/rotation-commit-message.md`

- **Task ID:** `T24-10`
- **Workstream:** D (Templates)
- **Dependencies:** T24-05
- **Files:** `sdd-rotate-phase/templates/rotation-commit-message.md`
- **Goal:** Provide an annotated conventional commit template for SDD phase rotation.

**Context & requirements:**
- Include conventional commit subject (`chore(sdd): snapshot phase-XX and rotate root docs`), body
  listing what was snapshotted and what was rotated, and trailer placeholders.
- Distinguish guidance and comments from committed text.

**Verification:**
- The template contains subject, body listing snapshotted and rotated files, and trailer sections.

---

#### T24-11 — Create `sdd-rotate-phase/templates/phase-snapshot-manifest.md`

- **Task ID:** `T24-11`
- **Workstream:** D (Templates)
- **Dependencies:** T24-05
- **Files:** `sdd-rotate-phase/templates/phase-snapshot-manifest.md`
- **Goal:** Provide the template for `specs/phases/phase-xx/notes.md` generated at phase rotation.

**Context & requirements:**
- Include sections for: Deviations from Plan, Lessons Learned, Risks Discovered, and Follow-ups for
  the Next Phase.
- Provide clear placeholders and guidance for capturing post-phase learnings.

**Verification:**
- The template contains all four standard post-phase review sections with placeholders.

---

#### T24-12 — Create `sdd-rotate-phase/templates/plan-snapshot.md`

- **Task ID:** `T24-12`
- **Workstream:** D (Templates)
- **Dependencies:** T24-05
- **Files:** `sdd-rotate-phase/templates/plan-snapshot.md`
- **Goal:** Provide an annotated template showing the exact structure of a correctly composed
  `specs/phases/phase-XX/plan.md` snapshot.

**Context & requirements:**
- Mirror the canonical format of `specs/phases/phase-17/plan.md`.
- Include: Roadmap Overview (completed-only rows up to the snapshotted phase marked ✅ Complete),
  Phase Dependencies (matching rows), Architecture/Data Model/Interfaces/Failure Modes/Security/
  Observability/Risks sections (copied verbatim with annotation), and the executed phase detail
  section (Objectives through Exit Criteria, all marked `[x]`).
- Include annotated comments explaining inclusion and exclusion boundaries.

**Verification:**
- The template mirrors `specs/phases/phase-17/plan.md` structure and includes all required sections.

---

### Workstream F — Eval Infrastructure

---

#### T24-13 — Create `sdd-rotate-phase/evals/train.json` (≥ 20 entries)

- **Task ID:** `T24-13`
- **Workstream:** F (Eval Infrastructure)
- **Dependencies:** T24-05
- **Files:** `sdd-rotate-phase/evals/train.json`
- **Goal:** Build a trigger-training dataset with at least 20 diverse prompts for `sdd-rotate-phase`.

**Verification:**
- `python3 -c "import json; data=json.load(open('sdd-rotate-phase/evals/train.json')); assert len(data) >= 20"`
  passes.
- Prompts include direct, indirect, and negative trigger examples using `sdd-rotate-phase` terms.

---

#### T24-14 — Copy shared eval viewer into `sdd-rotate-phase/eval-viewer/`

- **Task ID:** `T24-14`
- **Workstream:** F (Eval Infrastructure)
- **Dependencies:** T24-05
- **Files:** `sdd-rotate-phase/eval-viewer/`
- **Goal:** Provide the shared local web viewer for inspecting `sdd-rotate-phase` eval results.

**Context & requirements:**
- Migrate any usable existing viewer content from the renamed skill and fill missing files from the
  repository's shared eval-viewer pattern.
- Do not introduce skill-specific behavior beyond configuration required for `sdd-rotate-phase`.

**Verification:**
- `sdd-rotate-phase/eval-viewer/` exists and contains the same required viewer files as the shared pattern.

---

#### T24-15 — Create or migrate `sdd-rotate-phase/scripts/validate_skill.py`

- **Task ID:** `T24-15`
- **Workstream:** F (Eval Infrastructure)
- **Dependencies:** T24-05
- **Files:** `sdd-rotate-phase/scripts/validate_skill.py`
- **Goal:** Provide a per-skill validation wrapper for frontmatter, size, links, and eval syntax.

**Context & requirements:**
- Migrate the existing validator if present; otherwise use the established per-skill validator pattern.
- Validate the renamed skill identifier and paths rather than `rotate-phase-sdd`.

**Verification:**
- `python3 sdd-rotate-phase/scripts/validate_skill.py` executes successfully.
- The validator rejects the old skill name and broken local references.

---

### Workstream B — SKILL.md Rewrite

---

#### T24-16 — Rewrite `sdd-rotate-phase/SKILL.md` (v1.18.6)

- **Task ID:** `T24-16`
- **Workstream:** B (SKILL.md Rewrite)
- **Dependencies:** T24-05, T24-06, T24-07, T24-08, T24-09, T24-10, T24-11, T24-12
- **Files:** `sdd-rotate-phase/SKILL.md`
- **Goal:** Enrich the renamed skill with companion guidance, snapshot format rules, root trimming
  rules, and supporting references.

**Context & requirements:**
- Activate `skill-creator` before making any `SKILL.md` modification (DEC-007 and §7.5).
- Set frontmatter `name` to `sdd-rotate-phase`, update trigger phrases, and set version to `"1.18.6"`.
- Add a **Companion Skills** section covering `git-workflows`, `github-cli`, `git-workflows-runner`,
  and `gh-workflows-runner`.
- Add a **Phase plan.md Snapshot Format Rule** section (Roadmap Overview with completed phases only,
  verbatim Architecture sections, executed phase detail only; reference `phase-17/plan.md`).
- Add a **Root plan.md Trimming Rule** section (pruning completed phase detail sections from root
  `specs/plan.md` while keeping Roadmap Overview, dependencies, architecture, and incomplete phase
  details).
- Update Step 2 with explicit sub-step to remove completed phase detail from root `specs/plan.md`.
- Update Step 3 with explicit sub-step to compose `specs/phases/phase-XX/plan.md` in the canonical format.
- Cross-reference all reference files under `sdd-rotate-phase/references/` and templates under
  `sdd-rotate-phase/templates/`.

**Verification:**
- `grep -q '^name: sdd-rotate-phase$' sdd-rotate-phase/SKILL.md` passes.
- `grep -q 'version: "1.18.6"' sdd-rotate-phase/SKILL.md` passes.
- `grep -q 'Companion Skills' sdd-rotate-phase/SKILL.md` passes.
- `grep -q 'Phase plan.md Snapshot Format Rule' sdd-rotate-phase/SKILL.md` passes.
- `grep -q 'Root plan.md Trimming Rule' sdd-rotate-phase/SKILL.md` passes.
- `python3 sdd-rotate-phase/scripts/validate_skill.py` passes.

---

### Workstream F — Eval Infrastructure (continued)

---

#### T24-17 — Create `sdd-rotate-phase/evals/evals.json` (6 prompts)

- **Task ID:** `T24-17`
- **Workstream:** F (Eval Infrastructure)
- **Dependencies:** T24-16
- **Files:** `sdd-rotate-phase/evals/evals.json`
- **Goal:** Add six execution-quality eval cases covering the core `sdd-rotate-phase` workflow.

**Context & requirements:**
- Cover exactly these scenarios:
  1. Snapshot the current phase and rotate root files correctly (verifying snapshot plan.md format).
  2. Refuse to rotate when exit criteria still have unchecked items.
  3. Update `plan.md` phase status to ✅ Complete after snapshot and trim root `plan.md`.
  4. Delegate the rotation commit to `git-workflows-runner`.
  5. Detect that a snapshot folder already exists and stop with an error.
  6. Produce a `phases/phase-xx/notes.md` using the phase-snapshot-manifest template.

**Verification:**
- `sdd-rotate-phase/evals/evals.json` is valid JSON and contains exactly 6 prompt entries.
- Each required scenario is represented once with objective expected behavior.

---

#### T24-19 — Update `scripts/ci-validate.sh` for `sdd-rotate-phase`

- **Task ID:** `T24-19`
- **Workstream:** F (Eval Infrastructure)
- **Dependencies:** T24-13, T24-15, T24-17
- **Files:** `scripts/ci-validate.sh`
- **Goal:** Replace the old skill path in CI validation and include all `sdd-rotate-phase` eval assets
  in the repository gate.

**Verification:**
- `grep -q 'sdd-rotate-phase' scripts/ci-validate.sh` passes.
- `grep -q 'rotate-phase-sdd' scripts/ci-validate.sh` fails.
- `./scripts/ci-validate.sh` passes without new warnings.

---

### Workstream G — SDD Docs Phase 24 (continued)

---

#### T24-04 — Update `specs/validation.md` with Phase 24 gates

- **Task ID:** `T24-04`
- **Workstream:** G (SDD Docs Phase 24)
- **Dependencies:** T24-01
- **Files:** `specs/validation.md`
- **Goal:** Define objective Phase 24 acceptance, edge-case, and merge-readiness checks.

**Verification:**
- `specs/validation.md` maps Phase 24 objectives and exit criteria to evidence commands.
- Gates cover rename completeness, references, templates, personas, SKILL.md rewrite, evals, CI,
  and release checks.

---

#### T24-20 — Update `specs/spec-index.md` (SPEC-125–SPEC-129 and SPEC-002)

- **Task ID:** `T24-20`
- **Workstream:** G (SDD Docs Phase 24)
- **Dependencies:** T24-05 through T24-19
- **Files:** `specs/spec-index.md`, `specs/decisions.md` (verification only)
- **Goal:** Register the Phase 24 deliverables and correct the original rotate-phase skill path.

**Context & requirements:**
- Add / update SPEC-125 through SPEC-129 for the Phase 24 rename/enrichment deliverables.
- Update SPEC-002 to reference `sdd-rotate-phase` and its renamed path.
- Set implementation statuses based on actual completion evidence.
- Confirm that `specs/decisions.md` contains both DEC-039 (written by T24-02) and DEC-040
  (written by T24-03) before marking this task complete — Workstream G owns the `specs/` file
  set and this task is the natural final check on all `specs/` deliverables.

**Verification:**
- `grep -c 'SPEC-12[5-9]' specs/spec-index.md` returns 5.
- SPEC-002 references `sdd-rotate-phase/` and no longer references the old active path.
- SPEC-125 through SPEC-129 have statuses consistent with delivered files.
- `grep -q 'DEC-039' specs/decisions.md && grep -q 'DEC-040' specs/decisions.md` passes.

---

#### T24-21 — Snapshot Phase 24 and cut `v1.18.6` release

- **Task ID:** `T24-21`
- **Workstream:** G (SDD Docs Phase 24)
- **Dependencies:** T24-01 through T24-20
- **Pre-condition:** All Phase 24 exit criteria pass and Phase 23 is already archived under
  `specs/phases/phase-23/`.

**Steps:**
1. Activate `sdd-rotate-phase`; snapshot the executed Phase 24 `plan.md`, `tasks.md`,
   `validation.md`, and `notes.md` into `specs/phases/phase-24/`, then rotate root phase-scoped
   files and trim root `specs/plan.md`.
2. Activate and execute `release-run` for `v1.18.6`. Let that workflow generate release outputs,
   update version metadata, tag, and publish; do not pre-emptively duplicate its work.
3. Confirm the tag and GitHub release are visible.

**Acceptance criteria:**
- `specs/phases/phase-24/` contains `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.
- Snapshot `specs/phases/phase-24/plan.md` matches the canonical snapshot format.
- Root `specs/plan.md` has completed phase details pruned.
- `release-run` completes without errors.
- `git tag | grep -q '^v1.18.6$'` exits 0.
- `gh release view v1.18.6 --json tagName -q .tagName` returns `v1.18.6`.

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 24**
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
