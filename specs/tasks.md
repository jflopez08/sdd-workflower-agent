# Current Tasks — SDD Workflow Skills

**Phase:** 26 — `sdd-workflower` Agent Alignment, Mode Enhancement & Rule Extraction

**Version:** v1.19.0 → v1.20.0

**Target Release:** `v1.20.0`

**Status:** 🔵 In Progress

---

> **Lifecycle notice**
>
> At Phase 26 close, this file will be snapshotted to
> `specs/phases/phase-26/tasks.md` before root rotation.
>
> **Phase 25 tasks** are archived in [`specs/phases/phase-25/tasks.md`](phases/phase-25/tasks.md).

---

## Phase 26 — `sdd-workflower` Agent Alignment, Mode Enhancement & Rule Extraction

### Overview

Phase 26 matures and generalizes the `sdd-workflower` agent for Bob. It aligns the repository identity, generalizes the custom mode scope, synchronizes version references, reconciles architecture documentation, enhances the mode definition with structured SDD workflows, extracts reusable operational rules into dedicated files, defines tool permission groups, and performs a repository-wide consistency and validation pass.

**Workstreams:**
- **A**: Repository Identity Alignment — 5 tasks
- **B**: Custom Mode Scope Generalization — 3 tasks
- **C**: Version and Status Synchronization — 3 tasks
- **D**: Architecture Reconciliation — 3 tasks
- **E**: Mode Enhancement and Workflows — 3 tasks
- **F**: Rule Extraction and Categorization — 4 tasks
- **T**: Tool-Groups and Consistency — 4 tasks
- **G**: SDD Docs Phase 26 — 4 tasks

### Task Index

Tasks are ordered strictly to align with the alphabetical workstream order defined in the phase specifications of `specs/plan.md`.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T26-01 | Audit active files for `sdd-workflow` legacy names | A | — | [x] |
| T26-02 | Record DEC-044 (Repository Identity decision) | A | — | [x] |
| T26-03 | Update `README.md` with standardized identity statement | A | T26-01, T26-02 | [x] |
| T26-04 | Update installation files with identity terminology | A | T26-01, T26-02 | [x] |
| T26-05 | Specification Terminology Standardization | A | T26-01, T26-02 | [x] |
| T26-06 | Mode Scope & Assumption Audit | B | — | [x] |
| T26-07 | Generalize identity statement in mode YAML | B | T26-06 | [ ] |
| T26-08 | Generalize target-project assumptions in mode YAML | B | T26-06 | [ ] |
| T26-09 | Version Reference Inventory | C | — | [ ] |
| T26-10 | Update current version and capabilities in `README.md` | C | T26-09 | [ ] |
| T26-11 | Update version strings in installation examples | C | T26-09 | [ ] |
| T26-12 | Skill Inventory & Evidence Verification | D | — | [ ] |
| T26-13 | Remove absent skills and update pipelines in architecture doc | D | T26-12 | [ ] |
| T26-14 | Clarify `docs/ARCHITECTURE.md` maintenance rule in specs | D | T26-12 | [ ] |
| T26-15 | Conduct whole-file comparison of custom modes | E | — | [ ] |
| T26-16 | Extract non-SRE workflow patterns from reference | E | T26-15 | [ ] |
| T26-17 | Add structured SDD workflow definitions to mode YAML | E | T26-16 | [ ] |
| T26-18 | Inventory rules across mode YAML and specs | F | T26-17 | [ ] |
| T26-19 | Create root `rules/` and extract topic-based rules | F | T26-18 | [ ] |
| T26-20 | Format rule files with strict formatting rules | F | T26-19 | [ ] |
| T26-21 | Integrate rule-reading instructions in mode YAML | F | T26-20 | [ ] |
| T26-22 | Verify Bob's custom mode schema permissions | T | — | [ ] |
| T26-23 | Append complete 10 tool-groups list to mode YAML | T | T26-22 | [ ] |
| T26-24 | Run repository-wide consistency and reference checks | T | T26-03, T26-04, T26-05, T26-07, T26-08, T26-10, T26-11, T26-13, T26-14, T26-17, T26-21, T26-23 | [ ] |
| T26-25 | Run `ci-lint.sh` and `ci-validate.sh` validation checks | T | T26-24 | [ ] |
| T26-26 | Update `specs/tasks.md` (this file) | G | — | [x] <!-- self-completing: authoring this file is the task --> |
| T26-27 | Update `specs/validation.md` with Phase 26 gates | G | T26-26 | [ ] |
| T26-28 | Run spec-driven folder structure validations | G | T26-24 | [ ] |
| T26-29 | Snapshot Phase 26 and release `v1.20.0` | G | T26-25, T26-28 | [ ] |

---

## Detailed Task Specifications

### Workstream A — Repository Identity Alignment

---

#### T26-01 — Audit active files for `sdd-workflow` legacy names

- **Task ID:** `T26-01`
- **Workstream:** A (Repository Identity Alignment)
- **Dependencies:** None
- **Files:** Entire repository (Scan)
- **Goal:** Scan active (non-frozen) codebase files for occurrences of "sdd-workflow" and "sdd-workflow-agent" to prepare for rename decisions.

**Verification:**
- Active files containing legacy names are listed and classified.
- Zero legacy occurrences remain outside of historical `specs/phases/` snapshots after subsequent tasks.

---

#### T26-02 — Record DEC-044 (Repository Identity decision)

- **Task ID:** `T26-02`
- **Workstream:** A (Repository Identity Alignment)
- **Dependencies:** None
- **Files:** `specs/decisions.md`
- **Goal:** Document the architecture alignment decision to standardize the repository identity as the "sdd-workflower agent for Bob" rather than a standalone skill set or isolated mode.

**Verification:**
- `specs/decisions.md` contains the `DEC-044` section with clear context, decision, consequences, and alternative evaluations.

---

#### T26-03 — Update `README.md` with standardized identity statement

- **Task ID:** `T26-03`
- **Workstream:** A (Repository Identity Alignment)
- **Dependencies:** T26-01, T26-02
- **Files:** `README.md`
- **Goal:** Rewrite the introduction of `README.md` to establish the standardized identity statement of the "sdd-workflower agent for Bob".

**Verification:**
- `README.md` is updated to describe the repository as a bundle of custom mode, skills collection, and personas for subagents.
- No active references to legacy names are present in `README.md`.

---

#### T26-04 — Update installation files with identity terminology

- **Task ID:** `T26-04`
- **Workstream:** A (Repository Identity Alignment)
- **Dependencies:** T26-01, T26-02
- **Files:** `install.sh`, `install.ps1`, `docs/INSTALL.md`
- **Goal:** Align installation files, scripts, banners, logging, and guides to use "sdd-workflower agent for Bob" terminology.

**Verification:**
- `install.sh` and `install.ps1` execute with correct package name banners and output logs.
- `docs/INSTALL.md` uses synchronized terminology.

---

#### T26-05 — Specification Terminology Standardization

- **Task ID:** `T26-05`
- **Workstream:** A (Repository Identity Alignment)
- **Dependencies:** T26-01, T26-02
- **Files:** `specs/spec-index.md`, `specs/requirements.md`, `specs/constitution.md`
- **Goal:** Standardize identity statements across active spec documents, eliminating descriptions of the repo as only a skill collection or isolated mode.

**Verification:**
- All three specifications consistently use standard bundle terminology.

---

### Workstream B — Custom Mode Scope Generalization

---

#### T26-06 — Mode Scope & Assumption Audit

- **Task ID:** `T26-06`
- **Workstream:** B (Custom Mode Scope Generalization)
- **Dependencies:** None
- **Files:** `modes/sdd-workflower.yaml` (Scan)
- **Goal:** Locate and document all hard-coded project constraints and assumptions in custom mode configurations.

**Verification:**
- All occurrences are identified and categorized to prepare for generalization.

---

#### T26-07 — Generalize identity statement in mode YAML

- **Task ID:** `T26-07`
- **Workstream:** B (Custom Mode Scope Generalization)
- **Dependencies:** T26-06
- **Files:** `modes/sdd-workflower.yaml`
- **Goal:** Replace the role definition statement in custom mode with the project-neutral identity statement.

**Verification:**
- `modes/sdd-workflower.yaml` contains: `"You are Bob, an expert spec-driven development (SDD) orchestrator for software development projects."`

---

#### T26-08 — Generalize target-project assumptions in mode YAML

- **Task ID:** `T26-08`
- **Workstream:** B (Custom Mode Scope Generalization)
- **Dependencies:** T26-06
- **Files:** `modes/sdd-workflower.yaml`
- **Goal:** Strip out any tech stack assumptions (e.g., Rust, Python, Go, Make, Ruff) from custom instructions, directing Bob to derive target-project context dynamically from active specs.

**Verification:**
- Instructions guide Bob to discover project-specific languages and layouts dynamically from workspace files like `constitution.md` or `plan.md`.
- No target-project assumptions remain hard-coded in custom instructions.

---

### Workstream C — Version and Status Synchronization

---

#### T26-09 — Version Reference Inventory

- **Task ID:** `T26-09`
- **Workstream:** C (Version and Status Synchronization)
- **Dependencies:** None
- **Files:** Entire repository (Scan)
- **Goal:** Scan active codebase files for version strings (`1.19.0`, `1.18.6`, etc.) and establish an inventory of required updates.

**Verification:**
- Inventory is compiled identifying all files needing version alignment to target release `1.20.0`.

---

#### T26-10 — Update current version and capabilities in `README.md`

- **Task ID:** `T26-10`
- **Workstream:** C (Version and Status Synchronization)
- **Dependencies:** T26-09
- **Files:** `README.md`
- **Goal:** Update version references, capabilities matrix, and progress indicators in `README.md`.

**Verification:**
- `README.md` badges and tables reflect `1.19.0` in progress, targeting `1.20.0`.

---

#### T26-11 — Update version strings in installation examples

- **Task ID:** `T26-11`
- **Workstream:** C (Version and Status Synchronization)
- **Dependencies:** T26-09
- **Files:** `docs/INSTALL.md`, `install.sh`, `install.ps1`, `release-notes/RELEASE_NOTES.md`, `CHANGELOG.md`
- **Goal:** Update installation examples and command snippets to target the upcoming version `1.20.0` upon release, prepare the release notes draft, and create the draft `CHANGELOG.md` entry for `v1.20.0`.

**Verification:**
- `docs/INSTALL.md`, `install.sh`, and `install.ps1` contain synchronized versions targeting `1.20.0` for deployment.
- `release-notes/RELEASE_NOTES.md` exists and contains release draft contents.
- `CHANGELOG.md` contains a draft `## [1.20.0]` section header with placeholder release notes, ready for finalization at T26-29.

---

### Workstream D — Architecture Reconciliation

---

#### T26-12 — Skill Inventory & Evidence Verification

- **Task ID:** `T26-12`
- **Workstream:** D (Architecture Reconciliation)
- **Dependencies:** None
- **Files:** `skills/` (Scan), `docs/ARCHITECTURE.md` (Scan)
- **Goal:** Establish a checklist of skills in architecture docs and compare them against active `skills/` directories.

**Verification:**
- Deletion status of `task-run` and `release-run` skills is confirmed.

---

#### T26-13 — Remove absent skills and update pipelines in architecture doc

- **Task ID:** `T26-13`
- **Workstream:** D (Architecture Reconciliation)
- **Dependencies:** T26-12
- **Files:** `docs/ARCHITECTURE.md`
- **Goal:** Remove deleted skill references and rewrite pipeline sections as mode-orchestrated workflows coordination.

**Verification:**
- Stale mentions of `task-run` and `release-run` are removed from layouts and tables in `docs/ARCHITECTURE.md`.
- Task Execution Pipeline and Release Pipeline sections depict cohesive workflows orchestrated by the `sdd-workflower` mode.

---

#### T26-14 — Clarify `docs/ARCHITECTURE.md` maintenance rule in specs

- **Task ID:** `T26-14`
- **Workstream:** D (Architecture Reconciliation)
- **Dependencies:** T26-12
- **Files:** `specs/constitution.md`
- **Goal:** Add section `2.4 Architecture Documentation Maintenance` to enforce documentation hygiene.

**Verification:**
- `specs/constitution.md` contains the new rule mandating `docs/ARCHITECTURE.md` review and updates when skills are modified.

---

### Workstream E — Mode Enhancement and Workflows

---

#### T26-15 — Conduct whole-file comparison of custom modes

- **Task ID:** `T26-15`
- **Workstream:** E (Mode Enhancement and Workflows)
- **Dependencies:** None
- **Files:** `modes/sdd-workflower.yaml` (Scan), `external-references/custom_modes.yaml` (Scan)
- **Goal:** Perform comparative analysis of the custom modes to identify advanced stages, inputs, and delegation structures.

**Verification:**
- Comprehensive list of architectural improvements is compiled.

---

#### T26-16 — Extract non-SRE workflow patterns from reference

- **Task ID:** `T26-16`
- **Workstream:** E (Mode Enhancement and Workflows)
- **Dependencies:** T26-15
- **Files:** `modes/sdd-workflower.yaml`
- **Goal:** Filter out any SRE-specific terms (such as incident, on-call, Kubernetes, or Prometheus) while extracting structured SDD workflow patterns from the reference custom modes.

**Verification:**
- Extracted patterns contain zero SRE-specific terms, infrastructure management, or container operations.

---

#### T26-17 — Add structured SDD workflow definitions to mode YAML

- **Task ID:** `T26-17`
- **Workstream:** E (Mode Enhancement and Workflows)
- **Dependencies:** T26-16
- **Files:** `modes/sdd-workflower.yaml`
- **Goal:** Integrate 5 structured SDD workflow blocks containing explicit steps, prerequisites, inputs/outputs, delegation, and completion rules.

**Verification:**
- Custom mode YAML includes workflow definitions for SDD Setup, Task Planning, Task Execution, Release, and Phase Cadence.
- Explicit delegation syntax using `use_skill` and subagents is defined.
- Each workflow block defines error recovery behavior (what Bob does if a step fails or a prerequisite is unmet) and explicit completion criteria (observable conditions that mark the workflow done).

---

### Workstream F — Rule Extraction and Categorization

---

#### T26-18 — Inventory rules across mode YAML and specs

- **Task ID:** `T26-18`
- **Workstream:** F (Rule Extraction and Categorization)
- **Dependencies:** T26-17
- **Files:** `modes/sdd-workflower.yaml` (Scan), `specs/` (Scan)
- **Goal:** Collect all explicit and implied coding, testing, styling, and documentation rules.

**Verification:**
- Rule inventory is created with clear mappings to existing codebase files.

---

#### T26-19 — Create root `rules/` and extract topic-based rules

- **Task ID:** `T26-19`
- **Workstream:** F (Rule Extraction and Categorization)
- **Dependencies:** T26-18
- **Files:** `rules/critical.md`, `rules/code-style.md`, `rules/testing.md`, `rules/documentation.md`
- **Goal:** Establish a root-level `rules/` directory containing four distinct topic-based files with actionable rules.

**Verification:**
- All four markdown files are created under the new `rules/` folder.

---

#### T26-20 — Format rule files with strict formatting rules

- **Task ID:** `T26-20`
- **Workstream:** F (Rule Extraction and Categorization)
- **Dependencies:** T26-19
- **Files:** `rules/*.md`
- **Goal:** Apply flat unordered list formatting with a single level-one heading to each rule file, strictly avoiding intro prose, subheadings, tables, or nested lists. Establish rule precedence and eliminate cross-file duplication.

**Verification:**
- Every file in `rules/` contains exactly one level-one heading.
- Only a flat unordered list is present under the heading, with zero paragraphs, nested lists, or tables.
- Rules that appear in `rules/critical.md` are not duplicated in any topic file (`code-style.md`, `testing.md`, `documentation.md`).
- `rules/critical.md` contains a header comment or lead rule documenting the precedence order: critical rules override all topic-file rules on conflict.
- Each rule has a single authoritative home; no rule text is copy-pasted across files.

---

#### T26-21 — Integrate rule-reading instructions in mode YAML

- **Task ID:** `T26-21`
- **Workstream:** F (Rule Extraction and Categorization)
- **Dependencies:** T26-20
- **Files:** `modes/sdd-workflower.yaml`
- **Goal:** Add instruction prompting Bob to manually read the appropriate external rule files before executing workflows.

**Verification:**
- Instruction is integrated into the custom instructions section of `modes/sdd-workflower.yaml`.

---

### Workstream T — Tool-Groups and Consistency

---

#### T26-22 — Verify Bob's custom mode schema permissions

- **Task ID:** `T26-22`
- **Workstream:** T (Tool-Groups and Consistency)
- **Dependencies:** None
- **Files:** `modes/sdd-workflower.yaml` (Scan)
- **Goal:** Confirm standard tool-group names natively supported by Bob custom mode schema.

**Verification:**
- Supported tool-group permission structures are verified against the Bob mode schema.

---

#### T26-23 — Append complete 10 tool-groups list to mode YAML

- **Task ID:** `T26-23`
- **Workstream:** T (Tool-Groups and Consistency)
- **Dependencies:** T26-22
- **Files:** `modes/sdd-workflower.yaml`
- **Goal:** Append the complete 10-item `groups` list matching Bob's custom mode schema permissions.

**Verification:**
- `groups:` list contains exactly: `read`, `edit`, `browser`, `execute`, `mcp`, `skill`, `todo`, `subtask`, `subagent`, and `mode`.
- YAML parses successfully.

---

#### T26-24 — Run repository-wide consistency and reference checks

- **Task ID:** `T26-24`
- **Workstream:** T (Tool-Groups and Consistency)
- **Dependencies:** T26-03, T26-04, T26-05, T26-07, T26-08, T26-10, T26-11, T26-13, T26-14, T26-17, T26-21, T26-23
- **Files:** Entire repository (Validate)
- **Goal:** Ensure complete repository consistency, validating all file paths, cross-references, versions, and naming conventions.

**Verification:**
- Full consistency check completes with zero broken links or mismatched path references.

---

#### T26-25 — Run `ci-lint.sh` and `ci-validate.sh` validation checks

- **Task ID:** `T26-25`
- **Workstream:** T (Tool-Groups and Consistency)
- **Dependencies:** T26-24
- **Files:** Entire repository (Validate)
- **Goal:** Execute CI scripts locally to ensure full validation and schema compliance.

**Verification:**
- `bash scripts/ci-lint.sh` and `bash scripts/ci-validate.sh` complete with exit code 0.
- `modes/sdd-workflower.yaml` passes YAML syntax validation (e.g., `yamllint` or `python3 -c "import yaml; yaml.safe_load(open('modes/sdd-workflower.yaml'))"`) with no errors.
- Every file in `rules/` contains exactly one level-one heading followed only by a flat unordered list — verified by a formatting check (e.g., `grep -c '^#' rules/*.md` returns `1` per file; `grep -c '^##' rules/*.md` returns `0` per file).

---

### Workstream G — SDD Docs Phase 26

---

#### T26-26 — Update `specs/tasks.md` (this file)

- **Task ID:** `T26-26`
- **Workstream:** G (SDD Docs Phase 26)
- **Dependencies:** None
- **Files:** `specs/tasks.md`
- **Goal:** Initialize `specs/tasks.md` with the complete Phase 26 task index and specifications matching the alphabetical workstream sequence of `plan.md`.

**Verification:**
- `specs/tasks.md` contains T26-01 through T26-29.
- The phase, version transition, target release, workstreams, and dependencies match Phase 26 in `specs/plan.md`.

---

#### T26-27 — Update `specs/validation.md` with Phase 26 gates

- **Task ID:** `T26-27`
- **Workstream:** G (SDD Docs Phase 26)
- **Dependencies:** T26-26
- **Files:** `specs/validation.md`
- **Goal:** Define objective Phase 26 validation gates aligned with the updated task sequence.

**Verification:**
- `specs/validation.md` contains mappings matching the newly ordered task IDs T26-01 through T26-29.

---

#### T26-28 — Run spec-driven folder structure validations

- **Task ID:** `T26-28`
- **Workstream:** G (SDD Docs Phase 26)
- **Dependencies:** T26-24
- **Files:** `specs/` (Validate)
- **Goal:** Run SDD folder structure and spec-index compliance checks.

**Verification:**
- Validations execute and pass with no errors or warnings.

---

#### T26-29 — Snapshot Phase 26 and release `v1.20.0`

- **Task ID:** `T26-29`
- **Workstream:** G (SDD Docs Phase 26)
- **Dependencies:** T26-25, T26-28
- **Files:** `specs/`, `VERSION`, `CHANGELOG.md`, `README.md`
- **Goal:** Snapshot Phase 26 specifications into `specs/phases/phase-26/`, bump repo version to `1.20.0`, run script to sync skill versions, update changelog, update `README.md` to reflect the released version and current codebase stage, and push tag `v1.20.0`.

**Steps:**
1. Snapshot Phase 26 files (`plan.md`, `tasks.md`, `validation.md`, optional `notes.md`) to `specs/phases/phase-26/`.
2. Trim root `specs/plan.md` of Phase 26 details and update its roadmap status to ✅ Complete.
3. Bump `VERSION` file to `1.20.0` and execute `scripts/sync-skill-versions.sh`.
4. Finalize the `CHANGELOG.md` with release notes for `1.20.0`.
5. Update `README.md` to display version `1.20.0` and reflect the released stable stage of the codebase (updating progress status, matrices, or badges as appropriate).
6. Tag the commit as `v1.20.0` and push to remote.

**Verification:**
- `specs/phases/phase-26/` exists containing `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.
- Root `specs/plan.md` has Phase 26 details pruned and status marked as completed.
- `README.md` is updated with version `1.20.0` and correctly reflects the current stage of the codebase.
- Git tag `v1.20.0` is successfully published.

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 26**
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
