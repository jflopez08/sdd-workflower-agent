# <Project Name> — Phase Notes

<!-- Replace <Project Name> with your project name throughout this file.           -->
<!-- Save this file as phases/phase-<N>/notes.md when beginning end-of-phase work. -->

**Phase:** Phase <N> — <Phase title>
**Date closed:** <YYYY-MM-DD>
**Author(s):** <Name(s)>

---

## Deviations from Plan

<!-- Record anything that diverged from the original phase plan: tasks added,      -->
<!-- dropped, or re-scoped; timelines slipped; technical approaches changed; etc.  -->
<!-- Be factual. Link to the relevant task IDs or plan sections where helpful.     -->

| # | What changed | Reason | Impact | Linked task(s) |
|---|--------------|--------|--------|----------------|
| 1 | <Describe the deviation> | <Why did this happen?> | <Scope / timeline / quality effect> | <T-XX> |

**Summary:**
> _<One-to-two sentence narrative summarising the overall deviation picture for this phase.>_

---

## Lessons Learned

<!-- Capture insights the team can act on in future phases. Distinguish between    -->
<!-- things that went well (keep doing) and things that should change (stop/start).-->

### What went well

- <Describe a practice, decision, or event that produced a good outcome.>
- <Add additional items as needed.>

### What to improve

- <Describe a friction point, misstep, or gap and how to address it next time.>
- <Add additional items as needed.>

### Process / tooling observations

- <Note any workflow, template, or tooling change that would help future phases.>

---

## Risks Discovered

<!-- Document new risks that surfaced during this phase and were not in the risk    -->
<!-- register at the phase start. Add them to risk-register.md after this review.  -->

| Risk ID | Title | Severity | Probability | Status | Owner | Notes |
|---------|-------|----------|-------------|--------|-------|-------|
| R-<NNN> | <Short risk title> | H / M / L | H / M / L | 🔴 Open | <Name> | <Brief context> |

**Cross-reference:** Add new risks above to [`risk-register.md`](../../risk-register.md) before closing this phase.

---

## Follow-ups for Next Phase

<!-- List every item that must carry forward into the next phase: deferred tasks,   -->
<!-- unresolved questions, required decisions, or external dependencies to chase.   -->

| # | Follow-up item | Type | Owner | Target phase |
|---|----------------|------|-------|--------------|
| 1 | <What needs to happen?> | Deferred task / Open question / Decision / Dependency | <Name> | Phase <N+1> |

**Pre-phase checklist:**
- [ ] All follow-up items above have been triaged into the next phase's `tasks.md`.
- [ ] New risks have been added to `risk-register.md`.
- [ ] Lessons learned have been shared with the team (async note, retro, or standup).
- [ ] This notes file has been committed to `phases/phase-<N>/notes.md`.

---

<!--
Guidance notes:

Deviations from Plan  — focus on facts, not blame. The goal is a clear audit trail.
Lessons Learned       — actionable > observational. "We should use X next time" beats
                        "X was hard." Separate process improvements from one-off events.
Risks Discovered      — only new risks belong here; existing tracked risks stay in the
                        risk register. Use the same severity/probability scale (H/M/L).
Follow-ups            — every item here must land in the next phase's plan or tasks file
                        before the phase is considered fully closed.
-->
