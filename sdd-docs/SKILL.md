---
name: sdd-docs
description: >-
  Create, maintain, and rotate spec-driven development (SDD) documents using a multi-phase roadmap
  with phase snapshots for auditability. Use this skill whenever setting up SDD documentation for a
  new project; initializing a specs/ folder; creating requirements.md, plan.md, tasks.md,
  validation.md, or constitution.md; adding optional documents like decisions.md, risk-register.md,
  or spec-index.md; or rotating tasks.md and validation.md at phase boundaries. Also trigger for
  phrases like "set up SDD docs", "create plan.md", "initialize spec-driven workspace", "help me
  set up requirements", "create SDD documentation", "add a decision register", "add a risk register",
  or "create spec-index".
metadata:
  author: Product Excellence Office
  version: "1.2.0"
  display_name: SDD Docs
  short_description: Creates and maintains spec-driven development documents — requirements, plan, tasks, validation, constitution — with specs/ layout and phase snapshots.
  iconName: notebook
  example_prompts:
    - "Set up SDD docs for my new project"
    - "Create the plan.md and tasks.md for this project"
    - "Initialize a spec-driven development workspace"
    - "Help me set up requirements.md for this feature"
    - "Create SDD documentation structure for this project"
---

# Spec‑Driven Development (SDD) Docs Skill

Use this skill to produce and maintain a streamlined Spec‑Driven Development workflow with a
canonical folder layout, five core documents, optional governance documents, and a phase
snapshot/rotation scheme.

## Operating Assumptions

- All SDD specification documents live in the **`specs/`** folder (not `docs/`).
- User-facing reference documentation lives in the **`docs/`** folder.
- Root-level files (`README.md`, `CONTRIBUTING.md`, `VERSION`, `CHANGELOG.md`) live at the project root.
- `specs/plan.md` is a **single, multi‑phase roadmap** (living document).
- Phase execution artifacts are **snapshotted** into `specs/phases/phase-xx/` to preserve history.
- Root `specs/` files represent **current intent/work**.
- `specs/phases/` contains **frozen snapshots** of executed phases — do not rewrite history.

For detailed conventions on each folder, refer to:
- [`specs/specs-folder-conventions.md`](../specs/specs-folder-conventions.md) — SDD documents
- [`specs/docs-folder-conventions.md`](../specs/docs-folder-conventions.md) — Reference docs
- [`specs/root-files-conventions.md`](../specs/root-files-conventions.md) — Root files

---

## ⚠️ Mandatory File Placement Rule

**All SDD spec files MUST be created inside the `specs/` folder — never at the project root.**

This rule is non-negotiable and applies to every agent action in this skill:

| Action | Required path | ❌ Never do this |
|--------|--------------|-----------------|
| Create any core spec file | `specs/<file>.md` | `<file>.md` at project root |
| Create optional docs | `specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md` | at project root |
| Create phase snapshots | `specs/phases/phase-xx/<file>.md` | `phases/phase-xx/<file>.md` at root |
| Create phase index | `specs/phases/README.md` | `phases/README.md` at root |

**Before writing any file in this skill, verify the path starts with `specs/`.** If the user's project does not yet have a `specs/` directory, create it first.

The only files that legitimately live at the project root are: `README.md`, `CONTRIBUTING.md`, `VERSION`, `CHANGELOG.md`, and other non-spec files (`package.json`, `Makefile`, etc.).

---

## Repository Layout

```text
.
├── README.md                    # Project overview, quick start, links to docs/
├── CONTRIBUTING.md              # Version policy, release checklist, dev workflow
├── VERSION                      # Single source of truth: e.g. "1.0.0" (no v prefix)
├── CHANGELOG.md                 # Keep a Changelog format, updated by cleanup.sh
├── specs/                       # All SDD specification documents
│   ├── requirements.md          # "Why" — problem, goals, success criteria
│   ├── plan.md                  # "How" — multi-phase roadmap, architecture
│   ├── tasks.md                 # "What exactly" — current phase task breakdown
│   ├── validation.md            # "Proof" — acceptance criteria, merge checklist
│   ├── constitution.md          # "Ground rules" — standards, governance, agent rules
│   ├── spec-index.md            # Optional: capability map
│   ├── decisions.md             # Optional: decision register (ADR log)
│   ├── risk-register.md         # Optional: risk tracking
│   └── phases/
│       ├── README.md            # Phase history and snapshot policy
│       ├── phase-01/
│       │   ├── plan.md
│       │   ├── tasks.md
│       │   ├── validation.md
│       │   └── notes.md
│       └── phase-02/
│           └── ...
├── docs/                        # User-facing reference documentation
│   ├── INSTALL.md
│   ├── USAGE.md
│   ├── TOOLS.md
│   ├── ARCHITECTURE.md
│   ├── INTEGRATION.md
│   └── OPERATIONS.md
└── scripts/                     # Release automation
    ├── build.sh
    ├── release.sh
    ├── build-release.sh
    └── cleanup.sh
```

---

## Skill Outcomes

By applying this skill, you will be able to:

1. Define each SDD document with the right **scope, structure, and level of detail**.
2. Keep contracts clear between the five core documents:
   - **Why** (`specs/requirements.md`)
   - **How** (`specs/plan.md`)
   - **What exactly** (`specs/tasks.md`)
   - **Proof** (`specs/validation.md`)
   - **Ground rules** (`specs/constitution.md`)
3. Create optional governance documents when needed:
   - **Decision register** (`specs/decisions.md`)
   - **Risk register** (`specs/risk-register.md`)
   - **Capability map** (`specs/spec-index.md`)
4. Execute clean phase boundaries through **snapshotting** and **rotation**.
5. Preserve traceability and auditability without accumulating stale work.

---

# Core Document Instructions

## 1) `specs/requirements.md` — The "Why"

Defines the problem, goals, and success criteria from a user/business perspective.

**Include:**
- Problem statement / context
- Users/personas (if relevant)
- Goals (measurable where possible)
- Non‑goals (explicitly out of scope)
- Primary user flows / use cases
- Constraints (platform, compliance, performance, operational)
- High‑level success criteria
- Open questions

**Rotation policy:** ❌ No | **Snapshot:** Optional at major scope changes

---

## 2) `specs/plan.md` — The "How"

Translates requirements into a coherent multi-phase technical roadmap.

**Include:**
- Roadmap overview: phase list, objectives, dependencies
- Architecture overview: components, responsibilities, data flow
- Data model: entities, invariants, lifecycle, migration notes
- Interfaces/API contracts: schemas, errors, authN/authZ, versioning
- Failure modes: retries/timeouts, idempotency, partial failures
- Security/privacy: sensitive data handling, logging rules
- Observability: logs/metrics/traces required to operate safely
- Risks & tradeoffs

**Per-phase heading** (e.g. `## Phase 01 — Foundation`) must include:
Objectives, Deliverables, Non-goals, Dependencies, Exit criteria

**Rotation policy:** ❌ No (root stays as evolving roadmap) | **Snapshot:** ✅ Each phase

---

## 3) `specs/tasks.md` — The "What Exactly"

Breaks the plan into small, verifiable, ordered tasks.

**Each task must include:**
- ID (e.g. `T-01`)
- One-sentence goal
- Phase and requirement/validation links
- Expected files/modules changed
- Sequential steps
- Verification block (commands + expected outcomes)
- Dependencies

**Recommended ordering:** Contracts → Core logic + tests → Integration → E2E → Hardening → Docs

**Rotation policy:** ✅ Rotate at phase end | **Snapshot:** ✅ `phases/phase-xx/tasks.md`

---

## 4) `specs/validation.md` — The "Proof"

Defines objective pass/fail criteria for requirements and phase exit criteria.

**Include:**
- Requirement → validation mapping
- Test cases (unit, integration, contract, e2e)
- Edge cases, negative tests, abuse cases
- Non-functional checks (performance, security, reliability)
- Merge readiness checklist (CI gates, docs updated, no secrets in logs)

**Rotation policy:** ✅ Rotate at phase end | **Snapshot:** ✅ `phases/phase-xx/validation.md`

---

## 5) `specs/constitution.md` — The "Ground Rules"

Non-negotiable standards for code style, architecture, security, and agent behavior.

**Include:**
- Coding standards (naming, formatting, error handling)
- Architecture rules (layering, dependency direction, boundaries)
- Dependency policy (allowed/disallowed/approval)
- Security/privacy rules (secrets, logging redaction, PII)
- Testing rules (expectations for behavior changes)
- PR/review gates (traceability requirements)
- Agent rules (no broad refactors, minimal diffs, update tests)

**Rotation policy:** ❌ No | **Snapshot:** Rare (audits or major policy rewrites only)

---

# Optional Document Instructions

## `specs/decisions.md` — Decision Register

An append-only log of architectural, process, and scope decisions. Preserves the *why* behind
major choices. Add this document when the project has made at least one non-obvious decision
that future contributors or agents should understand.

**Each entry uses this template:**

```markdown
## DEC-XXX: Short Title

- **Date:** YYYY-MM-DD
- **Status:** Accepted | Superseded | Deferred | Proposed
- **Scope:** Architecture | Security | Testing | Operations | Product | Process
- **Related Docs:** [requirements.md](requirements.md), [plan.md](plan.md)

### Context
What problem or constraint led to this decision?

### Decision
What was decided?

### Alternatives Considered
- Option A — why rejected

### Consequences
What does this decision enable or prevent?
```

**Status values:** Accepted, Superseded, Deferred, Proposed

---

## `specs/risk-register.md` — Risk Tracking

Tracks technical and project risks with severity, probability, status, and mitigating tasks.
Add this document when the project has identified at least one non-trivial risk.

**Risk table format:**

```markdown
| ID | Title | Severity | Probability | Status | Mitigating Task(s) | Validation Gate |
|----|-------|----------|-------------|--------|--------------------|-----------------|
| R-01 | ... | H/M/L | H/M/L | 🟢/🟡/🔵/🔴/⏸ | T-XX | V-RXX |
```

**Status icons:** 🟢 Mitigated, 🟡 Monitored, 🔵 Accepted, 🔴 Open, ⏸ Deferred

---

## `specs/spec-index.md` — Capability Map

A durable index mapping capability areas to phases, status, and documents. Most useful once
the project has completed two or more phases.

**Format:**

```markdown
| ID | Capability Area | Status | Introduced In | Primary Docs |
|----|-----------------|--------|---------------|--------------|
| SPEC-001 | ... | Maintained | Phase 1 | requirements.md, plan.md |
```

**Status values:** Implemented, Maintained, Planned, Deferred

---

# Phase Operations (Snapshotting + Rotation)

## End-of-phase snapshot procedure

At phase close:

1. Create `specs/phases/phase-xx/`
2. Copy executed plan content → `phases/phase-xx/plan.md`
3. Copy executed tasks → `phases/phase-xx/tasks.md`
4. Copy executed validation → `phases/phase-xx/validation.md`
5. Write `phases/phase-xx/notes.md` capturing:
   - Deviations from plan
   - Lessons learned
   - Risks discovered
   - Follow-ups for the next phase
6. Update `specs/phases/README.md` with the new phase entry

## Root file rotation after snapshot

- Clear root `specs/tasks.md` and `specs/validation.md` for the next phase.
- Keep root `specs/plan.md` as the evolving roadmap; update phase status.
- Do not rotate `specs/requirements.md` or `specs/constitution.md`.
- Update `specs/spec-index.md` if present (mark phase capabilities as Implemented).
- Update `specs/risk-register.md` if present (record mitigations and status changes).

---

# Quick Reference — Rotation Matrix

| Document | Rotate? | Snapshot? |
|----------|---------|-----------|
| `specs/requirements.md` | ❌ No | Optional at major scope changes |
| `specs/plan.md` | ❌ No | ✅ Each phase |
| `specs/tasks.md` | ✅ Yes | ✅ `phases/phase-xx/tasks.md` |
| `specs/validation.md` | ✅ Yes | ✅ `phases/phase-xx/validation.md` |
| `specs/constitution.md` | ❌ No | Rare |
| `specs/decisions.md` | ❌ No (append) | ❌ No |
| `specs/risk-register.md` | ❌ No (update) | ❌ No |
| `specs/spec-index.md` | ❌ No (append) | ❌ No |
