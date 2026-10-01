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

Phase 26 matures and generalizes the sdd-workflower agent for Bob. It aligns the repository identity, generalizes the custom mode scope, synchronizes version references, reconciles architecture documentation, enhances the mode definition with structured SDD workflows, extracts reusable operational rules into dedicated files, defines tool permission groups, and performs a repository-wide consistency and validation pass.

**Workstreams:**
- **G**: SDD Docs Phase 26 — 3 tasks (governance, validation update, snapshot/release)
- **A**: Repository Identity Alignment — 4 tasks
- **B**: Custom Mode Scope Generalization — 3 tasks
- **C**: Version and Status Synchronization — 3 tasks
- **D**: Architecture Reconciliation — 3 tasks
- **E**: Mode Enhancement and Workflows — 3 tasks
- **F**: Rule Extraction and Categorization — 4 tasks
- **T**: Tool-Groups and Consistency — 2 tasks

### Task Index

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T26-00 | Update `specs/tasks.md` with Phase 26 tasks | G | — | [x] |
| T26-01 | Audit active files for `sdd-workflow` legacy names | A | — | [ ] |
| T26-04 | Record DEC-044 (Repository Identity decision) | A | — | [ ] |
| T26-05 | Inventory `modes/sdd-workflower.yaml` for project constraints | B | — | [ ] |
| T26-08 | Audit version strings and badges across files | C | — | [ ] |
| T26-11 | Compare skills directory with `docs/ARCHITECTURE.md` | D | — | [ ] |
| T26-14 | Conduct whole-file comparison of custom modes | E | — | [ ] |
| T26-17 | Inventory rules across mode YAML and specs | F | — | [ ] |
| T26-21 | Verify Bob's custom mode schema permissions | T | — | [ ] |
| T26-02 | Update `README.md` with standardized identity statement | A | T26-01, T26-04 | [ ] |
| T26-03 | Update installation files with identity terminology | A | T26-01, T26-04 | [ ] |
| T26-06 | Generalize identity statement in mode YAML | B | T26-05 | [ ] |
| T26-07 | Generalize target-project assumptions in mode YAML | B | T26-05 | [ ] |
| T26-09 | Update current version and capabilities in `README.md` | C | T26-08 | [ ] |
| T26-10 | Update version strings in installation examples | C | T26-08 | [ ] |
| T26-12 | Remove absent skills and update pipelines in architecture doc | D | T26-11 | [ ] |
| T26-13 | Clarify `docs/ARCHITECTURE.md` maintenance rule in specs | D | T26-11 | [ ] |
| T26-15 | Extract non-SRE workflow patterns from reference | E | T26-14 | [ ] |
| T26-16 | Add structured SDD workflow definitions to mode YAML | E | T26-15 | [ ] |
| T26-18 | Create root `rules/` and extract topic-based rules | F | T26-17 | [ ] |
| T26-19 | Format rule files with strict formatting rules | F | T26-18 | [ ] |
| T26-20 | Integrate rule-reading instructions in mode YAML | F | T26-19 | [ ] |
| T26-22 | Append complete 10 tool-groups list to mode YAML | T | T26-21 | [ ] |
| T26-23 | Run repository-wide consistency and reference checks | T | T26-02, T26-03, T26-06, T26-07, T26-09, T26-10, T26-12, T26-13, T26-16, T26-20, T26-22 | [ ] |
| T26-24 | Run `ci-lint.sh` and `ci-validate.sh` validation checks | T | T26-23 | [ ] |
| T26-30 | Run spec-driven folder structure validations | G | T26-23 | [ ] |
| T26-31 | Snapshot Phase 26 and release `v1.20.0` | G | T26-24, T26-30 | [ ] |

---

## Detailed Task Specifications

### Workstream G — SDD Docs Phase 26

#### T26-00 — Update `specs/tasks.md` with Phase 26 tasks
- **Task ID:** `T26-00`
- **Workstream:** G (SDD Docs Phase 26)
- **Dependencies:** None
- **Files:** `specs/tasks.md`
- **Goal:** Initialize `specs/tasks.md` with the complete Phase 26 task index and specifications.
- **Verification:**
  - `specs/tasks.md` exists and contains T26-00 through T26-31.
  - The task indexes and dependencies are structurally valid.

#### T26-30 — Run spec-driven folder structure validations
- **Task ID:** `T26-30`
- **Workstream:** G (SDD Docs Phase 26)
- **Dependencies:** T26-23
- **Files:** `specs/` (Validate)
- **Goal:** Run SDD validations (e.g. `sdd-validate` or custom scripts) to verify spec folder consistency.
- **Verification:**
  - Validation passes with no errors.

#### T26-31 — Snapshot Phase 26 and release `v1.20.0`
- **Task ID:** `T26-31`
- **Workstream:** G (SDD Docs Phase 26)
- **Dependencies:** T26-24, T26-30
- **Files:** `specs/`, `VERSION`, `CHANGELOG.md`
- **Goal:** Snapshot Phase 26 specification files, freeze them in `specs/phases/phase-26/`, bump repo version to `1.20.0`, and publish the release.
- **Verification:**
  - `specs/phases/phase-26/` exists containing snapshotted files.
  - Git tag `1.20.0` exists and matches the release version.

---

### Workstream A — Repository Identity Alignment

#### T26-01 — Audit active files for `sdd-workflow` legacy names
- **Task ID:** `T26-01`
- **Workstream:** A (Repository Identity Alignment)
- **Dependencies:** None
- **Files:** Entire workspace (Scan)
- **Goal:** Identify all occurrences of "sdd-workflow", "sdd-workflow-agent", and other obsolete terms in active (non-frozen) files.
- **Verification:**
  - Audit log produced with file names and line numbers.

#### T26-04 — Record DEC-044 (Repository Identity decision)
- **Task ID:** `T26-04`
- **Workstream:** A (Repository Identity Alignment)
- **Dependencies:** None
- **Files:** `specs/decisions.md`
- **Goal:** Document the decision to standardize the repository identity as the "sdd-workflower agent for Bob" comprising a mode, skills, and personas.
- **Verification:**
  - `specs/decisions.md` contains DEC-044 with appropriate rationale.

#### T26-02 — Update `README.md` with standardized identity statement
- **Task ID:** `T26-02`
- **Workstream:** A (Repository Identity Alignment)
- **Dependencies:** T26-01, T26-04
- **Files:** `README.md`
- **Goal:** Rewrite the introduction of `README.md` to establish the standardized identity statement.
- **Verification:**
  - `README.md` contains no active references to legacy names.
  - Identity statement clearly defines mode, skills, and personas composition.

#### T26-03 — Update installation files with identity terminology
- **Task ID:** `T26-03`
- **Workstream:** A (Repository Identity Alignment)
- **Dependencies:** T26-01, T26-04
- **Files:** `install.sh`, `install.ps1`, `docs/INSTALL.md`
- **Goal:** Update installation instructions, log messages, and scripts to use the correct repository-purpose naming.
- **Verification:**
  - `install.sh` and `install.ps1` execute dry-runs with correct banners.
  - `docs/INSTALL.md` uses synchronized terminology.

---

### Workstream B — Custom Mode Scope Generalization

#### T26-05 — Inventory `modes/sdd-workflower.yaml` for project constraints
- **Task ID:** `T26-05`
- **Workstream:** B (Custom Mode Scope Generalization)
- **Dependencies:** None
- **Files:** `modes/sdd-workflower.yaml` (Scan)
- **Goal:** Locate all hard-coded project constraints (e.g. `sdd-workflower-agent`) and classify them as package-specific, target-project-specific, example-specific, or ambiguous.
- **Verification:**
  - Classification matrix documented.

#### T26-06 — Generalize identity statement in mode YAML
- **Task ID:** `T26-06`
- **Workstream:** B (Custom Mode Scope Generalization)
- **Dependencies:** T26-05
- **Files:** `modes/sdd-workflower.yaml`
- **Goal:** Replace the project-limiting identity statement with the project-neutral statement: "You are Bob, an expert spec-driven development (SDD) orchestrator for software development projects."
- **Verification:**
  - Identity statement updated in roleDefinition.

#### T26-07 — Generalize target-project assumptions in mode YAML
- **Task ID:** `T26-07`
- **Workstream:** B (Custom Mode Scope Generalization)
- **Dependencies:** T26-05
- **Files:** `modes/sdd-workflower.yaml`
- **Goal:** Remove assumptions of coding technology or layouts from mode custom instructions, making clear that Bob derives context from the active repository's specs.
- **Verification:**
  - Instructions reviewed and verified as project-neutral.

---

### Workstream C — Version and Status Synchronization

#### T26-08 — Audit version strings and badges across files
- **Task ID:** `T26-08`
- **Workstream:** C (Version and Status Synchronization)
- **Dependencies:** None
- **Files:** Entire workspace (Scan)
- **Goal:** Scan for hard-coded version strings (`1.19.0` or `1.18.6`) in badges, examples, and scripts.
- **Verification:**
  - List of affected files compiled.

#### T26-09 — Update current version and capabilities in `README.md`
- **Task ID:** `T26-09`
- **Workstream:** C (Version and Status Synchronization)
- **Dependencies:** T26-08
- **Files:** `README.md`
- **Goal:** Update `README.md` metrics table, badges, and capability listings to reflect correct version details.
- **Verification:**
  - `README.md` displays correct release state and current version metrics.

#### T26-10 — Update version strings in installation examples
- **Task ID:** `T26-10`
- **Workstream:** C (Version and Status Synchronization)
- **Dependencies:** T26-08
- **Files:** `docs/INSTALL.md`, `install.sh`, `install.ps1`
- **Goal:** Ensure installation examples and tag lookups are configured to point to version `1.20.0` upon deployment.
- **Verification:**
  - Installation path strings correctly parameterized or updated.

---

### Workstream D — Architecture Reconciliation

#### T26-11 — Compare skills directory with `docs/ARCHITECTURE.md`
- **Task ID:** `T26-11`
- **Workstream:** D (Architecture Reconciliation)
- **Dependencies:** None
- **Files:** `skills/` (Scan), `docs/ARCHITECTURE.md` (Scan)
- **Goal:** Establish a checklist of skills in `@docs/ARCHITECTURE.md` and check them against `@skills/` directory.
- **Verification:**
  - List of stale mentions compiled (expecting `task-run`, `release-run` as stale).

#### T26-12 — Remove absent skills and update pipelines in architecture doc
- **Task ID:** `T26-12`
- **Workstream:** D (Architecture Reconciliation)
- **Dependencies:** T26-11
- **Files:** `docs/ARCHITECTURE.md`
- **Goal:** Remove stale skill references from directory layouts and skill tables, and rewrite pipeline descriptions to present them as `sdd-workflower` mode orchestrations.
- **Verification:**
  - `grep` searches for deleted skills return no matches.
  - Prose is coherent and grammatically correct.

#### T26-13 — Clarify `docs/ARCHITECTURE.md` maintenance rule in specs
- **Task ID:** `T26-13`
- **Workstream:** D (Architecture Reconciliation)
- **Dependencies:** T26-11
- **Files:** `specs/constitution.md`
- **Goal:** Ensure `specs/constitution.md` has a specific and actionable maintenance rule requiring `docs/ARCHITECTURE.md` to be reviewed whenever skills are modified.
- **Verification:**
  - `specs/constitution.md` contains the `2.4 Architecture Documentation Maintenance` section.

---

### Workstream E — Mode Enhancement and Workflows

#### T26-14 — Conduct whole-file comparison of custom modes
- **Task ID:** `T26-14`
- **Workstream:** E (Mode Enhancement and Workflows)
- **Dependencies:** None
- **Files:** `modes/sdd-workflower.yaml` (Scan), `external-references/custom_modes.yaml` (Scan)
- **Goal:** Run a complete, whole-file comparison of both custom mode definitions to identify structured workflow design patterns.
- **Verification:**
  - Key structural improvements (stages, entry/exit criteria, inputs/outputs) identified.

#### T26-15 — Extract non-SRE workflow patterns from reference
- **Task ID:** `T26-15`
- **Workstream:** E (Mode Enhancement and Workflows)
- **Dependencies:** T26-14
- **Files:** `modes/sdd-workflower.yaml`
- **Goal:** Separate applicable workflow-description patterns from SRE-specific content, filtering out incident, cloud, Kubernetes, and on-call duties.
- **Verification:**
  - Clean layout templates drafted.

#### T26-16 — Add structured SDD workflow definitions to mode YAML
- **Task ID:** `T26-16`
- **Workstream:** E (Mode Enhancement and Workflows)
- **Dependencies:** T26-15
- **Files:** `modes/sdd-workflower.yaml`
- **Goal:** Integrate five core SDD workflow blocks into `modes/sdd-workflower.yaml` with explicit step-by-step delegation logic and parameters.
- **Verification:**
  - Workflow blocks integrated.
  - YAML parses successfully.

---

### Workstream F — Rule Extraction and Categorization

#### T26-17 — Inventory rules across mode YAML and specs
- **Task ID:** `T26-17`
- **Workstream:** F (Rule Extraction and Categorization)
- **Dependencies:** None
- **Files:** `modes/sdd-workflower.yaml` (Scan), `specs/` (Scan)
- **Goal:** Scan for all explicit and implied rules to construct a flat list of rules suitable for extraction.
- **Verification:**
  - Rule inventory completed.

#### T26-18 — Create root `rules/` and extract topic-based rules
- **Task ID:** `T26-18`
- **Workstream:** F (Rule Extraction and Categorization)
- **Dependencies:** T26-17
- **Files:** `rules/critical.md`, `rules/code-style.md`, `rules/testing.md`, `rules/documentation.md`
- **Goal:** Create the `rules/` folder and write the four categorized Markdown rule files.
- **Verification:**
  - `rules/` directory exists containing the four files.

#### T26-19 — Format rule files with strict formatting rules
- **Task ID:** `T26-19`
- **Workstream:** F (Rule Extraction and Categorization)
- **Dependencies:** T26-18
- **Files:** `rules/*.md`
- **Goal:** Format every rule file to have exactly one level-one heading and top-level unordered list items only.
- **Verification:**
  - Rule files conform to formatting standards with no paragraphs or tables.

#### T26-20 — Integrate rule-reading instructions in mode YAML
- **Task ID:** `T26-20`
- **Workstream:** F (Rule Extraction and Categorization)
- **Dependencies:** T26-19
- **Files:** `modes/sdd-workflower.yaml`
- **Goal:** Add a custom instruction to `modes/sdd-workflower.yaml` prompting Bob to read relevant external rules before starting workflows.
- **Verification:**
  - Instruction is present in the customInstructions section.

---

### Workstream T — Tool-Groups and Consistency

#### T26-21 — Verify Bob's custom mode schema permissions
- **Task ID:** `T26-21`
- **Workstream:** T (Tool-Groups and Consistency)
- **Dependencies:** None
- **Files:** `modes/sdd-workflower.yaml` (Scan)
- **Goal:** Verify standard tool-group names natively supported by Bob custom mode schema and identify any compatibility behaviors.
- **Verification:**
  - Permissions model documented.

#### T26-22 — Append complete 10 tool-groups list to mode YAML
- **Task ID:** `T26-22`
- **Workstream:** T (Tool-Groups and Consistency)
- **Dependencies:** T26-21
- **Files:** `modes/sdd-workflower.yaml`
- **Goal:** Append the `groups:` list containing all 10 values to the end of `modes/sdd-workflower.yaml` at correct indentation.
- **Verification:**
  - Mode definition has a `groups` field with all 10 scalar items.

#### T26-23 — Run repository-wide consistency and reference checks
- **Task ID:** `T26-23`
- **Workstream:** T (Tool-Groups and Consistency)
- **Dependencies:** T26-02, T26-03, T26-06, T26-07, T26-09, T26-10, T26-12, T26-13, T26-16, T26-20, T26-22
- **Files:** Entire workspace (Validate)
- **Goal:** Perform a final consistency check to verify all paths, naming conventions, versions, and cross-references are structurally valid.
- **Verification:**
  - Verification returns zero failures.

#### T26-24 — Run `ci-lint.sh` and `ci-validate.sh` validation checks
- **Task ID:** `T26-24`
- **Workstream:** T (Tool-Groups and Consistency)
- **Dependencies:** T26-23
- **Files:** Entire workspace (Validate)
- **Goal:** Run core validation scripts locally to confirm complete syntactic and metadata compliance.
- **Verification:**
  - Scripts exit with code 0.
