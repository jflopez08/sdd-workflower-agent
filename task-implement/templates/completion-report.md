# Completion Report Template

Annotated example of the Step 6 completion report produced at the end of each task
implementation with the `task-implement` skill. Fill in each section before handing off
to `task-verify`.

---

## Files

List every file that was created or modified during this task. Use workspace-relative paths.

```
Created:
  - task-implement/templates/completion-report.md

Modified:
  - src/foo/bar.go
  - docs/api.md
```

If no files were modified (e.g., the task only ran commands), write `None`.

---

## Verification output

Record the exact command run and the observed result for each Verification item in the task block.

```
Command:  grep -i "files\|verification\|deviation\|next step" task-implement/templates/completion-report.md
Result:   Matched 4 lines — PASS

Command:  go test ./...
Result:   ok  github.com/example/repo  0.312s — PASS
```

All commands listed in the task's **Verification** section must appear here with their results
before the report is considered complete.

---

## Deviations

Describe any deliberate deviation from the task spec — a step that was skipped, reworded,
or replaced with an equivalent approach. Explain the reason.

If the implementation followed the spec exactly, write:

```
None
```

---

## Next step

The natural next action after this implementation is complete.

```
Run `task-verify T17-11` to confirm all acceptance criteria pass and the full test suite is green.
```

Replace `T17-11` with the actual task ID being completed.
