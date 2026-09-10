## [v1.18.0] - 2026-09-12

### Added
- **`task-verify/SKILL.md`** — rewritten to ≤500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.18.0"` (T18-13).
- **`task-verify/references/toolchain-detection.md`** — heuristics for identifying project test toolchains (Go, Rust, Python, JS/TS, Makefile, scripts) with fallback and ambiguity rules (T18-01).
- **`task-verify/references/parallel-verification.md`** — strategy and dispatch patterns for parallel subagent verification and fail-fast result aggregation (T18-02).
- **`task-verify/references/companion-skills.md`** — catalogue of seven companion skills and four runner personas with invocation triggers (T18-03).
- **`task-verify/references/troubleshooting.md`** — failure-recovery guidance covering six common verification failure patterns (T18-04).
- **`task-verify/templates/verification-report.md`** — standard markdown report template for summarizing task verification outcomes (T18-05).
- **`task-verify/evals/evals.json`** — 6 execution-quality eval prompts covering the full `task-verify` pipeline (T18-14).
- **`task-verify/evals/train.json`** — trigger-training eval set (≥ 20 entries) (T18-06).
- **`task-verify/eval-viewer/`** — local eval result viewer copied for `task-verify` (T18-07).
- **`task-verify/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `task-verify` (T18-08).
- **`specs/phases/phase-18/`** — Phase 18 snapshot: `plan.md`, `tasks.md`, `validation.md`, `notes.md` (T18-18).

### Changed
- **`scripts/ci-validate.sh`** — `task-verify` added to the skill eval validation loop so it participates in the CI eval gate (T18-16).
- **`specs/spec-index.md`** — SPEC-095 through SPEC-099 registered and marked Implemented covering Phase 18 deliverables (T18-17).
- **`specs/decisions.md`** — DEC-032 (`task-verify` persona reuse evaluation) recorded; T18-15 marked N/A (T18-10, T18-11).
