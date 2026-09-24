# Companion Skills & Personas — `sdd-status`

A catalogue of companion skills and delegatable personas used by or interacting with `sdd-status` workflows. Each entry details when the skill or persona is relevant, whether it is activated directly or delegated as a subagent, and provides concrete invocation patterns.

---

## `git-workflows`

**Type:** Skill (Activated)  
**Skill name:** `git-workflows`

### When Relevant to `sdd-status` Workflows

Activate `git-workflows` whenever you need reference guidance on Git standards and branching conventions during a status update:

- **Branch validation:** Confirming current branch conventions (e.g. `feature/<task-id>`, `fix/<issue-id>`) before committing checkpoint progress.
- **Commit message conventions:** Authoring structured conventional commits (e.g. `feat(<scope>): <summary>`, `docs(<scope>): <summary>`) with task trailers (`Refs TXX-YY`).
- **Clean staging practices:** Reviewing best practices for staging SDD-specific files while avoiding unrelated working tree artifacts.

### Invocation Pattern

```markdown
# Ask for commit message formatting guidance:
"git-workflows: what is the conventional commit structure for an in-progress SDD checkpoint?"

# Guidance on staging hygiene:
"git-workflows: how should I stage only phase-related documentation changes on a dirty branch?"
```

---

## `github-cli`

**Type:** Skill (Activated)  
**Skill name:** `github-cli`

### When Relevant to `sdd-status` Workflows

Activate `github-cli` for interactive or direct remote GitHub operations associated with a status checkpoint:

- **Opening Pull Requests:** Creating a draft or review PR from the feature branch to `main` after pushing a status commit.
- **Checking PR & CI Status:** Querying whether existing PRs or CI workflows are green before or after a status push.
- **Issue & Milestone Linking:** Associating remote branches, PRs, or commits with milestones and tracking issues.

### Invocation Pattern

```bash
# Open a pull request for the active feature branch after pushing status:
gh pr create --title "feat(status): checkpoint progress on Phase 23" --body "Status checkpoint for Phase 23 tasks. Refs #123"

# Check the status of the current branch's PR:
gh pr status

# Check recent GitHub Actions runs:
gh run list --limit 5
```

---

## `git-workflows-runner`

**Type:** Persona / Subagent (Delegatable)  
**Agent file:** `agent_personas/git-workflows-runner.yaml`

### When Relevant to `sdd-status` Workflows

Spawn `git-workflows-runner` when you need an autonomous delegate to perform local Git inspections or pre-commit checks without polluting the main agent's context:

- **Commit Message Linting (`commit-lint`):** Verifying that a generated status commit message strictly adheres to conventional commit specifications before running `git commit`.
- **Pre-Merge / Working Tree Audit (`pre-merge`):** Inspecting the branch for conflict markers, unstaged artifacts, or untracked changes before creating a status commit.

> **Note:** For routine, standard status commits where the commit message is directly formed inline, `sdd-status` executes `git commit` inline. `git-workflows-runner` is used when detached validation or automated staging analysis is preferred.

### Invocation Pattern

```yaml
# Delegating commit message linting to git-workflows-runner
spawn_subagent:
  name: "general"
  description: |
    Use agent_personas/git-workflows-runner.yaml to audit the proposed status commit message.
    Scope: commit-lint
    Commit message: "docs(status): checkpoint Phase 23 reference documentation"
```

---

## `gh-workflows-runner`

**Type:** Persona / Subagent (Delegatable)  
**Agent file:** `agent_personas/gh-workflows-runner.yaml`

### When Relevant to `sdd-status` Workflows

Spawn `gh-workflows-runner` when remote repository operations or PR monitoring need to be performed headlessly:

- **Remote Branch & PR Status (`pr-status`):** Polling remote PR checks and reporting the review/CI status back to the main agent.
- **Repository Health Audits (`all` or `repo-health`):** Checking remote upstream health and release branch status following a status push.

> **Note:** Similar to `git-workflows-runner`, post-push operations in `sdd-status` can be handled directly via CLI or delegated to `gh-workflows-runner` when asynchronous monitoring or structured reporting is required.

### Invocation Pattern

```yaml
# Delegating PR and remote health check to gh-workflows-runner
spawn_subagent:
  name: "general"
  description: |
    Use agent_personas/gh-workflows-runner.yaml to monitor PR status and verify CI checks.
    Repository: "owner/sdd-workflower-agent"
    Scope: "pr-status"
```

---

## Optional Commit Delegate: `quick-commit-agent`

**Type:** Persona / Subagent (Optional Delegation)  
**Agent file:** `agent_personas/quick-commit-agent.yaml`

Per **DEC-031**, `sdd-status` does not define a dedicated `status-commit-agent`. Instead:
- In standard flows, `sdd-status` executes Steps 3.1–3.4 (`git add`, `git commit`, `git push`) inline.
- When delegating commit execution to a subagent (e.g. for context isolation or automated handling of multi-file status checkpoints), `agent_personas/quick-commit-agent.yaml` is the designated delegation target.

### Invocation Pattern

```yaml
spawn_subagent:
  name: "general"
  description: |
    Delegate status checkpoint commit to quick-commit-agent.
    Files: ["specs/tasks.md", "CHANGELOG.md", "sdd-status/references/companion-skills.md"]
    Commit message: "docs(status): update Phase 23 tasks and add companion-skills reference"
    Push: true
```

---

## Quick Reference Summary

| Companion / Persona | Mode | Primary Role in `sdd-status` | Execution Method |
|---|---|---|---|
| `git-workflows` | Skill | Conventional commit conventions, branch standards, staging advice | Activated skill in context |
| `github-cli` | Skill | Interactive `gh` commands for PR creation, CI status, and issue queries | Activated skill / CLI commands |
| `git-workflows-runner` | Persona | Headless local Git inspection, commit message linting, pre-merge checks | Subagent delegation (`git-workflows-runner.yaml`) |
| `gh-workflows-runner` | Persona | Headless remote GitHub audit, PR status polling, CI monitoring | Subagent delegation (`gh-workflows-runner.yaml`) |
| `quick-commit-agent` | Persona | Optional headless executor for staging, committing, and pushing status changes | Subagent delegation (`quick-commit-agent.yaml`) |
