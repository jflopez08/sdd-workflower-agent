# Companion Skills — `sdd-docs`

A concise catalogue of companion skills and personas relevant to SDD docs workflows. Each entry
describes when the skill is relevant within the SDD lifecycle and provides an example invocation
pattern.

---

## `git-workflows`

**Purpose:** Branching strategy, commit conventions, and pre-merge hygiene for phase commits.

**When relevant to SDD docs workflows:**
- Deciding the branching model before starting a new phase (e.g., whether to use `feature/<task-id>`
  branches or commit directly to `main`).
- Writing well-formed conventional commit messages for task commits and phase-close commits.
- Running pre-merge hygiene checks (conflict detection, stale branch cleanup) before a
  phase rotation or release.

**Trigger phrases:** `"branch strategy"`, `"commit conventions"`, `"how should I branch"`,
`"pre-merge hygiene"`, `"git workflow"`

**Example invocation:**
```
How should I branch for task T19-02 — should I use a feature branch or commit to main?
```

---

## `github-cli`

**Purpose:** PR creation and CI status checks for phase-close releases.

**When relevant to SDD docs workflows:**
- Opening a pull request after a task commit or phase-close commit is pushed to its feature
  branch.
- Checking CI / Actions status to confirm the branch is green before merging or tagging.
- Managing GitHub releases when `release-publish` or the `sdd-workflower` mode release pipeline delegates remote operations.

**Trigger phrases:** `"open PR"`, `"create pull request"`, `"gh cli"`, `"check CI"`,
`"create GitHub release"`, `"merge via gh"`

**Example invocation:**
```
Open a PR for feature/t19-02 against main — use the task ID and goal as the PR title and body.
```

---

## `git-workflows-runner`

**Purpose:** Local Git delegate subagent — executes Git operations in the local working tree on
behalf of the main agent.

**When relevant to SDD docs workflows:**
- Offloading sequences of local Git commands (branch creation, staging, committing, tagging)
  to a subagent when the main context needs to stay focused on content decisions.
- Running local verification steps (`git log`, `git diff --stat`, `git stash`) without
  consuming main-agent context.
- Acting as the local-side executor in parallel task runs where multiple branches are
  manipulated concurrently.

**Trigger phrases:** `"delegate git"`, `"run git locally"`, `"git subagent"`,
`"use git-workflows-runner"`, `"local git delegate"`

**Example invocation:**
```
Spawn git-workflows-runner to stage all changes in sdd-docs/references/, commit with message
"docs(refs): add companion-skills.md", and push to feature/t19-02.
```

---

## `gh-workflows-runner`

**Purpose:** GitHub remote ops delegate subagent — executes GitHub remote operations (PR
management, release creation, CI status polling) on behalf of the main agent.

**When relevant to SDD docs workflows:**
- Creating or updating pull requests after a phase-close push without interrupting the main
  agent's workflow.
- Polling GitHub Actions CI results and reporting pass/fail back to the orchestrating agent.
- Publishing GitHub releases (tagging, uploading release notes, setting pre-release flags)
  as a delegated step inside `release-publish` or the `sdd-workflower` mode release pipeline.

**Trigger phrases:** `"delegate github ops"`, `"gh subagent"`, `"remote github delegate"`,
`"use gh-workflows-runner"`, `"poll CI"`, `"publish release remotely"`

**Example invocation:**
```
Spawn gh-workflows-runner to open a PR from feature/t19-02 into main with title
"docs(refs): add companion-skills.md" and body referencing T19-02.
```

---

## Quick Reference

| Skill | Domain | SDD lifecycle moment |
|-------|--------|---------------------|
| `git-workflows` | Local Git strategy & hygiene | Before branching, committing, or merging at any phase boundary |
| `github-cli` | GitHub remote operations (interactive) | After pushing — open PRs, check CI, tag releases |
| `git-workflows-runner` | Local Git delegate (subagent) | Offload local Git commands during parallel or long-running task runs |
| `gh-workflows-runner` | GitHub remote delegate (subagent) | Offload PR creation, CI polling, release publishing to a background agent |
