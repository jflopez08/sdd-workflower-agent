# Final Report — Template

> **Template document** for the `task-run` skill.  
> See also: [pipeline-overview.md](../references/pipeline-overview.md) · [confirmation-pause.md](confirmation-pause.md)

---

## Purpose

The Final Report is emitted at the end of a successful `task-run` pipeline run — after Phase 3
(Commit) completes. It provides a concise, self-contained summary of everything that happened:
what was built, how it was verified, and where the resulting PR lives.

---

## Report Format

Emit the following block at the end of a completed pipeline run — substituting the bracketed
fields with actual values:

```
## Task Run — Final Report

**Task:** [TASK-ID] — [Task Goal]

### Files changed
  - [path/to/file-1]  (created | modified)
  - [path/to/file-2]  (created | modified)
  - [path/to/file-N]  (created | modified)

### Verification results
  [command-1]  ✅ passed
  [command-2]  ✅ passed
  [command-N]  ✅ passed

### Commit SHA
  [full 40-char SHA]

### PR URL
  [https://github.com/<org>/<repo>/pull/<number>]

### Next task
  [TASK-ID] — [Task Goal]  (or "None — all tasks complete")
```

---

## Field Rules

| Field | Rule |
|---|---|
| **Task** | The task ID exactly as it appears in `tasks.md`, followed by the task's Goal line. |
| **Files changed** | Every file created or modified since branching. State `created` or `modified` for each. Omit build artifacts and auto-generated lock files unless they are a task deliverable. |
| **Verification results** | One line per Verification command from the task block. Show the command and its pass/fail status. If any command failed and was subsequently fixed, show only the final passing state. |
| **Commit SHA** | The full 40-character SHA of the merge commit (or the feature-branch commit if the PR has not yet been merged). Obtain with `git rev-parse HEAD`. |
| **PR URL** | The full HTTPS URL of the opened pull request. If the PR was not yet opened (e.g. the user responded `no` at the Confirmation Pause), write `N/A — pipeline stopped at Confirmation Pause`. |
| **Next task** | The ID and goal of the next incomplete task in `tasks.md` within the same workstream, or the first incomplete task in the next workstream. If no tasks remain, write `None — all tasks complete`. |

---

## Usage Notes

- This template documents the *contract* for the final report — the exact text emitted at runtime
  is produced by the orchestrating agent, not by copying this file verbatim.
- The report must be emitted even when the PR was not opened (e.g. user said `no` at the
  Confirmation Pause). In that case, set **PR URL** to `N/A` and still include the Commit SHA.
- If the pipeline was aborted before Phase 3 (e.g. a verification failure that could not be
  fixed), do not emit a Final Report. Instead, output a failure summary stating which phase failed
  and what the blocking error was.
- Verification results must reflect the *actual commands run*, not a copy of the task's
  Verification block. Commands that were skipped or substituted must be noted explicitly.
