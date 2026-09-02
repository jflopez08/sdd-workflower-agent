# Validation — Phase 11: `rust-qa` Skill Enhancement

**Phase:** 11 — `rust-qa` Skill Enhancement
**Status:** 🔲 Planned
**Target tag:** v1.11.0

> **Phase 10 validation** is archived at [`specs/phases/phase-10/validation.md`](phases/phase-10/validation.md).
> This file will be snapshotted verbatim to [`specs/phases/phase-11/validation.md`](phases/phase-11/validation.md) at phase close.

---

> **Lifecycle notice**
>
> **At Phase 11 close:** This file will be snapshotted verbatim to `specs/phases/phase-11/validation.md`
> before any changes are made to the root file.

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| V11-01 | T11-01 | `rust-qa/SKILL.md` exists and is non-empty | ✅ PASS | 450 lines |
| V11-02 | T11-01 | `wc -l rust-qa/SKILL.md` ≤ 500 | ✅ PASS | 450 lines |
| V11-03 | T11-01 | `./scripts/ci-validate.sh` passes on `rust-qa/SKILL.md` | ✅ PASS | `validate-skill.sh rust-qa` → PASS |
| V11-04 | T11-01 | `rust-qa/SKILL.md` frontmatter `version` is `"1.11.0"` | ✅ PASS | |
| V11-05 | T11-01 | `rust-qa/SKILL.md` references companion files in `references/` and `templates/` | ✅ PASS | 8 companion refs in header |
| V11-06 | T11-02 | `rust-qa/references/testing-patterns.md` exists and is non-empty | ⬜ PENDING | |
| V11-07 | T11-02 | File contains ≥ 6 distinct sections | ⬜ PENDING | |
| V11-08 | T11-02 | File includes annotated code examples for each pattern | ⬜ PENDING | |
| V11-09 | T11-03 | `rust-qa/references/linting-config.md` exists and is non-empty | ⬜ PENDING | |
| V11-10 | T11-03 | File contains annotated `clippy.toml` block with ≥ 10 lint entries explained | ⬜ PENDING | |
| V11-11 | T11-03 | File contains annotated `rustfmt.toml` block | ⬜ PENDING | |
| V11-12 | T11-04 | `rust-qa/references/ci-templates.md` exists and is non-empty | ⬜ PENDING | |
| V11-13 | T11-04 | File contains at least one GitHub Actions workflow snippet | ⬜ PENDING | |
| V11-14 | T11-04 | File contains at least one GitLab CI snippet | ⬜ PENDING | |
| V11-15 | T11-05 | `rust-qa/references/unsafe-guidelines.md` exists and is non-empty | ⬜ PENDING | |
| V11-16 | T11-05 | File contains safety comment examples using `// SAFETY:` convention | ⬜ PENDING | |
| V11-17 | T11-05 | File includes an audit checklist with ≥ 5 items | ⬜ PENDING | |
| V11-18 | T11-06 | `rust-qa/templates/unit_test.rs` exists and contains `#[cfg(test)]` block | ⬜ PENDING | |
| V11-19 | T11-06 | File contains AAA pattern comments and error-case test example | ⬜ PENDING | |
| V11-20 | T11-07 | `rust-qa/templates/clippy.toml` exists and is valid TOML | ⬜ PENDING | |
| V11-21 | T11-07 | File contains commented rationale blocks and minimum Rust version header | ⬜ PENDING | |
| V11-22 | T11-08 | `rust-qa/templates/rustfmt.toml` exists and is valid TOML | ⬜ PENDING | |
| V11-23 | T11-08 | File contains commented rationale blocks | ⬜ PENDING | |
| V11-24 | T11-09 | `rust-qa/templates/criterion_bench.rs` exists with `criterion_group!` and `criterion_main!` | ⬜ PENDING | |
| V11-25 | T11-09 | File includes `black_box` usage and throughput measurement example | ⬜ PENDING | |
| V11-26 | T11-10 | `rust-qa/scripts/bootstrap_qa.sh` exists and is executable | ⬜ PENDING | |
| V11-27 | T11-10 | Script exits 0 when `rustup` is available and components are installed | ⬜ PENDING | |
| V11-28 | T11-10 | Script skips existing `clippy.toml`/`rustfmt.toml` with `[SKIP]` message | ⬜ PENDING | |
| V11-29 | T11-10 | `--dry-run` flag prints `[DRY RUN]` lines without writing | ⬜ PENDING | |
| V11-30 | T11-10 | Script exits 1 if `rustup` binary not found | ⬜ PENDING | |
| V11-31 | T11-11 | `rust-qa/scripts/run_checks.sh` exists and is executable | ⬜ PENDING | |
| V11-32 | T11-11 | Script outputs `[PASS]` or `[FAIL]` prefix for each check | ⬜ PENDING | |
| V11-33 | T11-11 | Script exits 0 only when all checks pass | ⬜ PENDING | |
| V11-34 | T11-11 | `--scope unit\|clippy\|all` flag respected | ⬜ PENDING | |
| V11-35 | T11-11 | `--coverage` flag enables `cargo tarpaulin` (or prints hint if not installed) | ⬜ PENDING | |
| V11-36 | T11-12 | `agents/rust-qa-runner.yaml` exists | ⬜ PENDING | |
| V11-37 | T11-12 | Agent YAML defines input schema: `workspace_root`, `scope` | ⬜ PENDING | |
| V11-38 | T11-12 | Agent YAML defines output schema: `test_results`, `clippy_findings`, `format_issues`, `coverage`, `unsafe_usage`, `blocking_issues` | ⬜ PENDING | |
| V11-39 | T11-12 | Agent constrains against destructive operations | ⬜ PENDING | |
| V11-40 | T11-12 | `scripts/validate_agent.py` exits 0 on `agents/rust-qa-runner.yaml` | ⬜ PENDING | |
| V11-41 | T11-13 | `rust-qa/evals/evals.json` exists and is valid JSON | ⬜ PENDING | |
| V11-42 | T11-13 | `rust-qa/evals/evals.json` contains exactly 6 prompts | ⬜ PENDING | |
| V11-43 | T11-13 | Evals cover all 6 required scenarios | ⬜ PENDING | |
| V11-44 | T11-14 | `rust-qa/evals/train.json` exists and is valid JSON | ⬜ PENDING | |
| V11-45 | T11-14 | `rust-qa/evals/train.json` contains ≥ 20 entries | ⬜ PENDING | |
| V11-46 | T11-15 | `rust-qa/eval-viewer/` directory exists | ⬜ PENDING | |
| V11-47 | T11-15 | `rust-qa/eval-viewer/` contains the same files as `scripts/eval-viewer/` | ⬜ PENDING | |
| V11-48 | T11-16 | `rust-qa/scripts/validate_skill.py` exists | ⬜ PENDING | |
| V11-49 | T11-16 | `python3 rust-qa/scripts/validate_skill.py` exits 0 | ⬜ PENDING | |
| V11-50 | T11-17 | `scripts/ci-validate.sh` includes `rust-qa` in the eval validation pass | ⬜ PENDING | `grep 'rust-qa' scripts/ci-validate.sh` returns a match |
| V11-51 | T11-17 | `./scripts/ci-validate.sh` exits 0 after the update | ⬜ PENDING | |
| V11-52 | T11-18 | `specs/spec-index.md` contains SPEC-058 through SPEC-062 | ⬜ PENDING | |
| V11-53 | T11-18 | `specs/decisions.md` contains DEC-023 | ⬜ PENDING | |
| V11-54 | T11-18 | `specs/risk-register.md` contains R-13 and R-14 | ⬜ PENDING | |
| V11-55 | T11-18 | `specs/phases/phase-10/` contains `plan.md`, `tasks.md`, `validation.md`, `notes.md` | ⬜ PENDING | |
| V11-56 | T11-19 | `git tag --list v1.11.0` returns `v1.11.0` | ⬜ PENDING | |
| V11-57 | T11-19 | GitHub release `v1.11.0` is published with release notes | ⬜ PENDING | |
| V11-58 | T11-19 | `cat VERSION` returns `1.11.0` | ⬜ PENDING | |
| V11-59 | T11-19 | `rust-qa/SKILL.md` frontmatter shows `version: "1.11.0"` after sync | ⬜ PENDING | |

---

## Edge Cases & Negative Tests

| Check | Scenario | Expected Behaviour |
|-------|----------|-------------------|
| EC11-01 | `bootstrap_qa.sh` run without `rustup` on PATH | Exits 1 with message: `ERROR: rustup not found; install from https://rustup.rs` |
| EC11-02 | `bootstrap_qa.sh` detects existing `clippy.toml` or `rustfmt.toml` | Skips write, prints `[SKIP]`; never overwrites without `--force` flag |
| EC11-03 | `run_checks.sh` run against a workspace that does not compile | Runs `cargo check` first; if it fails, marks all downstream checks as `[SKIP]` and exits 1 |
| EC11-04 | `cargo tarpaulin` not installed when `--coverage` is requested | Prints installation hint; skips coverage without failing the overall run |
| EC11-05 | `rust-qa-runner.yaml` receives `workspace_root` pointing to a non-compiling workspace | Agent includes compile error in `blocking_issues`; does not proceed with clippy or test |

---

## Non-Functional Checks

| Check | Requirement | Gate |
|-------|-------------|------|
| NFR11-01 | `bootstrap_qa.sh` runs on macOS and Linux with only bash and Rust toolchain | V11-26, V11-27 |
| NFR11-02 | `rust-qa/SKILL.md` ≤ 500 lines | V11-02 |
| NFR11-03 | `./scripts/ci-validate.sh` passes on all managed SKILL.md files including `rust-qa` | V11-03, V11-51 |
| NFR11-04 | No secrets or tokens in any committed file | Pre-merge checklist |

---

## Merge Readiness Checklist

Before merging Phase 11 work into `main`:

- [ ] All gates above are `✅ PASS` (V11-56/V11-57 confirmed after tag push).
- [ ] Phase 10 snapshot committed to `specs/phases/phase-10/`.
- [ ] No secrets or tokens in any committed file.
- [ ] `CHANGELOG.md` updated with Phase 11 entries.
- [ ] `specs/spec-index.md` updated with SPEC-058–SPEC-062 and Phase 11 version history entry.
- [ ] `specs/decisions.md` contains DEC-023.
- [ ] `specs/risk-register.md` contains R-13 and R-14.
