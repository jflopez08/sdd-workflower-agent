# New Skill Candidates — Phase 4 Survey

**Status:** Phase 4 deliverable (T4-23)
**Author:** Phase 4 gap analysis, eval runs across Workstreams A–E
**Gates:** Phase 5 Workstream A

---

## Purpose

This document records skill candidates surfaced during Phase 4 eval runs and quality
review across `sdd-docs`, `rotate-phase-sdd`, and `sdd-status`. It provides a prioritised
shortlist with go/no-go rationale for each candidate.

The two Phase 5 pre-approved skills (`sdd-validate`, `sdd-plan-next-phase`) are listed for
completeness. All additional candidates are ranked by coverage gap severity, identified via
eval failure modes and trigger analysis.

---

## Summary Table

| # | Candidate Name | Priority | Phase 5? | Go/No-Go |
|---|---------------|----------|----------|----------|
| 1 | `sdd-validate` | P0 | ✅ Yes | **Go** |
| 2 | `sdd-plan-next-phase` | P0 | ✅ Yes | **Go** |
| 3 | `sdd-populate-tasks` | P1 | No | **Go** |
| 4 | `sdd-eval-runner` | P2 | No | **Deferred** |
| 5 | `sdd-review-pr` | P2 | No | **Deferred** |
| 6 | `sdd-risk-update` | P3 | No | **Deferred** |

---

## Phase 5 Pre-Approved Pair

### 1. `sdd-validate`

**Description:** Runs structural validation on all SDD documents in a `specs/` folder.
Reports gaps, missing required sections, and policy violations against `specs/constitution.md`.

**Gap identified:** Across all six `sdd-docs` eval prompts, there is no mechanism to *check*
an existing `specs/` folder for compliance after initial creation. Eval case 6 (root-placement
rejection) tests that `sdd-docs` refuses to create files at the wrong path — but once created,
no skill validates ongoing structure compliance. Users running `sdd-docs` and then manually
editing files have no way to detect regressions. The `scripts/validate-skill.sh` validates
**skill directories** (SKILL.md structure), not **project spec directories**. This is a
distinct gap.

**Trigger phrases:**
- `sdd-validate`
- "validate my SDD docs"
- "check specs/ folder structure"
- "lint my spec files"
- "is my specs/ folder correct"
- "check for missing sections in requirements.md"
- "validate against constitution"
- "spec compliance check"

**Expected output:** A structured report listing each checked file (`requirements.md`,
`plan.md`, `tasks.md`, `validation.md`, `constitution.md`), what was found vs. what was
required, and a pass/fail verdict with actionable remediation steps.

**Go/No-Go rationale:** **Go.** This fills the most critical gap in the SDD workflow — there
is currently no way to detect document drift after initial creation. The eval infrastructure
(`validate-skill.sh`, `grade-skill-evals.py`) is already modelled; a companion
`sdd-validate` skill applies the same principle to spec documents. Pre-approved for Phase 5.

---

### 2. `sdd-plan-next-phase`

**Description:** Guided workflow for drafting the next phase section in `specs/plan.md`
based on `requirements.md`, current phase exit status, and any open risks or deferred tasks.

**Gap identified:** The `rotate-phase-sdd` eval (case 3) covers the scenario where
incomplete tasks must be carried forward — but the skill provides no guidance on how to
*populate the next phase plan*. After `rotate-phase-sdd` clears `specs/tasks.md` and
`specs/validation.md`, users are left with stubs and no structured way to translate
`requirements.md` and phase notes into a concrete `## Phase N+1` section in `plan.md`.
The `sdd-docs` train data contains no trigger phrases for this scenario; coverage is zero.

**Trigger phrases:**
- `sdd-plan-next-phase`
- "plan the next phase"
- "draft phase 5 in plan.md"
- "what should phase N+1 contain"
- "help me write the next phase section"
- "populate tasks for the next phase"
- "next phase planning"
- "draft next phase based on requirements"

**Expected output:** A completed `## Phase N+1` section in `specs/plan.md` with Objectives,
Deliverables, Non-Goals, Dependencies, and Exit Criteria derived from open requirements,
deferred tasks, and lessons from the completed phase notes.

**Go/No-Go rationale:** **Go.** No current skill covers post-rotation planning. The gap is
directly evidenced by the `rotate-phase-sdd` eval step 6 report, which ends with
*"Populate specs/tasks.md with Phase NN+1 tasks from specs/plan.md"* — but the step of
*writing* that plan section is unsupported. Pre-approved for Phase 5.

---

## Additional Candidates (Beyond Phase 5 Pre-Approved Pair)

### 3. `sdd-populate-tasks`

**Description:** Translates a completed `## Phase N` section in `specs/plan.md` into a
full `specs/tasks.md` task list. Reads Deliverables and Exit Criteria from `plan.md`,
generates task entries with IDs, goals, implementation steps, verification blocks, and
expected changes in the canonical `tasks.md` format.

**Gap identified:** Across the full Phase 4 eval corpus, task-list creation is never covered
as a discrete step. The `sdd-docs` skill can create a starter `tasks.md` with one sample
task — but populating it from a multi-workstream phase plan (with 20+ tasks across 5+
workstreams) requires significant manual effort. During Phase 4 execution, task T4-19 alone
required populating 23 tasks across 6 workstreams from the Phase 4 plan. No skill exists to
automate or guide that decomposition. The eval for `sdd-docs` (case 1) checks that a
`tasks.md` is created with *at least one task* — the minimum viable output — but real-world
plans require structured decomposition that the current skill set cannot provide.

**Trigger phrases:**
- `sdd-populate-tasks`
- "generate tasks from plan.md"
- "populate tasks.md from plan"
- "break the plan into tasks"
- "decompose phase deliverables into tasks"
- "create task list from plan"
- "generate task breakdown for phase N"
- "turn the plan deliverables into tasks"

**Expected output:** A fully populated `specs/tasks.md` containing one task entry per
deliverable or workstream item identified in `specs/plan.md`. Each task has an ID
(`T<N>-XX`), goal, steps, verification block, expected changes, and dependencies. A task
index table is prepended.

**Go/No-Go rationale:** **Go.** This is the highest-value additional candidate. The gap is
directly evidenced by Phase 4 execution — generating the 23-task Phase 4 task list required
manual authoring without tooling support. The skill would save an estimated 2–4 hours per
phase close and dramatically reduce human error in task numbering, cross-referencing, and
format compliance. Recommend for Phase 5 or Phase 6.

---

### 4. `sdd-eval-runner`

**Description:** Guided wrapper around the eval testing workflow documented in each skill's
`references/testing-workflow.md`. Orchestrates: workspace setup → prompt execution → grading
with `grade-skill-evals.py` → review UI generation via `eval-viewer/` → feedback ingestion
→ SKILL.md iteration.

**Gap identified:** Phase 4 Workstream E produced detailed `references/testing-workflow.md`
files for all three SDD skills — but each document is a *manual procedure*, not an
orchestrated skill. Running a full eval cycle requires 7 manual steps, multiple directory
structures, and knowledge of the grader and viewer CLI. Users who want to improve a skill
must follow the workflow docs without tooling assistance. The `skill-creator` skill covers
eval *authoring* but not eval *execution and iteration*. No current skill bridges
`evals/evals.json` → grading → feedback loop.

**Trigger phrases:**
- `sdd-eval-runner`
- "run the evals for sdd-docs"
- "test this skill with its eval set"
- "grade the skill outputs"
- "run the eval loop for rotate-phase-sdd"
- "iterate on the skill with evals"
- "skill quality check"
- "benchmark skill against eval set"

**Expected output:** Step-by-step orchestration of the full eval loop: workspace directory
created, each prompt executed, outputs saved in the required format, `grade-skill-evals.py`
run with results displayed, `eval-viewer` HTML generated with a link for review, and
feedback ingestion ready.

**Go/No-Go rationale:** **Deferred** (re-evaluated T8-10). The original **Go** verdict was
conditional on the eval corpus reaching a critical mass. As of the T8-10 re-evaluation, only
**7 skill directories** have `evals/evals.json` files (threshold: ≥ 10). The three release
skills added in Phase 7 (`release-prepare`, `release-run`, and one additional) bring the
count to 7, still 3 short of the threshold. An automated orchestration skill before the corpus
is wide enough would add tooling debt with insufficient benefit. Revisit when the eval corpus
reaches 10 or more skill directories — likely Phase 9.

> **Phase 8 Evidence (T8-10):**
> - Eval corpus count: **7** skill directories with `evals/evals.json`
>   (`release-prepare`, `release-run`, `rotate-phase-sdd`, `sdd-docs`, `sdd-populate-tasks`,
>   `sdd-status`, `external-references/persona-creator`)
> - Promotion threshold: ≥ 10 skill directories
> - Pass rate: N/A (promotion criterion is corpus size, not pass rate)
> - Disposition: **Deferred** — 3 directories short of threshold; revisit Phase 9

---

### 5. `sdd-review-pr`

**Description:** Reviews a feature branch PR for an SDD-managed project against the
`specs/constitution.md` and the completed task's Verification block. Checks: correct
branch naming, task marker updated in `tasks.md`, expected files changed, commit message
format, validation commands pass, no spec documents modified without justification.

**Gap identified:** The `task-merge` skill (SPEC-007) covers generic PR review and merge.
However, it has no SDD-specific awareness — it does not check that the PR closes a task
from `specs/tasks.md`, that the commit message references a task ID, or that changed
`specs/` files are consistent with the task's Expected changes block. The `sdd-status` eval
case 5 reveals that feature-branch PR creation is partially supported — the skill detects
the branch and can invoke `github-cli` — but post-creation review for SDD compliance is
absent. Users relying only on `task-merge` may merge PRs that leave `specs/tasks.md`
in an inconsistent state.

**Trigger phrases:**
- `sdd-review-pr`
- "review this PR against the spec"
- "check this PR for SDD compliance"
- "does this PR close the task correctly"
- "verify task is complete in the PR"
- "SDD PR review"
- "check commit message convention for SDD task"

**Expected output:** A structured review report: task ID confirmed, marker `[x]` in
`tasks.md`, expected changed files present, commit message uses conventional format and
references task ID, constitution constraints satisfied, verification commands passing.
Either approves the PR or lists specific required changes before merge.

**Go/No-Go rationale:** **Deferred** (re-evaluated T8-11). The original **Conditional Go**
verdict was contingent on Phase 7 `task-merge` usage data showing an SDD-specific PR pass
rate below 85%. As of the T8-11 re-evaluation, `task-merge` has no eval corpus in this
repository — it is an external platform skill not tracked by the SDD project's CI eval gate.
The 7 skill directories with `evals/evals.json` files (threshold reached after Phase 8:
`release-prepare`, `release-run`, `rotate-phase-sdd`, `sdd-docs`, `sdd-populate-tasks`,
`sdd-status`, and `external-references/persona-creator`) do not include `task-merge`.
Without an SDD-specific PR pass-rate signal, the promotion condition cannot be satisfied.
The gap remains real but is partially mitigated by the existing `task-merge` + `task-verify`
combination. Revisit when a `task-merge` eval set covering SDD PR scenarios is available —
likely Phase 9 or later.

> **Phase 8 Evidence (T8-11):**
> - Eval corpus count: **7** skill directories with `evals/evals.json` (none include `task-merge`)
> - SDD-specific PR pass rate: **unavailable** — `task-merge` has no eval set in this repository
> - Promotion threshold: SDD-specific PR pass rate < 85%
> - Disposition: **Deferred** — promotion condition cannot be satisfied without a `task-merge`
>   eval corpus; revisit Phase 9 or later

---

### 6. `sdd-risk-update`

**Description:** Guided workflow for reviewing and updating `specs/risk-register.md` at
phase boundaries — scanning completed tasks for mitigated risks, escalating new risks found
during phase execution, and producing a summary of open risks for the `rotate-phase-sdd`
validation step.

**Gap identified:** The `rotate-phase-sdd` skill Step 1 validation includes checking
`specs/risk-register.md` for 🔴 Open risks, and Step 2 includes updating risk statuses.
However, the procedure is manual and vague. During Phase 4, risk register updates were
deferred (T4-21 scope was limited to `spec-index.md` and `decisions.md`). The `sdd-docs`
evals include `risk-register.md` creation (eval case 2) but no update or review scenario.
A dedicated skill would close the loop on risk tracking at phase boundaries.

**Trigger phrases:**
- `sdd-risk-update`
- "update the risk register"
- "review open risks before phase close"
- "mark risks as mitigated"
- "add a new risk to the register"
- "escalate this risk"
- "risk register review"

**Expected output:** An updated `specs/risk-register.md` with current task mitigations
applied (status changed to 🟢 or 🔵), any new risks from phase execution appended, and a
summary of remaining 🔴 Open risks for the phase rotation gate.

**Go/No-Go rationale:** **Deferred** (re-evaluated T8-12). The original **Deferred** verdict
was contingent on `specs/risk-register.md` growing to more than 10 active rows. As of the
T8-12 re-evaluation, the register contains **7 active rows** (R-01 through R-07), still 3
short of the threshold. The gap exists but the workflow is adequately covered by the
`rotate-phase-sdd` Step 2 procedure for projects at current scale. Revisit when the register
grows beyond 10 active rows — not projected before Phase 9 or later.

> **Phase 8 Evidence (T8-12):**
> - Active risk-register rows: **7** (R-01 through R-07)
> - Promotion threshold: > 10 active rows
> - Pass rate: N/A (promotion criterion is register size, not pass rate)
> - Disposition: **Deferred** — 3 rows short of threshold; revisit Phase 9 or later

---

## Gap Analysis Summary

### Coverage gaps by workstream

| Workstream | Gap | Addressed by |
|-----------|-----|-------------|
| A — Eval Sets | No skill to *run* evals, only *author* them | `sdd-eval-runner` (P2) |
| B — Grading | Grader is CLI-only; no guided loop | `sdd-eval-runner` (P2) |
| C — CI Integration | Skill structure validated; spec docs are not | `sdd-validate` (P0, pre-approved) |
| D — SDD Docs Phase 4 | Next-phase plan population is manual | `sdd-plan-next-phase` (P0), `sdd-populate-tasks` (P1) |
| E — Reference Docs | Testing workflow docs are manuals, not skills | `sdd-eval-runner` (P2) |
| F — Candidates Survey | Risk tracking not enforced at phase close | `sdd-risk-update` (P3, deferred) |

### Severity distribution

| Priority | Count | Candidates |
|----------|-------|-----------|
| P0 (phase-blocking gap) | 2 | `sdd-validate`, `sdd-plan-next-phase` |
| P1 (high-effort manual workaround) | 1 | `sdd-populate-tasks` |
| P2 (moderate gap, tooling exists) | 2 | `sdd-eval-runner`, `sdd-review-pr` |
| P3 (deferred, low urgency) | 1 | `sdd-risk-update` |

---

## Recommended Phase 5 Scope

Phase 5 Workstream A should proceed with the pre-approved pair:

1. **`sdd-validate`** (P0) — highest ROI; closes the only structural gap with no existing workaround.
2. **`sdd-plan-next-phase`** (P0) — fills the post-rotation planning void directly evidenced by rotate-phase-sdd Step 6.

**Recommend adding to Phase 5 scope:**

3. **`sdd-populate-tasks`** (P1) — task decomposition is the most time-consuming manual step in each phase; the Phase 4 execution evidence is unambiguous. If Phase 5 capacity allows a third skill, this is the candidate.

**Defer to Phase 6:**

4. `sdd-eval-runner` — eval infrastructure must stabilize first with Phase 5 new skills added to the eval corpus.
5. `sdd-review-pr` — reassess after Phase 5 `task-merge` usage data is available.
6. `sdd-risk-update` — defer until risk register scale warrants a dedicated workflow.
