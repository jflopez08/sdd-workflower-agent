# Current Tasks — SDD Workflow Skills

**Phase:** 11 — `rust-qa` Skill Enhancement

**Version:** v1.10.0 → v1.11.0

**Target Release:** `v1.11.0`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> **At Phase 11 close:** This file will be snapshotted verbatim to `specs/phases/phase-11/tasks.md`
> before any changes are made to the root file.
>
> **Phase 10 tasks** are archived in [`specs/phases/phase-10/tasks.md`](phases/phase-10/tasks.md).

---

## Phase 11 — `rust-qa` Skill Enhancement

### Overview

Phase 11 slims `rust-qa/SKILL.md` to ≤ 500 lines by extracting heavy reference content into
companion files under `references/`, `templates/`, and `scripts/`. Workstream A rewrites
`SKILL.md` with version bumped to `"1.11.0"`. Workstream B adds four reference files
(`testing-patterns.md`, `linting-config.md`, `ci-templates.md`, `unsafe-guidelines.md`).
Workstream C adds four templates (`unit_test.rs`, `clippy.toml`, `rustfmt.toml`,
`criterion_bench.rs`). Workstream D creates `bootstrap_qa.sh` and `run_checks.sh` scripts.
Workstream E creates the `rust-qa-runner.yaml` headless agent persona (DEC-023). Workstream F
adds full eval infrastructure. Workstream G closes the phase with SDD docs updates and the
v1.11.0 release.

**Workstreams:**
- **A**: SKILL.md Rewrite — 1 task
- **B**: Reference Files — 4 tasks
- **C**: Templates — 4 tasks
- **D**: Scripts — 2 tasks
- **E**: Agent Persona — 1 task
- **F**: Eval Infrastructure — 5 tasks
- **G**: SDD Docs & Phase Close — 2 tasks

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|------------|--------|
| T11-01 | Rewrite `rust-qa/SKILL.md` (≤ 500 lines, version 1.11.0) | A | [x] |
| T11-02 | Create `rust-qa/references/testing-patterns.md` | B | [x] |
| T11-03 | Create `rust-qa/references/linting-config.md` | B | [x] |
| T11-04 | Create `rust-qa/references/ci-templates.md` | B | [x] |
| T11-05 | Create `rust-qa/references/unsafe-guidelines.md` | B | [x] |
| T11-06 | Create `rust-qa/templates/unit_test.rs` | C | [x] |
| T11-07 | Create `rust-qa/templates/clippy.toml` | C | [x] |
| T11-08 | Create `rust-qa/templates/rustfmt.toml` | C | [x] |
| T11-09 | Create `rust-qa/templates/criterion_bench.rs` | C | [x] |
| T11-10 | Create `rust-qa/scripts/bootstrap_qa.sh` | D | [x] |
| T11-11 | Create `rust-qa/scripts/run_checks.sh` | D | [x] |
| T11-12 | Create `agents/rust-qa-runner.yaml` | E | [x] |
| T11-13 | Create `rust-qa/evals/evals.json` | F | [x] |
| T11-14 | Create `rust-qa/evals/train.json` | F | [x] |
| T11-15 | Copy eval-viewer into `rust-qa/eval-viewer/` | F | [x] |
| T11-16 | Create `rust-qa/scripts/validate_skill.py` | F | [x] |
| T11-17 | Update `scripts/ci-validate.sh` to include `rust-qa` | F | [x] |
| T11-18 | Update SDD docs and spec-index | G | [x] |
| T11-19 | Cut Release `v1.11.0` | G | [x] |

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 11**
>
> These rules are codified in [`constitution.md §7.5`](constitution.md) and
> [`§7.6`](constitution.md) and enforced at PR review time (§6.2 checklist):
>
> - **Any SKILL.md in a managed skill directory that is created or modified** — activate
>   `skill-creator` first:
>   ```
>   use_skill("skill-creator")
>   ```
>
> - **Any agent persona YAML file in `agents/` that is created or modified** — activate
>   `persona-creator` first:
>   ```
>   use_skill("persona-creator")
>   ```
>
> A task that modifies both a SKILL.md and an `agents/` file must activate **both** skills
> before proceeding.

---

## Upcoming Phases

| Phase | Title | Target Release |
|-------|-------|----------------|
| Phase 12 | `python-qa` Skill Enhancement | **v1.12.0** |

> Phase 12 scope is defined in [`plan.md §Phase 12`](plan.md).

---

## Workstream A — SKILL.md Rewrite

### T11-01 — Rewrite `rust-qa/SKILL.md` (≤ 500 lines, version 1.11.0)

**Workstream:** A
**Depends on:** —
**Skill consultation:** Activate `skill-creator` before starting (§7.5)

**Description:**
Rewrite `rust-qa/SKILL.md` to ≤ 500 lines. Move full clippy config blocks, CI YAML, criterion
benchmark templates, and unsafe-code guidelines into reference files created in Workstreams B
and C. Keep the core decision logic, patterns, and tool command reference inline. Bump frontmatter
`version` to `"1.11.0"`.

**Acceptance criteria:**
- `rust-qa/SKILL.md` exists and `wc -l rust-qa/SKILL.md` ≤ 500
- Frontmatter `version` field is `"1.11.0"`
- `./scripts/ci-validate.sh` passes on `rust-qa/SKILL.md`
- File references companion files in `references/` and `templates/`

---

## Workstream B — Reference Files

### T11-02 — Create `rust-qa/references/testing-patterns.md`

**Workstream:** B
**Depends on:** —

**Description:**
Create `rust-qa/references/testing-patterns.md` covering unit tests, integration tests, doc tests,
async testing, property-based tests with proptest, and test fixture helpers with full annotated
examples.

**Acceptance criteria:**
- File exists and is non-empty
- Contains ≥ 6 distinct sections (one per pattern area)
- Includes annotated code examples for each pattern

---

### T11-03 — Create `rust-qa/references/linting-config.md`

**Workstream:** B
**Depends on:** —

**Description:**
Create `rust-qa/references/linting-config.md` — full `clippy.toml` and `rustfmt.toml`
configuration reference with rationale; common clippy lint categories and known false-positive
workarounds.

**Acceptance criteria:**
- File exists and is non-empty
- Contains annotated `clippy.toml` block with ≥ 10 lint entries explained
- Contains annotated `rustfmt.toml` block

---

### T11-04 — Create `rust-qa/references/ci-templates.md`

**Workstream:** B
**Depends on:** —

**Description:**
Create `rust-qa/references/ci-templates.md` — GitHub Actions and GitLab CI templates for
`cargo test`, `cargo clippy`, `cargo fmt --check`, and criterion benchmark runs, parameterised
for Rust edition and toolchain.

**Acceptance criteria:**
- File exists and is non-empty
- Contains at least one GitHub Actions workflow snippet
- Contains at least one GitLab CI snippet

---

### T11-05 — Create `rust-qa/references/unsafe-guidelines.md`

**Workstream:** B
**Depends on:** —

**Description:**
Create `rust-qa/references/unsafe-guidelines.md` — when unsafe is justified, required safety
comments, ownership invariant documentation, and audit checklist.

**Acceptance criteria:**
- File exists and is non-empty
- Contains safety comment examples using `// SAFETY:` convention
- Includes an audit checklist with ≥ 5 items

---

## Workstream C — Templates

### T11-06 — Create `rust-qa/templates/unit_test.rs`

**Workstream:** C
**Depends on:** —

**Description:**
Annotated unit test module stub with AAA pattern (Arrange-Act-Assert), error testing, and
`#[cfg(test)]` block.

**Acceptance criteria:**
- File exists and contains `#[cfg(test)]` block
- Contains AAA pattern comments
- Includes error-case test example

---

### T11-07 — Create `rust-qa/templates/clippy.toml`

**Workstream:** C
**Depends on:** —

**Description:**
Opinionated clippy config with commented rationale for each enabled/disabled lint.

**Acceptance criteria:**
- File exists and is valid TOML
- Contains commented rationale blocks
- Minimum Rust version requirement documented in header comment

---

### T11-08 — Create `rust-qa/templates/rustfmt.toml`

**Workstream:** C
**Depends on:** —

**Description:**
Opinionated rustfmt config with commented rationale for non-default settings.

**Acceptance criteria:**
- File exists and is valid TOML
- Contains commented rationale blocks

---

### T11-09 — Create `rust-qa/templates/criterion_bench.rs`

**Workstream:** C
**Depends on:** —

**Description:**
Criterion benchmark scaffold with `black_box` usage and throughput measurement example.

**Acceptance criteria:**
- File exists and contains `criterion_group!` and `criterion_main!` macros
- Includes `black_box` usage and throughput configuration example

---

## Workstream D — Scripts

### T11-10 — Create `rust-qa/scripts/bootstrap_qa.sh`

**Workstream:** D
**Depends on:** T11-07, T11-08

**Description:**
Idempotent script that ensures `clippy` and `rustfmt` are installed via `rustup component add`,
writes template config files if absent, and configures pre-commit hooks. Must be cross-platform
(macOS + Linux).

**Acceptance criteria:**
- File exists and is executable (`chmod +x`)
- Accepts `--workspace <path>` flag to target a specific Rust workspace
- Exits 0 when `rustup` is available and components are installed
- Skips existing `clippy.toml`/`rustfmt.toml` with `[SKIP]` message (does not overwrite without `--force`)
- `--force` flag overrides the skip guard
- `--dry-run` flag prints `[DRY RUN]` lines without writing
- Exits 1 if `rustup` binary not found
- Exits 2 on template write failure (e.g. permissions error)

---

### T11-11 — Create `rust-qa/scripts/run_checks.sh`

**Workstream:** D
**Depends on:** T11-10

**Description:**
Runs `cargo fmt --check`, `cargo clippy -- -D warnings`, `cargo test`, and optionally
`cargo tarpaulin` for coverage; exits non-zero on any failure with a `[PASS]` / `[FAIL]`
per-check summary.

**Acceptance criteria:**
- File exists and is executable
- Accepts `--workspace <path>` flag to target a specific Rust workspace
- Accepts `--scope unit|clippy|all` flag
- Accepts `--coverage` flag to enable `cargo tarpaulin`
- Outputs `[PASS]` or `[FAIL]` prefix for each check
- Exits 0 only when all checks pass
- Exits 1 with summary when one or more checks fail
- On a non-compiling workspace: runs `cargo check` first; marks all downstream checks as `[SKIP]`; exits 1

---

## Workstream E — Agent Persona

### T11-12 — Create `agents/rust-qa-runner.yaml`

**Workstream:** E
**Depends on:** T11-11
**Skill consultation:** Activate `persona-creator` before starting (§7.6)

**Description:**
Headless agent that accepts a Rust workspace path and a scope (unit / clippy / all); runs
`run_checks.sh`; returns a structured report with sections: Test Results, Clippy Findings,
Format Issues, Coverage, Unsafe Usage, and Blocking Issues. Record disposition in
`specs/decisions.md` as DEC-023.

**Acceptance criteria:**
- `agents/rust-qa-runner.yaml` exists
- Input schema defines: `workspace_root`, `scope`
- Output schema defines: `test_results`, `clippy_findings`, `format_issues`, `coverage`, `unsafe_usage`, `blocking_issues`
- Agent constrains against destructive operations (no `cargo clean --release`, no file deletion)
- `scripts/validate_agent.py` exits 0

---

## Workstream F — Eval Infrastructure

### T11-13 — Create `rust-qa/evals/evals.json`

**Workstream:** F
**Depends on:** T11-01

**Description:**
6 execution-quality eval prompts covering: (1) write unit tests for a Rust module using AAA
pattern, (2) configure clippy with strict settings, (3) add criterion benchmarks,
(4) set up property-based tests with proptest, (5) configure pre-commit hooks for Rust,
(6) interpret a clippy warning output and apply the suggested fix.

**Acceptance criteria:**
- File exists and is valid JSON
- Contains exactly 6 prompt entries
- All 6 required scenarios covered
- `./scripts/ci-validate.sh` (or grader) exits 0 for all 6 eval entries

---

### T11-14 — Create `rust-qa/evals/train.json`

**Workstream:** F
**Depends on:** T11-01

**Description:**
Trigger-training eval set (≥ 20 entries) for the `rust-qa` skill.

**Acceptance criteria:**
- File exists and is valid JSON
- Contains ≥ 20 entries

---

### T11-15 — Copy eval-viewer into `rust-qa/eval-viewer/`

**Workstream:** F
**Depends on:** —

**Description:**
Copy the shared eval-viewer pattern from `scripts/eval-viewer/` into `rust-qa/eval-viewer/`.

**Acceptance criteria:**
- `rust-qa/eval-viewer/` directory exists
- Contains the same files as `scripts/eval-viewer/`

---

### T11-16 — Create `rust-qa/scripts/validate_skill.py`

**Workstream:** F
**Depends on:** T11-01

**Description:**
Per-skill validation wrapper matching the pattern in `sdd-docs/scripts/validate_skill.py`.

**Acceptance criteria:**
- File exists
- `python3 rust-qa/scripts/validate_skill.py` exits 0

---

### T11-17 — Update `scripts/ci-validate.sh` to include `rust-qa`

**Workstream:** F
**Depends on:** T11-16

**Description:**
Add `rust-qa` to the eval validation pass in `scripts/ci-validate.sh`.

**Acceptance criteria:**
- `grep 'rust-qa' scripts/ci-validate.sh` returns a match
- `./scripts/ci-validate.sh` exits 0 after the update

---

## Workstream G — SDD Docs & Phase Close

### T11-18 — Update SDD docs and spec-index

**Workstream:** G
**Depends on:** T11-01 through T11-17

**Description:**
Update all SDD documentation to reflect Phase 11 completion:
- `specs/spec-index.md` — add SPEC-058 through SPEC-062
- `specs/decisions.md` — add DEC-023 (rust-qa-runner disposition)
- `specs/risk-register.md` — add R-13 and R-14
- `specs/validation.md` — update with Phase 11 validation gates
- `specs/phases/phase-10/` — confirm snapshot is complete
- `specs/phases/README.md` — confirm Phase 10 row and frozen snapshot entry
- Rotate root `tasks.md` and `validation.md` — replace with fresh stubs for Phase 12

**Acceptance criteria:**
- `specs/spec-index.md` contains SPEC-058 through SPEC-062
- `specs/decisions.md` contains DEC-023
- `specs/risk-register.md` contains R-13 and R-14
- `specs/validation.md` reflects Phase 11 validation gates
- `specs/phases/phase-10/` contains `plan.md`, `tasks.md`, `validation.md`, `notes.md`
- `specs/phases/README.md` has a row for Phase 10 marked frozen
- Root `tasks.md` is rotated to a Phase 12 stub (Phase 11 content archived)
- Root `validation.md` is rotated to a Phase 12 stub (Phase 11 content archived)

---

### T11-19 — Cut Release `v1.11.0`

**Workstream:** G
**Depends on:** T11-18

**Description:**
Cut the v1.11.0 release following the standard release workflow:
- Run `scripts/sync-skill-versions.sh` to propagate `"1.11.0"` to all managed skill frontmatter
- Update `VERSION` file to `1.11.0`
- Update `CHANGELOG.md` with Phase 11 entries
- Create and push git tag `v1.11.0`
- Publish GitHub release with release notes

**Acceptance criteria:**
- `git tag --list v1.11.0` returns `v1.11.0`
- GitHub release `v1.11.0` is published with release notes
- `cat VERSION` returns `1.11.0`
- `rust-qa/SKILL.md` frontmatter shows `version: "1.11.0"` after sync
