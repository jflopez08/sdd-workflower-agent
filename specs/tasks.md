# Current Tasks — SDD Workflow Skills

**Phase:** 23 — `status-sdd` → `sdd-status` Rename & Enhancement

**Version:** v1.18.4 → v1.18.5

**Target Release:** `v1.18.5`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> At Phase 23 close, this file will be snapshotted to
> `specs/phases/phase-23/tasks.md` before root rotation.
>
> **Phase 22 tasks** are archived in [`specs/phases/phase-22/tasks.md`](phases/phase-22/tasks.md).

---

## Phase 23 — `status-sdd` → `sdd-status` Rename & Enhancement

### Overview

Phase 23 renames `status-sdd/` to `sdd-status/`, updates all repository cross-references, and
enriches the renamed skill using the `external-references/persona-creator/` pattern. It adds a
**Companion Skills** section, normative reference files, structured templates, persona reuse
evaluation, and eval infrastructure so `sdd-status` participates in the CI eval gate. The phase
preserves the existing status workflow behavior.

**Workstreams:**
- **A**: Rename — 2 tasks
- **B**: SKILL.md Rewrite — 1 task
- **C**: Reference Files — 3 tasks
- **D**: Templates — 2 tasks
- **E**: Agent Personas — 2 tasks
- **F**: Eval Infrastructure — 5 tasks
- **G**: SDD Docs Phase 23 — 4 tasks

### Task Index

Tasks are ordered by dependency depth: no-dependency tasks first, then tasks grouped by increasing
number of internal dependencies.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T23-01 | Update `specs/tasks.md` (this file) | G | — | [x] <!-- self-completing: authoring this file is the task --> |
| T23-02 | Record DEC-037 rename decision | A | — | [x] |
| T23-03 | Evaluate personas and record DEC-038 | E | — | [x] |
| T23-04 | Update `specs/validation.md` with Phase 23 gates | G | T23-01 | [x] |
| T23-05 | Rename `status-sdd/` to `sdd-status/` and update cross-references | A | T23-02 | [x] |
| T23-06 | Create `sdd-status/references/companion-skills.md` | C | T23-05 | [x] |
| T23-07 | Create `sdd-status/references/status-commit-guide.md` | C | T23-05 | [x] |
| T23-08 | Create `sdd-status/references/troubleshooting.md` | C | T23-05 | [x] |
| T23-09 | Create `sdd-status/templates/status-commit-message.md` | D | T23-05 | [x] |
| T23-10 | Create `sdd-status/templates/status-report.md` | D | T23-05 | [x] |
| T23-11 | Create `sdd-status/evals/train.json` (≥ 20 entries) | F | T23-05 | [x] |
| T23-12 | Copy shared eval viewer into `sdd-status/eval-viewer/` | F | T23-05 | [x] |
| T23-13 | Create or migrate `sdd-status/scripts/validate_skill.py` | F | T23-05 | [x] |
| T23-14 | Rewrite `sdd-status/SKILL.md` (v1.18.5) | B | T23-05 – T23-08 | [x] |
| T23-15 | Create `sdd-status/evals/evals.json` (6 prompts) | F | T23-14 | [x] |
| T23-16 | Author a status-commit persona if DEC-038 warrants | E | T23-03, T23-05 | [x] |
| T23-17 | Update `scripts/ci-validate.sh` for `sdd-status` | F | T23-11, T23-13, T23-15 | [x] |
| T23-18 | Update `specs/spec-index.md` (SPEC-120–SPEC-124 and SPEC-003) | G | T23-05 – T23-17 | [x] |
| T23-19 | Snapshot Phase 23 and cut `v1.18.5` release | G | T23-01 – T23-18 | [x] |

---

## Detailed Task Specifications

### Workstream G — SDD Docs Phase 23

---

#### T23-01 — Update `specs/tasks.md` (this file)

- **Task ID:** `T23-01`
- **Workstream:** G (SDD Docs Phase 23)
- **Dependencies:** None
- **Files:** `specs/tasks.md`
- **Goal:** Initialize `specs/tasks.md` with the complete Phase 23 task index and detailed task
  specifications.

**Verification:**
- `specs/tasks.md` contains T23-01 through T23-19.
- The phase, version transition, target release, workstreams, and dependencies match Phase 23 in
  `specs/plan.md`.

---

### Workstream A — Rename

---

#### T23-02 — Record DEC-037 rename decision

- **Task ID:** `T23-02`
- **Workstream:** A (Rename)
- **Dependencies:** None
- **Files:** `specs/decisions.md`
- **Goal:** Record the decision to rename the skill from `status-sdd` to `sdd-status` before the
  directory rename is executed.

**Context & requirements:**
- Record the motivation, scope, compatibility impact, rejected alternatives, and required
  repository-wide cross-reference updates.
- Identify the rename as cosmetic: the status workflow behavior and pipeline steps do not change.

**Verification:**
- `specs/decisions.md` contains a `DEC-037` heading and an accepted rename decision.
- DEC-037 explicitly maps `status-sdd` to `sdd-status` and documents the no-behavior-change scope.

---

#### T23-05 — Rename `status-sdd/` to `sdd-status/` and update cross-references

- **Task ID:** `T23-05`
- **Workstream:** A (Rename)
- **Dependencies:** T23-02
- **Files:** `status-sdd/`, `sdd-status/`, `specs/spec-index.md`, `specs/plan.md`,
  `specs/decisions.md`, `specs/constitution.md`, `install.sh`, `install.ps1`, `README.md`,
  `CONTRIBUTING.md`, and any other file containing `status-sdd`
- **Goal:** Rename the skill directory and identifiers while preserving all existing content and
  workflow behavior.

**Steps:**
1. Move `status-sdd/` to `sdd-status/` without dropping existing files.
2. Change the `SKILL.md` frontmatter `name` from `status-sdd` to `sdd-status` and replace the
   `/status-sdd` trigger phrase with `/sdd-status`.
3. Search the full repository for `status-sdd` and update active cross-references to `sdd-status`,
   including install scripts and SDD documents.
4. Preserve frozen historical snapshots where changing a reference would rewrite executed phase
   history; document any intentional historical occurrences.

**Verification:**
- `test -d sdd-status && test ! -d status-sdd` passes.
- `grep -q '^name: sdd-status$' sdd-status/SKILL.md` passes.
- `grep -q '/sdd-status' sdd-status/SKILL.md` passes.
- A repository search finds no stale active references to `status-sdd`; any remaining matches are
  confined to frozen history or the Phase 23 rename record.
- Existing files from `status-sdd/` are present under `sdd-status/`.

---

### Workstream E — Agent Personas

---

#### T23-03 — Evaluate personas and record DEC-038

- **Task ID:** `T23-03`
- **Workstream:** E (Agent Personas)
- **Dependencies:** None
- **Files:** `agents/`, `specs/decisions.md`
- **Goal:** Determine whether existing personas can handle local commit and remote push steps in the
  `sdd-status` workflow and whether a dedicated status-commit persona adds value.

**Context & requirements:**
- Review `agents/git-workflows-runner.yaml`, `agents/gh-workflows-runner.yaml`, and any other
  relevant personas.
- Assess direct delegation for status commits and pushes using the DEC-017 criteria: distinct role,
  distinct tool set, and distinct output schema.
- Record the assessment and go/no-go verdict for T23-16 as DEC-038.

**Verification:**
- `specs/decisions.md` contains a `DEC-038` heading.
- DEC-038 assesses both named personas and gives an explicit verdict on a new persona.

---

#### T23-16 — Author a status-commit persona if DEC-038 warrants

- **Task ID:** `T23-16`
- **Workstream:** E (Agent Personas)
- **Dependencies:** T23-03, T23-05
- **Files:** `agents/` (conditional)
- **Goal:** Create a dedicated status-commit persona only when DEC-038 demonstrates a distinct role,
  tool set, and output schema; otherwise mark this task N/A.

**Context & requirements:**
- If warranted, activate `persona-creator` before authoring the YAML.
- Define strict responsibilities, tool boundaries, canonical output, and refusal behavior.
- If not warranted, do not create a redundant persona; record the N/A rationale against DEC-038.

**Verification:**
- If warranted, the new `agents/*.yaml` file passes the persona schema and repository validation.
- If not warranted, the task is marked N/A and DEC-038 contains the rationale.

---

### Workstream C — Reference Files

---

#### T23-06 — Create `sdd-status/references/companion-skills.md`

- **Task ID:** `T23-06`
- **Workstream:** C (Reference Files)
- **Dependencies:** T23-05
- **Files:** `sdd-status/references/companion-skills.md`
- **Goal:** Catalogue the companion skills and delegatable personas used by status workflows.

**Context & requirements:**
- Cover `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`.
- For each entry, explain when it is relevant, whether it is activated or delegated, and provide an
  example invocation pattern.

**Verification:**
- The file exists and contains all four companion entries with usage guidance.

---

#### T23-07 — Create `sdd-status/references/status-commit-guide.md`

- **Task ID:** `T23-07`
- **Workstream:** C (Reference Files)
- **Dependencies:** T23-05
- **Files:** `sdd-status/references/status-commit-guide.md`
- **Goal:** Define the normative content and Git behavior of an SDD status commit.

**Context & requirements:**
- Specify which changed SDD files to stage and how to avoid unrelated changes.
- Define the conventional commit format, body content, and task/phase trailers.
- Explain when to push immediately versus defer, how upstream branches are handled, when
  `CHANGELOG.md` must be updated, and when a status commit triggers a release.

**Verification:**
- The guide covers staging, commit format, push/defer rules, CHANGELOG rules, and release triggers.
- Guidance remains consistent with the existing status workflow and repository constitution.

---

#### T23-08 — Create `sdd-status/references/troubleshooting.md`

- **Task ID:** `T23-08`
- **Workstream:** C (Reference Files)
- **Dependencies:** T23-05
- **Files:** `sdd-status/references/troubleshooting.md`
- **Goal:** Document diagnostics and remediation for common `sdd-status` failures.

**Context & requirements:**
- Cover: nothing to commit, `tasks.md` not updated before the status run, `CHANGELOG.md` conflict,
  and push rejection caused by a missing upstream branch.
- Include observable symptoms, likely cause, safe remediation, and a verification check for each.

**Verification:**
- The file exists and covers all four required failure modes.

---

### Workstream D — Templates

---

#### T23-09 — Create `sdd-status/templates/status-commit-message.md`

- **Task ID:** `T23-09`
- **Workstream:** D (Templates)
- **Dependencies:** T23-05
- **Files:** `sdd-status/templates/status-commit-message.md`
- **Goal:** Provide an annotated conventional commit template for SDD status updates.

**Context & requirements:**
- Include a conventional commit subject, a body describing updated state, and trailer placeholders
  for task IDs and the phase reference.
- Use comments or placeholders that clearly distinguish guidance from committed text.

**Verification:**
- The template contains subject, body, task ID trailer, and phase trailer sections.

---

#### T23-10 — Create `sdd-status/templates/status-report.md`

- **Task ID:** `T23-10`
- **Workstream:** D (Templates)
- **Dependencies:** T23-05
- **Files:** `sdd-status/templates/status-report.md`
- **Goal:** Provide the structured in-chat summary shown before a status commit.

**Context & requirements:**
- Include sections for files changed, task states updated, CHANGELOG entry status, validation
  results, and the proposed commit/push action.
- Make the pending user-visible action and any blockers explicit.

**Verification:**
- The template contains all required summary sections and clear placeholders.

---

### Workstream F — Eval Infrastructure

---

#### T23-11 — Create `sdd-status/evals/train.json` (≥ 20 entries)

- **Task ID:** `T23-11`
- **Workstream:** F (Eval Infrastructure)
- **Dependencies:** T23-05
- **Files:** `sdd-status/evals/train.json`
- **Goal:** Build a trigger-training dataset with at least 20 diverse prompts for `sdd-status`.

**Verification:**
- `python3 -c "import json; data=json.load(open('sdd-status/evals/train.json')); assert len(data) >= 20"`
  passes.
- Prompts include direct, indirect, and negative trigger examples using current `sdd-status` terms.

---

#### T23-12 — Copy shared eval viewer into `sdd-status/eval-viewer/`

- **Task ID:** `T23-12`
- **Workstream:** F (Eval Infrastructure)
- **Dependencies:** T23-05
- **Files:** `sdd-status/eval-viewer/`
- **Goal:** Provide the shared local web viewer for inspecting `sdd-status` eval results.

**Context & requirements:**
- Migrate any usable existing viewer content from the renamed skill and fill missing files from the
  repository's shared eval-viewer pattern.
- Do not introduce skill-specific behavior beyond configuration required for `sdd-status`.

**Verification:**
- `sdd-status/eval-viewer/` exists and contains the same required viewer files as the shared pattern.

---

#### T23-13 — Create or migrate `sdd-status/scripts/validate_skill.py`

- **Task ID:** `T23-13`
- **Workstream:** F (Eval Infrastructure)
- **Dependencies:** T23-05
- **Files:** `sdd-status/scripts/validate_skill.py`
- **Goal:** Provide a per-skill validation wrapper for frontmatter, size, links, and eval syntax.

**Context & requirements:**
- Migrate the existing validator if present; otherwise use the established per-skill validator
  pattern.
- Validate the renamed skill identifier and paths rather than `status-sdd`.

**Verification:**
- `python3 sdd-status/scripts/validate_skill.py` executes successfully.
- The validator rejects the old skill name and broken local references.

---

### Workstream B — SKILL.md Rewrite

---

#### T23-14 — Rewrite `sdd-status/SKILL.md` (v1.18.5)

- **Task ID:** `T23-14`
- **Workstream:** B (SKILL.md Rewrite)
- **Dependencies:** T23-05, T23-06, T23-07, T23-08
- **Files:** `sdd-status/SKILL.md`
- **Goal:** Enrich the renamed skill with companion guidance and supporting references without
  changing status workflow behavior.

**Context & requirements:**
- Activate `skill-creator` before making any `SKILL.md` modification (DEC-007 and §7.5).
- Set frontmatter `name` to `sdd-status`, update trigger phrases, and set version to `"1.18.5"`.
- Add a **Companion Skills** section covering `git-workflows`, `github-cli`,
  `git-workflows-runner`, and `gh-workflows-runner`.
- Cross-reference all three files under `sdd-status/references/`.
- Preserve existing pipeline steps and functional behavior.

**Verification:**
- `grep -q '^name: sdd-status$' sdd-status/SKILL.md` passes.
- `grep -q 'version: "1.18.5"' sdd-status/SKILL.md` passes.
- `grep -q 'Companion Skills' sdd-status/SKILL.md` passes.
- `python3 sdd-status/scripts/validate_skill.py` passes.

---

### Workstream F — Eval Infrastructure (continued)

---

#### T23-15 — Create `sdd-status/evals/evals.json` (6 prompts)

- **Task ID:** `T23-15`
- **Workstream:** F (Eval Infrastructure)
- **Dependencies:** T23-14
- **Files:** `sdd-status/evals/evals.json`
- **Goal:** Add six execution-quality eval cases covering the core `sdd-status` workflow.

**Context & requirements:**
- Cover exactly these scenarios:
  1. Commit an in-progress status update with the correct commit message format.
  2. Update `tasks.md` task states before committing.
  3. Add a `CHANGELOG.md` entry as part of the status commit.
  4. Delegate the commit to `git-workflows-runner`.
  5. Refuse to commit when there are no staged changes.
  6. Handle a push rejection by retrying with `--set-upstream`.

**Verification:**
- `sdd-status/evals/evals.json` is valid JSON and contains exactly 6 prompt entries.
- Each required scenario is represented once with objective expected behavior.

---

#### T23-17 — Update `scripts/ci-validate.sh` for `sdd-status`

- **Task ID:** `T23-17`
- **Workstream:** F (Eval Infrastructure)
- **Dependencies:** T23-11, T23-13, T23-15
- **Files:** `scripts/ci-validate.sh`
- **Goal:** Replace the old skill path in CI validation and include all `sdd-status` eval assets in
  the repository gate.

**Verification:**
- `grep -q 'sdd-status' scripts/ci-validate.sh` passes.
- `grep -q 'status-sdd' scripts/ci-validate.sh` fails.
- `./scripts/ci-validate.sh` passes without new warnings.

---

### Workstream G — SDD Docs Phase 23 (continued)

---

#### T23-04 — Update `specs/validation.md` with Phase 23 gates

- **Task ID:** `T23-04`
- **Workstream:** G (SDD Docs Phase 23)
- **Dependencies:** T23-01
- **Files:** `specs/validation.md`
- **Goal:** Define objective Phase 23 acceptance, edge-case, and merge-readiness checks.

**Verification:**
- `specs/validation.md` maps Phase 23 objectives and exit criteria to evidence commands.
- Gates cover rename completeness, references, templates, personas, evals, CI, and release checks.

---

#### T23-18 — Update `specs/spec-index.md` (SPEC-120–SPEC-124 and SPEC-003)

- **Task ID:** `T23-18`
- **Workstream:** G (SDD Docs Phase 23)
- **Dependencies:** T23-05 through T23-17
- **Files:** `specs/spec-index.md`
- **Goal:** Register the Phase 23 deliverables and correct the original status skill path.

**Context & requirements:**
- Add SPEC-120 through SPEC-124 for the Phase 23 rename/enrichment deliverables.
- Update SPEC-003 to reference `sdd-status` and its renamed path.
- Set implementation statuses based on actual completion evidence.

**Verification:**
- `grep -c 'SPEC-12[0-4]' specs/spec-index.md` returns 5.
- SPEC-003 references `sdd-status/` and no longer references the old active path.
- SPEC-120 through SPEC-124 have statuses consistent with delivered files.

---

#### T23-19 — Snapshot Phase 23 and cut `v1.18.5` release

- **Task ID:** `T23-19`
- **Workstream:** G (SDD Docs Phase 23)
- **Dependencies:** T23-01 through T23-18
- **Pre-condition:** All Phase 23 exit criteria pass and Phase 22 is already archived under
  `specs/phases/phase-22/`.

**Steps:**
1. Activate `rotate-phase-sdd`; snapshot the executed Phase 23 `plan.md`, `tasks.md`,
   `validation.md`, and `notes.md` into `specs/phases/phase-23/`, then rotate root phase-scoped
   files.
2. Activate and execute `release-run` for `v1.18.5`. Let that workflow generate release outputs,
   update version metadata, tag, and publish; do not pre-emptively duplicate its work.
3. Confirm the tag and GitHub release are visible.

**Acceptance criteria:**
- `specs/phases/phase-23/` contains `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.
- `release-run` completes without errors.
- `git tag | grep -q '^v1.18.5$'` exits 0.
- `gh release view v1.18.5 --json tagName -q .tagName` returns `v1.18.5`.

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 23**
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
