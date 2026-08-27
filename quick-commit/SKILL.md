---
name: quick-commit
description: >
  Commit and push miscellaneous changes directly to main — changes that are
  unrelated to any task.md task. Invoked explicitly as /quick-commit. Stages
  changed files, writes a conventional commit message, and pushes to main. No PR
  is opened.
metadata:
  disable-model-invocation: false
  author: Product Excellence Office
  version: "1.5.0"
  display_name: Quick Commit
  short_description: Stages miscellaneous changes, writes a conventional commit message, and pushes directly to main — no PR opened.
  iconName: upload
  example_prompts:
    - "/quick-commit"
    - "Quick commit these config changes"
    - "Just push this hotfix directly to main"
    - "Commit and push these docs changes without a PR"
    - "Stage everything and push a quick commit to main"
---

# Quick Commit

Commit and push miscellaneous changes directly to the `main` branch. No PR, no task context.

## Step 1 — Review the Working Tree

Run both commands and review the output:

```bash
git status
git diff --stat
```

Show the user what is staged, unstaged, and untracked. If there are changes the user may not intend to commit (build artifacts, temp files, secrets), flag them explicitly before proceeding.

## Step 2 — Confirm Target Branch Is main

Run:

```bash
git branch --show-current
```

If the current branch is **not** `main`, stop and tell the user. This skill commits directly to `main` — do not run it on a feature branch without explicit user confirmation.

## Step 3 — Stage Files

Ask the user: "Should I stage all changes (`git add .`) or only specific files?"

- If all: run `git add .`
- If specific: run `git add <file1> <file2> ...` using the files the user names

## Step 4 — Write the Commit Message

Write a conventional commit message based on the diff:

- **Subject**: `<type>(<scope>): <imperative summary>` — ≤72 chars, no trailing period
- **Type**: `fix`, `chore`, `docs`, `refactor`, `style`, `test`, `build`, `ci` — pick the best fit for out-of-band work
- **Body**: only if the *why* is non-obvious (skip for trivial changes)

Show the proposed message to the user and wait for approval before committing.

## Step 5 — Commit

```bash
git commit -m "<subject>"
```

If a body is needed, use a second `-m` flag:

```bash
git commit -m "<subject>" -m "<body>"
```

## Step 6 — Push to main

```bash
git push origin main
```

If the push fails because of a non-fast-forward (remote has commits the local branch doesn't), stop and tell the user — do not force-push. They should pull and resolve manually.

## Step 7 — Confirm

Report:
- Commit SHA (from `git log -1 --oneline`)
- Files committed
- Push result
