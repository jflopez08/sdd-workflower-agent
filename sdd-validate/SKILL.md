---
name: sdd-validate
description: >-
  Validate all SDD documents in a specs/ folder against the structural rules in
  specs/constitution.md. Reports gaps, missing required sections, and policy violations
  in a structured checklist. Use whenever you want to check your SDD project for
  compliance, validate document structure, or detect drift after manual edits. Trigger
  phrases include "sdd-validate", "validate my SDD docs", "check specs/ folder structure",
  "lint my spec files", "is my specs/ folder correct",
  "check for missing sections in requirements.md", "validate against constitution",
  "spec compliance check", "are my SDD documents correct", "check my specs folder",
  "validate specs/", or any request to confirm that SDD documents are structurally sound.
metadata:
  author: Product Excellence Office
  version: "1.18.2"
  display_name: SDD Validate
  short_description: Validates all SDD documents in specs/ against constitution.md and reports gaps, missing sections, and policy violations.
  iconName: checkmark
  example_prompts:
    - "Validate my SDD docs against the constitution"
    - "Check my specs/ folder for missing sections"
    - "sdd-validate — are my spec documents correct?"
    - "Lint my spec files for compliance"
    - "Is my specs/ folder structure correct?"
---

# SDD Validate

Structural validator for spec-driven development document sets. Checks each document in
`specs/` against the required sections defined in `specs/constitution.md` and this skill's
built-in rules, then produces a pass/fail checklist with actionable remediation steps.

For the full per-document section checklist, see
[`references/quick-reference.md`](references/quick-reference.md).

---

## When to Use This Skill

Run `sdd-validate` any time you want to confirm that a `specs/` folder is structurally
sound — after initial creation, after manual edits, before a phase rotation, or as part
of a PR review. It fills the gap that `scripts/validate-skill.sh` does not cover:
validating **project spec documents** rather than **skill directories**.

---

## Operating Assumptions

- SDD spec documents live in `specs/` (not `docs/`, not the project root).
- The five core documents are `requirements.md`, `plan.md`, `tasks.md`, `validation.md`,
  and `constitution.md`.
- Optional documents (`decisions.md`, `risk-register.md`, `spec-index.md`) are checked
  only if they exist.
- Phase snapshots in `specs/phases/phase-XX/` are checked if they exist.
- The skill reads actual file content — it does not execute shell scripts or Python.

---

## Validation Workflow

### Step 1 — Locate the specs/ folder

Ask the user for the path to their project root if it is not already clear from context.
Confirm that `specs/` exists at that root.

```
Expected: <project-root>/specs/
```

If `specs/` does not exist, immediately report:

```
❌ FAIL — specs/ directory not found at <project-root>/specs/
   Remediation: Run sdd-docs to initialize the specs/ folder.
```

Then stop — the remaining checks require files inside `specs/`.

### Step 2 — Inventory present documents

List all `.md` files in `specs/` (non-recursive) and in `specs/phases/` (recursive).
Build two lists:

- **Core documents present / absent** — check each of the five mandatory files.
- **Optional documents present** — note which optional files exist (checked in Step 4).

### Step 3 — Validate each core document

For each core document found, read its content and verify the required sections are
present. Use the section tables in [`references/quick-reference.md`](references/quick-reference.md).

For each missing required section, record:

```
❌ <filename> — missing section: "<section heading>"
```

For each document that passes all section checks:

```
✅ <filename> — all required sections present
```

If a core document is entirely absent:

```
❌ <filename> — FILE MISSING
   Remediation: Run sdd-docs to create this document.
```

### Step 4 — Validate optional documents (if present)

Apply the same section-presence check to any optional documents that were found in Step 2.
Use the optional-document tables in `references/quick-reference.md`.

### Step 5 — Validate constitution.md policy rules

Read `specs/constitution.md` and check these structural invariants:

| Check | Rule |
|-------|------|
| Skill frontmatter section exists | `## 1.1 Skill Frontmatter` or equivalent heading |
| Required fields table present | A table listing `name`, `description`, `metadata.*` fields |
| Forbidden patterns section present | A section describing what is not allowed |
| Agent rules section present | `## 7` or a section titled "Agent Rules" |
| Versioning section present | `## 8` or a section titled "Versioning" |

### Step 6 — Check phase snapshots (if present)

If `specs/phases/` exists, for each `phase-XX/` subdirectory check that these four files
are present:

- `plan.md`
- `tasks.md`
- `validation.md`
- `notes.md`

Missing snapshot files are reported as warnings (⚠️), not failures, because snapshot
completeness is enforced at rotation time rather than continuously.

### Step 7 — Check placement policy

Verify that no core SDD files exist at the project root or in `docs/`. Specifically,
check that none of these filenames appear outside `specs/`:

- `requirements.md`, `plan.md`, `tasks.md`, `validation.md`, `constitution.md`

If any are found outside `specs/`:

```
❌ PLACEMENT VIOLATION — <filename> found at <path> (must be in specs/)
   Remediation: Move the file to specs/<filename>.
```

### Step 8 — Produce the validation report

Output the structured report in this format:

```
## SDD Validation Report
**Project root:** <path>
**Checked at:** <timestamp or "now">

### Core Documents

| File | Status | Notes |
|------|--------|-------|
| specs/requirements.md | ✅ PASS | All required sections present |
| specs/plan.md         | ❌ FAIL | Missing section: "## Architecture Overview" |
| specs/tasks.md        | ✅ PASS | All required sections present |
| specs/validation.md   | ✅ PASS | All required sections present |
| specs/constitution.md | ✅ PASS | All required sections present |

### Optional Documents

| File | Status | Notes |
|------|--------|-------|
| specs/decisions.md    | ✅ PASS | All required sections present |
| specs/risk-register.md | ⚠️ WARN | File present but no rows in risk table |

### Phase Snapshots

| Snapshot | Status | Notes |
|----------|--------|-------|
| specs/phases/phase-01/ | ✅ PASS | All four snapshot files present |
| specs/phases/phase-02/ | ⚠️ WARN | Missing notes.md |

### Placement Policy

✅ No core SDD files found outside specs/

### Summary

**Result: ❌ FAIL — 1 error, 1 warning**

Errors must be fixed before phase rotation. Warnings are advisory.

### Remediation Steps

1. **specs/plan.md** — Add a `## Architecture Overview` section describing the system
   components and their relationships.
```

---

## Output Conventions

- **✅ PASS** — check passed; no action required.
- **❌ FAIL** — required condition not met; must be fixed before phase rotation or PR merge.
- **⚠️ WARN** — advisory; should be fixed but does not block rotation.

After the report, state the overall result clearly:

- `✅ All checks passed — specs/ folder is compliant.`
- `❌ Validation failed — N error(s) found. See remediation steps above.`
- `⚠️ Validation passed with warnings — N warning(s). See notes above.`

---

## Section Requirements (Summary)

Full per-document checklists are in [`references/quick-reference.md`](references/quick-reference.md).
The tables below are the canonical source used during Step 3.

### requirements.md — Required Sections

| Required Section |
|-----------------|
| `## Problem Statement` (or `# … Requirements` h1 + body text) |
| `## Goals` or `## Functional Goals` |
| `## Users` or `## Users & Personas` or `## Primary Users` |

### plan.md — Required Sections

| Required Section |
|-----------------|
| A roadmap table (Markdown table with Phase / Title / Status columns) |
| At least one `## Phase N` or `## Phase N —` heading |
| `## Architecture Overview` or equivalent architecture section |

### tasks.md — Required Sections

| Required Section |
|-----------------|
| A task index table (Markdown table with task IDs) |
| At least one task block with `### T` heading |

### validation.md — Required Sections

| Required Section |
|-----------------|
| At least one `## Gate` or `### Gate` heading or a gates table |
| An indication of pass/fail status per gate |

### constitution.md — Required Sections

| Required Section |
|-----------------|
| `## 1` or a section covering coding standards |
| `## 2` or a section covering architecture rules |
| Agent rules section (`## 7` or "Agent Rules") |
| Versioning section (`## 8` or "Versioning") |

---

## Limitations

- This skill reads Markdown structure (heading presence) — it does not verify prose quality
  or semantic correctness of content.
- It does not run shell commands or validators; it analyzes file content directly.
- `specs/constitution.md` project rules can vary; the skill checks for structural patterns
  rather than exact strings. Adjust interpretation to the project's actual constitution.
