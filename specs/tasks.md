# Current Tasks — SDD Workflow Skills

**Phase:** 27 — Agent Persona Markdown Migration and Skill Subagent Guidance Standardization

**Version:** v1.20.0 → v1.21.0

**Target Release:** `v1.21.0`

**Status:** 🔵 In Progress

---

> **Lifecycle notice**
>
> At Phase 27 close, this file will be snapshotted to
> `specs/phases/phase-27/tasks.md` before root rotation.
>
> **Phase 26 tasks** are archived in [`specs/phases/phase-26/tasks.md`](phases/phase-26/tasks.md).

---

## Phase 27 — Agent Persona Markdown Migration and Skill Subagent Guidance Standardization

### Overview

Phase 27 normalizes the `agent_personas/` directory by migrating all persona filenames from `.yaml` to `.md`, updates `scripts/validate_agent.py` to accept the new extension, audits and repairs all active documentation and specification references, removes detailed persona-usage instructions from `SKILL.md` files, standardizes the `## Companion Skills and Agent Personas` section across all 17 skills, creates or updates per-skill `subagent-guide.md` reference files with the canonical spawning opener, ensures `companion-skills.md` files cover skill relationships only, and prepares the release for Git tag `v1.21.0`.

**Workstreams:**
- **A**: Archived Validation Gate Normalization — 2 tasks
- **B**: Agent Persona File Extension Migration — 2 tasks
- **C**: Active Specification and Documentation Reference Audit — 2 tasks
- **D**: `SKILL.md` Agent Persona Guidance Audit — 2 tasks
- **E**: Standardized Companion Skills and Agent Personas Sections — 2 tasks
- **F**: Per-Skill Subagent Guides — 2 tasks
- **G**: Companion Skill Documentation Separation — 2 tasks
- **H**: Repository-Wide Validation and Release Preparation — 4 tasks

### Task Index

Tasks are ordered strictly to align with the alphabetical workstream order defined in the phase specifications of `specs/plan.md`.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T27-01 | Inventory archived phase validation files | A | — | [x] |
| T27-02 | Confirm all archived gates are completed | A | T27-01 | [x] |
| T27-03 | Rename all 10 persona files from `.yaml` to `.md` and update `validate_agent.py` | B | — | [x] |
| T27-04 | Validate persona renames and record extension-policy decision | B | T27-03 | [x] |
| T27-05 | Audit active specs and docs for `.yaml` persona references | C | T27-03 | [x] |
| T27-06 | Update all in-scope active file persona path references to `.md` | C | T27-05 | [x] |
| T27-07 | Inventory all 17 `SKILL.md` files for persona/subagent content | D | T27-06 | [x] |
| T27-08 | Remove or relocate detailed persona/subagent instructions from `SKILL.md` files | D | T27-07 | [ ] |
| T27-09 | Derive canonical `## Companion Skills and Agent Personas` section structure | E | T27-07 | [ ] |
| T27-10 | Add or normalize the section across all 17 applicable `SKILL.md` files | E | T27-09 | [ ] |
| T27-11 | Derive canonical `subagent-guide.md` structure from reference implementation | F | T27-09 | [ ] |
| T27-12 | Create or update `subagent-guide.md` for all applicable skills | F | T27-11 | [ ] |
| T27-13 | Inventory all existing `companion-skills.md` files for mixed subagent content | G | — | [ ] |
| T27-14 | Remove mixed subagent content and create missing `companion-skills.md` files | G | T27-13 | [ ] |
| T27-15 | Run static, link, and line-count validation | H | T27-08, T27-10, T27-12, T27-14 | [ ] |
| T27-16 | Confirm migration completeness: no stale `.yaml` persona references remain | H | T27-15 | [ ] |
| T27-17 | Run `ci-lint.sh` and `ci-validate.sh` validation checks | H | T27-16 | [ ] |
| T27-18 | Snapshot Phase 27 and release `v1.21.0` | H | T27-17 | [ ] |

---

## Detailed Task Specifications

### Workstream A — Archived Validation Gate Normalization

---

#### T27-01 — Inventory archived phase validation files

- **Task ID:** `T27-01`
- **Workstream:** A (Archived Validation Gate Normalization)
- **Dependencies:** None
- **Files:** `specs/phases/` (Scan — all 26 archived `validation.md` files)
- **Goal:** Inspect every `specs/phases/phase-*/validation.md` file and record which gate format each file uses (`[x]`, `[ ]`, or other).

**Verification:**
- A complete inventory table lists all 26 files with their gate-completion status.
- Any `[ ]` incomplete gates found are flagged for remediation before T27-02 completes.

---

#### T27-02 — Confirm all archived gates are completed

- **Task ID:** `T27-02`
- **Workstream:** A (Archived Validation Gate Normalization)
- **Dependencies:** T27-01
- **Files:** `specs/phases/` (any files flagged in T27-01)
- **Goal:** Confirm that every archived validation gate is `[x]`. Document any exceptions discovered and remediate them; if all gates are already `[x]`, document the confirmation result with no file changes required.

**Verification:**
- `grep -r "- \[ \]" specs/phases/` returns no output.
- Inventory record or planning note documents the confirmation outcome.

---

### Workstream B — Agent Persona File Extension Migration

---

#### T27-03 — Rename all 10 persona files from `.yaml` to `.md` and update `validate_agent.py`

- **Task ID:** `T27-03`
- **Workstream:** B (Agent Persona File Extension Migration)
- **Dependencies:** None
- **Files:** `agent_personas/gh-workflows-runner.yaml`, `agent_personas/git-workflows-runner.yaml`, `agent_personas/go-qa-runner.yaml`, `agent_personas/python-qa-runner.yaml`, `agent_personas/quick-commit-agent.yaml`, `agent_personas/release-changelog-validator.yaml`, `agent_personas/release-qa-reviewer.yaml`, `agent_personas/rust-qa-runner.yaml`, `agent_personas/sdd-snapshot-agent.yaml`, `agent_personas/sdd-status-analyzer.yaml`, `scripts/validate_agent.py`
- **Goal:** Execute all 10 `git mv` renames from `.yaml` to `.md` and update `scripts/validate_agent.py` to accept `.md` as a valid persona extension — or require it as the new convention — so post-rename validation exits 0 for all renamed files.

**Steps:**
1. Pre-flight check: confirm no `agent_personas/*.md` file already exists (collision guard).
2. For each of the 10 files: `git mv agent_personas/<name>.yaml agent_personas/<name>.md`.
3. Update `scripts/validate_agent.py` extension acceptance logic (decision per T27-04).
4. Run `python3 scripts/validate_agent.py` against all renamed files and confirm exit 0 with no warnings.

**Verification:**
- `ls agent_personas/*.yaml` returns no matches (or `No such file or directory`).
- `ls agent_personas/*.md` lists all 10 renamed files.
- `python3 scripts/validate_agent.py` exits 0 with no extension warnings for any `.md` persona file.

---

#### T27-04 — Validate persona renames and record extension-policy decision

- **Task ID:** `T27-04`
- **Workstream:** B (Agent Persona File Extension Migration)
- **Dependencies:** T27-03
- **Files:** `specs/decisions.md`
- **Goal:** Confirm the rename map is complete and there are no broken links to the renamed files; record the extension-policy decision (accept both `.yaml` and `.md`, or require `.md` only) in `specs/decisions.md` as a new decision entry.

**Verification:**
- No `.yaml` files remain in `agent_personas/`.
- `specs/decisions.md` contains a new decision entry documenting the `.yaml` → `.md` migration policy and the `validate_agent.py` extension convention chosen.

---

### Workstream C — Active Specification and Documentation Reference Audit

---

#### T27-05 — Audit active specs and docs for `.yaml` persona references

- **Task ID:** `T27-05`
- **Workstream:** C (Active Specification and Documentation Reference Audit)
- **Dependencies:** T27-03
- **Files:** `README.md`, `specs/spec-index.md`, `specs/tasks.md`, `specs/decisions.md`, `docs/ARCHITECTURE.md` (Scan)
- **Goal:** Scan all active (non-frozen) files for references to `agent_personas/*.yaml` or `agents/*.yaml` paths; classify each occurrence as a forward-instruction reference (must be updated) or a historical record (must be preserved).

**Verification:**
- A classified list of all occurrences is compiled.
- Every forward-instruction reference is flagged for update in T27-06.
- Every historical record is explicitly flagged as preserve.

---

#### T27-06 — Update all in-scope active file persona path references to `.md`

- **Task ID:** `T27-06`
- **Workstream:** C (Active Specification and Documentation Reference Audit)
- **Dependencies:** T27-05
- **Files:** `README.md`, `specs/spec-index.md`, `specs/tasks.md`, `specs/decisions.md`, `docs/ARCHITECTURE.md` (as applicable from T27-05)
- **Goal:** Apply all updates identified in T27-05: update the 10 persona links in `README.md`, update the 5 `agents/*.yaml` rows in `specs/spec-index.md`, update the governance tip in `specs/tasks.md`, update forward-instruction references in `specs/decisions.md`, and update any `.yaml` persona path references in `docs/ARCHITECTURE.md`.

**Verification:**
- `grep -n "agent_personas.*\.yaml" README.md` returns no output.
- `grep -n "agents.*\.yaml" specs/spec-index.md` returns no output.
- No active in-scope file instructs creation, update, or enhancement of a `.yaml` agent-persona file.
- Historical decision records in `specs/decisions.md` are unchanged.

---

### Workstream D — `SKILL.md` Agent Persona Guidance Audit

---

#### T27-07 — Inventory all 17 `SKILL.md` files for persona/subagent content

- **Task ID:** `T27-07`
- **Workstream:** D (`SKILL.md` Agent Persona Guidance Audit)
- **Dependencies:** T27-06
- **Files:** `skills/*/SKILL.md` (all 17, Scan)
- **Goal:** For each of the 17 `SKILL.md` files, record: current line count, whether detailed persona/subagent instructions are present, what content is a candidate for relocation to `subagent-guide.md`, and any `.yaml`-path references that must be updated to `.md`.

**Verification:**
- Inventory table lists all 17 skills with line count, persona/subagent content presence, and relocation candidates.


**Result:** [`specs/t27-07-skill-inventory.md`](t27-07-skill-inventory.md) — 8 of 17 skills contain detailed persona/subagent instructions; 7 are candidates for relocation to `subagent-guide.md`; 0 files have `.yaml` persona-path references requiring update.


---

#### T27-08 — Remove or relocate detailed persona/subagent instructions from `SKILL.md` files

- **Task ID:** `T27-08`
- **Workstream:** D (`SKILL.md` Agent Persona Guidance Audit)
- **Dependencies:** T27-07
- **Files:** `skills/*/SKILL.md` (affected files identified in T27-07)
- **Goal:** Remove or relocate all detailed persona-usage procedures, spawn invocation blocks, persona prompt templates, and `.yaml`-path references from each affected `SKILL.md`, retaining only concise routing pointers to the skill's `subagent-guide.md`.

**Verification:**
- No affected `SKILL.md` contains detailed subagent spawning instructions that belong in a `subagent-guide.md`.
- Every affected `SKILL.md` retains a concise routing pointer to its `subagent-guide.md`.
- Every `SKILL.md` is ≤ 500 lines after changes (`wc -l skills/*/SKILL.md` — all files ≤ 500).

---

### Workstream E — Standardized Companion Skills and Agent Personas Sections

---

#### T27-09 — Derive canonical `## Companion Skills and Agent Personas` section structure

- **Task ID:** `T27-09`
- **Workstream:** E (Standardized Companion Skills and Agent Personas Sections)
- **Dependencies:** T27-07
- **Files:** `skills/sdd-docs/SKILL.md` (Read — canonical reference)
- **Goal:** Read `skills/sdd-docs/SKILL.md` to extract and document the canonical three-subsection structure (`### Companion Skills`, `### Delegatable Agent Personas`, `### Subagent Usage Patterns`) as the normalization template for all other skills.

**Verification:**
- Canonical section template is documented and ready for application in T27-10.
- `skills/sdd-docs/SKILL.md` is confirmed unchanged by this task.

---

#### T27-10 — Add or normalize the section across all 17 applicable `SKILL.md` files

- **Task ID:** `T27-10`
- **Workstream:** E (Standardized Companion Skills and Agent Personas Sections)
- **Dependencies:** T27-09
- **Files:** All 17 `skills/*/SKILL.md` files
- **Goal:** Apply the canonical `## Companion Skills and Agent Personas` section (with all three required subsections) to every applicable `SKILL.md`. Skills already compliant are verified unchanged; non-compliant skills are normalized. Only real, verified relationships from repository content may be listed — no invented personas or companion-skill relationships.

**Steps:**
1. `skills/sdd-docs/SKILL.md` — verify already compliant; no changes.
2. `skills/sdd-populate-tasks/SKILL.md` — normalize to canonical parent heading.
3. `skills/sdd-rotate-phase/SKILL.md` — restructure existing `## Companion Skills` and `## Subagent Usage` sections under canonical heading.
4. `skills/sdd-status/SKILL.md` — restructure existing sections under canonical heading.
5. `skills/sdd-plan-next-phase/SKILL.md` — add or complete missing subsections.
6. `skills/release-prepare/SKILL.md` — add section with applicable personas.
7. `skills/release-publish/SKILL.md` — add section with applicable personas.
8. `skills/quick-commit/SKILL.md` — add section with `quick-commit-agent` persona.
9. `skills/task-verify/SKILL.md` — add section; note parallel subagent usage pattern.
10. `skills/sdd-validate/SKILL.md` — add section with `git-workflows-runner` persona.
11. `skills/git-workflows/SKILL.md` — add section; if no subagent used, document N/A.
12. `skills/go-qa/SKILL.md` — add section with `go-qa-runner` persona.
13. `skills/rust-qa/SKILL.md` — add section with `rust-qa-runner` persona.
14. `skills/python-qa/SKILL.md` — add section with `python-qa-runner` persona.
15. `skills/task-implement/SKILL.md` — add section; note no dedicated subagent used.
16. `skills/task-commit/SKILL.md` — add section; note no dedicated subagent used.
17. `skills/task-merge/SKILL.md` — add section; note no dedicated subagent used.

**Verification:**
- All 17 `SKILL.md` files have exactly the canonical `## Companion Skills and Agent Personas` section with the three required subsections.
- No empty, invented, or misleading persona relationships are present.
- All files are ≤ 500 lines after additions.

---

### Workstream F — Per-Skill Subagent Guides

---

#### T27-11 — Derive canonical `subagent-guide.md` structure from reference implementation

- **Task ID:** `T27-11`
- **Workstream:** F (Per-Skill Subagent Guides)
- **Dependencies:** T27-09
- **Files:** `skills/sdd-docs/references/subagent-guide.md` (Read — canonical reference)
- **Goal:** Read `skills/sdd-docs/references/subagent-guide.md` to extract and document the canonical `subagent-guide.md` structure as the template for new and updated guides, including the required canonical opener: `**Act as the <agent_persona> agent persona ... **`.

**Verification:**
- Canonical `subagent-guide.md` template is documented and ready for application in T27-12.
- The canonical opener format is confirmed: `**Act as the <agent_persona> agent persona ... **`

---

#### T27-12 — Create or update `subagent-guide.md` for all applicable skills

- **Task ID:** `T27-12`
- **Workstream:** F (Per-Skill Subagent Guides)
- **Dependencies:** T27-11
- **Files:** `skills/quick-commit/references/subagent-guide.md`, `skills/release-prepare/references/subagent-guide.md`, `skills/sdd-docs/references/subagent-guide.md`, `skills/sdd-rotate-phase/references/subagent-guide.md`, `skills/sdd-status/references/subagent-guide.md`, `skills/sdd-populate-tasks/references/subagent-guide.md` (create), `skills/release-publish/references/subagent-guide.md` (create), `skills/go-qa/references/subagent-guide.md` (create), `skills/rust-qa/references/subagent-guide.md` (create), `skills/python-qa/references/subagent-guide.md` (create), `skills/task-verify/references/subagent-guide.md` (create), `skills/sdd-validate/references/subagent-guide.md` (create)
- **Goal:** Create `subagent-guide.md` for every skill missing one (7 new files) and update existing guides (5 files) to standardize all subagent-spawning examples to the canonical opener. Confirm whether `skills/git-workflows` spawns subagents; create or note N/A accordingly.

**Steps:**
1. Update existing guides for canonical opener: `quick-commit`, `release-prepare`, `sdd-docs`, `sdd-rotate-phase`, `sdd-status`.
2. Create new `subagent-guide.md` for: `sdd-populate-tasks` (headless runners), `release-publish` (parallel subagents), `go-qa` (`go-qa-runner`), `rust-qa` (`rust-qa-runner`), `python-qa` (`python-qa-runner`), `task-verify` (parallel suite subagents), `sdd-validate` (`git-workflows-runner`).
3. Inspect `skills/git-workflows/SKILL.md` to confirm whether it spawns subagents; create guide if applicable, otherwise document N/A in `skills/git-workflows/references/`.
4. Verify each corresponding `SKILL.md` contains a concise pointer to its `subagent-guide.md`.

**Verification:**
- Every skill that uses subagents has a compliant `subagent-guide.md` in its `references/` directory.
- Every subagent-spawning pattern across all `subagent-guide.md` files uses the canonical opener `**Act as the <agent_persona> agent persona ... **`.
- Every `SKILL.md` that has a `subagent-guide.md` contains a concise routing pointer to it.
- Detailed invocation content lives only in the `subagent-guide.md`, not in the `SKILL.md`.

---

### Workstream G — Companion Skill Documentation Separation

---

#### T27-13 — Inventory all existing `companion-skills.md` files for mixed subagent content

- **Task ID:** `T27-13`
- **Workstream:** G (Companion Skill Documentation Separation)
- **Dependencies:** None
- **Files:** `skills/sdd-docs/references/companion-skills.md`, `skills/sdd-plan-next-phase/references/companion-skills.md`, `skills/sdd-populate-tasks/references/companion-skills.md`, `skills/sdd-rotate-phase/references/companion-skills.md`, `skills/sdd-status/references/companion-skills.md`, `skills/sdd-validate/references/companion-skills.md`, `skills/task-commit/references/companion-skills.md`, `skills/task-implement/references/companion-skills.md`, `skills/task-merge/references/companion-skills.md`, `skills/task-verify/references/companion-skills.md` (all 10, Scan)
- **Goal:** Inspect each of the 10 existing `companion-skills.md` files for mixed subagent or agent-persona usage instructions, spawning patterns, or persona prompt openers. Document which files contain mixed content requiring removal and where that content should be relocated.

**Verification:**
- Inventory table lists all 10 files with a classification: clean (skill relationships only) or mixed (contains subagent/persona content requiring removal).
- Relocation destination is documented for every piece of mixed content identified.

---

#### T27-14 — Remove mixed subagent content and create missing `companion-skills.md` files

- **Task ID:** `T27-14`
- **Workstream:** G (Companion Skill Documentation Separation)
- **Dependencies:** T27-13
- **Files:** Affected `companion-skills.md` files from T27-13; new files: `skills/go-qa/references/companion-skills.md`, `skills/rust-qa/references/companion-skills.md`, `skills/python-qa/references/companion-skills.md`, `skills/release-prepare/references/companion-skills.md`, `skills/release-publish/references/companion-skills.md`, `skills/git-workflows/references/companion-skills.md`, `skills/quick-commit/references/companion-skills.md` (create if applicable after per-skill inspection)
- **Goal:** Remove subagent and agent-persona usage instructions from any `companion-skills.md` that contains them (relocating to applicable `subagent-guide.md`); create missing `companion-skills.md` files for the 7 skills that may need them, documenting only verified skill-relationship content.

**Verification:**
- Every `companion-skills.md` covers skill relationships only; no spawning instructions, persona openers, or delegation procedures remain.
- Every newly created `companion-skills.md` documents only real companion-skill relationships verified from repository content — no invented relationships.
- Removed subagent content is confirmed present in the applicable `subagent-guide.md`.

---

### Workstream H — Repository-Wide Validation and Release Preparation

---

#### T27-15 — Run static, link, and line-count validation

- **Task ID:** `T27-15`
- **Workstream:** H (Repository-Wide Validation and Release Preparation)
- **Dependencies:** T27-08, T27-10, T27-12, T27-14
- **Files:** Entire repository (Validate)
- **Goal:** Execute static validation (no `.yaml` files in `agent_personas/`; `validate_agent.py` exits 0), link validation (all Markdown links to persona files resolve to `.md` targets), and line-count compliance (`wc -l skills/*/SKILL.md` — all ≤ 500).

**Verification:**
- `ls agent_personas/*.yaml` returns no matches.
- `python3 scripts/validate_agent.py` exits 0 for every file in `agent_personas/`.
- All Markdown links from `README.md`, `specs/`, and `skills/*/SKILL.md` to persona files resolve to `.md` targets.
- `wc -l skills/*/SKILL.md` — all files ≤ 500 lines.

---

#### T27-16 — Confirm migration completeness: no stale `.yaml` persona references remain

- **Task ID:** `T27-16`
- **Workstream:** H (Repository-Wide Validation and Release Preparation)
- **Dependencies:** T27-15
- **Files:** `README.md`, `specs/**` (active files), `docs/**`, `skills/*/SKILL.md` (Scan)
- **Goal:** Run a comprehensive grep sweep across all active files to confirm zero stale `agent_personas/*.yaml` or `agents/*.yaml` references remain in any in-scope file. Confirm all internal links among `SKILL.md`, `companion-skills.md`, `subagent-guide.md`, and renamed persona files resolve correctly.

**Verification:**
- `grep -r "agent_personas.*\.yaml\|agents.*\.yaml" README.md docs/ specs/ skills/` returns no results for active (non-archived) files.
- All internal links among `SKILL.md`, `companion-skills.md`, `subagent-guide.md`, and renamed persona files resolve correctly.
- Historical decision records in `specs/decisions.md` are preserved (not modified by the sweep).

---

#### T27-17 — Run `ci-lint.sh` and `ci-validate.sh` validation checks

- **Task ID:** `T27-17`
- **Workstream:** H (Repository-Wide Validation and Release Preparation)
- **Dependencies:** T27-16
- **Files:** Entire repository (Validate)
- **Goal:** Execute the full CI validation suite locally to confirm the repository is in a releasable state before tagging `v1.21.0`.

**Verification:**
- `bash scripts/ci-lint.sh` completes with exit code 0.
- `bash scripts/ci-validate.sh` completes with exit code 0.
- `VERSION` file, `CHANGELOG.md`, and all release metadata consistently reference target `1.21.0`.

---

#### T27-18 — Snapshot Phase 27 and release `v1.21.0`

- **Task ID:** `T27-18`
- **Workstream:** H (Repository-Wide Validation and Release Preparation)
- **Dependencies:** T27-17
- **Files:** `specs/`, `VERSION`, `CHANGELOG.md`, `README.md`
- **Goal:** Snapshot Phase 27 specifications into `specs/phases/phase-27/`, ensure all exit criteria, validation gates, merge readiness checklists, and status fields in the snapshotted/rotated files are marked as Complete (`[x]` / `✅ Complete`), bump repo version to `1.21.0`, run script to sync skill versions, finalize changelog, update `README.md` to reflect the released version and current codebase stage, and push tag `v1.21.0`.

**Steps:**
1. Snapshot Phase 27 files (`plan.md`, `tasks.md`, `validation.md`, optional `notes.md`) into `specs/phases/phase-27/`.
2. Ensure that across the rotated and snapshotted Phase 27 files (`specs/phases/phase-27/plan.md`, `specs/phases/phase-27/validation.md`, and `specs/phases/phase-27/tasks.md`):
   - All phase exit criteria checkboxes are marked completed (`- [x]`).
   - All validation gates and gate checklist items are marked completed (`[x]`).
   - The merge readiness checklist is marked completed (`- [x]`).
   - Phase status headers and table entries are set to `✅ Complete`.
   - All task statuses in the task index and detailed task specifications are marked as completed (`[x]`).
3. Update root `specs/plan.md` Phase 27 status to `✅ Complete`.
4. Bump `VERSION` file to `1.21.0` and execute `scripts/sync-skill-versions.sh`.
5. Finalize the `CHANGELOG.md` with release notes for `1.21.0`.
6. Update `README.md` to display version `1.21.0` and reflect the released stable stage of the codebase.
7. Tag the commit as `v1.21.0` and push to remote.

**Verification:**
- `specs/phases/phase-27/` exists containing `plan.md`, `tasks.md`, `validation.md`, and optionally `notes.md`.
- In `specs/phases/phase-27/`:
  - `grep -r -- "- \[ \]" specs/phases/phase-27/` returns no matches (all checkboxes are `[x]`).
  - Validation gates, exit criteria, merge readiness checklist, and task items are all marked completed.
  - Phase status is set to `✅ Complete`.
- Root `specs/plan.md` has Phase 27 status marked as `✅ Complete`.
- `README.md` is updated with version `1.21.0` and correctly reflects the current stage of the codebase.
- Git tag `v1.21.0` is successfully published.

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 27**
>
> These rules are codified in [`constitution.md §7.5`](constitution.md) and
> [`§7.6`](constitution.md) and enforced at PR review time (§6.2 checklist):
>
> 1. **Before modifying any `SKILL.md`:** You MUST activate the `skill-creator` skill.
>    Do not write or edit frontmatter or instructions without `skill-creator` active.
> 2. **Before authoring any agent persona (`agent_personas/*.md`):** You MUST activate the
>    `persona-creator` skill. Follow its structured process: identity design, tool selection,
>    output schema, behavioral constraints.
>
> *Violating these rules violates project constitution and will block PR approval.*
