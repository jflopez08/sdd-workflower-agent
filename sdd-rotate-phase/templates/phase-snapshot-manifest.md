# Phase Snapshot Manifest — `sdd-rotate-phase`

> **Purpose:** This file is written to `specs/phases/phase-XX/notes.md` during phase rotation.
> It captures post-phase learnings for future reference and feeds the incoming phase's planning.
> For the full rotation procedure see
> [`sdd-rotate-phase/references/rotation-checklist.md`](../references/rotation-checklist.md).

---

## Phase XX — Post-Phase Review

**Phase closed:** <!-- e.g. Phase 16 (v1.18.6) -->
**Date closed:** <!-- YYYY-MM-DD -->
**Closed by:** <!-- GitHub handle or "automated" -->

---

### 1. Deviations from Plan

> List any tasks that did not proceed as originally specified — scope changes, revisions,
> tasks that were deferred, split, or merged. Record the reason so future phases can update
> the planning heuristics.
>
> If there were no deviations, write: `None.`

<!-- PLACEHOLDER: Describe each deviation on its own line or as a short paragraph.
     Example:
       - T16-04 was split into T16-04a and T16-04b because the file grew too large to
         review atomically. The original plan did not anticipate the extra review step.
       - T16-11 was deferred to phase 17 — blocked on external PR approval.
-->

_No deviations recorded._

---

### 2. Lessons Learned

> Capture observations that would improve how the next phase is planned or executed.
> Focus on process, tooling, and estimation — not on the content of the changes.
>
> If there is nothing to capture, write: `None.`

<!-- PLACEHOLDER: Write each lesson as a short, actionable sentence.
     Example:
       - Template tasks that reference an upstream source should link to the exact
         file path, not just the skill name — makes cross-reference checks faster.
       - Allocating a dedicated "cleanup" task for leftover TODOs at the end of a
         workstream saved one surprise PR cycle.
-->

_No lessons recorded._

---

### 3. Risks Discovered

> List any new risks surfaced or escalated during this phase.
> Include risks that were discovered and immediately mitigated — the record still matters.
>
> If no new risks were found, write: `None.`

<!-- PLACEHOLDER: Write each risk with a brief impact assessment and current status.
     Example:
       - RISK: Upstream dependency on `task-commit/SKILL.md` format — if that template
         changes its heading structure, several sdd-rotate-phase references will need
         updating. Status: Noted; add a cross-reference check to the rotation checklist.
       - RISK: Eval dataset covers only English-language prompts — non-English trigger
         accuracy is untested. Status: Open; deferred to phase 18 eval expansion.
-->

_No risks recorded._

---

### 4. Follow-ups for the Next Phase

> List carry-over items, deferred improvements, or explicit recommendations for the
> incoming phase's planning session.
>
> Items here should be directly actionable — if an item is complex enough to be a task,
> propose it as a task ID in the next phase's `tasks.md`.
>
> If there are no follow-ups, write: `None.`

<!-- PLACEHOLDER: List each follow-up with a proposed owner or target phase if known.
     Example:
       - Add a negative-trigger eval for "rotate phase" prompts that target a different
         skill (e.g. sdd-plan-next-phase) to reduce false-positive triggers.
         → Proposed task: T25-03
       - Review and tighten the plan-snapshot template once the first real rotation
         uses it — the annotated comments may need pruning.
         → Proposed task: T25-04
-->

_No follow-ups recorded._

---

## Checklist Before Committing This File

- [ ] Phase number and close date filled in
- [ ] All four sections completed (or explicitly marked `None.`)
- [ ] Placeholders removed
- [ ] File saved to `specs/phases/phase-XX/notes.md` (replace `XX` with actual number)
- [ ] Commit message references this file in the snapshot body
  (see [`rotation-commit-message.md`](rotation-commit-message.md))
