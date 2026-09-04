# Troubleshooting — `task-run`

> **Reference document** for the `task-run` skill.
> See also: [pipeline-overview.md](pipeline-overview.md) · [companion-skills.md](companion-skills.md) · [verify-phase-guide.md](verify-phase-guide.md)

---

## Overview

This guide covers the six most common failure patterns in the `task-run` pipeline. Each entry
provides the **symptom** you will observe, the **root cause** behind it, and the **resolution**
steps to restore a clean run.

---

## Failure 1 — Dirty Working Tree on Branch Creation

**Symptom**

Phase 0 stops with a message like:

```
error: cannot branch over dirty working tree
Uncommitted changes detected in working tree — resolve before branching.
```

Or `git status --short` shows modified, staged, or untracked files unrelated to the current task.

**Root cause**

Work from a previous task (or exploratory edits) was left uncommitted before `task-run` was
invoked. `task-run` refuses to branch over a dirty tree to prevent unintended files from
contaminating the new feature branch.

**Resolution**

1. Review the uncommitted changes:
   ```bash
   git diff --stat
   git status --short
   ```
2. If the changes belong to a prior task, commit or stash them:
   ```bash
   git stash push -m "wip: pre-T14-XX stash"
   # or
   git add . && git commit -m "chore: save wip before branching"
   ```
3. If the changes are disposable, discard them:
   ```bash
   git checkout -- .
   git clean -fd
   ```
4. Re-run `task-run <task-id>` once the tree is clean.

---

## Failure 2 — Task ID Ambiguity

**Symptom**

`task-run` cannot locate a unique task block in `tasks.md`, or the supplied ID matches more than
one heading (e.g., `T14-1` matches `T14-10` through `T14-19`).

**Root cause**

The supplied task ID is a prefix or substring of multiple task IDs, or the ID does not match any
entry in the current `tasks.md`.

**Resolution**

1. Supply the fully qualified task ID, including leading zeros where applicable (e.g., `T14-05`,
   not `T14-5`).
2. Confirm the task exists in the active tasks file:
   ```bash
   grep "T14-05" specs/tasks.md
   ```
3. If the tasks file path differs from the default (`specs/tasks.md`), pass it explicitly:
   ```
   task-run T14-05 --tasks-file docs/tasks.md
   ```
4. If the task has been archived to a phase snapshot, it is no longer active. Look in
   `specs/phases/phase-<N>/tasks.md` for historical tasks.

---

## Failure 3 — Dependency Task Incomplete

**Symptom**

Phase 1 stops with a message identifying a blocking predecessor, for example:

```
T14-01 depends on T14-05. T14-05 is not yet complete. Complete T14-05 first.
```

**Root cause**

A task listed under **Depends on** in the task block has not been marked complete (`[x]`) in
`tasks.md`. `task-run` enforces dependency order to prevent partially-built deliverables.

**Resolution**

1. Identify the blocking task(s) listed in the **Depends on** field.
2. Run the blocking task(s) to completion first:
   ```
   task-run <blocking-task-id>
   ```
3. Once all predecessors are `[x]`, re-run the original task:
   ```
   task-run <original-task-id>
   ```

If a dependency is genuinely not required (e.g., it was superseded), update the **Depends on**
field in `tasks.md` before re-running. Do not skip dependencies silently.

---

## Failure 4 — Test Suite Flakiness

**Symptom**

Phase 2 fails with a non-zero exit code from a test command, but re-running the same command
immediately passes. The failure is non-deterministic — it changes between runs without any code
change.

**Root cause**

Flaky tests: tests that depend on timing, external services, random seeds, or shared mutable state
can fail intermittently. Parallel test execution (via subagents) can expose race conditions or
port conflicts that do not appear in serial runs.

**Resolution**

1. Re-run the failing test suite in isolation to confirm flakiness:
   ```bash
   go test ./... -count=3   # run 3 times to confirm non-determinism
   ```
2. If flakiness is confirmed, identify the failing test(s) from the output and investigate:
   - Race conditions → run with `-race` flag (Go) or equivalent
   - Port conflicts in parallel runs → isolate to a single suite first
   - External service dependencies → mock or skip in CI
3. Do not mark Phase 2 complete until the suite passes consistently (≥ 3 consecutive clean runs).
4. If the flaky test is a known pre-existing issue unrelated to the current task, document it in
   the PR description and get explicit confirmation from the user before proceeding.
5. See [verify-phase-guide.md](verify-phase-guide.md) for detailed parallel subagent strategy and
   known edge cases.

---

## Failure 5 — Push Rejection

**Symptom**

Phase 3 fails at the `git push` step with a message like:

```
! [rejected]  feature/t14-05 -> feature/t14-05 (non-fast-forward)
error: failed to push some refs to 'origin'
hint: Updates were rejected because the tip of your current branch is behind its remote counterpart.
```

**Root cause**

Another commit was pushed to the remote feature branch after the local branch was created — most
commonly because the branch already existed on the remote from a previous partial run, or a
collaborator pushed to it.

**Resolution**

1. Inspect the divergence:
   ```bash
   git log HEAD..origin/feature/t14-05 --oneline
   ```
2. If the remote commits are safe to incorporate (e.g., a prior partial run from the same task):
   ```bash
   git pull --rebase origin feature/t14-05
   ```
   Then re-run `git push`.
3. If the remote commits are from a collaborator and the divergence is intentional, ask the user
   how to resolve it before proceeding.
4. **Never force-push** (`git push --force` / `git push -f`) — this is a hard boundary enforced
   by `task-run`. Force-pushing rewrites history and can cause data loss for collaborators.

---

## Failure 6 — PR Creation Unavailable

**Symptom**

Phase 3 cannot open a pull request. Either the `create_pull_request` tool is not available in the
current environment, or the `gh` CLI is not installed/authenticated.

**Root cause**

`task-run` attempts to open the PR via the Bob `create_pull_request` tool first, then falls back
to the `gh` CLI. If neither is available (no MCP tool, no `gh` binary, or not authenticated to
the target GitHub host), PR creation fails.

**Resolution**

1. Check if `gh` is installed and authenticated:
   ```bash
   gh auth status
   ```
2. If not authenticated, run:
   ```bash
   gh auth login
   ```
   For GitHub Enterprise (e.g., `github.ibm.com`):
   ```bash
   gh auth login --hostname github.ibm.com
   ```
3. If `gh` is unavailable entirely, `task-run` will output the equivalent `gh pr create` command
   for you to run manually:
   ```bash
   gh pr create \
     --title "<commit subject>" \
     --body "<task ID, goal, summary, verification status>" \
     --base main \
     --head feature/<task-id>
   ```
   Copy and run this command once `gh` is available.
4. The commit and push (steps 1–5 of Phase 3) are already complete at this point — only PR
   creation failed. The branch is safe on the remote; the PR can be opened manually at any time.
