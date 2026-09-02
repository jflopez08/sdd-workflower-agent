---
name: rotate-phase-sdd
description: >-
  Complete current phase, snapshot documentation, and prepare for next phase in a spec-driven
  development project. Use this skill whenever a SDD phase is finishing and you need to snapshot
  the executed tasks and validation, clear the root specs/ files for the next phase, and update
  the plan, changelog, and phase history. Also trigger for "/rotate-phase-sdd", "complete the
  current phase", "snapshot phase and start next phase", "rotate phase", or "finish phase and
  prepare phase N+1".
metadata:
  user-invocable: true
  disable-model-invocation: false
  author: Product Excellence Office
  version: "1.11.0"
  display_name: Rotate Phase (SDD)
  short_description: Completes the current SDD phase, snapshots specs/ artifacts into phases/phase-XX/, and prepares for the next phase.
  iconName: renew
  example_prompts:
    - "/rotate-phase-sdd"
    - "Complete the current phase and start the next one"
    - "Rotate phase 01 of the SDD project"
    - "/rotate-phase-sdd 02"
    - "Snapshot phase 01 and prepare phase 02"
---

# Rotate Phase (SDD)

Complete the current SDD phase, freeze its artifacts into `specs/phases/phase-XX/`, and
prepare `specs/tasks.md` and `specs/validation.md` for the next phase.

For common rotation scenarios (incomplete tasks, version tags, multi-workstream phases),
see [`references/phase-rotation-patterns.md`](references/phase-rotation-patterns.md).

For subagent delegation patterns, see [`references/subagent-guide.md`](references/subagent-guide.md).

---

## ⚠️ Mandatory File Placement Rule

**All snapshot files and rotated spec files MUST be written inside `specs/` — never at the
project root.**

| Action | Required path | ❌ Never |
|--------|--------------|---------|
| Phase snapshot folder | `specs/phases/phase-XX/` | `phases/phase-XX/` at root |
| Frozen plan | `specs/phases/phase-XX/plan.md` | `phases/phase-XX/plan.md` at root |
| Frozen tasks | `specs/phases/phase-XX/tasks.md` | `phases/phase-XX/tasks.md` at root |
| Frozen validation | `specs/phases/phase-XX/validation.md` | `phases/phase-XX/validation.md` at root |
| Phase notes | `specs/phases/phase-XX/notes.md` | `phases/phase-XX/notes.md` at root |
| Phase history index | `specs/phases/README.md` | `phases/README.md` at root |
| Rotated tasks (next phase) | `specs/tasks.md` | `tasks.md` at project root |
| Rotated validation (next phase) | `specs/validation.md` | `validation.md` at project root |

Files legitimately outside `specs/` during rotation: `CHANGELOG.md` (root) and git commands.

---

## Step 0 — Determine Phase Numbers

1. Read `specs/tasks.md` (or `specs/plan.md`) to identify the current phase.
2. If the user passed a phase number (e.g. `/rotate-phase-sdd 02`), use that; otherwise infer
   from the phase heading.
3. Compute next phase: `current + 1`, zero-padded (e.g. `01` → `02`).

---

## Step 1 — Validate Phase Completion

1. Read `specs/tasks.md` — confirm every task is `[x]`. If any are `[ ]` or `[-]`, list them
   and ask the user to confirm intent before continuing.
   See [`references/phase-rotation-patterns.md`](references/phase-rotation-patterns.md) §2 for
   the incomplete-task decision tree.
2. Read `specs/validation.md` — confirm exit criteria and merge checklist are checked.
3. Read `specs/plan.md` — verify phase exit criteria are satisfied.
4. Check `specs/risk-register.md` (if present) — note any 🔴 Open risks.

---

## Step 2 — Update Progress Documents

1. **`CHANGELOG.md`** — prepend a new phase-completion entry:
   ```markdown
   ## [Phase XX Complete] - YYYY-MM-DD

   ### Phase XX Deliverables
   - <key deliverable>
   ```
   Insert after the file header, before the first existing `## [` entry.
   For drafting richer release notes, use [`release-notes`](../release-notes/SKILL.md).

2. **`specs/plan.md`** — mark the current phase as `✅ Complete` in the phase status table
   and add a completion note to the phase section.

3. **`specs/phases/README.md`** (create if absent) — append a row:
   ```markdown
   | Phase XX | YYYY-MM-DD | <one-line summary> |
   ```

4. **`specs/spec-index.md`** (if present) — update capabilities introduced this phase from
   `Planned` to `Implemented`.

5. **`specs/risk-register.md`** (if present) — update risk statuses based on mitigations
   delivered.

---

## Step 3 — Create Phase Snapshot

> **Subagent tip:** Delegate all four file writes to `sdd-snapshot-agent` in a single
> `spawn_subagent` call so they run while the main context handles Steps 2 and 4.
> See [`references/subagent-guide.md`](references/subagent-guide.md) for the call pattern,
> output schema, and verification commands.

1. Create `specs/phases/phase-XX/`.
2. **Freeze executed artifacts** (copy — preserve root files until rotation is confirmed):
   - `specs/plan.md` → `specs/phases/phase-XX/plan.md` (phase section excerpt)
   - `specs/tasks.md` → `specs/phases/phase-XX/tasks.md`
   - `specs/validation.md` → `specs/phases/phase-XX/validation.md`
3. **Write `specs/phases/phase-XX/notes.md`** — include:
   - Summary of what was delivered
   - Deviations from the original plan and why
   - Lessons learned
   - Risks discovered or escalated
   - Follow-ups and carryover for the next phase

---

## Step 4 — Rotate Root Files for the Next Phase

1. **Clear `specs/tasks.md`** — replace with a fresh header:
   ```markdown
   # Tasks — Phase NN+1

   > Phase: Phase NN+1 | Status: 🔵 In Progress

   ## Task List
   <!-- Tasks will be added here as planning for Phase NN+1 proceeds -->
   ```

2. **Clear `specs/validation.md`** — replace with a fresh header:
   ```markdown
   # Validation — Phase NN+1

   > Phase: Phase NN+1 | Status: 🔵 Pending

   ## Acceptance Criteria
   <!-- Validation criteria will be added here as planning proceeds -->
   ```

3. **Do NOT rotate** `specs/requirements.md`, `specs/constitution.md`,
   `specs/decisions.md`, `specs/risk-register.md`, or `specs/spec-index.md` — these are
   living documents.

---

## Step 5 — Git Operations

1. Stage all changes:
   ```bash
   git add specs/ CHANGELOG.md
   ```
2. Commit:
   ```bash
   git commit -m "chore(phase-XX): complete phase XX — rotate to phase NN+1"
   ```
3. If this phase carries a version tag (per `specs/plan.md`):
   ```bash
   git tag -a v<version> -m "Phase XX complete — v<version>"
   git push origin v<version>
   ```
   For the full tag + publish pipeline, use [`release-publish`](../release-publish/SKILL.md).
   For creating the GitHub Release, use [`github-cli`](../github-cli/SKILL.md).
4. Push the commit:
   ```bash
   git push origin <branch>
   ```
   For branch strategy decisions at phase boundaries, see [`git-workflows`](../git-workflows/SKILL.md).
   To open a phase-completion PR, use [`github-cli`](../github-cli/SKILL.md).

---

## Step 6 — Report Summary

```
✅ Phase XX complete

Snapshot created:  specs/phases/phase-XX/
Frozen:            tasks.md, validation.md, plan.md (phase excerpt), notes.md
Rotated:           specs/tasks.md, specs/validation.md (cleared for Phase NN+1)
Plan updated:      Phase XX marked ✅ Complete
Changelog updated: CHANGELOG.md

Next steps:
  - Populate specs/tasks.md with Phase NN+1 tasks from specs/plan.md
  - Update specs/validation.md with Phase NN+1 acceptance criteria
  - Run /status-sdd when tasks are added
```

---

## Phase Completion Checklist

- ✅ All tasks in `specs/tasks.md` marked `[x]`
- ✅ All validation criteria in `specs/validation.md` checked
- ✅ Exit criteria in `specs/plan.md` phase section satisfied
- ✅ `specs/phases/phase-XX/` snapshot created with all four files
- ✅ Root `specs/tasks.md` and `specs/validation.md` cleared for next phase
- ✅ `CHANGELOG.md` updated with phase summary
- ✅ `specs/plan.md` phase status updated to ✅ Complete
- ✅ Phase completion commit pushed

---

## Companion Skills

| Skill | When to invoke |
|-------|---------------|
| [`sdd-docs`](../sdd-docs/SKILL.md) | Understand or set up the full SDD document layout |
| [`status-sdd`](../status-sdd/SKILL.md) | Commit in-progress state mid-phase without rotating |
| [`task-implement`](../task-implement/SKILL.md) | Implement remaining tasks before rotation |
| [`task-run`](../task-run/SKILL.md) | Full pipeline (implement → verify → commit → PR) for a task |
| [`release-prepare`](../release-prepare/SKILL.md) | Draft `RELEASE_NOTES.md` before tagging at rotation |
| [`release-publish`](../release-publish/SKILL.md) | Tag + publish a version when the phase carries a release |
| [`release-run`](../release-run/SKILL.md) | Full release pipeline end-to-end (prepare → publish → cleanup) |
| [`release-notes`](../release-notes/SKILL.md) | Draft human-readable changelogs before the version tag |
| [`git-workflows`](../git-workflows/SKILL.md) | Branch strategy at phase boundaries |
| [`github-cli`](../github-cli/SKILL.md) | Create a phase-completion PR or GitHub Release after the tag |

---

## Subagent Usage

Spawn `sdd-snapshot-agent` when all four snapshot files need to be written at once. This keeps
the main context free for CHANGELOG updates, root file clearing, and git operations.

```javascript
spawn_subagent({
  name: "general",
  description: `
    You are sdd-snapshot-agent. Write exactly four snapshot files for Phase ${PHASE_NUM} into
    specs/phases/phase-${PHASE_NUM}/. Do not write any other files and do not modify any file
    outside that directory.

    Source content to snapshot:

    PLAN_EXCERPT (Phase ${PHASE_NUM} section from specs/plan.md):
    ${planExcerpt}

    TASKS (full content of specs/tasks.md):
    ${tasksContent}

    VALIDATION (full content of specs/validation.md):
    ${validationContent}

    Files to create:
    1. specs/phases/phase-${PHASE_NUM}/plan.md      — the Phase ${PHASE_NUM} section above
    2. specs/phases/phase-${PHASE_NUM}/tasks.md     — tasks content above, verbatim
    3. specs/phases/phase-${PHASE_NUM}/validation.md — validation content above, verbatim
    4. specs/phases/phase-${PHASE_NUM}/notes.md     — synthesize from:
         Summary: ${summary}
         Deviations: ${deviations}
         Lessons learned: ${lessonsLearned}
         Risks discovered: ${risksDiscovered}
         Carryover items: ${carryoverItems}

    Constraints:
    - Write ONLY inside specs/phases/phase-${PHASE_NUM}/ — no other paths.
    - Do NOT modify specs/tasks.md, specs/validation.md, specs/plan.md, or any root file.
    - Do NOT run git commands.

    Return a JSON object exactly matching this schema (no extra keys):
    {
      "files_written": ["specs/phases/phase-${PHASE_NUM}/plan.md",
                        "specs/phases/phase-${PHASE_NUM}/tasks.md",
                        "specs/phases/phase-${PHASE_NUM}/validation.md",
                        "specs/phases/phase-${PHASE_NUM}/notes.md"],
      "notes_summary": "<one-sentence summary used in specs/phases/README.md>",
      "warnings": []
    }
  `
})
```

**Variables to populate before calling:**

| Variable | Source |
|----------|--------|
| `PHASE_NUM` | Zero-padded current phase number (e.g. `"04"`) |
| `planExcerpt` | The Phase XX section read from `specs/plan.md` |
| `tasksContent` | Full content of `specs/tasks.md` |
| `validationContent` | Full content of `specs/validation.md` |
| `summary` | One-paragraph summary of what was delivered |
| `deviations` | Any tasks that deviated from the plan, or `"None"` |
| `lessonsLearned` | Observations worth noting, or `"None"` |
| `risksDiscovered` | New risks surfaced during the phase, or `"None"` |
| `carryoverItems` | Incomplete tasks carried to next phase, or `"None"` |

**After the subagent returns**, verify all four files were written:

```bash
for f in specs/phases/phase-${PHASE_NUM}/plan.md \
          specs/phases/phase-${PHASE_NUM}/tasks.md \
          specs/phases/phase-${PHASE_NUM}/validation.md \
          specs/phases/phase-${PHASE_NUM}/notes.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

If any file is missing or empty: check `warnings`, then write the missing file inline — do not
re-spawn the subagent for a single missing file.

The subagent must return:

```json
{
  "files_written": ["specs/phases/phase-XX/plan.md",
                    "specs/phases/phase-XX/tasks.md",
                    "specs/phases/phase-XX/validation.md",
                    "specs/phases/phase-XX/notes.md"],
  "notes_summary": "one-sentence summary for phases/README.md",
  "warnings": []
}
```

For the full call pattern, output schema, and failure-mode guidance, see
[`references/subagent-guide.md`](references/subagent-guide.md).

---

## References

| Document | Contents |
|----------|----------|
| [`references/phase-rotation-patterns.md`](references/phase-rotation-patterns.md) | Common rotation scenarios: clean phase, incomplete tasks, version bump, multi-workstream, no-tag phases |
| [`references/subagent-guide.md`](references/subagent-guide.md) | `sdd-snapshot-agent` call pattern, output schema, verification, failure modes |
