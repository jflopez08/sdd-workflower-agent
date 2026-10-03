# Subagent Guide — `rust-qa`

Full call pattern, scope table, output schema, and failure modes for the `rust-qa-runner` persona. Orchestrating skills (such as `task-verify`) spawn this persona to run Rust quality checks headlessly in parallel with other toolchain runners.

---

## When to Spawn

Spawn `rust-qa-runner` at **Step 4 (test suite)** of `task-verify` (or any orchestrating skill's QA step) when:

- The project root contains a `Cargo.toml` file.
- Independent test targets are running in parallel — `rust-qa-runner` is the Rust lane.
- The main context is large and offloading QA output reduces noise.

Do not spawn for ≤ 2 simple commands in an otherwise small context; run them inline instead.

---

## Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the rust-qa-runner agent persona.**

    Run Rust quality checks in the repository at: ${repositoryPath}
    Scope: ${scope}

    Scope definitions:
    - "unit"    — Run: cargo test --all-features
    - "clippy"  — Run: cargo clippy --all-targets --all-features -- -D warnings
    - "fmt"     — Run: cargo fmt --all -- --check
    - "all"     — Run unit + clippy + fmt in sequence

    For each command:
    1. Report the exact command executed.
    2. Report the exit code.
    3. On failure, include the first 30 lines of stderr/stdout.
    4. On success, report the number of tests run.

    Return a JSON object exactly matching this schema:
    {
      "persona":         "rust-qa-runner",
      "scope":           "${scope}",
      "test_result":     "PASS | FAIL | NOT_RUN",
      "clippy_result":   "PASS | FAIL | NOT_RUN",
      "fmt_result":      "PASS | FAIL | NOT_RUN",
      "coverage":        "<coverage percentage or null>",
      "unsafe_usage":    "<number of unsafe blocks or null>",
      "blocking_issues": [],
      "summary":         "<one-line summary>"
    }

    Constraints:
    - Do NOT modify any source file.
    - Do NOT run git commands.
    - If cargo is not installed, set all results to "NOT_RUN" and populate blocking_issues.
  `
})
```

---

## Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `repositoryPath` | Workspace root (e.g. `.` or absolute path) |
| `scope` | One of: `"unit"`, `"clippy"`, `"fmt"`, `"all"` |

---

## Expected Output Schema

| Field | Meaning |
|-------|---------|
| `persona` | Always `"rust-qa-runner"` |
| `scope` | The scope value passed in |
| `test_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `clippy_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `fmt_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `coverage` | Coverage percentage string or `null` if not reported |
| `unsafe_usage` | Count of `unsafe` blocks found, or `null` if not checked |
| `blocking_issues` | Array of strings describing anything that prevented a check from running |
| `summary` | Human-readable one-line outcome |

---

## Failure Modes

| Failure | Recovery |
|---------|----------|
| `test_result: "FAIL"` | Fix reported test failures; re-spawn with scope `"unit"` to confirm |
| `clippy_result: "FAIL"` | Fix reported Clippy lints; re-spawn with scope `"clippy"` to confirm |
| `fmt_result: "FAIL"` | Run `cargo fmt --all` to apply formatting; re-spawn with scope `"fmt"` to confirm |
| Non-zero exit on any command | Check `blocking_issues`; do not proceed to commit |
