# Subagent Guide — `rotate-phase-sdd`

When and how to delegate snapshot file creation to the `sdd-snapshot-agent` persona.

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

```javascript
spawn_subagent({
  name: "general",
  description: `
    You are sdd-snapshot-agent. Write exactly four snapshot files for Phase XX into
    specs/phases/phase-XX/. Do not write any other files.

    Source content to snapshot:
    - specs/plan.md excerpt for Phase XX (provided below)
    - specs/tasks.md (full content provided below)
    - specs/validation.md (full content provided below)

    Files to create:
    1. specs/phases/phase-XX/plan.md  — copy the Phase XX section from specs/plan.md
    2. specs/phases/phase-XX/tasks.md — copy specs/tasks.md verbatim
    3. specs/phases/phase-XX/validation.md — copy specs/validation.md verbatim
    4. specs/phases/phase-XX/notes.md — synthesize from the fields below

    notes.md fields:
    - Summary: <brief description of what was delivered>
    - Deviations: <list any tasks that deviated from the plan>
    - Lessons learned: <observations worth noting>
    - Risks discovered: <any new risks surfaced during the phase>
    - Carryover items: <incomplete tasks carried to next phase>

    <PASTE SOURCE CONTENT HERE>

    Return a JSON object:
    {
      "files_written": ["specs/phases/phase-XX/plan.md", ...],
      "notes_summary": "<one sentence summary used in notes.md>",
      "warnings": []
    }
  `
})
```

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
