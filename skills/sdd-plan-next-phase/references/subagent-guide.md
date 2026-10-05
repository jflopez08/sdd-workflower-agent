# Subagent Guide — `sdd-plan-next-phase`

Detailed call patterns and delegation instructions for the `git-workflows-runner` and `gh-workflows-runner` personas used in `sdd-plan-next-phase` Step 7.

---

## `git-workflows-runner` — Local Git Operations

Spawn `git-workflows-runner` to handle local branch creation, commit, and pre-merge checks after the user accepts the Phase N+1 section.

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the git-workflows-runner agent persona.**

    Perform the following local Git operations:
    1. Confirm the working tree is clean: git status --short (expect empty output).
    2. Create and checkout a feature branch: git checkout -b feature/plan-phase-${NEXT_PHASE}.
    3. Stage the updated plan: git add specs/plan.md.
    4. Commit: git commit -m "docs(plan): add Phase ${NEXT_PHASE} section".
    5. Verify the commit was created: git log --oneline -1.
    Report each step's result. Do not push.
  `
})
```

---

## `gh-workflows-runner` — Remote Push and PR

Spawn `gh-workflows-runner` after the local commit to push the branch and open a PR.

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the gh-workflows-runner agent persona.**

    Perform the following remote operations:
    1. Push the current branch: git push --set-upstream origin feature/plan-phase-${NEXT_PHASE}.
    2. Open a PR against main: gh pr create --title "docs(plan): add Phase ${NEXT_PHASE} section" --body "Adds the Phase ${NEXT_PHASE} plan section to specs/plan.md." --base main.
    3. Report the PR URL.
    Repository: ${repoName}
    Report findings.
  `
})
```

---

## Failure Modes

| Failure | Recovery |
|---------|----------|
| Branch already exists | Checkout the existing branch and amend the commit |
| Push rejected (non-fast-forward) | Do not force-push; report to user and ask how to proceed |
| PR creation fails | Output the equivalent `gh pr create` command for the user to run manually |
