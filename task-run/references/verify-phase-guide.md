# Verify Phase Guide — `task-run`

> **Reference document** for Phase 2 of the `task-run` pipeline.
> See also: [pipeline-overview.md](pipeline-overview.md) · [companion-skills.md](companion-skills.md) · [troubleshooting.md](troubleshooting.md)

---

## Purpose

Phase 2 proves that the implementation is complete, the expected files exist, and the change has not regressed the wider project. Do not continue to the Confirmation Pause while any required verification command is failing.

## Verification sequence

1. Confirm every file listed under **Expected changes** exists and is non-empty.
2. Run the task-specific Verification commands exactly as written, one at a time.
3. Diagnose and fix the first failure before running later commands.
4. Run the project's broader test, lint, and type-check targets.
5. Record the command and result for each check. Enter the Confirmation Pause only when all required checks pass.

## Parallel subagent strategy

Use parallel subagents when a project has multiple independent suites, such as unit tests, integration tests, lint, or language-specific checks. Give each subagent one self-contained command (or one tightly coupled command group), the workspace path, and the expected result. Example assignments include:

```text
Subagent A: run the unit test command and report failures with file and line numbers.
Subagent B: run the integration test command and report its exit code.
Subagent C: run the lint or type-check command and report diagnostics.
```

Start independent commands in the same turn, collect every result, and treat any non-zero exit code as a failed Phase 2. Do not parallelize dependent work: a build that produces artifacts must finish before tests that consume those artifacts, and a failing prerequisite must be fixed before dependent checks are retried. If the project has only one relevant suite, run it directly rather than creating unnecessary subagents.

## Toolchain detection heuristics

Inspect the repository root and its documented build files before choosing commands. Prefer the project's own scripts and Make targets over guessed commands.

| Indicator | Typical checks |
|---|---|
| `Makefile` | Inspect available targets with `make help` or the file contents; use the documented test, lint, and check targets. |
| `package.json` | Read `scripts`; use the repository's package manager and run the relevant `test`, `lint`, `typecheck`, or `build` scripts. |
| `pyproject.toml` | Inspect configured test and lint tools; commonly run `pytest`, `ruff`, `mypy`, or the project-provided task command. |
| `go.mod` | Run `go test ./...`; run `go vet ./...` when applicable. Use repository-specific build tags if documented. |
| `Cargo.toml` | Run `cargo test`; run `cargo clippy -- -D warnings` and `cargo fmt --check` when configured or required. |

A repository may contain more than one indicator. Detect all applicable toolchains and run independent suites in parallel. Check lockfiles and project documentation to select the correct package manager and environment rather than installing tools or changing dependencies during verification.

## Known edge cases

### Missing toolchain

If a required executable or runtime is missing, report the exact command and missing toolchain. Check the repository's setup documentation and available version managers first. Do not silently skip the check or replace it with a weaker command. If the environment cannot be prepared in the current run, stop with verification incomplete and tell the user what must be installed or supplied.

### Flaky tests

A sporadic failure is still a failure on the first run. Capture the failing test and output, then rerun only the affected command to determine whether it is reproducible. Inspect known retry configuration and CI guidance; do not hide flakiness by weakening assertions or adding arbitrary retries. Continue only after the test passes consistently enough for the project's documented policy, and record any accepted intermittent failure explicitly.

### Partial failure in parallel runs

A parallel batch can contain both passing and failing subagents. Wait for all started subagents to report so no result is lost, then identify the failing command(s) and diagnose them. Passing siblings do not make the batch green. Fix each failed check, rerun the failed commands and any dependent checks, and repeat the full relevant batch before entering the Confirmation Pause.

## Completion record

Report:

- Expected files confirmed present
- Each task-specific Verification command and its result
- Full-suite, lint, type-check, and build results that apply
- Any environment limitation or accepted flake, with explicit status

Only an entirely green result is ready for the mandatory Confirmation Pause.
