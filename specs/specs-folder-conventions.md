# `specs/` Folder Conventions

**Applies to:** Every project that uses the SDD Workflow skills.

The `specs/` folder is the home for all **specification-grade SDD documents** — the documents
that define *why*, *how*, *what exactly*, *proof*, and *ground rules* for a project. Future
projects must always name this folder `specs/` (not `docs/`, not `spec/`, not `documentation/`).

This convention was derived from the structure used in the `jira-mcp` reference project.

---

## Canonical Layout

```text
specs/
├── requirements.md        # "Why" — problem, goals, personas, success criteria
├── plan.md                # "How" — multi-phase roadmap, architecture, interfaces, risks
├── tasks.md               # "What exactly" — granular task breakdown for current phase
├── validation.md          # "Proof" — acceptance criteria, test cases, merge checklist
├── constitution.md        # "Ground rules" — coding standards, governance, agent rules
├── spec-index.md          # Optional: capability map linking all specs to phases
├── decisions.md           # Optional: durable decision register (ADR log)
├── risk-register.md       # Optional: risk tracking with status and mitigating tasks
└── phases/
    ├── README.md          # Phase snapshot policy and history
    ├── phase-01/
    │   ├── plan.md        # Frozen plan excerpt for phase 01
    │   ├── tasks.md       # Frozen task list executed in phase 01
    │   ├── validation.md  # Frozen validation criteria for phase 01
    │   └── notes.md       # Retrospective — deviations, lessons, risks, follow-ups
    ├── phase-02/
    │   └── ...
    └── phase-NN/
        └── ...
```

---

## Core Documents (Required)

### `specs/requirements.md` — The "Why"

Defines the problem, goals, personas, and success criteria from a user or business perspective.
Anchors the plan and constrains validation. Stable across phases.

**Must include:**
- Problem statement and context
- Users / personas (if relevant)
- Goals (measurable where possible)
- Non-goals (explicitly out of scope)
- Primary user flows or use cases
- Constraints (platform, compliance, performance, operational)
- High-level success criteria
- Open questions

**Rotation policy:** ❌ Do not rotate. Snapshot only at major scope changes.

---

### `specs/plan.md` — The "How"

Translates requirements into a coherent multi-phase technical roadmap. Covers architecture,
interfaces, data model, failure behavior, observability, and risks.

**Must include:**
- Roadmap overview — phase list, objectives, dependencies
- Architecture overview — components, responsibilities, data flow
- Data model — entities, invariants, lifecycle, migration notes
- Interface/API contracts — schemas, errors, authN/authZ, versioning
- Failure modes — retries/timeouts, idempotency, partial failures
- Security/privacy — sensitive data handling, logging rules
- Observability — logs/metrics/traces required to operate safely
- Risks and tradeoffs

**Per-phase headings** (e.g. `## Phase 01 — Foundation`) must include:
- Objectives, Deliverables, Non-goals, Dependencies, Exit criteria

**Rotation policy:** ❌ Do not replace root. ✅ Snapshot executed phase into `phases/phase-XX/plan.md`.

---

### `specs/tasks.md` — The "What Exactly"

Breaks the current phase plan into small, verifiable, ordered tasks suitable for human or agent
execution. This is the most frequently rotated document.

**Each task must include:**
- `T-NN` ID
- One-sentence goal
- Phase link and optional requirement/validation IDs
- Expected files or modules changed
- Sequential steps
- Verification block (commands + expected outcomes)
- Dependencies on prior tasks

**Recommended ordering within a phase:**
1. Contracts and scaffolding
2. Core logic and unit tests
3. Integration wiring
4. End-to-end / acceptance tests
5. Hardening (edge cases, performance, security)
6. Documentation and cleanup

**Rotation policy:** ✅ Rotate — clear `tasks.md` at phase end. ✅ Snapshot executed tasks into `phases/phase-XX/tasks.md`.

---

### `specs/validation.md` — The "Proof"

Defines objective pass/fail criteria proving requirements and phase exit criteria are met.

**Must include:**
- Requirement/phase objective → validation mapping
- Test cases (unit, integration, contract, e2e)
- Edge cases, negative tests, and abuse cases
- Non-functional checks (performance, security, reliability)
- Merge readiness checklist (CI gates, docs updated, no secrets in logs)

**Rotation policy:** ✅ Rotate — clear at phase end. ✅ Snapshot into `phases/phase-XX/validation.md`.

---

### `specs/constitution.md` — The "Ground Rules"

Non-negotiable rules for code style, architecture, dependency policy, security, PR gates,
and agent behavior. Applies to the entire project lifetime.

**Must include:**
- Coding standards (naming, formatting, error handling)
- Architecture rules (layering, dependency direction, module boundaries)
- Dependency policy (allowed/disallowed, approval required)
- Security/privacy rules (secrets, logging redaction, PII handling)
- Testing rules (expectations for behavior changes)
- PR/review gates (traceability expectations)
- Agent rules (no broad refactors, minimal diffs, update tests)

**Rotation policy:** ❌ Do not rotate. Living policy document. Snapshot rarely (only at major policy rewrites or audits).

---

## Optional Documents

### `specs/spec-index.md` — Capability Map

A durable index that maps capability areas to phases, status (Implemented / Maintained /
Planned / Deferred), and primary documents. Most useful once the project has multiple phases.

**Format:**

```markdown
| ID | Capability Area | Status | Introduced In | Primary Docs |
|----|-----------------|--------|---------------|--------------|
| SPEC-001 | ... | Maintained | Phase 1 | requirements.md, plan.md |
```

---

### `specs/decisions.md` — Decision Register

An append-only log of architectural, process, and scope decisions. Preserves the *why* behind
major choices, alternatives considered, and tradeoffs accepted.

**Each entry follows this template:**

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
- Option B — why rejected

### Consequences
What does this decision enable or prevent?
```

---

### `specs/risk-register.md` — Risk Tracking

Tracks technical, operational, and project risks with severity, probability, mitigation status,
and links to mitigating tasks.

**Each entry structure:**

```markdown
| ID | Title | Severity (H/M/L) | Probability (H/M/L) | Status | Mitigating Task(s) | Validation Gate |
|----|-------|-----------------|---------------------|--------|--------------------|-----------------|
```

Status values: 🟢 Mitigated, 🟡 Monitored, 🔵 Accepted, 🔴 Open, ⏸ Deferred

---

## Phase Snapshot Convention (`specs/phases/`)

At phase close:
1. Create `specs/phases/phase-XX/`
2. Copy `specs/plan.md` (the phase's section) → `phases/phase-XX/plan.md`
3. Copy `specs/tasks.md` → `phases/phase-XX/tasks.md`
4. Copy `specs/validation.md` → `phases/phase-XX/validation.md`
5. Write `phases/phase-XX/notes.md` capturing deviations, lessons, risks, and follow-ups
6. Keep a `specs/phases/README.md` that lists all phases with completion dates

After snapshotting, clear `specs/tasks.md` and `specs/validation.md` for the next phase.
Do not touch `requirements.md`, `constitution.md`, or the root `plan.md`.

---

## Rotation Matrix

| Document | Rotate at phase end? | Snapshot? |
|----------|---------------------|-----------|
| `requirements.md` | ❌ No | Optional at major scope changes |
| `plan.md` | ❌ No (root stays) | ✅ Phase excerpt into `phases/phase-XX/plan.md` |
| `tasks.md` | ✅ Yes (clear root) | ✅ `phases/phase-XX/tasks.md` |
| `validation.md` | ✅ Yes (clear root) | ✅ `phases/phase-XX/validation.md` |
| `constitution.md` | ❌ No | Rare (audits only) |
| `spec-index.md` | ❌ No (append only) | ❌ No |
| `decisions.md` | ❌ No (append only) | ❌ No |
| `risk-register.md` | ❌ No (update in place) | ❌ No |
