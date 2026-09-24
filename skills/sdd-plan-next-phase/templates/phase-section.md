## Phase N — <Descriptive Phase Title>

<!-- HEADING FORMAT: "Phase N — <Title>" where N is the next sequential phase number.        -->
<!-- Title should be a noun phrase describing the primary theme (e.g. "Eval Infrastructure").-->
<!-- ✅ DO:  "Phase 21 — Eval Infrastructure"                                                -->
<!-- ❌ DON'T: "Phase 21 — We are going to add evals and fix some things"                   -->

**Target Release:** vX.Y.Z

<!-- Target release is the semver tag that will be cut when this phase closes.              -->
<!-- Always a MINOR or PATCH bump from the previous release.                                -->
<!-- ✅ DO:  v1.19.0  (if adding new capability)                                            -->
<!-- ✅ DO:  v1.18.3  (if only fixing/enriching existing capability)                        -->
<!-- ❌ DON'T: leave as "vX.Y.Z" — fill in the actual version before committing.            -->

**Status:** 🔲 Planned

<!-- Status must be one of exactly three values — do not invent new statuses.               -->
<!-- 🔲 Planned       — phase defined, no tasks started                                     -->
<!-- 🔄 In Progress   — at least one task is underway                                       -->
<!-- ✅ Complete      — all exit criteria checked, release tag published                     -->

**Depends On:** Phase N-1 complete (vX.Y.Z-1 released)

<!-- State the predecessor phase number and the release gate version explicitly.            -->
<!-- ✅ DO:  "Phase 20 complete (v1.18.2 released)"                                         -->
<!-- ❌ DON'T: "previous phase done" — use the concrete phase number and version.            -->

---

### Objectives

<!-- Objectives explain WHY this phase exists and WHAT problem it solves.                   -->
<!-- Write 2–5 bullet points in outcome-oriented language.                                  -->
<!-- Each bullet should state what capability, improvement, or gap this phase addresses.    -->
<!--                                                                                        -->
<!-- ✅ DO:   State goals in terms of the problem solved or the value delivered.             -->
<!--         "Add eval infrastructure so sdd-plan-next-phase participates in the CI gate."  -->
<!--                                                                                        -->
<!-- ❌ DON'T: Repeat deliverable file names as objectives — those belong in Deliverables.  -->
<!--          "Create train.json and evals.json" is a task, not an objective.               -->
<!-- ❌ DON'T: Use vague statements without technical context.                              -->
<!--          "Improve quality" is not an acceptable objective.                             -->

- <Objective 1 — the primary problem or gap this phase closes. One clear, scoped sentence.>
- <Objective 2 — secondary improvement or capability introduced, if any.>
- <Objective 3 — alignment to repository or project milestone, if relevant.>

---

### Deliverables

<!-- Deliverables are every tangible artifact this phase produces or modifies.              -->
<!-- Organise by workstream. Label each item (A1, B2, etc.) for traceability to tasks.md.  -->
<!-- Every file path must be exact and relative to the repository root.                     -->
<!--                                                                                        -->
<!-- ✅ DO:   List every new file with its exact relative path.                             -->
<!--         List every existing file that will be modified.                               -->
<!--         Include a Target Directory Structure tree for visual orientation.              -->
<!--         Reference deliverable IDs (A1, B1 …) that match tasks.md entries.             -->
<!--                                                                                        -->
<!-- ❌ DON'T: Omit files — if it touches disk, it belongs here.                           -->
<!-- ❌ DON'T: Use vague descriptions. "Some new files" is not acceptable.                  -->
<!-- ❌ DON'T: Forget doc updates, snapshot tasks, and release artefacts.                   -->

#### Workstream A — <Workstream A Name>

<!-- One workstream = one focused concern (e.g. SKILL.md Rewrite, Reference Files …).      -->

- **A1** — `<path/to/file.md>` — <One sentence: what this file is and what it provides.>
- **A2** — `<path/to/another-file.md>` — <Description.>

#### Workstream B — <Workstream B Name>

- **B1** — `<path/to/file.md>` — <Description.>

<!-- Add further workstreams (C, D, E, F …) as needed. Only include workstreams            -->
<!-- that have at least one deliverable. Remove empty workstream blocks.                   -->

#### Target Directory Structure

<!-- Add or update the tree to show exactly what the directory looks like AFTER this phase.-->
<!-- Include only files changed or created in this phase — or show the full subtree if     -->
<!-- the structure itself is a deliverable.                                                 -->

```text
<skill-or-package-root>/
├── SKILL.md                    ← modified (Workstream A)
├── references/
│   └── <reference-file.md>     ← new (Workstream B)
├── templates/
│   └── <template-file.md>      ← new (Workstream C)
└── evals/
    └── <evals-file.json>       ← new (Workstream E)
```

---

### Non-Goals for Phase N

<!-- Non-Goals bound what is explicitly OUT OF SCOPE for this phase.                       -->
<!-- Every meaningful adjacent concern that is NOT being done should appear here.          -->
<!--                                                                                       -->
<!-- ✅ DO:   Be specific. Name the feature or area you are deferring and note why.        -->
<!--         "Do not change the required plan.md phase section structure." is clear.       -->
<!--         "Deferred to Phase N+1 — see T(N+1)-XX." is even better when known.          -->
<!--                                                                                       -->
<!-- ❌ DON'T: Say "out of scope" without naming what the thing is.                        -->
<!-- ❌ DON'T: Omit Non-Goals entirely — ambiguity invites scope creep.                    -->

- Do **not** <specific excluded feature or change — name it precisely>.
- Do **not** <another explicit exclusion>.
- Do **not** modify `<path/to/file>` — that is reserved for Phase N+1.

<!-- Add a "Deferred to" callout when an item is already planned downstream.               -->
<!-- Example:                                                                               -->
<!-- - Deferred to Phase 22: automated version-bump logic for SKILL.md frontmatter.        -->

---

### Dependencies

<!-- Dependencies are hard prerequisites that MUST be satisfied before this phase begins.  -->
<!-- Include three categories:                                                              -->
<!--   1. Predecessor phases / release gates.                                              -->
<!--   2. Skill or tool activation prerequisites.                                          -->
<!--   3. Inter-workstream ordering constraints within this phase.                         -->
<!--                                                                                       -->
<!-- ✅ DO:   Name the phase number AND the release version it maps to.                    -->
<!--         Name the skill (e.g. skill-creator) that must be activated.                  -->
<!--         Call out workstream ordering if B must finish before A can start.             -->
<!--                                                                                       -->
<!-- ❌ DON'T: Use "previous phase" — always be explicit about the phase number.           -->
<!-- ❌ DON'T: Assume tools are loaded — name every skill or agent persona required.       -->
<!-- ❌ DON'T: Omit inter-workstream sequencing — implicit ordering causes mistakes.       -->

- Phase N-1 must be complete and released (`vX.Y.Z-1` tag published).
- Activate `<skill-name>` before modifying `<file-this-skill-governs>`.
- <Workstream B> must be complete before <Workstream A> begins so that
  <Workstream A> can reference the outputs of <Workstream B> accurately.
- Decision record DEC-<NNN> must be documented in `specs/decisions.md`
  before <Workstream D> can proceed.

<!-- Remove any bullet that does not apply to this phase. Do not leave placeholder text.   -->

---

### Exit Criteria

<!-- Exit Criteria are objective, verifiable gates that must ALL be checked before the     -->
<!-- phase is considered complete and the release tag is cut.                              -->
<!--                                                                                       -->
<!-- Format: every item is a Markdown checkbox "- [ ]".                                   -->
<!-- Every criterion must be deterministic: pass or fail, no judgment calls.              -->
<!--                                                                                       -->
<!-- ✅ DO:   Use exact commands, file paths, and expected outputs.                        -->
<!--         Include CI script invocations (e.g. ./scripts/ci-validate.sh).               -->
<!--         Include deliverable existence checks (test -f …).                             -->
<!--         Include snapshot and release-tag steps as the final items.                    -->
<!--                                                                                       -->
<!-- ❌ DON'T: Write subjective criteria ("code looks clean", "team is happy").            -->
<!-- ❌ DON'T: Omit CI or test-suite pass criteria.                                        -->
<!-- ❌ DON'T: Omit the snapshot and release-cut steps at the end.                         -->

<!-- ── File existence checks ─────────────────────────────────────────────────────────── -->
- [ ] `<path/to/deliverable-A1>` exists and passes `./scripts/ci-validate.sh`.
- [ ] `<path/to/deliverable-B1>` exists and covers <specific content requirement>.

<!-- ── Test / eval pass criteria ─────────────────────────────────────────────────────── -->
- [ ] `<eval or test command>` exits 0 with no failures reported.

<!-- ── Documentation and index updates ───────────────────────────────────────────────── -->
- [ ] `specs/tasks.md` status column shows `[x]` for all Phase N tasks.
- [ ] `specs/plan.md` Phase N entry status updated to `✅ Complete`.
- [ ] `CHANGELOG.md` entry added for `vX.Y.Z`.

<!-- ── Release and snapshot ───────────────────────────────────────────────────────────── -->
- [ ] Phase N snapshotted: `specs/phases/phase-N/` directory created with
      `tasks.md`, `plan.md` excerpt, and any phase notes committed.
- [ ] `vX.Y.Z` tag pushed to `origin/main`.
