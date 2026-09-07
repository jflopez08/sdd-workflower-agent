---
name: task-merge
description: >
  Use when the user wants to review and merge a PR that was created by task-run or task-commit
  (e.g. "merge the PR", "review and merge", "task-merge", "merge the feature branch into main",
  "approve and merge T3A-01"). Reviews the diff thoroughly for quality, security, and architectural
  alignment, then merges via rebase onto main if approved.
metadata:
  author: Product Excellence Office
  version: "1.14.0"
  display_name: Task Merge
  short_description: Reviews a feature branch PR for quality and security, then merges it into main via rebase.
  iconName: merge
  example_prompts:
    - "Merge the PR for task T3A-01"
    - "Review and merge the feature branch into main"
    - "Approve and merge T-05"
    - "task-merge — the PR is ready"
    - "Merge the pull request after reviewing the diff"
---

# Task Merge

Reviews the open PR produced by `task-run` / `task-commit`, gates on an explicit approval step,
then merges the feature branch into `main` using **`gh pr merge --rebase`** so that GitHub
Enterprise records the PR as **Merged** (not just closed).

⚠️ **Never fast-forward merge or squash-merge without user instruction.** The default is always
rebase (`gh pr merge --rebase`).

---

## Phase 1 — Identify the Branch and PR

1. Check the current branch:
   ```bash
   git branch --show-current
   ```
   If on `main`, ask the user which feature branch to review. Otherwise use the current branch.

2. Confirm the branch name matches the expected `feature/<task-id>` pattern. If not, confirm with
   the user before continuing.

3. Show the diff summary between the feature branch and `main`:
   ```bash
   git log main..<branch> --oneline
   git diff main..<branch> --stat
   ```

4. Surface the PR details via `gh`:
   ```bash
   /opt/homebrew/bin/gh pr view --json url,title,state,number 2>/dev/null || echo "gh CLI not available"
   ```
   If available, display the PR number, title, URL, and current state. Store the PR number — it is
   needed in Phase 4.

---

## Phase 2 — Thorough Code Review

Read the full diff:
```bash
git diff main..<branch>
```

Review it across **all five dimensions**. Produce a structured report — do not skip any category,
even if it passes cleanly:

### 2a — Correctness & Code Quality
- Logic is correct; no obvious bugs or off-by-one errors
- No leftover debug output, commented-out code, or `TODO`/`FIXME` markers that should be resolved
- No dead code introduced
- No unrelated changes (scope creep from an adjacent task)

### 2b — Tests
- New behaviour is covered by tests
- Existing tests were not deleted or weakened without justification
- Tests are meaningful — not just coverage-padding assertions
- Test suite is confirmed green (if not already confirmed by `task-verify`, re-run it):
  ```bash
  go test ./...   # adapt to the project toolchain
  ```

### 2c — Naming & Style
- Names (variables, functions, types, files) are clear, consistent, and follow project conventions
- Formatting is clean (`gofmt` / project linter — adapt to language)
- Comments are accurate and not misleading

### 2d — Security
- No hardcoded secrets, tokens, or credentials
- User-supplied input is validated before use
- No new attack surface introduced (SQL injection, path traversal, open redirects, etc.)
- Sensitive data is not logged

### 2e — Architecture & Alignment
- Change respects the existing layer boundaries and dependency direction
- No new third-party dependencies introduced without justification
- Change aligns with the project's requirements and current-phase scope

---

## Phase 3 — Review Gate

Present the review findings as a concise report:

```
## PR Review: <branch>

### ✅ / ⚠️ / ❌  Correctness & Code Quality
<findings or "Clean — no issues found">

### ✅ / ⚠️ / ❌  Tests
<findings>

### ✅ / ⚠️ / ❌  Naming & Style
<findings>

### ✅ / ⚠️ / ❌  Security
<findings>

### ✅ / ⚠️ / ❌  Architecture & Alignment
<findings>

---
Overall: APPROVED / NEEDS CHANGES / BLOCKED

Proceed to merge? (yes / no / fix first)
```

**Legend:**
- ✅ = clean  ⚠️ = minor issue (merge allowed with note)  ❌ = blocking issue

**Rules:**
- Any ❌ means **BLOCKED** — do not offer to merge. Stop here and list what must be fixed.
- One or more ⚠️ means **NEEDS CHANGES** — present the issues, but let the user decide whether to
  merge anyway.
- All ✅ means **APPROVED** — proceed to Phase 4 after user confirms.

**Wait for explicit user confirmation before proceeding.** Do not merge automatically.

---

## Phase 4 — Rebase Locally, then Merge via GitHub API

Only proceed if the user said **yes** (or explicitly accepted ⚠️ findings).

The rebase is performed **locally first** so conflicts surface interactively and local/remote
history stays in sync. Once the rebased branch is on `origin`, `gh pr merge` does a trivial
fast-forward through the GitHub API — GHE records the PR as **Merged** with no server-side
transformation.

Do **not** push to `main` manually — that bypasses the GitHub API and leaves the PR open.

1. Ensure the working tree is clean:
   ```bash
   git status --short
   ```
   If dirty, stop and ask the user to stash or commit first.

2. Switch to the feature branch (if not already on it):
   ```bash
   git checkout <branch>
   ```

3. Fetch and rebase onto the latest `main` **locally**:
   ```bash
   git fetch origin
   git rebase origin/main
   ```
   If rebase conflicts occur: stop, display the conflicting files, and ask the user to resolve
   them manually. Do not attempt to auto-resolve conflicts. Once the user signals resolution is
   done, resume with `git rebase --continue`. Do not proceed until the rebase completes cleanly.

4. Push the rebased branch to `origin` using `--force-with-lease`:
   ```bash
   git push origin <branch> --force-with-lease
   ```
   `--force-with-lease` refuses to overwrite if someone else pushed to the branch since the last
   fetch — safer than `--force`. If it fails, stop and report; do not force-push.

5. Merge the PR via `gh` — since the branch is already rebased, this is a clean fast-forward
   through the GitHub API:
   ```bash
   /opt/homebrew/bin/gh pr merge <pr-number> --rebase --delete-branch
   ```
   - `--delete-branch` deletes the remote branch after a successful merge.
   - This call goes through the GitHub API, so GHE records the PR as **Merged**.

   **If `gh` is unavailable** (CLI not found or not authenticated):
   - Fall back to the manual sequence below **and warn the user** that the PR will need to be
     closed manually on GitHub:
     ```bash
     git checkout main
     git merge --ff-only <branch>
     git push origin main
     git push origin --delete <branch>
     ```
   - Then tell the user: "gh CLI was unavailable — the commits are on main but the PR was not
     closed via the API. Please close it manually on GitHub Enterprise."

6. Fast-forward local `main` to match `origin/main`:
   ```bash
   git checkout main
   git merge --ff-only origin/main
   ```
   This is guaranteed to succeed because all commits already exist in your local history.

7. Delete the local feature branch:
   ```bash
   # The remote branch was already removed by `--delete-branch`; the local
   # copy may or may not exist — check first to avoid a fatal error.
   git branch --list <branch>
   # Only delete if the branch is present locally (non-empty output from above)
   git branch -d <branch>
   ```

8. Verify local and remote `main` are identical:
   ```bash
   git fetch origin
   git diff main origin/main
   ```
   The diff must be empty. If it is not, stop and report — do not proceed to Phase 5.

---

## Phase 5 — Final Report

Summarise:

- Branch merged: `<branch>` → `main`
- Merge strategy: rebase (via `gh pr merge --rebase`)
- PR status: confirm **Merged** on GHE by running:
  ```bash
  /opt/homebrew/bin/gh pr view <pr-number> --json state,mergedAt,url
  ```
- Commit(s) landed (run `git log main -n 3 --oneline`)
- Branch deleted: remote `origin/<branch>` (by `--delete-branch`) and local `<branch>`
- Suggested next step: next task ID from `tasks.md` (if applicable)
