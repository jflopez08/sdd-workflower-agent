# Companion Skills — `sdd-plan-next-phase`

Reference catalogue of skills and personas that support plan-next-phase workflows.
Use this document to decide which skill or agent to invoke for Git and GitHub operations
that arise during or after drafting a new phase section.

---

## git-workflows

**Type:** Skill  
**Skill name:** `git-workflows`

### When it is relevant

Invoke `git-workflows` whenever you need guidance on local Git operations during the
plan-next-phase workflow:

- Creating the feature branch before editing `specs/plan.md` (e.g. `feature/phase-N+1-plan`).
- Writing a conventional commit message for the `plan.md` phase addition.
- Rebasing the feature branch onto `main` before opening a PR.
- Resolving merge conflicts that arise in `specs/plan.md` or `specs/tasks.md`.

### Example invocation patterns

```
# Request a feature branch for a plan.md change
"Create a feature branch for adding the Phase 21 section to plan.md"

# Request a commit message for the new phase addition
"Write a conventional commit message for the Phase 21 section I just added to plan.md"

# Rebase guidance
"How do I rebase my phase-21-plan branch onto main?"
```

---

## github-cli

**Type:** Skill  
**Skill name:** `github-cli`

### When it is relevant

Invoke `github-cli` whenever you need to interact with GitHub remote operations during
or after the plan-next-phase workflow:

- Opening a pull request for the `plan.md` phase addition branch.
- Checking CI status on the feature branch before merging.
- Fetching open PR list to confirm no conflicting `plan.md` changes are in flight.
- Merging an approved phase-addition PR via the CLI.

### Example invocation patterns

```
# Open a PR after pushing the plan.md update
"Create a PR from feature/phase-21-plan into main with title 'plan: add Phase 21 section'"

# Check CI status on the branch
"What is the CI status for feature/phase-21-plan?"

# List open PRs that touch plan.md
"List open PRs on this repo so I can check for conflicting plan.md changes"
```

---

## git-workflows-runner

**Type:** Persona / subagent  
**Agent file:** `agent_personas/git-workflows-runner.yaml`

### When it is relevant

Spawn `git-workflows-runner` as a headless delegate when you want automated local Git
checks to run without manual intervention — particularly useful in CI or batch workflows:

- Running commit-lint on the last commit to `plan.md` to confirm conventional-commit compliance.
- Auditing branches for merged or stale feature branches after a phase addition.
- Executing a full pre-merge check (commit-lint + branch-audit + hook installation check)
  before the `plan.md` PR is created.

The agent accepts two inputs — `repository_path` and `scope` — and returns a structured
JSON report. It is strictly limited to local `git` operations; it does not call `gh`.

### Example invocation patterns

```
# Lint the last commit after adding the Phase 21 section
spawn git-workflows-runner with:
  repository_path: "."
  scope: "commit-lint"

# Full pre-merge check before opening the PR
spawn git-workflows-runner with:
  repository_path: "."
  scope: "pre-merge"

# Audit branches after merging the phase addition
spawn git-workflows-runner with:
  repository_path: "."
  scope: "branch-audit"
```

---

## gh-workflows-runner

**Type:** Persona / subagent  
**Agent file:** `agent_personas/gh-workflows-runner.yaml`

### When it is relevant

Spawn `gh-workflows-runner` as a headless delegate when you need automated GitHub remote
health checks during or after the plan-next-phase workflow:

- Checking whether the feature branch PR is passing all required CI workflows before merge.
- Auditing the open PR queue to confirm no concurrent `plan.md` modifications are in flight.
- Verifying release readiness after the phase addition is merged (confirming the new tag will
  include the `plan.md` update).

The agent accepts two inputs — `repository` (`owner/repo`) and `scope` — and returns a
structured JSON report. It is strictly limited to `gh` CLI remote operations; it does not
run local `git` commands.

### Example invocation patterns

```
# Check CI status of the open plan.md PR before merging
spawn gh-workflows-runner with:
  repository: "org/sdd-project"
  scope: "pr-status"

# Verify release readiness after merging the phase section
spawn gh-workflows-runner with:
  repository: "org/sdd-project"
  scope: "release-check"

# Full remote health check
spawn gh-workflows-runner with:
  repository: "org/sdd-project"
  scope: "all"
```
