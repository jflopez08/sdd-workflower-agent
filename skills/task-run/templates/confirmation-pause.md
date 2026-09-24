# Confirmation Pause — Template

> **Template document** for the `task-run` skill.  
> See also: [pipeline-overview.md](../references/pipeline-overview.md) · [final-report.md](final-report.md)

---

## Purpose

The Confirmation Pause is the mandatory gate between Phase 2 (Verify) and Phase 3 (Commit). It
presents a summary of completed work and asks the user to explicitly approve the commit and PR
before any code is pushed.

**Rule:** Never proceed to Phase 3 without an explicit `yes` or accepted `edit message` from the
user. Do not interpret silence, continuation, or any other signal as approval.

---

## Pause Message Format

When Phase 2 completes successfully, emit the following block verbatim — substituting the
bracketed fields with actual values:

```
✅ Implementation complete
✅ All verification commands passed
✅ Full test suite passed

Files changed:
  - [path/to/file-1]
  - [path/to/file-2]
  - [path/to/file-N]

Proposed commit message:
  [type]([scope]): [imperative summary ≤ 72 chars]

  [Body paragraph — explain the why, not the what. Omit if obvious.]
  Refs [TASK-ID]

Proceed to commit and open a PR? (yes / no / edit message)
```

### Field rules

| Field | Rule |
|---|---|
| **Files changed** | List every file created or modified since branching. Omit build artifacts and auto-generated lock files unless they are part of the task deliverable. |
| **Proposed commit message** | Follow Conventional Commits format: `type(scope): summary`. Subject ≤ 72 chars. Body only when the *why* is not self-evident from the subject line. Always end with `Refs <TASK-ID>`. |
| **Proceed prompt** | Must appear on the last line of the block, exactly as shown. |

---

## Decision Rules

### Response: `yes`

**Meaning:** The user approves the proposed commit message and authorises the push and PR.

**Action:**
1. Proceed to Phase 3 immediately using the proposed commit message without modification.
2. Stage all task-related files, commit, push, and open the PR.

---

### Response: `no`

**Meaning:** The user does not want to commit at this time.

**Action:**
1. Stop the pipeline cleanly. Do **not** commit, push, or open a PR.
2. Print a brief confirmation that the pipeline has stopped, e.g.:

   ```
   Pipeline stopped at Confirmation Pause. No commit was made.
   Branch: feature/[task-id]
   Resume later with: /task-commit
   ```

3. Leave the feature branch and all working-tree changes intact.
4. The user may resume Phase 3 at any time by invoking `/task-commit` on the same branch.

---

### Response: `edit message`

**Meaning:** The user wants to revise the commit message before committing.

**Action:**
1. Prompt the user for the replacement commit message:

   ```
   Please provide the revised commit message:
   ```

2. Accept the user's replacement text verbatim (subject line + optional body). Do not reformat
   or auto-correct it unless explicitly asked.
3. Once the replacement message is received, proceed to Phase 3 using the revised message.
4. Do **not** re-display the full pause block — continue directly to commit.

---

## Abort Path

If the pipeline stops at this pause (response `no`):

- The feature branch `feature/[task-id]` remains checked out and fully intact.
- All implementation work is preserved.
- All verification commands were passing at the point of the pause.
- The user can re-enter Phase 3 independently:

  ```bash
  # Resume on the existing branch
  git checkout feature/[task-id]
  # Then invoke:
  /task-commit
  ```

---

## Usage Notes

- This template documents the *contract* for the pause — the exact text emitted at runtime is
  produced by the orchestrating agent, not by copying this file.
- The pause must appear even in non-interactive (scripted) contexts. If no human is present to
  respond, treat an absent response as `no` and halt the pipeline.
- Never skip the pause due to task urgency, automation flags, or assumed approval.
