# Subagent Guide — `sdd-status`

Full call pattern, input/output contract, and merge guidance for the `sdd-status-analyzer` persona.

---

## When to Spawn

Spawn `sdd-status-analyzer` when `specs/tasks.md` has **> 30 tasks** and reading it inline would inflate the main context with task-list noise.

---

## Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the sdd-status-analyzer agent persona.**

    Read specs/tasks.md and return a structured progress summary.

    For each task, extract:
    - Task ID (e.g. T5-01)
    - Short title
    - Status: [ ] pending | [-] in-progress | [x] complete | [!] blocked
    - Workstream

    Return a JSON array followed by a plain-text summary block:

    JSON array:
    [
      { "id": "T5-01", "title": "...", "status": "complete", "workstream": "A" },
      ...
    ]

    Plain-text summary:
      Phase X: N complete, M in-progress, P pending
      In-progress: T5-XX, T5-YY
      Next pending: T5-ZZ

    Constraints:
    - Read-only. Do NOT write or modify any file.
    - Derive all statuses exclusively from checkbox characters in the file.
    - Never infer status from surrounding prose.
  `
})
```

---

## Merging the Result

Use the subagent's JSON array to determine which tasks to mark `[-]` or `[x]` in `specs/tasks.md`. Use its plain-text summary as the `Phase:` line in the Step 4 report.

---

## `git-workflows-runner`

Delegates local Git operations (commit message linting, working tree audit) during a status
checkpoint so Git output does not pollute the main status context.

### When to Spawn

Spawn when detached validation or automated staging analysis is preferred over inline execution.
For routine standard status commits, execute `git add / git commit / git push` inline.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the git-workflows-runner agent persona.**

    Scope: ${scope}
    Commit message: "${commitMessage}"

    Scope definitions:
    - "commit-lint" — Verify the proposed commit message strictly adheres to Conventional Commits.
    - "pre-merge"   — Inspect the branch for conflict markers, unstaged artifacts, and untracked
                      changes before creating a status commit.

    Return a JSON object with:
    {
      "persona": "git-workflows-runner",
      "scope": "${scope}",
      "result": "PASS | FAIL",
      "issues": [],
      "summary": "<one-line outcome>"
    }

    Do NOT run git commit or git push. Linting and auditing only.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `scope` | One of: `"commit-lint"`, `"pre-merge"` |
| `commitMessage` | The proposed status commit message to lint |

### Expected Return

JSON object with `result` (`PASS` or `FAIL`), `issues` array, and `summary`.

---

## `gh-workflows-runner`

Delegates remote GitHub operations (PR status polling, repository health audit) after a status
push so the main context stays focused on report content.

### When to Spawn

Spawn when asynchronous PR monitoring or structured reporting is required after a status push.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the gh-workflows-runner agent persona.**

    Repository: "${repository}"
    Scope: "${scope}"

    Scope definitions:
    - "pr-status"   — Poll open PR checks and report review/CI status.
    - "repo-health" — Check remote upstream health and release branch status.
    - "all"         — Run pr-status + repo-health.

    Return a JSON object with:
    {
      "persona": "gh-workflows-runner",
      "scope": "${scope}",
      "result": "PASS | FAIL | UNKNOWN",
      "pr_url": "<URL or null>",
      "checks": [],
      "summary": "<one-line outcome>"
    }
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `repository` | `owner/repo` string for the target GitHub repository |
| `scope` | One of: `"pr-status"`, `"repo-health"`, `"all"` |

---

## `quick-commit-agent`

Delegates staging, committing, and pushing status checkpoint files when context isolation or
automated handling of multi-file status checkpoints is needed.

### When to Spawn

Per DEC-031: in standard flows, `sdd-status` executes `git add`, `git commit`, `git push`
inline. Delegate to `quick-commit-agent` only when context isolation is required or when
automating multi-file checkpoint commits.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the quick-commit-agent agent persona.**

    Stage, commit, and push the following files:
    Files: ${files}
    Commit message: "${commitMessage}"
    Push: true

    Return the commit SHA and push confirmation. Stop on any error.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `files` | JSON array of file paths to stage (e.g. `["specs/tasks.md", "CHANGELOG.md"]`) |
| `commitMessage` | Full conventional commit message for the status checkpoint |
