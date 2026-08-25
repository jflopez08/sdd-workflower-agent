---
name: status-sdd
description: >-
  Update project status, commit progress, and sync documentation in a spec-driven development
  project. Use this skill whenever you need to commit in-progress SDD work, sync tasks.md
  status, update CHANGELOG.md, or push a progress snapshot without completing a full phase.
  Also trigger for "/status-sdd", "update the project status and commit progress", "sync SDD
  docs and push a status commit", "commit my SDD progress", or "checkpoint the current work".
metadata:
  user-invocable: true
  disable-model-invocation: false
  author: Product Excellence Office
  version: "1.0.0"
  display_name: Status (SDD)
  short_description: Updates project status, syncs SDD documentation, and commits progress in a spec-driven development project.
  iconName: status
  example_prompts:
    - "/status-sdd"
    - "Update the project status and commit progress"
    - "Sync the SDD docs and push a status commit"
    - "/status-sdd \"feat(utils): implement network utilities\""
    - "Commit my SDD progress with a status update"
---

# Status Update (SDD)

Sync the current state of the SDD project, update documentation, and commit progress.

## Usage

```
/status-sdd
```

Or with an optional commit message:

```
/status-sdd "feat(utils): implement network utilities"
```

---

## Step 1 — Analyze Current State

1. Run `git status --short` to identify uncommitted changes.
2. Read `specs/tasks.md` to determine which phase is active and which tasks are in progress or complete.
3. Read the last few lines of `CHANGELOG.md` to understand what the last logged entry was.

---

## Step 2 — Update Documentation

1. **`specs/tasks.md`** — Ensure in-progress tasks are marked `[-]` and completed tasks are
   marked `[x]`. Do not mark tasks complete unless the user has confirmed completion.

2. **`CHANGELOG.md`** (root) — Append an in-progress note if meaningful work has accumulated
   since the last log entry. Use the `### In Progress` subsection under the current phase heading.
   Keep entries brief (one line each).

3. **Consistency check** — Verify that any file listed as "Expected changes" for completed tasks
   in `specs/tasks.md` actually exists. Report discrepancies but do not block the commit.

---

## Step 3 — Git Operations

1. Stage all pending changes:
   ```bash
   git add .
   ```

2. Generate a commit message using conventional commit format if the user did not supply one:
   - Determine the primary scope from the task IDs completed (e.g. `feat(auth)`, `fix(search)`).
   - Use the task goal as the subject line, trimmed to 72 characters.
   - Example: `feat(jira): implement rate limiter token bucket`

3. Commit:
   ```bash
   git commit -m "<message>"
   ```

4. Push:
   ```bash
   git push
   ```

---

## Step 4 — Report Summary

Print:
```
✅ Status committed

Branch:   <branch>
Commit:   <short sha> — <message>
Modified: <list of changed files>
Phase:    Phase XX — <N> tasks complete, <M> in progress, <P> remaining
```

---

## Conventional Commit Format

| Type | When to use |
|------|------------|
| `feat(<scope>)` | New capability or task delivered |
| `fix(<scope>)` | Bug fix |
| `docs(<scope>)` | Documentation only |
| `chore(<scope>)` | Build scripts, tooling, non-feature changes |
| `refactor(<scope>)` | Code change without feature or fix |
| `test(<scope>)` | Test-only changes |

The scope should be the primary module, package, or feature area touched.
