# Subagent Guide — `sdd-rotate-phase`

When and how to delegate snapshot file creation to the `sdd-snapshot-agent` persona.

> **Status:** The `spawn_subagent` call pattern below is **activated** in `sdd-rotate-phase/SKILL.md`
> (Step 3 — Subagent Usage section). This document is the canonical reference for the call
> variables, output schema, verification commands, and failure modes.

---

## When to Use a Subagent

Spawn `sdd-snapshot-agent` when **all three** conditions are true:

1. The snapshot folder (`specs/phases/phase-XX/`) does not yet exist.
2. All four artifact files need to be written (`plan.md`, `tasks.md`, `validation.md`, `notes.md`).
3. The main context should remain free for higher-level rotation steps (CHANGELOG update,
   root file clearing, git operations).

If only one or two snapshot files need to be written (e.g., `notes.md` only), write them
inline — subagent overhead is not worth it for fewer than three files.

---

## `spawn_subagent` Call Pattern

The call below passes all source content inline so the subagent operates in **Mode A** (no file
reads). Populate every `${variable}` before calling.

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

---

## Expected Output Schema

The subagent must return a JSON object conforming to:

```json
{
  "files_written": ["string"],
  "notes_summary": "string",
  "warnings": ["string"]
}
```

| Field | Type | Description |
|-------|------|-------------|
| `files_written` | string[] | Paths of all files actually written (must be 4 for a full snapshot) |
| `notes_summary` | string | One-sentence summary for the phase history table in `specs/phases/README.md` |
| `warnings` | string[] | Any non-fatal issues encountered (empty array if none) |

---

## Verifying Subagent Output

After the subagent completes, the parent agent must verify:

```bash
for f in specs/phases/phase-XX/plan.md \
          specs/phases/phase-XX/tasks.md \
          specs/phases/phase-XX/validation.md \
          specs/phases/phase-XX/notes.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

All four must be `OK`. If any file is missing or empty:

1. Check the subagent's `warnings` array for reported errors.
2. Write the missing file inline — do not re-spawn the subagent for a single missing file.

---

## Constraints for `sdd-snapshot-agent`

The subagent must be instructed to:

- Write **only** inside `specs/phases/phase-XX/` — no other paths.
- **Not** modify `specs/tasks.md`, `specs/validation.md`, `specs/plan.md`, or any root file.
- **Not** run git commands.
- Return the JSON output schema defined above.

These constraints prevent the snapshot subagent from accidentally clearing root files before
the parent agent has finished its own rotation steps.

---

## Failure Modes

| Failure | Cause | Recovery |
|---------|-------|----------|
| `files_written` has fewer than 4 entries | Subagent hit a write error | Write missing files inline |
| `notes_summary` is blank | Subagent couldn't infer a summary | Use the phase heading from `specs/plan.md` |
| File exists but is empty | Subagent wrote a zero-byte file | Overwrite inline with the source content |
| Subagent timed out | Source content too large | Split into two subagent calls (tasks+validation, plan+notes) |
