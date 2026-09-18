---
name: task-run
description: >
  Use when the user wants to run, execute, or complete a full task from tasks.md end-to-end
  (e.g. "run T3A-01", "complete this task", "task-run T3A-01", "do the full workflow for task X").
  Orchestrates the full pipeline: implement → verify → [confirmation pause] → commit + PR.
  Stops at any failure and requires explicit user confirmation before committing.
metadata:
  author: Product Excellence Office
  version: "1.18.5"
  display_name: Task Run
  short_description: Full end-to-end pipeline for a tasks.md task — implement, verify, confirm, then commit and open a PR.
  iconName: run
  example_prompts:
    - "Run task T3A-01 end to end"
    - "task-run T-05"
    - "Complete this task from tasks.md"
    - "Do the full workflow for task T-03"
    - "Execute T-02 — implement, verify, and push"
---

# Task Run

Full pipeline orchestrator: implement → verify → commit. Runs all three phases in sequence within
a single context. Stops on any failure. Requires explicit confirmation before the commit phase.

> **Subagent tip:** In Agent mode you have access to `spawn_subagent`. The verify phase (Phase 2) often involves multiple independent test commands (unit tests, vet/lint, integration tests) that can be run in parallel. If the project has clearly independent test suites, spawn each as a separate subagent in the same turn so they all run concurrently, then fail-fast if any returns a non-zero exit code. Do not parallelize steps that depend on each other (e.g., build must complete before tests can run).

---

## Companion Skills

Delegate to these skills rather than reimplementing their logic inline. Full entries — when to
invoke, which phase each serves, and example invocation patterns — are in
[`task-run/references/companion-skills.md`](references/companion-skills.md).

| Companion | Domain | Phase |
|-----------|--------|-------|
| `git-workflows` | Branching, commit conventions, pre-merge hygiene | Phase 0, Phase 3 |
| `github-cli` | PR creation, CI status, review operations | Phase 3 |
| `qa-go` | Go test runners, `go vet`, and lint | Phase 2 |
| `qa-rust` | Rust test runners and Clippy | Phase 2 |
| `qa-python` | Python test runners and linting | Phase 2 |
| `release-prepare` | Next-version decision and release notes | Post Phase 3 |
| `release-publish` | Tag creation and GitHub release publication | Post Phase 3 |

---

## Phase 0 — Create Feature Branch

Before touching any file, create and checkout a dedicated branch for this task.

1. Read the task ID from the user's input (e.g. `T3A-01`). If not provided, locate the next
   incomplete task in `docs/tasks.md` and confirm the ID with the user before continuing.

2. Check the current branch:
   ```bash
   git branch --show-current
   ```

3. If already on `feature/<task-id>` (case-insensitive match): continue — branch already exists.

4. Otherwise, ensure the working tree is clean before branching:
   ```bash
   git status --short
   ```
   If there are uncommitted changes unrelated to this task, stop and ask the user to stash or
   commit them first. Do not branch over a dirty working tree.

5. Create and checkout the feature branch from the latest `main`:
   ```bash
   git checkout main
   git pull origin main
   git checkout -b feature/<task-id-lowercased>
   ```
   Example: task `T3A-01` → branch `feature/t3a-01`.

6. Confirm the active branch is now `feature/<task-id>` before proceeding.

Mark `[x] Branch created: feature/<task-id>` in the todo list.

---

## Phase 1 — Implement

Follow the complete [`task-implement`] procedure:

1. Use `grep` to locate the task block in `docs/tasks.md` (or the tasks file the user specified).
2. Read the full task block with `read_file` — capture Goal, Steps, Verification, Dependencies, and any linked docs.
3. Check dependencies — if any predecessor task is incomplete, stop and tell the user which task must be done first.
4. Read every file the task will modify before touching it.
5. Use `update_todo_list` to create a checklist mirroring the task's Steps, plus a final `[ ] Verify` item.
6. Implement each step using `apply_diff` / `search_and_replace` for existing files, `write_file` for new ones. Tick each item `[x]` when done.
7. Run the task's own **Verification** commands from `execute_command`. If any fail, fix them before continuing — do not proceed to Phase 2 with a red verification.
8. Once the task implementation is actually complete, update the source tasks file (for example [`docs/tasks.md`](docs/tasks.md)) to mark that task complete before moving on. Use the file's existing completion convention; do not invent a new format.

Mark `[x] Implement complete` before moving on.

---

## Phase 2 — Verify

Follow the complete [`task-verify`] procedure:

1. Confirm all files listed under **Expected changes** exist.
2. Run each task Verification command one at a time. Stop on first failure — diagnose and fix before re-running.
3. Run the full test suite. If the project has independent test targets (e.g., unit tests, integration tests, lint), **spawn them as parallel subagents** so they all run concurrently:
   ```bash
   # Example for Go — spawn these in parallel:
   go test ./...
   go vet ./...
   ```
   Adapt to the project's actual toolchain (check for `Makefile`, `package.json`, `pyproject.toml`, etc.). Collect all results before continuing; fail-fast if any subagent reports a non-zero exit code.
4. All commands must pass before continuing.

Mark `[x] Verify complete` in the todo list.

---

## ⏸ Confirmation Pause

Before proceeding to Phase 3, present a summary to the user:

```
✅ Implementation complete
✅ All verification commands passed
✅ Full test suite passed

Files changed:
  - <list each file>

Proposed commit message:
  <type>(<scope>): <imperative summary>
  
  <body if needed>
  Refs <TASK-ID>

Proceed to commit and open a PR? (yes / no / edit message)
```

**Wait for explicit user confirmation.** Do not proceed until the user says yes (or provides an edited commit message).

If the user says **no**: stop here. The implementation and verification are complete — they can run `/task-commit` manually later.
If the user says **edit message**: accept the replacement message and continue with Phase 3.
If the user says **yes**: continue immediately.

---

## Phase 3 — Commit

Follow the complete [`task-commit`] procedure:

1. Review `git status` and `git diff --stat`. Flag any unexpected files (unrelated changes, build artifacts, temp files) — ask the user how to handle them before staging.
2. Stage the relevant files. If everything in the working tree belongs to this task, `git add .` is fine — state that reasoning.
3. Commit using the approved message:
   ```bash
   git commit -m "<subject>" -m "<body>"
   ```
4. The current branch is already `feature/<task-id>` from Phase 0. Confirm with:
   ```bash
   git branch --show-current
   ```
5. Push:
   ```bash
   git push origin <branch>
   ```
   If no upstream is set: `git push --set-upstream origin <branch>`.
   If push fails due to non-fast-forward: stop and tell the user — do not force-push.
6. Open a PR against `main` using Bob's `create_pull_request` tool:
   - **head**: current branch
   - **base**: `main` (fall back to `master` — check with `git branch -r | grep -E 'origin/main|origin/master'`)
   - **title**: commit subject line
   - **body**: task ID, goal, summary of changes, verification status
   
   If `create_pull_request` is unavailable, output the equivalent `gh` CLI command instead.

Mark `[x] Commit + PR complete` in the todo list.

---

## Final Report

Summarise the full run:

- Task ID and Goal
- Files created / modified (with links)
- Verification results (pass/fail per command)
- Commit SHA
- PR URL (or `gh` command)
- Next task ID to work on (if listed in `tasks.md`)
