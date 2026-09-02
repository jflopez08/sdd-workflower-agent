## [v1.11.0] - 2026-09-03

### Added
- **`rust-qa/SKILL.md`** — rewritten to ≤ 500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.11.0"` (T11-01).
- **`rust-qa/references/testing-patterns.md`** — unit, integration, doc, async, mocking, and property-based test patterns with annotated examples (T11-02).
- **`rust-qa/references/linting-config.md`** — full `clippy.toml` and `rustfmt.toml` configuration reference with rationale and known false-positive workarounds (T11-03).
- **`rust-qa/references/ci-templates.md`** — GitHub Actions and GitLab CI YAML snippets for `cargo test`, `cargo clippy`, `cargo fmt --check`, and Criterion benchmark runs (T11-04).
- **`rust-qa/references/unsafe-guidelines.md`** — when `unsafe` is justified, required `// SAFETY:` comment conventions, ownership invariant documentation, and audit checklist (T11-05).
- **`rust-qa/templates/unit_test.rs`** — annotated unit test scaffold with AAA pattern and `#[cfg(test)]` block (T11-06).
- **`rust-qa/templates/clippy.toml`** — opinionated Clippy configuration with commented rationale for each lint (T11-07).
- **`rust-qa/templates/rustfmt.toml`** — opinionated rustfmt configuration with commented rationale (T11-08).
- **`rust-qa/templates/criterion_bench.rs`** — Criterion benchmark scaffold with `black_box` and throughput measurement (T11-09).
- **`rust-qa/scripts/bootstrap_qa.sh`** — idempotent setup script that installs `clippy` and `rustfmt` via `rustup`, writes template configs if absent, and configures pre-commit hooks; supports `--dry-run`, `--force`, and `--workspace` flags (T11-10).
- **`rust-qa/scripts/run_checks.sh`** — runs `cargo fmt --check`, `cargo clippy -D warnings`, `cargo test`, and optional `cargo tarpaulin`; outputs `[PASS]`/`[FAIL]` per-check summary; supports `--scope unit|clippy|all` and `--coverage` flags (T11-11).
- **`agents/rust-qa-runner.yaml`** — headless `rust-qa-runner` agent persona: accepts a Rust workspace path and scope, runs `run_checks.sh`, and returns a structured report covering test results, clippy findings, format issues, coverage, unsafe usage, and blocking issues (T11-12, DEC-023).
- **`rust-qa/evals/evals.json`** — 6 execution-quality eval prompts covering AAA unit tests, Clippy config, Criterion benchmarks, proptest property-based tests, pre-commit hooks, and clippy warning remediation (T11-13).
- **`rust-qa/evals/train.json`** — ≥ 20 trigger-training entries for `rust-qa` skill activation (T11-14).
- **`rust-qa/eval-viewer/`** — interactive eval result viewer copied from `scripts/eval-viewer/` with path references updated for `rust-qa/evals/` (T11-15).
- **`rust-qa/scripts/validate_skill.py`** — per-skill validation wrapper matching the project-wide pattern; validates `evals.json` and `train.json` for `rust-qa` (T11-16).

### Changed
- **`scripts/ci-validate.sh`** — `rust-qa` added to the skill eval validation loop so it participates in the CI eval gate (T11-17).
- **`specs/spec-index.md`** — SPEC-058 through SPEC-062 registered covering Phase 11 deliverables: `rust-qa` SKILL.md rewrite, reference files, templates, scripts, and the `rust-qa-runner` agent (T11-18).
- **`specs/decisions.md`** — DEC-023 (`rust-qa-runner` disposition: Rust) recorded (T11-18).
- **`specs/risk-register.md`** — R-13 and R-14 recorded with mitigations (T11-18).
- **`specs/validation.md`** — Phase 11 validation gates documented (T11-18).
- **`specs/tasks.md`** and **`specs/validation.md`** — rotated to Phase 12 stubs; Phase 11 tasks archived to `specs/phases/phase-11/` (T11-18).
