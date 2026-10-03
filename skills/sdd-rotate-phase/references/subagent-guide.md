# Subagent Guide — `sdd-rotate-phase`

This document contains the full `sdd-snapshot-agent` call pattern, variable table, output schema, verification script, and failure-mode guidance for use during Step 3 of the phase rotation workflow.

---

## When to Spawn

Spawn `sdd-snapshot-agent` during **Step 3 — Create Phase Snapshot** when all four snapshot files need to be written at once. This keeps the main context free for CHANGELOG updates, root file clearing, and git operations.

---

## Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the sdd-snapshot-agent agent persona.**

    Write exactly four snapshot files for Phase ${PHASE_NUM} into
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

---

## Variables to Populate Before Calling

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

## Verification After Return

```bash
for f in specs/phases/phase-${PHASE_NUM}/plan.md \
          specs/phases/phase-${PHASE_NUM}/tasks.md \
          specs/phases/phase-${PHASE_NUM}/validation.md \
          specs/phases/phase-${PHASE_NUM}/notes.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

---

## Failure Modes

If any file is missing or empty: check `warnings` in the returned JSON, then write the missing file inline — do not re-spawn the subagent for a single missing file.
