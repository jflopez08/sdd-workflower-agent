# Subagent Guide — `sdd-status`

Full call pattern, input/output contract, and merge guidance for the `sdd-status-analyzer` persona.

---

## When to Spawn

Spawn `sdd-status-analyzer` when `specs/tasks.md` has **> 30 tasks** and reading it inline would inflate the main context with task-list noise.

---

## Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the sdd-status-analyzer agent persona.**

    Read specs/tasks.md and return a structured progress summary.

    For each task, extract:
    - Task ID (e.g. T5-01)
    - Short title
    - Status: [ ] pending | [-] in-progress | [x] complete | [!] blocked
    - Workstream

    Return a JSON array followed by a plain-text summary block:

    JSON array:
    [
      { "id": "T5-01", "title": "...", "status": "complete", "workstream": "A" },
      ...
    ]

    Plain-text summary:
      Phase X: N complete, M in-progress, P pending
      In-progress: T5-XX, T5-YY
      Next pending: T5-ZZ

    Constraints:
    - Read-only. Do NOT write or modify any file.
    - Derive all statuses exclusively from checkbox characters in the file.
    - Never infer status from surrounding prose.
  `
})
```

---

## Merging the Result

Use the subagent's JSON array to determine which tasks to mark `[-]` or `[x]` in `specs/tasks.md`. Use its plain-text summary as the `Phase:` line in the Step 4 report.
