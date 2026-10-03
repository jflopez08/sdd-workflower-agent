# Subagent Guide — `go-qa`

Full call pattern, scope table, output schema, and failure modes for the `go-qa-runner` persona. Orchestrating skills (such as `task-verify`) spawn this persona to run Go quality checks headlessly in parallel with other toolchain runners.

---

## When to Spawn

Spawn `go-qa-runner` at **Step 4 (test suite)** of `task-verify` (or any orchestrating skill's QA step) when:

- The project root contains a `go.mod` file.
- Independent test targets are running in parallel — `go-qa-runner` is the Go lane.
- The main context is large and offloading QA output reduces noise.

Do not spawn for ≤ 2 simple commands in an otherwise small context; run them inline instead.

---

## Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the go-qa-runner agent persona.**

    Run Go quality checks in the repository at: ${repositoryPath}
    Scope: ${scope}

    Scope definitions:
    - "unit"  — Run: go test ./... -race -count=1
    - "lint"  — Run: go vet ./...; then golangci-lint run if available
    - "all"   — Run unit + lint in sequence

    For each command:
    1. Report the exact command executed.
    2. Report the exit code.
    3. On failure, include the first 30 lines of stderr/stdout.
    4. On success, report the number of packages tested.

    Return a JSON object exactly matching this schema:
    {
      "persona":         "go-qa-runner",
      "scope":           "${scope}",
      "test_result":     "PASS | FAIL | NOT_RUN",
      "lint_result":     "PASS | FAIL | NOT_RUN",
      "coverage":        "<coverage percentage or null>",
      "blocking_issues": [],
      "summary":         "<one-line summary>"
    }

    Constraints:
    - Do NOT modify any source file.
    - Do NOT run git commands.
    - If golangci-lint is not installed, set lint_result to "NOT_RUN" and add a note in blocking_issues.
  `
})
```

---

## Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `repositoryPath` | Workspace root (e.g. `.` or absolute path) |
| `scope` | One of: `"unit"`, `"lint"`, `"all"` |

---

## Expected Output Schema

| Field | Meaning |
|-------|---------|
| `persona` | Always `"go-qa-runner"` |
| `scope` | The scope value passed in |
| `test_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `lint_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `coverage` | Coverage percentage string (e.g. `"82.4%"`) or `null` if not reported |
| `blocking_issues` | Array of strings describing anything that prevented a check from running |
| `summary` | Human-readable one-line outcome (e.g. `"All packages passed; golangci-lint not installed"`) |

---

## Failure Modes

| Failure | Recovery |
|---------|----------|
| `test_result: "FAIL"` | Fix reported test failures; re-spawn with scope `"unit"` to confirm |
| `lint_result: "FAIL"` | Fix reported lint issues; re-spawn with scope `"lint"` to confirm |
| `lint_result: "NOT_RUN"` | Install golangci-lint or accept `go vet` output only |
| Non-zero exit on any command | Check `blocking_issues`; do not proceed to commit |
