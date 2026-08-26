# Subagent Usage Guide — `status-sdd`

When to spawn `sdd-status-analyzer`, what to pass it, and how to integrate its output.

---

## When to Spawn `sdd-status-analyzer`

Spawn the analyzer subagent when the task list is large enough that reading and diffing it
inline would significantly inflate the main context:

| Condition | Action |
|-----------|--------|
| `specs/tasks.md` has **≤ 30 tasks** | Read inline — no subagent needed |
| `specs/tasks.md` has **> 30 tasks** | Spawn `sdd-status-analyzer` |
| Phase has multiple workstreams with mixed `[ ]` / `[-]` / `[x]` states | Spawn for accurate summary |
| User asks for a phase-level summary before committing | Spawn |

---

## Input Contract

Spawn `sdd-status-analyzer` with the following description:

```
Read specs/tasks.md. For each task, extract:
  - Task ID (e.g. T3-01)
  - Short title
  - Status: [ ] pending | [-] in-progress | [x] complete
  - Workstream
Return a JSON array:
[
  { "id": "T3-01", "title": "...", "status": "complete", "workstream": "A" },
  ...
]
Then append a plain-text summary:
  Phase X: N complete, M in-progress, P pending
  In-progress: T3-XX, T3-YY
  Next pending: T3-ZZ
```

No file modifications. Read-only.

---

## Output Contract

The subagent returns:

1. **JSON array** of all tasks with `id`, `title`, `status`, `workstream` fields.
2. **Plain-text summary** block:
   ```
   Phase 3: 5 complete, 2 in-progress, 11 pending
   In-progress: T3-04, T3-07
   Next pending: T3-08
   ```

---

## Integrating Subagent Output

Once the subagent returns:

1. Use the JSON array to determine which tasks to mark `[-]` or `[x]` in `specs/tasks.md`.
2. Use the plain-text summary as the `Phase:` line in the status commit report:
   ```
   Phase:    Phase 3 — 5 tasks complete, 2 in-progress, 11 remaining
   ```
3. Use `Next pending` to suggest the next task to the user after committing.

---

## Example — Spawning the Analyzer

```python
spawn_subagent(
    name="explore",
    description="""
Read specs/tasks.md. For each task, extract id, title, status, workstream.
Return JSON array + plain-text summary block.
Status values: complete=[x], in-progress=[-], pending=[ ].
No file modifications.
""",
    fork_context=False
)
```

---

## Avoiding Unnecessary Spawns

- If `git diff --name-only` shows only 2-3 files changed, a subagent adds overhead without
  benefit — read `specs/tasks.md` inline instead.
- If the user explicitly lists which tasks are complete, trust that input — no subagent needed.
- The subagent is a read-only analysis tool; it must never write or modify any file.
