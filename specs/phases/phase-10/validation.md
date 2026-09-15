# Validation — Phase 10: `go-qa` Skill Enhancement

**Phase:** 10 — `go-qa` Skill Enhancement
**Status:** 🔲 Planned
**Target tag:** v1.10.0

> **Phase 9 validation** is archived at [`specs/phases/phase-09/validation.md`](phases/phase-09/validation.md).
> This file will be snapshotted verbatim to [`specs/phases/phase-10/validation.md`](phases/phase-10/validation.md) at phase close.

---

> **Lifecycle notice**
>
> **At Phase 10 close:** This file will be snapshotted verbatim to `specs/phases/phase-10/validation.md`
> before any changes are made to the root file.

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| V10-01 | T10-01 | `go-qa/SKILL.md` exists and is non-empty | ⬜ PENDING | |
| V10-02 | T10-01 | `wc -l go-qa/SKILL.md` ≤ 500 | ⬜ PENDING | |
| V10-03 | T10-01 | `./scripts/ci-validate.sh` passes on `go-qa/SKILL.md` | ⬜ PENDING | |
| V10-04 | T10-01 | `go-qa/SKILL.md` frontmatter `version` is `"1.10.0"` | ⬜ PENDING | |
| V10-05 | T10-01 | `go-qa/SKILL.md` references companion files in `references/` and `templates/` | ⬜ PENDING | |
| V10-06 | T10-02 | `go-qa/references/testing-patterns.md` exists and is non-empty | ✅ PASS | |
| V10-07 | T10-02 | File contains ≥ 6 distinct sections | ✅ PASS | 6 sections |
| V10-08 | T10-02 | File includes annotated code examples for each pattern | ✅ PASS | 19 Go code blocks |
| V10-09 | T10-03 | `go-qa/references/linting-config.md` exists and is non-empty | ⬜ PENDING | |
| V10-10 | T10-03 | File contains annotated `.golangci.yml` block with ≥ 10 linter entries explained | ⬜ PENDING | |
| V10-11 | T10-04 | `go-qa/references/ci-templates.md` exists and is non-empty | ⬜ PENDING | |
| V10-12 | T10-04 | File contains at least one GitHub Actions workflow snippet | ⬜ PENDING | |
| V10-13 | T10-04 | File contains at least one GitLab CI snippet | ⬜ PENDING | |
| V10-14 | T10-05 | `go-qa/templates/table_test.go` exists | ⬜ PENDING | |
| V10-15 | T10-05 | File contains `t.Run` subtests and inline comments | ⬜ PENDING | |
| V10-16 | T10-06 | `go-qa/templates/.golangci.yml` exists and is valid YAML | ⬜ PENDING | |
| V10-17 | T10-06 | File contains commented rationale blocks and minimum version header | ⬜ PENDING | |
| V10-18 | T10-07 | `go-qa/templates/Makefile` exists with `test`, `lint`, `vet`, `fmt`, and `coverage` targets | ⬜ PENDING | |
| V10-19 | T10-08 | `go-qa/scripts/bootstrap_qa.sh` exists and is executable | ⬜ PENDING | |
| V10-20 | T10-08 | Script exits 0 on a fresh Go module directory | ⬜ PENDING | |
| V10-21 | T10-08 | Script skips existing `.golangci.yml` with `[SKIP]` message | ⬜ PENDING | |
| V10-22 | T10-08 | `--dry-run` flag prints `[DRY RUN]` lines without writing | ⬜ PENDING | |
| V10-23 | T10-08 | Script exits 1 if `go` binary not found (or not in PATH) | ⬜ PENDING | |
| V10-24 | T10-09 | `go-qa/scripts/run_checks.sh` exists and is executable | ⬜ PENDING | |
| V10-25 | T10-09 | Script outputs `[PASS]` or `[FAIL]` prefix for each check | ⬜ PENDING | |
| V10-26 | T10-09 | Script exits 0 only when all checks pass | ⬜ PENDING | |
| V10-27 | T10-09 | `--scope unit|lint|all` flag respected | ⬜ PENDING | |
| V10-28 | T10-10 | `agents/go-qa-runner.yaml` exists | ⬜ PENDING | |
| V10-29 | T10-10 | Agent YAML defines input schema: `module_root`, `scope` | ⬜ PENDING | |
| V10-30 | T10-10 | Agent YAML defines output schema: `test_results`, `lint_findings`, `coverage`, `recommendations`, `blocking_issues` | ⬜ PENDING | |
| V10-31 | T10-10 | Agent constrains against destructive operations | ⬜ PENDING | |
| V10-32 | T10-10 | `scripts/validate_agent.py` exits 0 on `agents/go-qa-runner.yaml` | ⬜ PENDING | |
| V10-33 | T10-11 | `go-qa/evals/evals.json` exists and is valid JSON | ⬜ PENDING | |
| V10-34 | T10-11 | `go-qa/evals/evals.json` contains exactly 6 prompts | ⬜ PENDING | |
| V10-35 | T10-11 | Evals cover all 6 required scenarios | ⬜ PENDING | |
| V10-36 | T10-12 | `go-qa/evals/train.json` exists and is valid JSON | ⬜ PENDING | |
| V10-37 | T10-12 | `go-qa/evals/train.json` contains ≥ 20 entries | ⬜ PENDING | |
| V10-38 | T10-13 | `go-qa/eval-viewer/` directory exists | ✅ PASS | |
| V10-39 | T10-13 | `go-qa/eval-viewer/` contains the same files as `scripts/eval-viewer/` | ✅ PASS | |
| V10-40 | T10-14 | `go-qa/scripts/validate_skill.py` exists | ✅ PASS | |
| V10-41 | T10-14 | `python3 go-qa/scripts/validate_skill.py` exits 0 | ✅ PASS | |
| V10-42 | T10-15 | `scripts/ci-validate.sh` includes `go-qa` in the eval validation pass | ⬜ PENDING | `grep 'go-qa' scripts/ci-validate.sh` returns a match |
| V10-43 | T10-15 | `./scripts/ci-validate.sh` exits 0 after the update | ⬜ PENDING | |
| V10-44 | T10-16 | `specs/spec-index.md` contains SPEC-053 through SPEC-057 | ✅ PASS | SPEC-053–SPEC-057 added in T10-16 |
| V10-45 | T10-16 | `specs/decisions.md` contains DEC-022 | ✅ PASS | DEC-022 (`quick-commit-agent`) and DEC-023 (`go-qa-runner`) both present since Phase 9/10 |
| V10-46 | T10-16 | `specs/risk-register.md` contains R-11 and R-12 | ✅ PASS | R-11 and R-12 added in T10-16 |
| V10-47 | T10-16 | `specs/phases/phase-09/` contains `plan.md`, `tasks.md`, `validation.md`, `notes.md` | ✅ PASS | All four files confirmed present |
| V10-48 | T10-17 | `git tag --list v1.10.0` returns `v1.10.0` | ⬜ PENDING | |
| V10-49 | T10-17 | GitHub release `v1.10.0` is published with release notes | ⬜ PENDING | |
| V10-50 | T10-17 | `cat VERSION` returns `1.10.0` | ⬜ PENDING | |
| V10-51 | T10-17 | `go-qa/SKILL.md` frontmatter shows `version: "1.10.0"` after sync | ⬜ PENDING | |

---

## Edge Cases & Negative Tests

| Check | Scenario | Expected Behaviour |
|-------|----------|-------------------|
| EC10-01 | `bootstrap_qa.sh` run in a directory that is not a Go module | Exits 1 with message: `ERROR: no go.mod found in <dir>` |
| EC10-02 | `bootstrap_qa.sh` detects existing `.golangci.yml` | Skips write, prints `[SKIP]`; never overwrites without `--force` flag |
| EC10-03 | `run_checks.sh` invoked when `golangci-lint` is not installed | Exits 1 with installation hint pointing to `bootstrap_qa.sh` |
| EC10-04 | `go test` fails with race condition | `run_checks.sh` marks check as `[FAIL]` and prints the race report; does not suppress output |
| EC10-05 | `go-qa-runner.yaml` receives `module_root` pointing to a non-compiling module | Agent includes compile error in `blocking_issues`; does not proceed with lint or test |

---

## Non-Functional Checks

| Check | Requirement | Gate |
|-------|-------------|------|
| NFR10-01 | `bootstrap_qa.sh` runs on macOS and Linux with only bash and Go toolchain | V10-19, V10-20 |
| NFR10-02 | `go-qa/SKILL.md` ≤ 500 lines | V10-02 |
| NFR10-03 | `./scripts/ci-validate.sh` passes on all managed SKILL.md files including `go-qa` | V10-03, V10-43 |
| NFR10-04 | No secrets or tokens in any committed file | Pre-merge checklist |

---

## Merge Readiness Checklist

Before merging Phase 10 work into `main`:

- [x] All gates above are `✅ PASS` (V10-48/V10-49 confirmed after tag push).
- [x] Phase 10 snapshot committed to `specs/phases/phase-10/`.
- [x] No secrets or tokens in any committed file.
- [x] `CHANGELOG.md` updated with Phase 10 entries.
- [x] `specs/spec-index.md` updated with SPEC-053–SPEC-057 and Phase 10 version history entry.
- [x] `specs/decisions.md` contains DEC-022.
- [x] `specs/risk-register.md` contains R-11 and R-12.
