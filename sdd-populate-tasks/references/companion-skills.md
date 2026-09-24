# Companion Skills — `sdd-populate-tasks`

A concise catalogue of companion skills and personas relevant to populate-tasks workflows. Each entry describes when the skill or persona is relevant when translating a `specs/plan.md` phase section into a fully populated `specs/tasks.md` file, along with example invocation patterns.

---

## `git-workflows`

**Type:** Skill  
**Skill name:** `git-workflows`

### When relevant to populate-tasks workflows

Invoke `git-workflows` whenever you need guidance on local Git operations and branching/commit conventions when updating or populating `specs/tasks.md`:

- Deciding the branching strategy before populating `specs/tasks.md` (e.g. creating `feature/<task-id>` or a dedicated branch for phase task generation).
- Writing well-formed conventional commit messages for `tasks.md` additions and updates (e.g. `docs(tasks): populate phase 21 tasks from plan`).
- Running pre-merge hygiene checks (conflict detection, staging hygiene) before merging task updates into `main`.

### Example invocation patterns

```
# Branching guidance for task population
"How should I branch before populating specs/tasks.md for Phase 21?"

# Commit message for task population
"Write a conventional commit message for populating specs/tasks.md with Phase 21 tasks"
```

---

## `github-cli`

**Type:** Skill  
**Skill name:** `github-cli`

### When relevant to populate-tasks workflows

Invoke `github-cli` whenever you need to perform GitHub remote operations during or after populating `specs/tasks.md`:

- Opening a pull request for the populated `specs/tasks.md` branch into `main`.
- Checking CI status on the feature branch to confirm validation checks pass.
- Managing PR reviews, labels, or milestone assignments for the task specification PR.

### Example invocation patterns

```
# Open a PR for populated tasks.md
"Create a PR from feature/populate-phase-21-tasks into main with title 'docs(tasks): populate Phase 21 tasks' and link to plan.md"

# Check CI status on the branch
"What is the CI status for feature/populate-phase-21-tasks?"
```

---

## `git-workflows-runner`

**Type:** Persona / subagent  
**Agent file:** `agent_personas/git-workflows-runner.yaml`

### When relevant to populate-tasks workflows

Spawn `git-workflows-runner` as a headless delegate when you want automated local Git checks or operations executed on the working tree without consuming main-agent context:

- Committing the populated `specs/tasks.md` and related reference docs locally.
- Linting commit messages (`commit-lint`) to ensure conventional commit standards for task generation.
- Running branch audits or pre-merge checks before opening a pull request.

The agent accepts two inputs — `repository_path` and `scope` — and returns a structured JSON report. It operates strictly on local `git` commands.

### Example invocation patterns

```
# Delegate local commit of populated tasks.md
spawn git-workflows-runner with:
  repository_path: "."
  scope: "commit-lint"

# Run pre-merge check on the tasks branch
spawn git-workflows-runner with:
  repository_path: "."
  scope: "pre-merge"
```

---

## `gh-workflows-runner`

**Type:** Persona / subagent  
**Agent file:** `agent_personas/gh-workflows-runner.yaml`

### When relevant to populate-tasks workflows

Spawn `gh-workflows-runner` as a headless delegate when you need automated GitHub remote operations and health checks during or after populating `specs/tasks.md`:

- Pushing the task branch and opening the PR against `main` automatically.
- Polling CI status on the opened `tasks.md` PR and reporting pass/fail status back to the main agent.
- Checking open PRs to ensure no concurrent modifications to `specs/tasks.md` conflict.

The agent accepts two inputs — `repository` (`owner/repo`) and `scope` — and returns a structured JSON report. It operates strictly through the `gh` CLI.

### Example invocation patterns

```
# Poll CI status of the open tasks.md PR
spawn gh-workflows-runner with:
  repository: "org/sdd-workflower-agent"
  scope: "pr-status"

# Remote health audit
spawn gh-workflows-runner with:
  repository: "org/sdd-workflower-agent"
  scope: "all"
```

---

## Quick Reference

| Companion / Tool | Type | Domain | Populate-tasks lifecycle moment |
|---|---|---|---|
| `git-workflows` | Skill | Local Git strategy & conventions | Branching strategy & commit message authoring for `tasks.md` changes |
| `github-cli` | Skill | GitHub remote operations (interactive) | Opening PRs, checking CI, reviewing PR status for populated `tasks.md` |
| `git-workflows-runner` | Persona / subagent | Local Git delegate (headless) | Committing populated `tasks.md`, running `commit-lint` & `pre-merge` checks |
| `gh-workflows-runner` | Persona / subagent | GitHub remote delegate (headless) | Delegating PR creation, CI polling, and remote PR status checks |
