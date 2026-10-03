# Subagent Guide — `sdd-populate-tasks`

Detailed call patterns and failure modes for the `git-workflows-runner` and `gh-workflows-runner` personas used in `sdd-populate-tasks` Step 5.

---

## `git-workflows-runner` — Pre-commit Validation

Spawn `git-workflows-runner` to run `commit-lint` and check branch hygiene before committing `specs/tasks.md`.

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the git-workflows-runner agent persona.**

    Run the following local Git checks:
    1. git diff --stat to list changed files.
    2. Confirm the branch name follows the project convention (feature/<task-id>).
    3. Check that the commit message (provided below) conforms to Conventional Commits format:
       - Subject ≤ 72 chars
       - Type is one of: feat, fix, docs, chore, refactor, test
       - Scope is present
    Proposed commit message: ${commitMessage}
    Report any issues. Do not commit or modify any files.
  `
})
```

---

## `gh-workflows-runner` — Post-push PR and CI Monitoring

Spawn `gh-workflows-runner` after pushing `specs/tasks.md` to monitor PR creation and CI health.

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the gh-workflows-runner agent persona.**

    Perform the following remote checks:
    1. Check if a PR exists for branch ${branchName} against main.
    2. If a PR exists, report its CI status (passing/failing/pending).
    3. List any failing CI checks with their names and error summaries.
    Scope: pr-status
    Repository: ${repoName}
    Report findings. Do not merge or modify any PR.
  `
})
```

---

## Failure Modes

| Failure | Recovery |
|---------|----------|
| `git-workflows-runner` reports commit-lint failures | Fix the commit message before committing |
| `gh-workflows-runner` reports no PR found | Create the PR manually with `gh pr create` |
| CI checks failing | Fix reported issues before merging |
