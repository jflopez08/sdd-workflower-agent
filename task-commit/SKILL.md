---
name: task-commit
description: >
  Use when the user wants to commit, push, or create a PR for a completed and verified task from
  tasks.md (e.g. "commit the task", "push and open a PR", "create a pull request for T3A-01",
  "git commit for this task"). Stages changed files, writes a conventional commit message, pushes,
  and opens a PR against main/master.
metadata:
  author: Product Excellence Office
  version: "1.14.0"
  display_name: Task Commit
  short_description: Stages, commits, pushes, and opens a PR for a completed and verified task from tasks.md.
  iconName: commit
  example_prompts:
    - "Commit the task I just finished"
    - "Push and open a PR for T3A-01"
    - "Create a pull request for task T-05"
    - "git commit for this task"
    - "Stage and push task T-02 changes to GitHub"
---

# Task Commit

Follow these steps to commit and publish a completed, verified task from a `tasks.md` file.

⚠️ **Only run this skill after `task-verify` has passed.** Never commit code that has failing tests.

## Step 1 — Ensure a Feature Branch Exists

Check the current branch:

```bash
git branch --show-current
```

- If already on a branch named `feature/<task-id>` (e.g. `feature/T3A-01`): continue.
- If on `main` or any other branch: create and checkout the feature branch now:

```bash
git checkout -b feature/<task-id>
```

Use the task ID exactly as it appears in `tasks.md` (e.g. `T3A-01`), lowercased and kebab-cased:
`feature/t3a-01`. If the user has already been working on a differently-named branch, ask before
creating a new one — do not silently move their work.

## Step 2 — Confirm Verification Passed

Ask: "Has `task-verify` passed for this task?"

If the user says no, stop and direct them to run `task-verify` first.
If the user says yes, continue.

## Step 3 — Review the Diff

Run:

```bash
git diff --stat
git status
```

Use `execute_command` for both. Review what is staged vs unstaged. If there are unexpected files (unrelated changes, generated artifacts, temp files), flag them to the user before staging.

## Step 4 — Stage Changed Files

Stage only the files relevant to the task:

```bash
git add <file1> <file2> ...
```

Do not blindly run `git add .` if there are unrelated changes in the working tree. If everything in `git status` belongs to this task, then `git add .` is fine — state that reasoning explicitly.

## Step 5 — Write the Commit Message

Read the task's **Goal** from `tasks.md` to understand intent. Then write a conventional commit message:

- **Subject**: `<type>(<scope>): <imperative summary>` — ≤72 chars, no trailing period
- **Type**: `feat`, `fix`, `perf`, `refactor`, `test`, `docs`, `chore` — choose the one that best describes the task
- **Body** (only if needed): explain *why*, not *what*. Reference the task ID (e.g. `Refs T3A-01`).

Show the proposed commit message to the user before running `git commit`.

## Step 6 — Commit

```bash
git commit -m "<subject>" -m "<body>"
```

Use separate `-m` flags for subject and body. If the body is multi-line, build it correctly.

## Step 7 — Push

```bash
git push origin <current-branch>
```

The current branch is the `feature/<task-id>` branch from Step 1. If the push fails (e.g. no upstream set), run:

```bash
git push --set-upstream origin <current-branch>
```

## Step 8 — Open a Pull Request

Use Bob's `create_pull_request` tool to open a PR:

- **head**: current branch (from Step 6)
- **base**: `main` (fall back to `master` if `main` does not exist — check with `git branch -r | grep -E 'main|master'`)
- **title**: the commit subject line
- **body**: include the task ID, goal, summary of changes, and a link to verification passing

If `create_pull_request` is not available (e.g. no GitHub remote configured), output the `gh` CLI command instead:

```bash
gh pr create --title "<subject>" --body "<body>" --base main
```

## Step 9 — Report

Confirm:
- Commit SHA
- Branch pushed to
- PR URL (or the gh command to run)
- Next task ID to work on (if listed in `tasks.md`)
