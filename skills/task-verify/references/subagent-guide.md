# Subagent Guide — `task-verify`

Full dispatch patterns, result-merging rules, and failure modes for parallel QA runner subagents used in Step 4 of the `task-verify` workflow.

---

## When to Spawn

Spawn parallel QA runners at **Step 4 (test suite)** when the project has independent test targets that do not share state. Each runner occupies a separate subagent so all suites run concurrently.

**Spawn conditions:**
- Project has two or more independent toolchains (e.g., Go + Python, Rust + linting).
- Unit tests and static analysis tools are isolated and do not bind shared ports or write to the same fixture.
- The main context is large and offloading QA output preserves token budget.

**Do not parallelize when:**
- Suites share a database, port, or output directory.
- One suite must build or migrate state that another suite consumes.

See [`parallel-verification.md`](parallel-verification.md) for the full decision guide.

---

## Dispatch Pattern

Spawn all applicable runners in the **same turn** (parallel, not sequential):

```javascript
// Go project — spawn unit and lint in parallel
spawn_subagent({
  name: "general",
  description: `
    **Act as the go-qa-runner agent persona.**

    Run Go quality checks in the repository at: ${repositoryPath}
    Scope: all

    Run go test ./... -race -count=1 and go vet ./...
    Return a JSON result with persona, scope, test_result, lint_result, coverage, blocking_issues, and summary.
    Do NOT modify any source file. Do NOT run git commands.
  `
})

// Python project — spawn alongside go-qa-runner in the same turn
spawn_subagent({
  name: "general",
  description: `
    **Act as the python-qa-runner agent persona.**

    Run Python quality checks in the repository at: ${repositoryPath}
    Scope: all

    Run pytest --tb=short -q, ruff check ., and mypy src/
    Return a JSON result with persona, scope, test_result, lint_result, type_result, coverage, blocking_issues, and summary.
    Do NOT modify any source file. Do NOT run git commands.
  `
})
```

For the full call patterns and output schemas for each runner, see the runner's own skill guide:
- Go: [`../go-qa/references/subagent-guide.md`](../go-qa/references/subagent-guide.md)
- Rust: [`../rust-qa/references/subagent-guide.md`](../rust-qa/references/subagent-guide.md)
- Python: [`../python-qa/references/subagent-guide.md`](../python-qa/references/subagent-guide.md)

---

## Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `repositoryPath` | Workspace root (e.g. `.` or absolute path) |

Scope is always `"all"` unless the task's Verification block specifies a narrower check.

---

## Merging Results

After all subagents return, merge their results into one report:

1. Collect JSON results from each runner.
2. Map each runner's fields to a row in the verification summary table.
3. Overall result is **PASS** only when every required runner returns PASS on every relevant check.
4. Report `NOT_RUN` and `BLOCKED` separately — they are not passes.

Example merged summary:

```text
Parallel verification result
- Go / unit: PASS (go test ./...)
- Go / lint: FAIL (go vet ./...; 2 findings)
- Python / unit: PASS (pytest; 18 passed)
- Python / lint: NOT RUN (ruff unavailable)
Overall: FAIL — 1 suite failed, 1 suite was not run
```

---

## Fail-Fast vs Collect-All

| Policy | Use when |
|--------|----------|
| **Fail-fast** | A prerequisite failure makes other suites invalid, or task explicitly requires it |
| **Collect all** | Suites are isolated read-only checks (preferred for unit + lint + type) |

See [`parallel-verification.md`](parallel-verification.md) for the complete fail-fast semantics guide.

---

## Failure Modes

| Failure | Recovery |
|---------|----------|
| Any runner returns `"FAIL"` | Fix the reported issues; re-spawn only that runner to confirm |
| Any runner returns `"BLOCKED"` | Resolve the blocking issue (missing tool, missing env); re-spawn |
| Subagent returns no JSON | Runner failed to start; run the check inline and report |
| All runners pass but task verification fails | Task-specific Verification commands failed — fix those separately |
