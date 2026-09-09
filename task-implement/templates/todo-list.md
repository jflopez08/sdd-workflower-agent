# Todo-List Template

Annotated example of a task todo list used during implementation with the `task-implement` skill.
Copy the checklist structure below and replace the step descriptions with the actual steps from
your task block.

---

## Status markers

| Marker | Meaning | When to use |
|--------|---------|-------------|
| `[ ]`  | Pending | The item has not been started. All items start here. |
| `[-]`  | In progress | The item is actively being worked on. Only one item should be `[-]` at a time. Transition from `[ ]` to `[-]` in the same `update_todo_list` call that marks the previous item `[x]`. Never set `[-]` ahead of time as a signal of intent. |
| `[x]`  | Completed | The item is fully done. A `[ ]` item must pass through `[-]` before becoming `[x]`. |

---

## Example checklist

The checklist below mirrors a hypothetical task with four steps. Replace the descriptions with the
actual steps from the **Steps** section of your task block.

```
[x] Step 1 — Read all files the task will modify        ← completed; moved to [x] once reads were done
[-] Step 2 — Add the new function to src/foo.go         ← currently in progress
[ ] Step 3 — Update the unit test in src/foo_test.go    ← not yet started
[ ] Step 4 — Document the new function in docs/api.md   ← not yet started
[ ] Run verification                                     ← always the final item; run all Verification commands from the task block
```

### Transition sequence

1. Start with all items `[ ]`.
2. When you begin a step, mark it `[-]` **in the same `update_todo_list` call** that marks the
   previous step `[x]`. Never advance `[-]` ahead of your actual work.
3. When a step is fully done, mark it `[x]` and simultaneously mark the next step `[-]`.
4. The last item is always `[ ] Run verification`. Mark it `[-]` when you start running the
   Verification commands from the task block, then `[x]` once all commands pass.

### Adding items mid-task

If you discover a required sub-step during implementation, insert it as a new `[ ]` item
immediately — never remove or re-order already-completed items.

---

## Rules

- **One item per task step.** Each entry in the **Steps** section of the task block gets its own
  checklist item. Do not group multiple steps under a single checkbox.
- **`Run verification` is always last.** It corresponds to running the **Verification** commands
  from the task block, not to any individual implementation step.
- **Never skip `[-]`.** A `[ ]` item must be set to `[-]` before it can become `[x]`. Jumping
  directly from `[ ]` to `[x]` in a single call is not allowed.
- **Only one `[-]` at a time.** Marking two items in-progress simultaneously misrepresents the
  current state and confuses progress tracking.
