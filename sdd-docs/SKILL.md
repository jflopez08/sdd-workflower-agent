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
  version: "1.12.0"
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

Produce and maintain a streamlined SDD workflow with a canonical folder layout, five core
documents, optional governance documents, and a phase snapshot/rotation scheme.

For detailed file conventions, see [`references/doc-conventions.md`](references/doc-conventions.md).
For a companion skills map, see [`references/cross-skill-map.md`](references/cross-skill-map.md).

---

## Operating Assumptions

- All SDD specification documents live in **`specs/`** (not `docs/`).
- User-facing reference docs live in **`docs/`**.
- Root-level files (`README.md`, `CONTRIBUTING.md`, `VERSION`, `CHANGELOG.md`) stay at the project root.
- `specs/plan.md` is a **single, multi-phase roadmap** (living document).
- Phase execution artifacts are **snapshotted** into `specs/phases/phase-xx/` — never rewrite history.
- Root `specs/` files represent **current intent/work**.

---

## ⚠️ Mandatory File Placement Rule

**All SDD spec files MUST be created inside `specs/` — never at the project root.**

| Action | Required path | ❌ Never do this |
|--------|--------------|-----------------|
| Core spec file | `specs/<file>.md` | `<file>.md` at root |
| Optional docs | `specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md` | at root |
| Phase snapshots | `specs/phases/phase-xx/<file>.md` | `phases/phase-xx/<file>.md` at root |
| Phase index | `specs/phases/README.md` | `phases/README.md` at root |

**Before writing any file, verify the path starts with `specs/`.**

---

## Repository Layout

```text
.
├── README.md / CONTRIBUTING.md / VERSION / CHANGELOG.md   ← root only
├── specs/
│   ├── requirements.md    # Why
│   ├── plan.md            # How (multi-phase roadmap)
│   ├── tasks.md           # What exactly (current phase)
│   ├── validation.md      # Proof (acceptance gates)
│   ├── constitution.md    # Ground rules (governance)
│   ├── decisions.md       # Optional: ADR log
│   ├── risk-register.md   # Optional: risk tracking
│   ├── spec-index.md      # Optional: capability map
│   └── phases/
│       ├── README.md
│       └── phase-xx/
│           ├── plan.md / tasks.md / validation.md / notes.md
├── docs/                  ← INSTALL, USAGE, TOOLS, ARCHITECTURE, INTEGRATION, OPERATIONS
└── scripts/               ← release.sh, cleanup.sh, ci-validate.sh, ci-test.sh
```

---

## Core Documents

### `specs/requirements.md` — The "Why"

Defines the problem, goals, and success criteria from a user/business perspective.

**Include:** Problem statement · Users/personas · Goals (measurable) · Non-goals ·
Primary user flows · Constraints (platform, compliance, performance) · Success criteria ·
Open questions

**Rotation:** ❌ No · **Snapshot:** Optional at major scope changes

---

### `specs/plan.md` — The "How"

Translates requirements into a coherent multi-phase technical roadmap.

**Include:** Phase list with objectives + dependencies · Architecture overview ·
Data model · Interfaces/API contracts · Failure modes · Security/privacy ·
Observability · Risks & tradeoffs

**Per-phase heading** must include: Objectives, Deliverables, Non-goals, Dependencies, Exit criteria

**Rotation:** ❌ No · **Snapshot:** ✅ Each phase

---

### `specs/tasks.md` — The "What Exactly"

Breaks the plan into small, verifiable, ordered tasks.

**Each task must include:** ID (e.g. `T-01`) · One-sentence goal · Phase/requirement links ·
Expected files changed · Sequential steps · Verification block · Dependencies

**Recommended ordering:** Contracts → Core logic + tests → Integration → E2E → Hardening → Docs

**Rotation:** ✅ Rotate at phase end · **Snapshot:** ✅ `phases/phase-xx/tasks.md`

---

### `specs/validation.md` — The "Proof"

Defines objective pass/fail criteria and phase exit gates.

**Include:** Requirement → validation mapping · Test cases (unit, integration, contract, e2e) ·
Edge cases + negative tests · Non-functional checks · Merge readiness checklist

**Rotation:** ✅ Rotate at phase end · **Snapshot:** ✅ `phases/phase-xx/validation.md`

---

### `specs/constitution.md` — The "Ground Rules"

Non-negotiable standards for code style, architecture, security, and agent behavior.

**Include:** Coding standards · Architecture rules · Dependency policy · Security/privacy rules ·
Testing rules · PR/review gates · Agent rules

**Rotation:** ❌ No · **Snapshot:** Rare (audits or major policy rewrites only)

---

## Optional Documents

### `specs/decisions.md` — Decision Register

Append-only log of architectural, process, and scope decisions. Use this template:

```markdown
## DEC-XXX: Short Title

- **Date:** YYYY-MM-DD
- **Status:** Accepted | Superseded | Deferred | Proposed
- **Scope:** Architecture | Security | Testing | Operations | Product | Process

### Context / Decision / Alternatives Considered / Consequences
```

See [`templates/decisions.md.template`](templates/decisions.md.template) for a full annotated example.

---

### `specs/risk-register.md` — Risk Tracking

| ID | Title | Severity | Probability | Status | Mitigating Task(s) | Gate |
|----|-------|----------|-------------|--------|--------------------|------|
| R-01 | … | H/M/L | H/M/L | 🟢/🟡/🔵/🔴/⏸ | T-XX | V-RXX |

**Status:** 🟢 Mitigated · 🟡 Monitored · 🔵 Accepted · 🔴 Open · ⏸ Deferred

See [`templates/risk-register.md.template`](templates/risk-register.md.template).

---

### `specs/spec-index.md` — Capability Map

| ID | Capability Area | Status | Introduced In | Primary Docs |
|----|-----------------|--------|---------------|--------------|
| SPEC-001 | … | Maintained | Phase 1 | requirements.md, plan.md |

**Status:** Implemented · Maintained · Planned · Deferred

See [`templates/spec-index.md.template`](templates/spec-index.md.template).

---

## Phase Operations (Snapshot + Rotation)

### End-of-phase snapshot

1. Create `specs/phases/phase-xx/`
2. Copy executed plan content → `phases/phase-xx/plan.md`
3. Copy executed tasks → `phases/phase-xx/tasks.md`
4. Copy executed validation → `phases/phase-xx/validation.md`
5. Write `phases/phase-xx/notes.md` — deviations, lessons learned, risks, follow-ups
6. Update `specs/phases/README.md`

Use [`rotate-phase-sdd`](../rotate-phase-sdd/SKILL.md) to run this procedure end-to-end.

### Root file rotation after snapshot

| Document | Rotate? | Snapshot? |
|----------|---------|-----------|
| `specs/requirements.md` | ❌ No | Optional at major scope changes |
| `specs/plan.md` | ❌ No | ✅ Each phase |
| `specs/tasks.md` | ✅ Yes | ✅ `phases/phase-xx/tasks.md` |
| `specs/validation.md` | ✅ Yes | ✅ `phases/phase-xx/validation.md` |
| `specs/constitution.md` | ❌ No | Rare |
| `specs/decisions.md` | ❌ Append | ❌ No |
| `specs/risk-register.md` | ❌ Update | ❌ No |
| `specs/spec-index.md` | ❌ Append | ❌ No |

---

## Templates

Starter templates for all eight SDD documents are in the `templates/` folder:

| Template | Purpose |
|----------|---------|
| [`requirements.md.template`](templates/requirements.md.template) | Full annotated requirements stub |
| [`plan.md.template`](templates/plan.md.template) | Multi-phase roadmap starter |
| [`tasks.md.template`](templates/tasks.md.template) | Task breakdown with sample task |
| [`validation.md.template`](templates/validation.md.template) | Gate-based validation starter |
| [`constitution.md.template`](templates/constitution.md.template) | Governance with all required sections |
| [`decisions.md.template`](templates/decisions.md.template) | Decision register with sample entry |
| [`risk-register.md.template`](templates/risk-register.md.template) | Risk tracking with sample row |
| [`spec-index.md.template`](templates/spec-index.md.template) | Capability map with sample entry |

Copy the relevant template and fill in the placeholders. Comments (`<!-- -->`) in each file explain what to put where.

---

## Companion Skills

Use these skills alongside `sdd-docs` as the workflow progresses. For a full cross-reference table,
see [`references/cross-skill-map.md`](references/cross-skill-map.md).

| Skill | When to invoke |
|-------|---------------|
| [`rotate-phase-sdd`](../rotate-phase-sdd/SKILL.md) | Snapshot + rotate at phase close; delegates snapshot file creation to `sdd-snapshot-agent` |
| [`status-sdd`](../status-sdd/SKILL.md) | Commit in-progress state mid-phase without full task completion |
| [`task-implement`](../task-implement/SKILL.md) | Implement a single task from `tasks.md` step-by-step |
| [`task-run`](../task-run/SKILL.md) | Full pipeline for a task — implement → verify → commit → PR |
| [`task-verify`](../task-verify/SKILL.md) | Run verification commands for a completed task |
| [`task-commit`](../task-commit/SKILL.md) | Stage and commit a completed task with a conventional commit message |
| [`task-merge`](../task-merge/SKILL.md) | Review and merge a task PR into main |
| [`quick-commit`](../quick-commit/SKILL.md) | Commit miscellaneous doc changes directly to main (no PR) |
| [`release-prepare`](../release-prepare/SKILL.md) | Draft `release-notes/RELEASE_NOTES.md` before cutting a version |
| [`release-publish`](../release-publish/SKILL.md) | Tag and publish a version; invoked at phase-close when the phase carries a release |
| [`release-run`](../release-run/SKILL.md) | Full release pipeline end-to-end (prepare → publish → cleanup) |
| [`git-workflows`](../git-workflows/SKILL.md) | Branch strategy decisions at phase boundaries or during active development |
| [`github-cli`](../github-cli/SKILL.md) | Open PRs after a phase commit, tag pushes, or when creating GitHub releases |
| [`release-notes`](../release-notes/SKILL.md) | Draft human-readable changelogs at phase close or before a version tag |

---

## Subagent Usage

Spawning subagents is most useful in SDD workflows when:

1. **Phase snapshot creation** — `rotate-phase-sdd` can delegate the writing of multiple frozen
   artifact files to `sdd-snapshot-agent`, which runs in parallel and only writes inside
   `specs/phases/phase-xx/`. This keeps the main context free for higher-level rotation steps.

2. **Large task-list analysis** — when `tasks.md` has more than ~30 tasks, spawn
   `sdd-status-analyzer` to count completions, surface blocked items, and return a structured
   summary. The parent agent merges the summary into the status commit message without reading
   every task line itself.

For detailed patterns, call sequences, and output schemas, see
[`references/subagent-guide.md`](references/subagent-guide.md).
