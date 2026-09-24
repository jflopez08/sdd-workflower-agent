# Pipeline Overview — `task-run`

> **Reference document** for the `task-run` skill.
> See also: [companion-skills.md](companion-skills.md) · [verify-phase-guide.md](verify-phase-guide.md) · [troubleshooting.md](troubleshooting.md)

---

## Four-Phase Pipeline

`task-run` orchestrates four sequential phases. Each phase must succeed before the next starts.

```
┌─────────────────────────────────────────────────────────────────┐
│  Phase 0           Phase 1           Phase 2           Phase 3  │
│  Branch       →    Implement    →    Verify            Commit   │
│                                          │                      │
│                                   ⏸ Confirmation Pause          │
│                                          │                      │
│                                          └──────────────────→   │
└─────────────────────────────────────────────────────────────────┘
```

---

## Phase 0 — Branch

**Input:** Task ID (from user input or next incomplete task in `tasks.md`)  
**Output:** Active feature branch `feature/<task-id-lowercased>`

1. Read or confirm the task ID.
2. Check `git status --short` — abort if the working tree is dirty with unrelated changes.
3. Checkout `main`, pull latest, then create and switch to `feature/<task-id>`.

**Exit condition:** `git branch --show-current` returns `feature/<task-id>`.

---

## Phase 1 — Implement

**Input:** Task block from `tasks.md` (Goal, Steps, Verification, Dependencies)  
**Output:** Modified/created source files; task marked complete in `tasks.md`

1. Read the full task block with `read_file`.
2. Check that all declared dependencies are complete — stop if any predecessor is incomplete.
3. Create a `update_todo_list` checklist mirroring the task's Steps.
4. Execute each step: `apply_diff` / `search_and_replace` for edits, `write_file` for new files.
5. Run the task's own Verification commands. Fix any failure before continuing.
6. Mark the task complete in `tasks.md` using the file's existing convention (e.g., `[x]` in the Task Index row).

**Exit condition:** All step items ticked `[x]`, task Verification passes, `tasks.md` updated.

---

## Phase 2 — Verify

**Input:** Completed implementation from Phase 1  
**Output:** Green full test suite; confirmation that all expected files exist

1. Confirm all expected-change files exist on disk.
2. Re-run each task Verification command in sequence. Stop on first failure; fix before retrying.
3. Run the full project test suite. For independent test targets, spawn parallel subagents (see [verify-phase-guide.md](verify-phase-guide.md)).
4. Collect all results. Fail-fast if any subagent or command returns non-zero.

**Exit condition:** All Verification commands pass; full test suite green.

After Phase 2 passes, the pipeline halts at the **Confirmation Pause** (see below) before continuing.

---

## Phase 3 — Commit

**Input:** User confirmation (yes / edit message) from Confirmation Pause  
**Output:** Commit on feature branch + open PR against `main`

1. Review `git diff --stat` — flag unexpected files; ask the user before staging them.
2. Stage files with `git add .` (state the reasoning) or selectively if warranted.
3. Commit with the approved message: `git commit -m "<subject>" -m "<body>"`.
4. Push: `git push origin feature/<task-id>`.
5. Open a PR against `main` (title = commit subject, body = task ID + goal + verification status).

**Exit condition:** Commit exists on remote; PR is open.

---

## Data Flow Between Phases

```
User input
  │  task ID
  ▼
Phase 0 (Branch)
  │  branch name, clean working tree
  ▼
Phase 1 (Implement)
  │  modified files, task marked [x] in tasks.md
  ▼
Phase 2 (Verify)
  │  test results (all green)
  ▼
⏸ Confirmation Pause
  │  user: yes / edit message
  ▼
Phase 3 (Commit)
  │  commit SHA, PR URL
  ▼
Final Report
```

---

## Confirmation Pause Contract

The Confirmation Pause is a mandatory stop between Phase 2 and Phase 3. No code is committed or
pushed without explicit user approval.

### What triggers it

The Pause is entered automatically when Phase 2 completes with all commands passing.

### Pause message format

```
✅ Implementation complete
✅ All verification commands passed
✅ Full test suite passed

Files changed:
  - <file>
  - <file>

Proposed commit message:
  <type>(<scope>): <imperative summary>

  <body if needed>
  Refs <TASK-ID>

Proceed to commit and open a PR? (yes / no / edit message)
```

### Valid responses

| Response | Meaning | Action |
|----------|---------|--------|
| `yes` | Approve and proceed | Continue to Phase 3 immediately |
| `no` | Abort | Stop here; no commit made. User can run `/task-commit` later. |
| `edit message` | Revise commit text | Accept the replacement message the user provides; continue to Phase 3 |

### Abort path

If the user says `no`, the pipeline stops cleanly. The implementation is complete and all tests
pass. The user may resume by running `/task-commit` on the same feature branch at any time.

---

## Stop / Restart Semantics

`task-run` does not maintain state between sessions. When restarting after an abort or failure:

| Stopped at | How to resume |
|------------|---------------|
| Phase 0 failure (dirty tree) | Stash or commit unrelated changes; re-invoke `task-run <task-id>` |
| Phase 1 failure (step fails) | Fix the issue; re-invoke `task-run <task-id>` |
| Phase 2 failure (tests fail) | Fix the failing test; re-invoke from the same branch or run `/task-verify` then `/task-commit` |
| Confirmation Pause (`no`) | Run `/task-commit` on branch `feature/<task-id>` |
| Phase 3 failure (push rejected) | See [troubleshooting.md](troubleshooting.md) §5 — push rejection |

All phases are idempotent with respect to branch creation: if `feature/<task-id>` already exists
and the working tree is on it, Phase 0 is skipped automatically.

---

## Standalone vs. Orchestrated Invocation

The three companion skills (`task-implement`, `task-verify`, `task-commit`) can be called
independently or as part of the orchestrated `task-run` pipeline.

| Scenario | Use `task-run` | Use companion directly |
|----------|---------------|------------------------|
| Full workflow, first time through | ✅ | — |
| Resume after Confirmation Pause `no` | — | `/task-commit` |
| Re-run tests only after a fix | — | `/task-verify` |
| Implement without committing (draft) | — | `/task-implement` |
| Commit an already-verified branch | — | `/task-commit` |
| End-to-end with single confirmation point | ✅ | — |
| CI pipeline invocation (no human loop) | — | Sequence individually with `--no-confirm` |

> **Rule of thumb:** Use `task-run` when you want the full guarded pipeline with a single human
> confirmation point. Use the companions directly when you need to re-enter the pipeline at a
> specific phase.
