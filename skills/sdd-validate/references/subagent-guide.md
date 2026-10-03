# Subagent Guide — `sdd-validate`

Full call patterns, output schemas, and handoff rules for the `git-workflows-runner` and `gh-workflows-runner` personas used in post-validation remediation workflows.

> **Note:** `sdd-validate` itself does not spawn subagents — it reads files and produces a validation report inline. Subagent delegation applies only in the follow-up commit and push steps after doc fixes have been applied.

---

## When to Spawn

Spawn after `sdd-validate` has identified and applied doc fixes to the `specs/` directory:

1. **`git-workflows-runner`** — spawn to commit the applied fixes to the local working tree.
2. **`gh-workflows-runner`** — spawn after `git-workflows-runner` confirms a successful push, to open a PR against `main`.

Do not spawn either runner if no files were changed by the remediation step.

---

## `git-workflows-runner` — Commit Doc Fixes

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the git-workflows-runner agent persona.**

    Commit the SDD doc fixes that were just applied to the working tree.

    Files to stage: ${filesToStage}
    Commit message: ${commitMessage}

    Steps:
    1. git add ${filesToStage}
    2. Validate that the commit message conforms to Conventional Commits:
       - Type: docs
       - Scope: specs
       - Subject ≤ 72 chars
    3. git commit -m "${commitMessage}"
    4. Report the commit SHA.

    Return a JSON object:
    {
      "commit_sha":   "<40-char SHA | null>",
      "push_outcome": "not_attempted",
      "error":        "<error message | null>"
    }

    Constraints:
    - Stage ONLY the files listed above — do not stage unrelated changes.
    - Do NOT push. Do NOT run gh commands.
    - If the commit message does not conform, report the violation and do not commit.
  `
})
```

### Variables to Populate

| Variable | Source |
|----------|--------|
| `filesToStage` | Space-separated list of fixed spec paths (e.g. `specs/requirements.md specs/validation.md`) |
| `commitMessage` | Conventional commit message (e.g. `docs(specs): add missing Goals section to requirements.md`) |

---

## `gh-workflows-runner` — Push and Open PR

Spawn after `git-workflows-runner` returns `commit_sha` (non-null):

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the gh-workflows-runner agent persona.**

    Push the doc-fix branch and open a pull request.

    Branch: ${branch}
    PR title: ${prTitle}
    PR body: ${prBody}

    Steps:
    1. git push origin ${branch} (or --set-upstream if no upstream)
    2. gh pr create --base main --head ${branch} --title "${prTitle}" --body "${prBody}"
    3. Report the PR URL.

    Return a JSON object:
    {
      "pr_url":       "<PR URL | null>",
      "push_outcome": "success | failed",
      "error":        "<error message | null>"
    }

    Constraints:
    - Do NOT modify any files.
    - Do NOT force-push. If push fails with non-fast-forward, report the error and stop.
  `
})
```

### Variables to Populate

| Variable | Source |
|----------|--------|
| `branch` | Current feature branch name |
| `prTitle` | PR title (e.g. `docs(specs): fix validation failures from sdd-validate`) |
| `prBody` | PR body — include task ID, list of fixed files, and validation status |

---

## Handoff Sequence

```
sdd-validate → apply doc fixes inline → git-workflows-runner → gh-workflows-runner
```

Do not invoke `gh-workflows-runner` until `git-workflows-runner` returns a non-null `commit_sha`.

---

## Failure Modes

| Failure | Recovery |
|---------|----------|
| `git-workflows-runner` reports commit-lint violation | Fix the commit message; re-invoke |
| `git-workflows-runner` returns `commit_sha: null` | Check `error` field; fix and re-invoke before pushing |
| `gh-workflows-runner` reports non-fast-forward | Pull remote changes and resolve divergence manually |
| `gh-workflows-runner` reports `pr_url: null` | Run `gh pr create` manually with the reported command |
