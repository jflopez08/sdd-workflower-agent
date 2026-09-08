---
name: task-verify
description: >
  Use when the user wants to verify, test, or validate that a completed task from tasks.md is
  working correctly (e.g. "verify T3A-01", "run tests for this task", "validate the task", "check
  my implementation"). Runs the task's Verification block, then runs the broader test suite to
  ensure nothing regressed.
metadata:
  author: Product Excellence Office
  version: "1.16.0"
  display_name: Task Verify
  short_description: Validates a completed task by running its Verification block and the broader test suite to catch regressions.
  iconName: checkmark
  example_prompts:
    - "Verify task T3A-01"
    - "Run tests for this task"
    - "Validate my implementation of T-05"
    - "Check if task T-03 is working correctly"
    - "task-verify — make sure nothing is broken"
---

# Task Verify

Follow these steps to validate a completed task from a `tasks.md` file.

## Step 1 — Locate the Task's Verification Block

1. If the user provided a task ID, use `grep` to find it in `specs/tasks.md` (canonical SDD path)
   or the tasks file the user points at.
2. Read the full task block with `read_file` — extract the **Verification** commands verbatim.
3. Also note any **Expected changes** listed — use these to confirm the right files were touched.

## Step 2 — Confirm Expected Files Exist

For each file or path listed under **Expected changes** (or inferred from the task steps):
- Use `glob` or `read_file` to confirm the file exists and is non-empty.
- If a file is missing, report it immediately and stop — do not proceed to running tests.

## Step 3 — Run Task-Specific Verification

Run each command from the task's **Verification** block using `execute_command`, one at a time:

1. Print the command before running it.
2. On failure: show the error output, diagnose the likely cause, and stop. Do not continue to the next command.
3. On success: note the result and continue.

All task verification commands must pass before moving to Step 4.

## Step 4 — Run the Broader Test Suite

After task verification passes, run the project's standard test suite to check for regressions:

```bash
go test ./...
```

If the project has a lint step, also run:

```bash
go vet ./...
```

Adapt these commands to the project's actual toolchain (check for a `Makefile`, `package.json`, `pyproject.toml`, etc. if the project is not Go).

## Step 5 — Report Results

Summarise verification outcome:

- ✅ / ❌ for each task verification command (with output snippet on failure)
- ✅ / ❌ for the full test suite
- ✅ / ❌ for lint/vet (if run)
- List any test failures with file paths and line numbers
- Coverage delta if the test runner reported it

If everything passes, tell the user: **"Verification complete — ready for task-commit."**
If anything fails, do not suggest committing — fix the failures first.
