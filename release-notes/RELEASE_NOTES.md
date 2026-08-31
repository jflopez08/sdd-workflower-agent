## [v1.9.0] - 2026-09-03

### Added
- **`quick-commit/SKILL.md`** — full rewrite to support any branch with dynamic branch auto-detection (`git branch --show-current`) and an advisory confirmation gate for protected branch patterns (`main`, `master`, `develop`) (T9-01, DEC-021).
- **`quick-commit/references/branch-strategy.md`** — documents safe-to-push-direct vs. PR-required branch patterns; explains the advisory-warning design from DEC-021; clarifies that remote branch protection is the authoritative gate (T9-02).
- **`quick-commit/references/conventional-commits.md`** — complete conventional commit type/scope reference, breaking-change syntax, multi-line body rules, and 10 annotated examples (T9-03).
- **`quick-commit/references/subagent-guide.md`** — delegation contract for `quick-commit-agent`: when to spawn, context to pass, expected output schema (T9-06).
- **`quick-commit/templates/commit-message.md`** — fill-in-the-blank commit message template with inline field annotations and pointer to the full conventional-commits reference (T9-04).
- **`quick-commit/scripts/validate_commit.py`** — cross-platform stdlib-only conventional commit message validator; exits non-zero on type/length violations; advisory-only for unknown scopes (T9-05, SPEC-050, R-08).
- **`quick-commit/scripts/validate_skill.py`** — per-skill validation wrapper matching the project-wide pattern; validates evals.json and train.json for `quick-commit` (T9-10).
- **`quick-commit/evals/evals.json`** — 6 execution-quality eval prompts covering feature-branch happy path, main-branch advisory, advisory decline, validation failure, non-fast-forward push rejection, and partial staging (T9-07).
- **`quick-commit/evals/train.json`** — 20+ trigger-training entries covering direct invocations and task-adjacent phrasings for `quick-commit` activation (T9-08).
- **`quick-commit/eval-viewer/`** — interactive eval result viewer copied from `scripts/eval-viewer/` with path references updated for `quick-commit/evals/` (T9-09).
- **`agents/quick-commit-agent.yaml`** — headless `quick-commit-agent` persona: accepts branch, staged file list, and change summary; generates a conventional commit message; runs `git commit` and `git push`; returns a structured result; refuses main/master pushes unless `confirmed_main_push: true` is set (T9-06, SPEC-051, DEC-022).

### Changed
- **`scripts/ci-validate.sh`** — `quick-commit` added to the skill eval validation loop so it participates in the CI eval gate (T9-11).
- **`specs/spec-index.md`** — SPEC-048–SPEC-052 registered covering the `quick-commit` rewrite, reference files, templates, `validate_commit.py`, `quick-commit-agent`, and eval infrastructure (T9-12).
- **`specs/decisions.md`** — DEC-021 (advisory warning design for protected branches) and DEC-022 (`quick-commit-agent` disposition: Go) recorded (T9-12).
- **`specs/risk-register.md`** — R-08 (scope validation advisory-only) and R-09 (protected-branch advisory vs. hard-stop) recorded with mitigations verified (T9-12).
- **`install.sh`** and **`install.ps1`** — `quick-commit` eval infrastructure files added to both install scripts so the full skill bundle is included in fresh installs and upgrades (T9-11).
