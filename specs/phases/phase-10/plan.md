# Phase 10 Plan Snapshot — `go-qa` Skill Enhancement

> This is a frozen snapshot of the Phase 10 section from `specs/plan.md` taken at phase close.
> Do not modify this file.

---

## Phase 10 — `go-qa` Skill Enhancement

**Target Release:** v1.10.0
**Status:** ✅ Complete
**Depends On:** Phase 9 complete (v1.9.0 released)

### Objectives

- Slim `go-qa/SKILL.md` to ≤ 500 lines by extracting heavy reference content into companion
  files under `references/`, `templates/`, and `scripts/`.
- Provide scaffolding scripts so an agent or user can bootstrap Go test and lint tooling
  without reading the full skill.
- Introduce a headless `go-qa-runner` agent persona that can be spawned to execute quality
  checks and return a structured report.
- Add eval infrastructure so `go-qa` participates in the CI eval gate alongside the release
  skills.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Rewrite `go-qa/SKILL.md` (activate `skill-creator` first — §7.5) to ≤ 500 lines.
  Move CI/CD examples, full golangci-lint config blocks, and Makefile templates to reference
  files. Keep the core decision logic, patterns, and tool command reference inline.
  Version bumped to `"1.10.0"` in frontmatter; run `scripts/sync-skill-versions.sh` at
  release time.

#### Workstream B — Reference Files

- **B1** — `go-qa/references/testing-patterns.md` — table-driven tests, golden files, async
  patterns, race detection, testify usage, and benchmark templates with full annotated examples.
- **B2** — `go-qa/references/linting-config.md` — full `.golangci.yml` configuration reference
  with all key linter explanations, severity levels, and rationale.
- **B3** — `go-qa/references/ci-templates.md` — GitHub Actions and GitLab CI YAML snippets
  ready to copy-paste; parameterised for Go version and module path.

#### Workstream C — Templates

- **C1** — `go-qa/templates/table_test.go` — annotated table-driven test scaffold for a
  standard Go function, with subtests and error-case coverage.
- **C2** — `go-qa/templates/.golangci.yml` — production-ready golangci-lint config with
  commented rationale for each enabled linter.
- **C3** — `go-qa/templates/Makefile` — standard Go QA Makefile with `test`, `lint`, `vet`,
  `fmt`, and `coverage` targets.

#### Workstream D — Scripts

- **D1** — `go-qa/scripts/bootstrap_qa.sh` — idempotent script that installs `golangci-lint`
  and `goimports`, writes the template `.golangci.yml` if absent, and adds pre-commit hooks.
  Must be cross-platform (macOS + Linux); uses `go install` rather than a package manager.
  ```
  bash go-qa/scripts/bootstrap_qa.sh [--project-dir <path>]
  ```
- **D2** — `go-qa/scripts/run_checks.sh` — runs `go vet`, `golangci-lint run`, `gofmt -l`,
  and `go test ./... -race -cover`; exits non-zero on any failure with a per-check summary.

#### Workstream E — Agent Persona

- **E1** — `agents/go-qa-runner.yaml` — headless agent that accepts a Go module root path
  and a scope (unit / lint / all); runs `run_checks.sh`; returns a structured QA report with
  sections: Test Results, Lint Findings, Coverage, Recommendations, and Blocking Issues.
  Activate `persona-creator` skill before authoring (§7.6). Agent disposition recorded in
  `specs/decisions.md` as DEC-022.

#### Workstream F — Eval Infrastructure

- **F1** — `go-qa/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) write table-driven tests for a given function, (2) set up golangci-lint from scratch,
  (3) add race-detection to an existing test suite, (4) configure pre-commit hooks,
  (5) interpret a golangci-lint failure output and suggest fixes,
  (6) add benchmarks to a performance-critical function.
- **F2** — `go-qa/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **F3** — `go-qa/eval-viewer/` — copy shared eval-viewer pattern.
- **F4** — `go-qa/scripts/validate_skill.py` — per-skill validation wrapper.
- **F5** — Update `scripts/ci-validate.sh` to include `go-qa` in the eval pass.

#### Workstream G — SDD Docs Phase 10

- Update `specs/spec-index.md` with SPEC-053–SPEC-057.
- Update `specs/tasks.md` with Phase 10 tasks.
- Update `specs/validation.md` with Phase 10 validation gates.
- Update `specs/decisions.md` with DEC-022 (go-qa-runner disposition).
- Update `specs/risk-register.md` with risks R-11 and R-12 (see Risks below).
- Snapshot Phase 9 → `specs/phases/phase-09/` and rotate root files.
- Cut `v1.10.0` release.

### Interfaces

#### `go-qa/scripts/bootstrap_qa.sh` Interface

```bash
# Usage
bash go-qa/scripts/bootstrap_qa.sh [--project-dir <path>] [--dry-run]

# Exit codes
0   Bootstrap complete (or already up-to-date)
1   Required toolchain missing (go not found)
2   Template write failed (permissions error)

# Dry-run output format
[DRY RUN] Would install: golangci-lint → $(go env GOPATH)/bin/golangci-lint
[DRY RUN] Would write: <project-dir>/.golangci.yml (template)
[SKIP] .golangci.yml already exists — not overwriting
```

#### `go-qa/scripts/run_checks.sh` Interface

```bash
# Usage
bash go-qa/scripts/run_checks.sh [--project-dir <path>] [--scope unit|lint|all]

# Exit codes
0   All checks passed
1   One or more checks failed — summary printed to stdout

# Output format
[PASS] go vet ./...
[FAIL] golangci-lint run: 3 issues found
[PASS] gofmt -l: no unformatted files
[FAIL] go test ./... -race: 1 test failed
```

### Failure Modes

| Scenario | Behaviour |
|----------|-----------|
| `bootstrap_qa.sh` run in a directory that is not a Go module | Exits 1 with message: `ERROR: no go.mod found in <dir>` |
| `bootstrap_qa.sh` detects existing `.golangci.yml` | Skips write, prints `[SKIP]`; never overwrites without `--force` flag |
| `run_checks.sh` invoked when `golangci-lint` is not installed | Exits 1 with installation hint pointing to `bootstrap_qa.sh` |
| `go test` fails with race condition | `run_checks.sh` marks check as `[FAIL]` and prints the race report; does not suppress output |

### Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-11 | `golangci-lint` version installed by `bootstrap_qa.sh` diverges from version assumed by template `.golangci.yml` | M | M | Script pins a minimum version via `--version` flag; template header documents the minimum version requirement |
| R-12 | `go-qa-runner` agent invoked against a module that does not compile | M | M | `run_checks.sh` runs `go build ./...` as a pre-flight check; agent schema includes a Blocking Issues section for compile errors |

### Non-Goals for Phase 10

- Do **not** add new linting rules beyond what golangci-lint already supports.
- Do **not** add fuzz testing support in this phase.
- Do **not** change the skill's frontmatter `name` field.

### Dependencies

- Phase 9 must be complete.
- `skill-creator` must be activated before modifying `go-qa/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring `agents/go-qa-runner.yaml` (§7.6).
- `scripts/ci-validate.sh` must be passing for `go-qa` before adding it to the CI eval gate.

### Exit Criteria

- [ ] `go-qa/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [ ] `go-qa/references/testing-patterns.md`, `linting-config.md`, and `ci-templates.md` exist.
- [ ] `go-qa/templates/table_test.go`, `.golangci.yml`, and `Makefile` exist.
- [ ] `go-qa/scripts/bootstrap_qa.sh` exits 0 on a fresh Go module and skips existing configs.
- [ ] `go-qa/scripts/run_checks.sh` exits 0 on a passing module and non-zero on failures.
- [ ] `agents/go-qa-runner.yaml` exists and passes `scripts/validate_agent.py`.
- [ ] `go-qa/evals/evals.json` contains 6 prompts and all pass the grader.
- [ ] `go-qa/evals/train.json` contains ≥ 20 entries.
- [ ] `scripts/ci-validate.sh` includes `go-qa` in its eval pass.
- [ ] `specs/decisions.md` contains DEC-022.
- [ ] `specs/risk-register.md` contains R-11 and R-12.
- [ ] `specs/spec-index.md` updated with SPEC-053–SPEC-057.
- [ ] `v1.10.0` tag published and GitHub release visible.
