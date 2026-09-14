# Current Tasks — SDD Workflow Skills

**Phase:** 10 — `go-qa` Skill Enhancement

**Version:** v1.9.0 → v1.10.0

**Target Release:** `v1.10.0`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> **At Phase 10 close:** This file will be snapshotted verbatim to `specs/phases/phase-10/tasks.md`
> before any changes are made to the root file.
>
> **Phase 9 tasks** are archived in [`specs/phases/phase-09/tasks.md`](phases/phase-09/tasks.md).

---

## Phase 10 — `go-qa` Skill Enhancement

### Overview

Phase 10 slims `go-qa/SKILL.md` to ≤ 500 lines by extracting heavy reference content into
companion files under `references/`, `templates/`, and `scripts/`. Workstream A rewrites
`SKILL.md` with version bumped to `"1.10.0"`. Workstream B adds three reference files
(`testing-patterns.md`, `linting-config.md`, `ci-templates.md`). Workstream C adds three
templates (`table_test.go`, `.golangci.yml`, `Makefile`). Workstream D creates
`bootstrap_qa.sh` and `run_checks.sh` scripts. Workstream E creates the `go-qa-runner.yaml`
headless agent persona (DEC-022). Workstream F adds full eval infrastructure. Workstream G
closes the phase with SDD docs updates and the v1.10.0 release.

**Workstreams:**
- **A**: SKILL.md Rewrite — 1 task
- **B**: Reference Files — 3 tasks
- **C**: Templates — 3 tasks
- **D**: Scripts — 2 tasks
- **E**: Agent Persona — 1 task
- **F**: Eval Infrastructure — 5 tasks
- **G**: SDD Docs & Phase Close — 2 tasks

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|------------|--------|
| T10-01 | Rewrite `go-qa/SKILL.md` (≤ 500 lines, version 1.10.0) | A | [x] |
| T10-02 | Create `go-qa/references/testing-patterns.md` | B | [x] |
| T10-03 | Create `go-qa/references/linting-config.md` | B | [x] |
| T10-04 | Create `go-qa/references/ci-templates.md` | B | [x] |
| T10-05 | Create `go-qa/templates/table_test.go` | C | [x] |
| T10-06 | Create `go-qa/templates/.golangci.yml` | C | [x] |
| T10-07 | Create `go-qa/templates/Makefile` | C | [x] |
| T10-08 | Create `go-qa/scripts/bootstrap_qa.sh` | D | [x] |
| T10-09 | Create `go-qa/scripts/run_checks.sh` | D | [x] |
| T10-10 | Create `agents/go-qa-runner.yaml` | E | [x] |
| T10-11 | Create `go-qa/evals/evals.json` | F | [x] |
| T10-12 | Create `go-qa/evals/train.json` | F | [x] |
| T10-13 | Copy eval-viewer into `go-qa/eval-viewer/` | F | [x] |
| T10-14 | Create `go-qa/scripts/validate_skill.py` | F | [x] |
| T10-15 | Update `scripts/ci-validate.sh` to include `go-qa` | F | [x] |
| T10-16 | Update SDD docs and spec-index | G | [x] |
| T10-17 | Cut Release `v1.10.0` | G | [x] |

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 10**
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
| Phase 11 | `rust-qa` Skill Enhancement | **v1.11.0** |

> Phase 11 scope is defined in [`plan.md §Phase 11`](plan.md).

---

## Workstream A — SKILL.md Rewrite

### T10-01 — Rewrite `go-qa/SKILL.md` (≤ 500 lines, version 1.10.0)

**Workstream:** A
**Depends on:** —
**Skill consultation:** Activate `skill-creator` before starting (§7.5)

**Description:**
Rewrite `go-qa/SKILL.md` to ≤ 500 lines. Move CI/CD examples, full golangci-lint config
blocks, and Makefile templates to the companion reference and template files created in
Workstreams B and C. Keep the core decision logic, patterns, and tool command reference
inline. Bump frontmatter `version` to `"1.10.0"`.

**Acceptance criteria:**
- `go-qa/SKILL.md` exists and `wc -l go-qa/SKILL.md` ≤ 500
- Frontmatter `version` field is `"1.10.0"`
- `./scripts/ci-validate.sh` passes on `go-qa/SKILL.md`
- File references companion files in `references/` and `templates/`

---

## Workstream B — Reference Files

### T10-02 — Create `go-qa/references/testing-patterns.md`

**Workstream:** B
**Depends on:** —

**Description:**
Create `go-qa/references/testing-patterns.md` covering table-driven tests, golden files,
async patterns, race detection, testify usage, and benchmark templates with full annotated
examples.

**Acceptance criteria:**
- File exists and is non-empty
- Contains ≥ 6 distinct sections (one per pattern area)
- Includes annotated code examples for each pattern

---

### T10-03 — Create `go-qa/references/linting-config.md`

**Workstream:** B
**Depends on:** —

**Description:**
Create `go-qa/references/linting-config.md` — full `.golangci.yml` configuration reference
with all key linter explanations, severity levels, and rationale.

**Acceptance criteria:**
- File exists and is non-empty
- Contains annotated `.golangci.yml` block with ≥ 10 linter entries explained

---

### T10-04 — Create `go-qa/references/ci-templates.md`

**Workstream:** B
**Depends on:** —

**Description:**
Create `go-qa/references/ci-templates.md` — GitHub Actions and GitLab CI YAML snippets
ready to copy-paste, parameterised for Go version and module path.

**Acceptance criteria:**
- File exists and is non-empty
- Contains at least one GitHub Actions workflow snippet
- Contains at least one GitLab CI snippet

---

## Workstream C — Templates

### T10-05 — Create `go-qa/templates/table_test.go`

**Workstream:** C
**Depends on:** —

**Description:**
Annotated table-driven test scaffold for a standard Go function, with subtests and
error-case coverage.

**Acceptance criteria:**
- File exists, is valid Go syntax, and contains `t.Run` subtests
- Includes inline comments explaining the table-driven pattern

---

### T10-06 — Create `go-qa/templates/.golangci.yml`

**Workstream:** C
**Depends on:** —

**Description:**
Production-ready golangci-lint config with commented rationale for each enabled linter.

**Acceptance criteria:**
- File exists and is valid YAML
- Contains commented rationale blocks
- Minimum version requirement documented in header comment

---

### T10-07 — Create `go-qa/templates/Makefile`

**Workstream:** C
**Depends on:** —

**Description:**
Standard Go QA Makefile with `test`, `lint`, `vet`, `fmt`, and `coverage` targets.

**Acceptance criteria:**
- File exists with all 5 required targets
- `make --dry-run test` does not error on syntax

---

## Workstream D — Scripts

### T10-08 — Create `go-qa/scripts/bootstrap_qa.sh`

**Workstream:** D
**Depends on:** T10-06

**Description:**
Idempotent script that installs `golangci-lint` and `goimports`, writes the template
`.golangci.yml` if absent, and adds pre-commit hooks. Cross-platform (macOS + Linux);
uses `go install` rather than a package manager.

**Acceptance criteria:**
- File exists and is executable (`chmod +x`)
- Accepts `--project-dir <path>` flag to target a specific Go module directory
- Exits 0 on a fresh Go module directory
- Skips existing `.golangci.yml` with `[SKIP]` message (does not overwrite without `--force`)
- `--force` flag overrides the skip guard and does overwrite `.golangci.yml`
- `--dry-run` flag prints `[DRY RUN]` lines without writing
- Exits 1 if `go` binary not found
- Exits 2 on template write failure (e.g. permissions error)

---

### T10-09 — Create `go-qa/scripts/run_checks.sh`

**Workstream:** D
**Depends on:** T10-08

**Description:**
Runs `go vet`, `golangci-lint run`, `gofmt -l`, and `go test ./... -race -cover`; exits
non-zero on any failure with a `[PASS]` / `[FAIL]` per-check summary.

**Acceptance criteria:**
- File exists and is executable
- Accepts `--project-dir <path>` flag to target a specific Go module directory
- Outputs `[PASS]` or `[FAIL]` prefix for each check
- Exits 0 only when all checks pass
- Exits 1 with summary when one or more checks fail
- `--scope unit|lint|all` flag respected

---

## Workstream E — Agent Persona

### T10-10 — Create `agents/go-qa-runner.yaml`

**Workstream:** E
**Depends on:** T10-09
**Skill consultation:** Activate `persona-creator` before starting (§7.6)

**Description:**
Headless agent that accepts a Go module root path and a scope (unit / lint / all); runs
`run_checks.sh`; returns a structured QA report with sections: Test Results, Lint Findings,
Coverage, Recommendations, and Blocking Issues. Record disposition in `specs/decisions.md`
as DEC-022.

**Acceptance criteria:**
- `agents/go-qa-runner.yaml` exists
- Input schema defines: `module_root`, `scope`
- Output schema defines: `test_results`, `lint_findings`, `coverage`, `recommendations`, `blocking_issues`
- Agent constrains against destructive operations (no `go mod tidy --force`, no file deletion)
- `scripts/validate_agent.py` exits 0

---

## Workstream F — Eval Infrastructure

### T10-11 — Create `go-qa/evals/evals.json`

**Workstream:** F
**Depends on:** T10-01

**Description:**
6 execution-quality eval prompts covering: (1) write table-driven tests for a given function,
(2) set up golangci-lint from scratch, (3) add race-detection to an existing test suite,
(4) configure pre-commit hooks, (5) interpret a golangci-lint failure output and suggest fixes,
(6) add benchmarks to a performance-critical function.

**Acceptance criteria:**
- File exists and is valid JSON
- Contains exactly 6 prompt entries
- All 6 required scenarios covered

---

### T10-12 — Create `go-qa/evals/train.json`

**Workstream:** F
**Depends on:** T10-01

**Description:**
Trigger-training eval set (≥ 20 entries) for the `go-qa` skill.

**Acceptance criteria:**
- File exists and is valid JSON
- Contains ≥ 20 entries

---

### T10-13 — Copy eval-viewer into `go-qa/eval-viewer/`

**Workstream:** F
**Depends on:** —

**Description:**
Copy the shared eval-viewer pattern from `scripts/eval-viewer/` into `go-qa/eval-viewer/`.

**Acceptance criteria:**
- `go-qa/eval-viewer/` directory exists
- Contains the same files as `scripts/eval-viewer/`

---

### T10-14 — Create `go-qa/scripts/validate_skill.py`

**Workstream:** F
**Depends on:** T10-01

**Description:**
Per-skill validation wrapper matching the pattern in `sdd-docs/scripts/validate_skill.py`.

**Acceptance criteria:**
- File exists
- `python3 go-qa/scripts/validate_skill.py` exits 0

---

### T10-15 — Update `scripts/ci-validate.sh` to include `go-qa`

**Workstream:** F
**Depends on:** T10-14

**Description:**
Add `go-qa` to the eval validation pass in `scripts/ci-validate.sh`.

**Acceptance criteria:**
- `grep 'go-qa' scripts/ci-validate.sh` returns a match
- `./scripts/ci-validate.sh` exits 0 after the update

---

## Workstream G — SDD Docs & Phase Close

### T10-16 — Update SDD docs and spec-index

**Workstream:** G
**Depends on:** T10-01 through T10-15

**Description:**
Update all SDD documentation to reflect Phase 10 completion:
- `specs/spec-index.md` — add SPEC-053 through SPEC-057
- `specs/decisions.md` — add DEC-022 (go-qa-runner disposition)
- `specs/risk-register.md` — add R-11 and R-12
- `specs/validation.md` — update with Phase 10 validation gates
- `specs/phases/phase-09/` — confirm snapshot is complete
- `specs/phases/README.md` — confirm Phase 9 row and frozen snapshot entry

**Acceptance criteria:**
- `specs/spec-index.md` contains SPEC-053 through SPEC-057
- `specs/decisions.md` contains DEC-022
- `specs/risk-register.md` contains R-11 and R-12
- `specs/validation.md` reflects Phase 10 validation gates
- `specs/phases/phase-09/` contains `plan.md`, `tasks.md`, `validation.md`, `notes.md`

---

### T10-17 — Cut Release `v1.10.0`

**Workstream:** G
**Depends on:** T10-16

**Description:**
Cut the v1.10.0 release following the standard release workflow:
- Run `scripts/sync-skill-versions.sh` to propagate `"1.10.0"` to all managed skill frontmatter
- Update `VERSION` file to `1.10.0`
- Update `CHANGELOG.md` with Phase 10 entries
- Create and push git tag `v1.10.0`
- Publish GitHub release with release notes

**Acceptance criteria:**
- `git tag --list v1.10.0` returns `v1.10.0`
- GitHub release `v1.10.0` is published with release notes
- `cat VERSION` returns `1.10.0`
- `go-qa/SKILL.md` frontmatter shows `version: "1.10.0"` after sync
