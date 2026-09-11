# Current Tasks — <Project Name> (Dependency-Ordered)

<!-- Replace <Project Name> with your project name throughout this file. -->

**Phase:** <N> — <Phase Title>

**Version:** v<X.Y.Z> – v<X.Y.Z>

**Target Release:** `v<X.Y.Z>`

**Status:** 🔵 In Progress — Phase <N> execution in progress

---

> **Lifecycle notice**
>
> **At Phase <N> close:** This file will be snapshotted verbatim to
> `specs/phases/phase-<NN>/tasks.md` before any changes are made to the root file.
>
> **Phase <N-1> tasks** are archived in
> [`specs/phases/phase-<prev>/tasks.md`](phases/phase-<prev>/tasks.md).

---

## Phase <N> — <Phase Title>

### Overview

<!--
2–4 sentences summarising what this phase delivers and why. Include the
key drivers (what was wrong before, what the phase fixes, what the phase enables).
-->

<Phase summary paragraph.>

**Phase drivers:**
- <Driver 1 — the gap, problem, or constraint this phase addresses>
- <Driver 2>

**Workstreams:**
- **A**: <Name> — <N> tasks
- **B**: <Name> — <N> tasks
- **C**: <Name> — <N> tasks

---

### Task Index

<!--
ORDERING RULE
=============
Tasks must be listed tier-by-tier so that an implementer can work top-to-bottom
without ever encountering a task whose dependency has not yet been completed.

  Tier 0  — Tasks with no dependencies.  Safe to start immediately.
  Tier 1  — Tasks whose ONLY dependencies are Tier-0 tasks.
  Tier 2  — Tasks whose dependencies include at least one Tier-1 task.
  Tier N  — Tasks whose deepest dependency chain reaches Tier N-1.

Within a tier, tasks may be worked in parallel or in any order.
A task MUST NOT appear in the table before every task it depends on.

Update Status using: [ ] Pending | [x] Complete
Keep this table in sync with the Detailed Task Specifications below.
-->

| Task ID  | Title                          | Workstream | Dependencies       | Tier   | Status |
|----------|-------------------------------|------------|--------------------|--------|--------|
<!-- ── Tier 0 ── no dependencies; safe to start immediately ───────────────────── -->
| T<N>-01  | <Task title — no deps>        | A          | None               | Tier 0 | [ ]    |
| T<N>-02  | <Task title — no deps>        | B          | None               | Tier 0 | [ ]    |
| T<N>-03  | <Task title — no deps>        | C          | None               | Tier 0 | [ ]    |
<!-- ── Tier 1 ── depends only on Tier-0 tasks listed above ───────────────────── -->
| T<N>-04  | <Task title — deps on T01>    | A          | T<N>-01            | Tier 1 | [ ]    |
| T<N>-05  | <Task title — deps on T02>    | B          | T<N>-02            | Tier 1 | [ ]    |
<!-- ── Tier 2 ── depends on at least one Tier-1 task ─────────────────────────── -->
| T<N>-06  | <Task title — deps on T04+05> | A          | T<N>-04, T<N>-05   | Tier 2 | [ ]    |

---

## Workstream A — <Name>

<!--
── TIER 0 ──────────────────────────────────────────────────────────────────────
Tier-0 tasks have no dependencies.  They are safe to implement in any order or
in parallel.  All other tasks must wait until all Tier-0 tasks they reference
are marked [x] complete.
────────────────────────────────────────────────────────────────────────────────
-->

### T<N>-01 — <Task Title> [Tier 0]

**Objective:** <One-sentence description of what this task produces and why.>

**Expected changes:** `<path/to/file>` (new file)

**Dependencies:** None

**Implementation Steps:**
1. <Step 1 — concrete, imperative action.>
2. <Step 2.>
3. <Step 3.>

**Validation:**
```bash
# Confirm the output file was created
test -f <path/to/file> && echo "pass" || echo "FAIL"
# Expected: pass
```

**Gate:** `<path/to/file>` exists and all validation commands print `pass`.

---

### T<N>-02 — <Task Title> [Tier 0]

**Objective:** <One-sentence description.>

**Expected changes:** `<path/to/file>` (new file)

**Dependencies:** None

**Implementation Steps:**
1. <Step 1.>
2. <Step 2.>

**Validation:**
```bash
test -f <path/to/file> && echo "pass" || echo "FAIL"
# Expected: pass
```

**Gate:** `<path/to/file>` exists and validation passes.

---

## Workstream B — <Name>

### T<N>-03 — <Task Title> [Tier 0]

**Objective:** <One-sentence description.>

**Expected changes:** `<path/to/file>` (new file)

**Dependencies:** None

**Implementation Steps:**
1. <Step 1.>
2. <Step 2.>

**Validation:**
```bash
test -f <path/to/file> && echo "pass" || echo "FAIL"
# Expected: pass
```

**Gate:** `<path/to/file>` exists and validation passes.

---

<!--
── TIER 1 ──────────────────────────────────────────────────────────────────────
Tier-1 tasks depend only on Tier-0 tasks.  Do NOT start a Tier-1 task until
every Tier-0 task it lists as a dependency is marked [x] complete in the
Task Index above.
────────────────────────────────────────────────────────────────────────────────
-->

### T<N>-04 — <Task Title> [Tier 1]

**Objective:** <One-sentence description — must reference the Tier-0 output it builds on.>

**Expected changes:** `<path/to/file>` (modified)

**Dependencies:** T<N>-01 <!-- T<N>-01 must be [x] before this task begins -->

**Implementation Steps:**
1. Read the output produced by T<N>-01 at `<path/to/file>`.
2. <Step 2 building on T<N>-01's output.>
3. <Step 3.>

**Validation:**
```bash
# Verify the dependency output is present first
test -f <path/to/dependency-file> && echo "dep ok" || echo "MISSING DEPENDENCY"
# Then verify this task's own output
<command-to-verify-t04-output>
# Expected: dep ok, then <expected output>
```

**Gate:** Dependency file exists, and this task's output file exists with correct content.

---

### T<N>-05 — <Task Title> [Tier 1]

**Objective:** <One-sentence description — builds on T<N>-02.>

**Expected changes:** `<path/to/file>` (new file)

**Dependencies:** T<N>-02 <!-- T<N>-02 must be [x] before this task begins -->

**Implementation Steps:**
1. Read the output produced by T<N>-02.
2. <Step 2.>

**Validation:**
```bash
test -f <path/to/file> && echo "pass" || echo "FAIL"
# Expected: pass
```

**Gate:** Validation passes and T<N>-02's output remains unchanged.

---

<!--
── TIER 2 ──────────────────────────────────────────────────────────────────────
Tier-2 tasks depend on at least one Tier-1 task.  Do NOT start a Tier-2 task
until every Tier-1 (and Tier-0) task it depends on is marked [x] complete.
────────────────────────────────────────────────────────────────────────────────
-->

### T<N>-06 — <Task Title> [Tier 2]

**Objective:** <One-sentence description — integrates outputs of T<N>-04 and T<N>-05.>

**Expected changes:** `<path/to/file>` (new file)

**Dependencies:** T<N>-04, T<N>-05 <!-- both Tier-1 tasks must be [x] before this starts -->

**Implementation Steps:**
1. Confirm T<N>-04 output exists at `<path/to/t04-file>`.
2. Confirm T<N>-05 output exists at `<path/to/t05-file>`.
3. <Step 3 — integrating or consuming both outputs.>
4. <Step 4.>

**Validation:**
```bash
# Verify both dependencies
test -f <path/to/t04-file> && test -f <path/to/t05-file> && echo "deps ok" || echo "MISSING DEPS"
# Verify this task's output
<command-to-verify-t06-output>
# Expected: deps ok, then <expected output>
```

**Gate:** Both dependencies present and this task's validation command prints the expected output.

---
