# Companion Skills — `sdd-validate`

Catalogue of companion skills and personas that work alongside `sdd-validate` in common
workflows. Each entry describes when the companion is relevant and provides at least one
invocation pattern so agents can delegate appropriately.

---

## `git-workflows`

**What it is:** A skill covering Git commit conventions, branch naming, and commit message
formatting — including the specific conventions for documentation-fix commits that follow a
validation failure.

**When it is relevant to sdd-validate workflows:**
- After `sdd-validate` reports a structural gap (missing section, wrong placement, failed
  gate), the fix is typically a small documentation edit. `git-workflows` provides the
  correct conventional-commit format for doc-fix commits so the history remains clean and
  machine-parseable.
- When deciding whether a doc fix should land on `main` directly or go through a short-lived
  branch (`fix/spec-*`), the branch naming rules in `git-workflows` are authoritative.

**Example invocation patterns:**
```
# After fixing a missing section flagged by sdd-validate:
git-workflows — what commit message format should I use for a docs fix?

# Checking branch naming convention before creating a fix branch:
git-workflows — what is the correct branch name for a spec correction?
```

---

## `github-cli`

**What it is:** A skill providing `gh` CLI usage for GitHub operations — including checking
CI workflow status, listing recent runs, and interpreting pass/fail results.

**When it is relevant to sdd-validate workflows:**
- `sdd-validate` flags structural issues but cannot check whether CI gates have passed.
  Before declaring a spec document set merge-ready, use `github-cli` to confirm that the
  most recent workflow run is green.
- When a `validate` gate requires that a specific GitHub Actions workflow (e.g.,
  `validate-skill.sh` in CI) passes, `github-cli` provides the commands to query run status
  without leaving the terminal.

**Example invocation patterns:**
```
# Check whether the latest CI run on the current branch passed:
github-cli — show me the status of the most recent Actions run on this branch

# List failed jobs from the last workflow run:
gh run view --log-failed
```

---

## `git-workflows-runner`

**What it is:** A local Git delegate subagent — a persona that executes Git operations
(stage, commit, amend) on the local working tree on behalf of the main agent after a
validation run completes.

**When it is relevant to sdd-validate workflows:**
- When `sdd-validate` identifies one or more doc fixes that must be committed before the
  next gate check, `git-workflows-runner` can be spawned to handle staging and committing
  those fixes autonomously, keeping the main agent's context clean.
- Useful in long validation runs where multiple small corrections are needed across several
  spec files — the runner handles the Git mechanics while the main agent continues
  evaluating remaining documents.

**Example invocation patterns:**
```
# Spawn after applying doc fixes to commit them:
spawn git-workflows-runner — stage and commit the sdd-validate doc fixes with message
  "docs(specs): add missing ## Goals section to requirements.md"

# Amend the last commit to include an additional file that was missed:
git-workflows-runner — amend the last commit to include specs/validation.md
```

---

## `gh-workflows-runner`

**What it is:** A GitHub remote operations delegate subagent — a persona that handles
pushing branches to remote, opening pull requests, and polling PR status on behalf of the
main agent.

**When it is relevant to sdd-validate workflows:**
- After local doc fixes have been committed (typically by `git-workflows-runner`),
  `gh-workflows-runner` pushes the branch and opens a PR, so the main agent does not need
  to context-switch into GitHub operations.
- When a validation workflow requires that a PR be open and CI-green before merge, this
  persona monitors the PR and reports back when all required checks pass.

**Example invocation patterns:**
```
# Push the fix branch and open a PR after committing doc corrections:
spawn gh-workflows-runner — push feature/fix-spec-goals and open a PR against main
  with title "fix(specs): add missing sections flagged by sdd-validate"

# Poll until CI is green on the open PR:
gh-workflows-runner — wait for all required checks to pass on PR #42 and report back
```

---

## Quick-Reference: When to Invoke Which Companion

| Situation | Companion to invoke |
|-----------|---------------------|
| Need to commit a doc fix after a validation failure | `git-workflows` (conventions) or `git-workflows-runner` (execution) |
| Need to check CI gate status before marking a doc set merge-ready | `github-cli` |
| Need to push a fix branch and open a PR automatically | `gh-workflows-runner` |
| Need to confirm correct commit message format for a spec edit | `git-workflows` |
| Need to amend or squash doc-fix commits before push | `git-workflows-runner` |
