## [v1.13.0] - 2026-09-03

### Added
- **`git-workflows/SKILL.md`** — rewritten to ≤ 500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.13.0"` (T13-01).
- **`git-workflows/reference/branching.md`** — branching strategies, naming conventions, branch lifecycle, and merge vs rebase guidance (T13-02).
- **`git-workflows/reference/commits.md`** — Conventional Commits specification, commit hygiene rules, interactive rebase patterns, and signing conventions (T13-03).
- **`git-workflows/reference/pull-requests.md`** — PR lifecycle, review etiquette, description templates, merge strategy selection, and CI gate requirements (T13-04).
- **`git-workflows/reference/troubleshooting.md`** — common Git failure modes with diagnosis steps and recovery commands (T13-05).
- **`git-workflows/templates/commit-message.txt`**, **`git-workflows/templates/pr-description.md`**, **`git-workflows/templates/.gitmessage`** — reusable commit message and PR description templates (T13-06).
- **`git-workflows/scripts/setup_hooks.sh`** — idempotent Git hook installer; backs up existing hooks before overwriting; supports `--dry-run` and `--force` flags (T13-07).
- **`git-workflows/scripts/validate_commit.sh`** — Conventional Commits linter for commit-msg hook; supports `--advisory` flag to warn without blocking (T13-08).
- **`git-workflows/scripts/clean_branches.sh`** — prunes merged local and remote branches with dry-run and force modes (T13-09).
- **`agents/git-workflows-runner.yaml`** — headless `git-workflows-runner` agent persona for local Git operations; hard boundary excludes all GitHub-remote tools (T13-10, DEC-025).
- **`agents/gh-workflows-runner.yaml`** — headless `gh-workflows-runner` agent persona for GitHub remote operations (PR creation, review, merge, release); local Git tools excluded (T13-11, DEC-025).
- **`git-workflows/evals/evals.json`** — 6 execution-quality eval prompts covering branching strategy, Conventional Commits, PR lifecycle, rebase, hook setup, and branch cleanup (T13-12).
- **`git-workflows/evals/train.json`** — ≥ 20 trigger-training entries for `git-workflows` skill activation (T13-12).
- **`git-workflows/eval-viewer/`** — interactive eval result viewer copied from `scripts/eval-viewer/` with path references updated for `git-workflows/evals/` (T13-13).
- **`git-workflows/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `git-workflows` (T13-13).

### Changed
- **`quick-commit/SKILL.md`** — cross-references added to `git-workflows` shared assets (commit templates, hook scripts) replacing duplicated inline content (T13-14).
- **`quick-commit/templates/commit-message.md`** — updated to reference `git-workflows/templates/commit-message.txt` as canonical upstream source (T13-16).
- **`quick-commit/references/subagent-guide.md`** — updated with E1/E2 agent delegation patterns using `git-workflows-runner` and `gh-workflows-runner` (T13-17).
- **`quick-commit/scripts/validate_commit.py`** — aligned with `git-workflows/scripts/validate_commit.sh`: same Conventional Commits rules, same `--advisory` flag, same exit code contract (T13-15).
- **`scripts/ci-validate.sh`** — `git-workflows` added to the skill eval validation loop (T13-13).
- **`specs/spec-index.md`** — SPEC-068 through SPEC-076 registered covering Phase 13 deliverables: `git-workflows` SKILL.md rewrite, reference files, templates, scripts, agent personas, and eval infrastructure (T13-18).
- **`specs/decisions.md`** — DEC-025 (`git-workflows` local-vs-remote agent boundary) recorded (T13-18).
- **`specs/risk-register.md`** — R-17 (hook file overwrite), R-18 (`validate_commit.sh` blocking non-CC commits), and R-19 (Python/shell validator divergence) recorded with mitigations (T13-18).
- **`specs/validation.md`** — Phase 13 validation gates documented (T13-18).
- **`specs/tasks.md`** and **`specs/validation.md`** — rotated to Phase 14 stubs; Phase 13 tasks archived to `specs/phases/phase-13/` (T13-19).

