---
name: sdd-rotate-phase
description: >-
  Complete current phase, snapshot documentation, and prepare for next phase in a spec-driven
  development project. Use this skill whenever a SDD phase is finishing and you need to snapshot
  the executed tasks and validation, clear the root specs/ files for the next phase, and update
  the plan, changelog, and phase history. Also trigger for "/sdd-rotate-phase", "complete the
  current phase", "snapshot phase and start next phase", "rotate phase", or "finish phase and
  prepare phase N+1".
metadata:
  user-invocable: true
  disable-model-invocation: false
  author: Product Excellence Office
  version: "1.19.0"
  display_name: Rotate Phase (SDD)
  short_description: Completes the current SDD phase, snapshots specs/ artifacts into phases/phase-XX/, and prepares for the next phase.
  iconName: renew
  example_prompts:
    - "/sdd-rotate-phase"
    - "Complete the current phase and start the next one"
    - "Rotate phase 01 of the SDD project"
    - "/sdd-rotate-phase 02"
    - "Snapshot phase 01 and prepare phase 02"
    - "Finish phase and prepare phase N+1"
    - "snapshot phase and start next phase"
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
2. If the user passed a phase number (e.g. `/sdd-rotate-phase 02`), use that; otherwise infer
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

2. **`specs/plan.md`** — two sub-steps:
   - **2a. Mark complete:** Update the Roadmap Overview table row for Phase XX from
     `🔵 In Progress` to `✅ Complete` and add a completion note to the phase section.
   - **2b. Trim completed phase detail:** remove the completed phase detail section —
     the entire `## Phase XX — <Title>` through its Exit Criteria — for the phase that
     just completed, as well as any prior completed phases still present in root `specs/plan.md`.
     Keep the Roadmap Overview table (all phases), Phase Dependencies list, all Architecture
     and shared sections, and all detail sections for phases that are still `🔵 In Progress`
     or `🔲 Planned`. See the **Root plan.md Trimming Rule** section and
     [`references/plan-md-trimming-guide.md`](references/plan-md-trimming-guide.md) for the
     full ruleset and verification commands.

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
   - `specs/tasks.md` → `specs/phases/phase-XX/tasks.md`
   - `specs/validation.md` → `specs/phases/phase-XX/validation.md`
3. **Compose `specs/phases/phase-XX/plan.md`** in the canonical snapshot format using
   [`templates/plan-snapshot.md`](templates/plan-snapshot.md) as the template and
   [`specs/phases/phase-17/plan.md`](../specs/phases/phase-17/plan.md) as the reference
   example. The snapshot must contain:
   - **Roadmap Overview table**: completed phases only (Phase 1 through Phase XX, all `✅ Complete`).
   - **Phase Dependencies**: entries for completed phases only.
   - **Architecture & shared sections**: copied verbatim from root `specs/plan.md`.
   - **Executed phase detail**: only the `## Phase XX — <Title>` section with all Exit
     Criteria marked `[x]`. No other phase detail sections.
   See the **Phase plan.md Snapshot Format Rule** section and
   [`references/plan-md-trimming-guide.md`](references/plan-md-trimming-guide.md) for the
   full ruleset, verification commands, and edge cases.
4. **Write `specs/phases/phase-XX/notes.md`** — include:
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
  - Run /sdd-status when tasks are added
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

| Skill / Persona | Type | Activation | When to invoke |
|-----------------|------|------------|---------------|
| [`sdd-docs`](../sdd-docs/SKILL.md) | Skill | `use_skill sdd-docs` | Understand or set up the full SDD document layout |
| [`sdd-status`](../sdd-status/SKILL.md) | Skill | `use_skill sdd-status` | Commit in-progress state mid-phase without rotating |
| [`task-implement`](../task-implement/SKILL.md) | Skill | `use_skill task-implement` | Implement remaining tasks before rotation |
| [`task-run`](../task-run/SKILL.md) | Skill | `use_skill task-run` | Full pipeline (implement → verify → commit → PR) for a task |
| [`release-prepare`](../release-prepare/SKILL.md) | Skill | `use_skill release-prepare` | Draft `RELEASE_NOTES.md` before tagging at rotation |
| [`release-publish`](../release-publish/SKILL.md) | Skill | `use_skill release-publish` | Tag + publish a version when the phase carries a release |
| [`release-run`](../release-run/SKILL.md) | Skill | `use_skill release-run` | Full release pipeline end-to-end (prepare → publish → cleanup) |
| [`release-notes`](../release-notes/SKILL.md) | Skill | `use_skill release-notes` | Draft human-readable changelogs before the version tag |
| [`git-workflows`](../git-workflows/SKILL.md) | Skill | `use_skill git-workflows` | Commit message format and tag conventions at phase boundaries |
| [`github-cli`](../github-cli/SKILL.md) | Skill | `use_skill github-cli` | Create a phase-completion PR or GitHub Release after the tag |
| `git-workflows-runner` | Persona / subagent | `spawn_subagent` | Off-load local stage → commit → tag → push to a focused delegate |
| `gh-workflows-runner` | Persona / subagent | `spawn_subagent` | Off-load remote PR creation, CI polling, and merge after push |

For detailed usage patterns, invocation examples, and delegation instructions for each companion,
see [`references/companion-skills.md`](references/companion-skills.md).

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

## Phase plan.md Snapshot Format Rule

When composing `specs/phases/phase-XX/plan.md`, follow this canonical structure (reference:
[`specs/phases/phase-17/plan.md`](../specs/phases/phase-17/plan.md)):

| Section | Rule |
|---------|------|
| **Roadmap Overview table** | Include **only completed phases** (Phase 1 through Phase XX, all `✅ Complete`). Exclude `🔲 Planned` and `🔵 In Progress` rows. |
| **Phase Dependencies** | Include only dependency entries for the phases in the Roadmap Overview table. No forward-looking entries. |
| **Architecture & shared sections** | Copy verbatim from root `specs/plan.md` (`## Architecture Overview`, `## Data Model`, `## Interfaces & API Contracts`, `## Failure Modes & Resilience`, `## Security & Privacy`, `## Observability`, `## Risks & Tradeoffs`). Do not paraphrase. |
| **Phase detail section** | Include **only** the `## Phase XX — <Title>` section for the phase being snapshotted. All Exit Criteria must be `[x]`. No other phase detail sections. |

Use [`templates/plan-snapshot.md`](templates/plan-snapshot.md) as the fill-in template.
See [`references/plan-md-trimming-guide.md`](references/plan-md-trimming-guide.md) §1 for the
full rules, verification commands, and edge cases.

---

## Root plan.md Trimming Rule

After validating the phase snapshot, trim root `specs/plan.md`:

**Remove:**
- The entire `## Phase XX — <Title>` detailed breakdown section (from the heading through its
  Exit Criteria) for the phase that just completed.
- Any prior completed-phase detail sections (`## Phase N — …`) that were not trimmed in
  earlier rotations.

**Keep:**
- The Roadmap Overview table (all phases — past, current, future).
- The Phase Dependencies list (all entries).
- All Architecture and shared sections verbatim.
- Full detail sections for all phases still `🔵 In Progress` or `🔲 Planned`.

**Verify after trimming:**

```bash
# No completed-phase detail headers should remain in root plan.md
# (adjust upper bound to the phase that just completed, e.g. 24)
for p in $(seq 1 24); do
  if grep -q "^## Phase $p " specs/plan.md; then
    echo "FAIL: root plan.md still contains detail section for completed Phase $p"
  fi
done
```

See [`references/plan-md-trimming-guide.md`](references/plan-md-trimming-guide.md) §2 for the
complete ruleset and idempotency checks.

---

## References

| Document | Contents |
|----------|----------|
| [`references/companion-skills.md`](references/companion-skills.md) | Detailed profiles and invocation patterns for all companion skills and personas |
| [`references/phase-rotation-patterns.md`](references/phase-rotation-patterns.md) | Common rotation scenarios: clean phase, incomplete tasks, version bump, multi-workstream, no-tag phases |
| [`references/plan-md-trimming-guide.md`](references/plan-md-trimming-guide.md) | Snapshot composition rules, root trimming rules, verification commands, and edge cases |
| [`references/rotation-checklist.md`](references/rotation-checklist.md) | Step-by-step rotation checklist for manual verification |
| [`references/troubleshooting.md`](references/troubleshooting.md) | Troubleshooting guide for common rotation failures |
| [`references/subagent-guide.md`](references/subagent-guide.md) | `sdd-snapshot-agent` call pattern, output schema, verification, failure modes |
| [`templates/plan-snapshot.md`](templates/plan-snapshot.md) | Fill-in template for `specs/phases/phase-XX/plan.md` snapshots |
| [`templates/phase-snapshot-manifest.md`](templates/phase-snapshot-manifest.md) | Manifest template listing all snapshot files for a phase |
| [`templates/rotation-commit-message.md`](templates/rotation-commit-message.md) | Template for the phase-rotation git commit message |
