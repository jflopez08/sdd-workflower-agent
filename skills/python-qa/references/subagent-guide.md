# Subagent Guide — `python-qa`

Full call pattern, scope table, output schema, and failure modes for the `python-qa-runner` persona. Orchestrating skills (such as `task-verify`) spawn this persona to run Python quality checks headlessly in parallel with other toolchain runners.

---

## When to Spawn

Spawn `python-qa-runner` at **Step 4 (test suite)** of `task-verify` (or any orchestrating skill's QA step) when:

- The project root contains a `pyproject.toml`, `setup.py`, or `setup.cfg` file.
- Independent test targets are running in parallel — `python-qa-runner` is the Python lane.
- The main context is large and offloading QA output reduces noise.

Do not spawn for ≤ 2 simple commands in an otherwise small context; run them inline instead.

---

## Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the python-qa-runner agent persona.**

    Run Python quality checks in the repository at: ${repositoryPath}
    Scope: ${scope}

    Scope definitions:
    - "unit"  — Run: pytest --tb=short -q
    - "lint"  — Run: ruff check .; if unavailable, run flake8 .
    - "type"  — Run: mypy src/ (or the directory containing Python source)
    - "all"   — Run unit + lint + type in sequence

    For each command:
    1. Report the exact command executed.
    2. Report the exit code.
    3. On failure, include the first 30 lines of stderr/stdout.
    4. On success, report the number of tests passed or files checked.

    Return a JSON object exactly matching this schema:
    {
      "persona":         "python-qa-runner",
      "scope":           "${scope}",
      "test_result":     "PASS | FAIL | NOT_RUN",
      "lint_result":     "PASS | FAIL | NOT_RUN",
      "type_result":     "PASS | FAIL | NOT_RUN",
      "fmt_result":      "PASS | FAIL | NOT_RUN",
      "coverage":        "<coverage percentage or null>",
      "blocking_issues": [],
      "summary":         "<one-line summary>"
    }

    Constraints:
    - Do NOT modify any source file.
    - Do NOT run git commands.
    - If pytest is not installed, set test_result to "NOT_RUN" and populate blocking_issues.
    - Activate a virtual environment if one is present at .venv/ or venv/ before running checks.
  `
})
```

---

## Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `repositoryPath` | Workspace root (e.g. `.` or absolute path) |
| `scope` | One of: `"unit"`, `"lint"`, `"type"`, `"all"` |

---

## Expected Output Schema

| Field | Meaning |
|-------|---------|
| `persona` | Always `"python-qa-runner"` |
| `scope` | The scope value passed in |
| `test_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `lint_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `type_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `fmt_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` (black/ruff format check) |
| `coverage` | Coverage percentage string or `null` if not reported |
| `blocking_issues` | Array of strings describing anything that prevented a check from running |
| `summary` | Human-readable one-line outcome |

---

## Failure Modes

| Failure | Recovery |
|---------|----------|
| `test_result: "FAIL"` | Fix reported test failures; re-spawn with scope `"unit"` to confirm |
| `lint_result: "FAIL"` | Fix reported lint issues; re-spawn with scope `"lint"` to confirm |
| `type_result: "FAIL"` | Fix type errors; re-spawn with scope `"type"` to confirm |
| `lint_result: "NOT_RUN"` | Install ruff or flake8; check venv activation |
| Non-zero exit on any command | Check `blocking_issues`; do not proceed to commit |
