# Example Populated `tasks.md` — Phase Hypo (Hypothetical)

<!--
  PURPOSE: Full annotated example of a populated tasks.md for a hypothetical phase.
  
  HOW TO READ THIS FILE:
    - Every block below is a real, runnable task definition — nothing is left abstract.
    - Comments (<!-- … -->) explain why each choice was made. Strip them when authoring
      a real tasks.md.
    - Tasks are ordered by dependency depth (Tier 0 first, then Tier 1, then Tier 2).
      The Task Index table reflects that same ordering.
  
  HOW TO USE AS A STARTING POINT:
    1. Copy this file to docs/tasks.md (or the path your project uses).
    2. Replace the hypothetical phase name ("Hypo"), phase number, and task IDs
       (THypo-XX) with your real values.
    3. Remove all comments.
    4. Add or remove task blocks to match your actual workstreams.
-->

---

## Phase Hypo — Widget Refactor

<!--
  Phase header: one short sentence stating the deliverable and its purpose.
  DO:   Name the concrete artifact and why it matters.
  DON'T: Write "We are going to do some refactoring work."
-->

**Goal:** Refactor the widget renderer into a typed, testable module so downstream teams can
import it without taking on the legacy build toolchain.

---

### Task Index

<!--
  TASK INDEX ANNOTATION GUIDE
  ───────────────────────────
  The task index is the single source of truth for:
    • status tracking (the [ ] / [x] column), and
    • verifying that tasks are ordered correctly before work begins.
  
  Ordering rule: sort by Tier (ascending), then by workstream, then by numeric suffix.
  A reviewer should be able to scan the Deps column top-to-bottom and never see a task
  referenced before it appears as a row.
  
  Column guide:
    Task ID     — matches the heading ID exactly (e.g. THypo-01).
    Title       — short noun phrase, ≤ 60 chars.
    Workstream  — single uppercase letter (A, B, C, …) defined in the legend below.
    Deps        — comma-separated task IDs; "—" if none.
    Status      — [ ] pending, [x] complete.
-->

Tasks are ordered by dependency depth: no-dependency tasks first, then tasks grouped by
increasing number of internal dependencies.

| Task ID    | Title                                  | Workstream | Deps                  | Status |
|------------|----------------------------------------|------------|-----------------------|--------|
| THypo-01   | Create `src/widget/types.ts`           | A          | —                     | [ ]    |
| THypo-02   | Create `src/widget/renderer.ts`        | A          | —                     | [ ]    |
| THypo-03   | Create `src/widget/renderer.test.ts`   | B          | THypo-01, THypo-02    | [ ]    |
| THypo-04   | Update `docs/architecture.md`          | C          | THypo-03              | [ ]    |

<!--
  Why this ordering works:
  
    Tier 0: THypo-01, THypo-02 — no dependencies, can be worked in parallel.
    Tier 1: THypo-03            — depends on both Tier-0 tasks; safe to start once both complete.
    Tier 2: THypo-04            — depends on THypo-03 (Tier 1); must wait for tests to pass.
  
  A single column scan of Deps confirms no forward references:
    THypo-01 Deps: —               ✓ nothing above it needed
    THypo-02 Deps: —               ✓ nothing above it needed
    THypo-03 Deps: THypo-01, -02   ✓ both appear in rows above
    THypo-04 Deps: THypo-03        ✓ appears in the row above
-->

**Workstream legend:**
- **A** — Core implementation (types and renderer)
- **B** — Test coverage
- **C** — Documentation

---

<!--
  ─── TIER BOUNDARY: TIER 0 ───────────────────────────────────────────────────
  
  Tasks below have no internal dependencies.
  They may all be started on the first day of the phase, in any order, even in parallel.
  
  ─────────────────────────────────────────────────────────────────────────────
-->

<!-- Tier: 0 — no dependencies -->

### THypo-01 — Create `src/widget/types.ts`

**Objective:** Create the shared TypeScript type definitions for the widget renderer so that
both the renderer module and its consumers compile against a single contract.

**Expected changes:**
- `src/widget/types.ts` (new file)

<!--
  Only one new file. THypo-02 will import from this file, but THypo-02 creates its own file —
  do not list `src/widget/renderer.ts` here.
-->

**Dependencies:** None

**Implementation Steps:**
1. Create `src/widget/types.ts` with the `WidgetConfig` and `WidgetState` interface definitions.
2. Export both interfaces as named exports.
3. Add JSDoc comments to every field explaining its valid range.

<!--
  Three steps, each a single imperative sentence. Step 2 extends Step 1 but is a distinct
  action (exporting vs. defining). Step 3 adds documentation — separate concern, separate step.
-->

**Validation:**
```bash
# File exists and is non-empty
[ -s src/widget/types.ts ] && echo OK

# Both interfaces are exported
grep -q "export interface WidgetConfig" src/widget/types.ts && echo OK
grep -q "export interface WidgetState"  src/widget/types.ts && echo OK
```

<!--
  Three assertions, one per exported symbol. Using grep -q keeps this CI-portable.
  No TypeScript compiler invoked here — that belongs in THypo-03's validation.
-->

**Gate:** `src/widget/types.ts` exists, exports `WidgetConfig` and `WidgetState`, and every
field has a JSDoc comment.

---

<!-- Tier: 0 — no dependencies -->

### THypo-02 — Create `src/widget/renderer.ts`

**Objective:** Create the renderer module that consumes `WidgetConfig` and produces a
`WidgetState`, replacing the legacy inline rendering logic.

**Expected changes:**
- `src/widget/renderer.ts` (new file)

**Dependencies:** None

<!--
  THypo-02 logically depends on THypo-01 (it will import the types), but since THypo-01
  creates a new file rather than modifying a shared one, the two tasks can be written and
  reviewed independently. The TypeScript compiler catch will happen in THypo-03.
  
  If your team prefers strict ordering here, change Dependencies to: THypo-01 and move
  this block below THypo-01 in the Tier-0 group (it stays Tier 0 only if THypo-01 is also
  Tier 0; otherwise it becomes Tier 1).
-->

**Implementation Steps:**
1. Create `src/widget/renderer.ts` with a named export `renderWidget(config: WidgetConfig): WidgetState`.
2. Implement the pure rendering logic, deriving every `WidgetState` field from `config`.
3. Add an `// @internal` comment at the top of the file marking it as a package-private module.

**Validation:**
```bash
# File exists and is non-empty
[ -s src/widget/renderer.ts ] && echo OK

# Default export is present
grep -q "export function renderWidget" src/widget/renderer.ts && echo OK
```

**Gate:** `src/widget/renderer.ts` exists and exports a `renderWidget` function with the
correct signature.

---

<!--
  ─── TIER BOUNDARY: TIER 1 ───────────────────────────────────────────────────
  
  Tasks below depend on at least one Tier-0 task.
  Do not start any Tier-1 task until ALL tasks it lists in its Dependencies field
  are marked [x] in the index above.
  
  ─────────────────────────────────────────────────────────────────────────────
-->

<!-- Tier: 1 — depends on THypo-01 and THypo-02 -->

### THypo-03 — Create `src/widget/renderer.test.ts`

**Objective:** Create a unit-test suite for `renderWidget` that achieves ≥ 90 % branch
coverage, validating both the types contract and the renderer logic.

**Expected changes:**
- `src/widget/renderer.test.ts` (new file)

**Dependencies:** THypo-01 (type definitions must exist), THypo-02 (renderer must be implemented)

**Implementation Steps:**
1. Create `src/widget/renderer.test.ts` importing both `WidgetConfig` and `renderWidget`.
2. Write test cases covering the happy path, an empty config, and each error branch.
3. Run `npx tsc --noEmit` to confirm the file compiles without type errors.
4. Run `npx jest src/widget/renderer.test.ts --coverage` and confirm ≥ 90 % branch coverage.

**Validation:**
```bash
# File exists
[ -s src/widget/renderer.test.ts ] && echo OK

# TypeScript compiles without errors
npx tsc --noEmit && echo OK

# Tests pass
npx jest src/widget/renderer.test.ts
# Expected: Test Suites: 1 passed
```

**Gate:** All tests pass, TypeScript compiles cleanly, and branch coverage is ≥ 90 %.

---

<!--
  ─── TIER BOUNDARY: TIER 2 ───────────────────────────────────────────────────
  
  Tasks below depend on at least one Tier-1 task.
  Do not start any Tier-2 task until its listed dependencies are [x].
  
  At this tier you should have confidence in the implementation and test results —
  documentation tasks typically live here because they summarise what was built.
  
  ─────────────────────────────────────────────────────────────────────────────
-->

<!-- Tier: 2 — depends on THypo-03 (Tier 1) -->

### THypo-04 — Update `docs/architecture.md`

**Objective:** Update the architecture document to reflect the new widget renderer module,
so future contributors understand how the renderer fits into the overall system.

**Expected changes:**
- `docs/architecture.md` (modified)

**Dependencies:** THypo-03 (tests must pass before documentation is considered stable)

<!--
  Documentation tasks that describe the result of other tasks belong at the highest tier
  of their dependencies. Here THypo-03 is Tier 1, so THypo-04 is Tier 2.
  
  The dependency on THypo-03 (rather than just THypo-02) is intentional: we want the
  architecture doc to reflect the tested, stable API, not a work-in-progress.
-->

**Implementation Steps:**
1. Open `docs/architecture.md` and locate the "Rendering Pipeline" section.
2. Replace the prose describing the legacy inline rendering with a description of the new
   `renderWidget` function and its `WidgetConfig` → `WidgetState` contract.
3. Add a Mermaid sequence diagram showing the call flow from consumer to `renderWidget`.
4. Update the "Last Updated" date in the document header.

**Validation:**
```bash
# File was modified (non-empty)
[ -s docs/architecture.md ] && echo OK

# New module name is mentioned
grep -q "renderWidget" docs/architecture.md && echo OK

# Mermaid block is present
grep -q '```mermaid' docs/architecture.md && echo OK
```

**Gate:** `docs/architecture.md` references `renderWidget`, contains a Mermaid sequence
diagram of the call flow, and the "Last Updated" date is current.

---

<!--
  ─── QUICK REFERENCE: DEPENDENCY ORDERING ────────────────────────────────────
  
  RULE: Every task's dependencies must appear as rows ABOVE it in the Task Index.
  
  TIER FORMULA:
    tier(task) = max(tier(dep) for dep in task.dependencies) + 1
    tier(task) = 0   if task has no dependencies
  
  EXAMPLE FROM THIS FILE:
    THypo-01: tier = 0  (no deps)
    THypo-02: tier = 0  (no deps)
    THypo-03: tier = max(tier(THypo-01), tier(THypo-02)) + 1 = max(0, 0) + 1 = 1
    THypo-04: tier = max(tier(THypo-03)) + 1 = max(1) + 1 = 2
  
  WHAT GOES WRONG WITHOUT ORDERING:
    If THypo-04 appeared before THypo-03 in the index, an agent or developer reading
    top-to-bottom would start THypo-04 before tests existed — leading to documentation
    that describes untested behaviour.
  
  ─────────────────────────────────────────────────────────────────────────────
-->
