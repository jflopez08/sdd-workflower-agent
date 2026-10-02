---
name: sdd-status
description: >-
  Update project status, commit progress, and sync documentation in a spec-driven development
  project. Use this skill whenever you need to commit in-progress SDD work, sync tasks.md
  status, update CHANGELOG.md, or push a progress snapshot without completing a full phase.
  Also trigger for "/sdd-status", "update the project status and commit progress", "sync SDD
  docs and push a status commit", "commit my SDD progress", or "checkpoint the current work".
metadata:
  user-invocable: true
  disable-model-invocation: false
  author: Product Excellence Office
  version: "1.20.0"
  display_name: Status (SDD)
  short_description: Updates project status, syncs SDD documentation, and commits progress in a spec-driven development project.
  iconName: status
  example_prompts:
    - "/sdd-status"
    - "Update the project status and commit progress"
    - "Sync the SDD docs and push a status commit"
    - "/sdd-status \"feat(utils): implement network utilities\""
    - "Commit my SDD progress with a status update"
---

# Status Update (SDD)

Sync the current state of the SDD project, update documentation, and commit progress.

For commit message conventions and scope guidance, see
[`references/commit-patterns.md`](references/commit-patterns.md).

For subagent delegation with large task lists, see
[`references/subagent-guide.md`](references/subagent-guide.md).

## Usage

```
/sdd-status
```

Or with an optional commit message:

```
/sdd-status "feat(utils): implement network utilities"
```

---

## Step 1 — Analyze Current State

1. Run `git status --short` to identify uncommitted changes.
2. Read `specs/tasks.md` to determine which phase is active and which tasks are in progress or
   complete. If the task list has **> 30 tasks**, spawn `sdd-status-analyzer` — see
   [Subagent Usage](#subagent-usage) below.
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
   - For full scope and type guidance, see [`references/commit-patterns.md`](references/commit-patterns.md).

3. Commit:
   ```bash
   git commit -m "<message>"
   ```

4. Push:
   ```bash
   git push
   ```
   If working on a **feature branch** and the status commit should be visible for review, use
   [`github-cli`](../github-cli/SKILL.md) to open a PR after pushing.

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

For multi-scope commits and workstream-specific examples, see
[`references/commit-patterns.md`](references/commit-patterns.md).

---

## Companion Skills and Agent Personas

Use these skills and agent personas alongside `sdd-status` throughout the status-commit workflow. For comprehensive details, see [`references/companion-skills.md`](references/companion-skills.md) and [`references/subagent-guide.md`](references/subagent-guide.md).

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| [`sdd-docs`](../sdd-docs/SKILL.md) | Understand or set up the full SDD document layout |
| [`sdd-rotate-phase`](../sdd-rotate-phase/SKILL.md) | Snapshot + rotate at phase close (not just a status commit) |
| [`task-implement`](../task-implement/SKILL.md) | Implement a single task from `tasks.md` step-by-step |
| [`task-commit`](../task-commit/SKILL.md) | Preferred alternative when a task is **fully complete** rather than in progress |
| [`quick-commit`](../quick-commit/SKILL.md) | Commit miscellaneous changes directly to `main` without a PR |
| [`git-workflows`](../git-workflows/SKILL.md) | Branch strategy decisions during active development |
| [`github-cli`](../github-cli/SKILL.md) | Open a PR after a status commit when working on a feature branch |

> **sdd-status vs task-commit:** Use `sdd-status` for in-progress checkpoints. Switch to
> `task-commit` once the task passes all verification gates and is ready for review.
> `github-cli` is the right follow-up when the commit lands on a feature branch and needs a PR.

### Delegatable Agent Personas

Two agent personas can be spawned via `spawn_subagent` to offload work and conserve main context: `sdd-status-analyzer` (large task-list analysis) and `git-workflows-runner` (local Git inspection, commit-message linting, and pre-merge checks). For remote PR and CI monitoring after a status push, spawn `gh-workflows-runner`.

For detailed call patterns, output schemas, and merge guidance, see [`references/subagent-guide.md`](references/subagent-guide.md).

### Subagent Usage Patterns

For invocation examples covering large task-list analysis, local git automation, and remote CI monitoring, see [`references/subagent-guide.md`](references/subagent-guide.md) and [`references/companion-skills.md`](references/companion-skills.md).

---

## References

| Document | Contents |
|----------|----------|
| [`references/commit-patterns.md`](references/commit-patterns.md) | Conventional commit format, scope examples per SDD workstream, type guide, multi-scope guidance |
| [`references/subagent-guide.md`](references/subagent-guide.md) | When to spawn `sdd-status-analyzer`, input/output contract, merge guidance |
| [`references/companion-skills.md`](references/companion-skills.md) | Catalogue of companion skills and delegatable personas used by `sdd-status` |
| [`references/status-commit-guide.md`](references/status-commit-guide.md) | Normative rules for status commit content and Git behavior |
| [`references/troubleshooting.md`](references/troubleshooting.md) | Diagnostics and remediation for common `sdd-status` failures and edge cases |
