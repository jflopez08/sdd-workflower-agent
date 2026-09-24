# Companion Skills — `task-run`

> **Reference document** for the `task-run` skill.
> See also: [pipeline-overview.md](pipeline-overview.md) · [verify-phase-guide.md](verify-phase-guide.md) · [troubleshooting.md](troubleshooting.md)

---

## Overview

`task-run` orchestrates seven companion skills. Each companion covers a focused domain; `task-run`
delegates to them rather than duplicating their logic inline.

| Companion | Domain | Pipeline Phase |
|-----------|--------|----------------|
| `git-workflows` | Branching, commit conventions, pre-merge hygiene | Phase 0, Phase 3 |
| `github-cli` | PR creation, CI status, review operations | Phase 3 |
| `qa-go` | Go test runners, vet, and lint | Phase 2 |
| `qa-rust` | Rust test runners and Clippy | Phase 2 |
| `qa-python` | Python test runners and linting | Phase 2 |
| `release-prepare` | Next-version decision and release notes | Post Phase 3 |
| `release-publish` | Tag creation and GitHub release publication | Post Phase 3 |

---

## `git-workflows`

**Domain:** Branching, commit conventions, pre-merge hygiene

**When to invoke:**

- **Phase 0 (Branch):** when determining the correct branch-naming convention, verifying the
  working tree is clean before branching, or pulling the latest `main`.
- **Phase 3 (Commit):** when writing a conventional commit message, reviewing `git diff --stat`
  before staging, or applying pre-merge hygiene checks.

**Pipeline phases served:** Phase 0, Phase 3

**Example invocation pattern:**

```
use_skill("git-workflows")
# Then follow the branching or commit sub-procedure as directed by the task.
```

Activate `git-workflows` before any `git checkout -b` or `git commit` operation when the
commit message format is non-trivial or the branch strategy needs validation.

---

## `github-cli`

**Domain:** PR creation, CI status, review operations

**When to invoke:**

- **Phase 3 (Commit):** when the `create_pull_request` built-in tool is unavailable, or when you
  need to check CI status after pushing, add reviewers, or label a PR.
- Also useful for querying open PRs on the same branch before creating a duplicate.

**Pipeline phases served:** Phase 3

**Example invocation pattern:**

```
use_skill("github-cli")
# Use the gh CLI reference to construct the correct `gh pr create` command.
```

When `create_pull_request` is unavailable, `github-cli` provides the canonical `gh pr create`
command with the correct flags (`--title`, `--body`, `--base`, `--head`).

---

## `qa-go`

**Domain:** Go test runners, `go vet`, and lint

**When to invoke:**

- **Phase 2 (Verify):** when the project contains a `go.mod` file and verification requires
  running `go test ./...`, `go vet ./...`, or a Go linter.
- Spawn as a parallel subagent alongside `qa-rust` or `qa-python` if the project is polyglot.

**Pipeline phases served:** Phase 2

**Example invocation pattern:**

```
# Spawned as a parallel subagent:
spawn_subagent(
  name="general",
  description="Run go test ./... and go vet ./... in the workspace root. Report exit code and any failures."
)
```

`qa-go` covers toolchain detection (presence of `go.mod`), correct test flags, and known Go
edge cases such as build tags and test caching.

---

## `qa-rust`

**Domain:** Rust test runners and Clippy

**When to invoke:**

- **Phase 2 (Verify):** when the project contains a `Cargo.toml` file and verification requires
  running `cargo test`, `cargo clippy`, or `cargo fmt --check`.
- Spawn as a parallel subagent when Go or Python suites are also running.

**Pipeline phases served:** Phase 2

**Example invocation pattern:**

```
# Spawned as a parallel subagent:
spawn_subagent(
  name="general",
  description="Run cargo test and cargo clippy -- -D warnings in the workspace root. Report exit code and any failures."
)
```

`qa-rust` covers toolchain detection (presence of `Cargo.toml`), workspace vs. single-crate
layouts, and Clippy lint levels.

---

## `qa-python`

**Domain:** Python test runners and linting

**When to invoke:**

- **Phase 2 (Verify):** when the project contains a `pyproject.toml`, `setup.py`, or `setup.cfg`
  file and verification requires running `pytest`, `ruff`, `flake8`, or `mypy`.
- Spawn as a parallel subagent when Go or Rust suites are also running.

**Pipeline phases served:** Phase 2

**Example invocation pattern:**

```
# Spawned as a parallel subagent:
spawn_subagent(
  name="general",
  description="Run pytest and ruff check . in the workspace root. Report exit code and any failures."
)
```

`qa-python` covers virtual-environment detection, `pyproject.toml` vs. `setup.py` layouts, and
common edge cases like missing `__init__.py` or import-path misconfigurations.

---

## `release-prepare`

**Domain:** Next-version decision and release notes drafting

**When to invoke:**

- **Post Phase 3:** after the PR is merged (or as part of a release task in `tasks.md`) when you
  need to decide the next semantic version and draft a `CHANGELOG.md` entry.
- Also invoke when the completed task is the last task in a phase and a version bump is due.

**Pipeline phases served:** Post Phase 3 (outside the core pipeline)

**Example invocation pattern:**

```
use_skill("release-prepare")
# Follow the release-prepare procedure to determine next version and draft release notes.
```

`release-prepare` reads `CHANGELOG.md` and recent `git log` output to suggest the correct
semver bump (major / minor / patch) and produces a draft `CHANGELOG.md` entry for review.

---

## `release-publish`

**Domain:** Tag creation and GitHub release publication

**When to invoke:**

- **Post Phase 3:** after `release-prepare` has confirmed the version and the `CHANGELOG.md` entry
  has been approved. Use to create the git tag and publish the GitHub release.
- Only invoke after the `release-prepare` output has been reviewed and accepted.

**Pipeline phases served:** Post Phase 3 (outside the core pipeline)

**Example invocation pattern:**

```
use_skill("release-publish")
# Follow the release-publish procedure to create the tag and publish the release.
```

`release-publish` pushes the version tag, creates the GitHub release with the drafted notes,
and confirms the release is visible on GitHub.

---

## Decision Table — Which Companion to Activate

| Situation | Activate |
|-----------|----------|
| Branching strategy unclear or non-standard branch name needed | `git-workflows` |
| Commit message format needs validation | `git-workflows` |
| `create_pull_request` tool unavailable | `github-cli` |
| Need to check CI status or add reviewers after push | `github-cli` |
| Project has `go.mod` — need to run Go tests | `qa-go` |
| Project has `Cargo.toml` — need to run Rust tests | `qa-rust` |
| Project has `pyproject.toml` / `setup.py` — need Python tests | `qa-python` |
| Multi-language project — need parallel test runs | All applicable QA companions, spawned in parallel |
| Task is the last in a phase — version bump due | `release-prepare` → `release-publish` |
