# quick-commit-agent — Subagent Invocation Guide

This document explains how parent skills invoke `quick-commit-agent` and how to handle the
structured result it returns.

---

## Overview

`quick-commit-agent` is a headless delegate that accepts inputs describing a pending commit,
generates a conventional commit message, validates it, and executes `git commit` + `git push`.
It always returns a structured JSON result — parent skills must inspect this result before
reporting success to the user.

---

## Required inputs

| Field | Type | Required | Description |
|---|---|---|---|
| `branch` | string | yes | Branch to push to. Use `git branch --show-current` output if not already known. |
| `staged_files` | list of strings | yes | Files to stage. Pass `["."]` to stage all changes. |
| `change_summary` | string | yes | Plain-language description of what changed. Used to generate the commit subject. |
| `confirmed_main_push` | boolean | conditional | Must be `true` when `branch` is `main`, `master`, or `develop`. Omit on feature branches. |

---

## Output schema

The agent always returns a JSON block with exactly these four fields:

```json
{
  "commit_sha":    "<40-char SHA | null>",
  "pushed_branch": "<branch name | null>",
  "push_outcome":  "success | failed",
  "error":         "<error message | null>"
}
```

| Field | Meaning |
|---|---|
| `commit_sha` | Full SHA of the committed revision, or `null` if the commit step did not run. |
| `pushed_branch` | Name of the branch that was pushed, or `null` if push did not run. |
| `push_outcome` | `"success"` when the push completed; `"failed"` for any error (validation, protection, non-fast-forward, git error). |
| `error` | Human-readable error description when `push_outcome` is `"failed"`, or `null` on success. |

---

## Invoking the agent

Spawn the agent as a subagent. Pass the required inputs in the prompt. Example:

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the quick-commit-agent agent persona.**

    branch: "feature/my-branch"
    staged_files: ["quick-commit/SKILL.md", "quick-commit/scripts/validate_commit.py"]
    change_summary: "add validate_commit.py and document usage in SKILL.md"
  `
})
```

For a protected-branch push where the user has already confirmed:

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the quick-commit-agent agent persona.**

    branch: "main"
    staged_files: ["."]
    change_summary: "bump version to 1.9.0 in SKILL.md"
    confirmed_main_push: true
  `
})
```

---

## Handling the result

After the agent returns, the parent skill must:

1. Parse the JSON block from the agent's output.
2. Check `push_outcome`:
   - `"success"` — report commit SHA and branch to the user; the task is done.
   - `"failed"` — surface the `error` field to the user with context-appropriate remediation.

### Common failure cases and remediation

| `error` substring | Cause | Suggested action for the parent skill |
|---|---|---|
| `requires confirmed_main_push: true` | Attempted push to a protected branch without confirmation | Re-invoke with `confirmed_main_push: true` only after the user has acknowledged the advisory warning. |
| `non-fast-forward` | Remote has commits the local branch lacks | Tell the user to pull and resolve divergence manually; do not retry automatically. |
| `not a valid conventional commit type` | Generated commit message failed validation | Revise `change_summary` to be more descriptive; re-invoke the agent. |
| `cannot read file` | `validate_commit.py` is missing (exit 2) | The agent proceeds with a warning; no action needed unless validation is mandatory. |
| Any other git error | Unexpected git failure | Surface the full `error` field and ask the user to resolve before retrying. |

---

## Interaction with `validate_commit.py`

The agent calls `python3 quick-commit/scripts/validate_commit.py "<subject>"` to validate the
generated commit subject before committing. Exit code behaviour:

| Exit code | Meaning | Agent action |
|---|---|---|
| 0 | Valid (advisory warnings may appear on stderr) | Proceed to commit. |
| 1 | Invalid type or description too long | Revise subject and retry; do not commit until valid. |
| 2 | Script not found or unreadable | Proceed with a WARNING in the `error` field; commit still runs. |

The validator script is at `quick-commit/scripts/validate_commit.py` relative to the workspace
root. It requires only Python 3 stdlib — no installation needed.

---

## Protected-branch guard

The agent enforces the same advisory guard as the interactive `quick-commit` skill:

- Branches named `main`, `master`, or `develop` require `confirmed_main_push: true` in the
  input. If absent, the agent returns immediately with `push_outcome: "failed"`.
- The parent skill is responsible for surfacing the advisory warning to the user and collecting
  confirmation before re-invoking with the flag set.

---

## Never do

- Do **not** pass `confirmed_main_push: true` automatically without first showing the user the
  advisory warning and receiving an explicit "yes".
- Do **not** retry a failed push with `--force`; surface the error and wait for user resolution.
- Do **not** ignore a `push_outcome: "failed"` result and report success to the user.

---

## Delegating to agent personas (E1 / E2)

Parent skills that need to extend beyond what `quick-commit` covers can delegate to two
dedicated agent personas. Understanding their boundaries prevents incorrect tool usage.

### E1 — `agent_personas/git-workflows-runner.md`

Handles **local Git operations only**: commit-message linting, branch hygiene audits, and
pre-merge readiness checks. It never invokes `gh` or any GitHub remote commands.

**Scope values:**

| Scope | What it runs |
|---|---|
| `commit-lint` | Validates the last commit message via `validate_commit.sh` |
| `branch-audit` | Dry-runs `clean_branches.sh` to identify merged/stale branches |
| `pre-merge` | Runs `commit-lint` + `branch-audit` + checks for the commit-msg hook |
| `all` | All of the above |

**Required inputs:**

| Field | Type | Description |
|---|---|---|
| `repository_path` | string | Absolute or relative path to the local git repository |
| `scope` | string | One of the scope values above |

### E2 — `agent_personas/gh-workflows-runner.md`

Handles **post-push GitHub operations** only: pull request status, CI workflow run results,
issue backlog health, and release readiness. It never invokes raw `git` commands.

**Scope values:**

| Scope | What it checks |
|---|---|
| `pr-status` | Lists open PRs with CI status and review state |
| `workflow-run` | Reports the latest run per workflow file; flags failures |
| `issue-audit` | Summarises open issue backlog health |
| `release-check` | Reports the latest release tag and unreleased commits |
| `all` | All of the above |

**Required inputs:**

| Field | Type | Description |
|---|---|---|
| `repository` | string | GitHub repository in `owner/repo` format |
| `scope` | string | One of the scope values above |

---

## Boundary rule

> **`quick-commit` is a local-Git-only skill — it must never invoke `gh` commands.**

When a caller needs both a local commit and a subsequent GitHub action, it sequences the two
operations in order:

1. Run `quick-commit` (or E1) to stage, commit, and push the branch.
2. Only after a successful push, invoke E2 to open a PR or check CI status.

Never merge these two steps into a single agent call.

---

## Delegation decision table

Use this table to decide which component handles a given user intent:

| User intent | Delegate to | Scope |
|---|---|---|
| Stage + commit + push on a feature branch | `quick-commit` skill or E1 (`agent_personas/git-workflows-runner.md`) | `pre-merge` |
| Validate commit message only | `git-workflows/scripts/validate_commit.sh` (D2) or `validate_commit.py` | — |
| Check branch hygiene before committing | E1 (`agent_personas/git-workflows-runner.md`) | `branch-audit` |
| Open a PR after push | E2 (`agent_personas/gh-workflows-runner.md`) | `pr-status` |
| Check CI status after push | E2 (`agent_personas/gh-workflows-runner.md`) | `workflow-run` |
