# Phase 11 Plan Snapshot — `rust-qa` Skill Enhancement

> **Snapshot:** This is a point-in-time copy of the Phase 11 section from `specs/plan.md`,
> taken at phase close (T11-18). The full living roadmap is at [`specs/plan.md`](../../plan.md).

---

## Phase 11 — `rust-qa` Skill Enhancement

**Target Release:** v1.11.0
**Status:** ✅ Complete
**Depends On:** Phase 10 complete (v1.10.0 released)

### Objectives

- Slim `rust-qa/SKILL.md` to ≤ 500 lines by extracting heavy reference content into companion
  files under `references/`, `templates/`, and `scripts/`.
- Provide Rust-specific scaffolding for clippy, rustfmt, criterion, and proptest.
- Introduce a headless `rust-qa-runner` agent persona for CI-quality reporting.
- Add eval infrastructure so `rust-qa` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Rewrite `rust-qa/SKILL.md` (activate `skill-creator` first — §7.5) to ≤ 500 lines.
  Move full clippy config blocks, CI YAML, criterion benchmark templates, and unsafe-code
  guidelines into reference files. Version bumped to `"1.11.0"` in frontmatter; run
  `scripts/sync-skill-versions.sh` at release time.

#### Workstream B — Reference Files

- **B1** — `rust-qa/references/testing-patterns.md` — unit tests, integration tests, doc tests,
  async testing, property-based tests with proptest, and test fixture helpers with full examples.
- **B2** — `rust-qa/references/linting-config.md` — full `clippy.toml` and `rustfmt.toml`
  reference with rationale; common clippy lint categories and known false-positive workarounds.
- **B3** — `rust-qa/references/ci-templates.md` — GitHub Actions and GitLab CI templates for
  `cargo test`, `cargo clippy`, `cargo fmt --check`, and criterion benchmark runs.
- **B4** — `rust-qa/references/unsafe-guidelines.md` — when unsafe is justified, required safety
  comments, ownership invariant documentation, and audit checklist.

#### Workstream C — Templates

- **C1** — `rust-qa/templates/unit_test.rs` — annotated unit test module stub with AAA pattern,
  error testing, and `#[cfg(test)]` block.
- **C2** — `rust-qa/templates/clippy.toml` — opinionated clippy config with commented rationale.
- **C3** — `rust-qa/templates/rustfmt.toml` — opinionated rustfmt config.
- **C4** — `rust-qa/templates/criterion_bench.rs` — criterion benchmark scaffold with
  `black_box` usage and throughput measurement example.

#### Workstream D — Scripts

- **D1** — `rust-qa/scripts/bootstrap_qa.sh` — idempotent script that ensures `clippy` and
  `rustfmt` are installed via `rustup component add`, writes template config files if absent,
  and configures pre-commit hooks. Must be cross-platform (macOS + Linux).
- **D2** — `rust-qa/scripts/run_checks.sh` — runs `cargo fmt --check`, `cargo clippy -- -D warnings`,
  `cargo test`, and optionally `cargo tarpaulin` for coverage; exits non-zero on any failure
  with a per-check summary.

#### Workstream E — Agent Persona

- **E1** — `agents/rust-qa-runner.yaml` — headless agent that accepts a Rust workspace path
  and a scope (unit / clippy / all); runs `run_checks.sh`; returns a structured report with
  sections: Test Results, Clippy Findings, Format Issues, Coverage, Unsafe Usage, and Blocking
  Issues. Activate `persona-creator` skill before authoring (§7.6). Agent disposition recorded
  in `specs/decisions.md` as DEC-024.

#### Workstream F — Eval Infrastructure

- **F1** — `rust-qa/evals/evals.json` — 6 execution-quality eval prompts.
- **F2** — `rust-qa/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **F3** — `rust-qa/eval-viewer/` — copy shared eval-viewer pattern.
- **F4** — `rust-qa/scripts/validate_skill.py` — per-skill validation wrapper.
- **F5** — Update `scripts/ci-validate.sh` to include `rust-qa` in the eval pass.

#### Workstream G — SDD Docs Phase 11

- Update `specs/spec-index.md` with SPEC-058–SPEC-062.
- Update `specs/tasks.md` with Phase 11 tasks.
- Update `specs/validation.md` with Phase 11 validation gates.
- Update `specs/decisions.md` with DEC-024 (rust-qa-runner disposition).
- Update `specs/risk-register.md` with risks R-13 and R-14.
- Snapshot Phase 11 → `specs/phases/phase-11/` and rotate root files.
- Cut `v1.11.0` release.

### Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-13 | `clippy.toml` template uses lint rules not available in older toolchain | M | M | Template header documents minimum Rust version; `bootstrap_qa.sh` checks toolchain |
| R-14 | `rust-qa-runner` invoked against a non-compiling workspace | M | M | `run_checks.sh` runs `cargo check` pre-flight; agent schema includes `blocking_issues` |

### Exit Criteria

- [x] `rust-qa/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [x] `rust-qa/references/testing-patterns.md`, `linting-config.md`, `ci-templates.md`, and `unsafe-guidelines.md` exist.
- [x] `rust-qa/templates/unit_test.rs`, `clippy.toml`, `rustfmt.toml`, and `criterion_bench.rs` exist.
- [x] `rust-qa/scripts/bootstrap_qa.sh` exits 0 on a fresh Rust workspace and skips existing configs.
- [x] `rust-qa/scripts/run_checks.sh` exits 0 on a passing workspace and non-zero on failures.
- [x] `agents/rust-qa-runner.yaml` exists and passes `scripts/validate_agent.py`.
- [x] `rust-qa/evals/evals.json` contains 6 prompts and all pass the grader.
- [x] `rust-qa/evals/train.json` contains ≥ 20 entries.
- [x] `scripts/ci-validate.sh` includes `rust-qa` in its eval pass.
- [x] `specs/decisions.md` contains DEC-024.
- [x] `specs/risk-register.md` contains R-13 and R-14.
- [x] `specs/spec-index.md` updated with SPEC-058–SPEC-062.
- [ ] `v1.11.0` tag published and GitHub release visible. ← Completed in T11-19
