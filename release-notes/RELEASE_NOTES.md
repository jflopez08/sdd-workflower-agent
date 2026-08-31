## [v1.8.0] - 2026-08-31

### Added
- **`agents/release-changelog-validator.yaml`** — subagent persona for validating `RELEASE_NOTES.md` format against `changelog-format.md`; activated by `release-prepare` (T8-02).
- **`agents/release-qa-reviewer.yaml`** — subagent persona for post-publish QA checks (tag visible on GitHub, `CHANGELOG.md` updated, install scripts reference new version); activated by `release-run` (T8-02).
- **`release-prepare/references/subagent-guide.md`** — delegation contract for `release-changelog-validator`: when to spawn, context to pass, expected output schema (T8-02).
- **`release-run/references/subagent-guide.md`** — delegation contract for `release-qa-reviewer`: when to spawn, context to pass, expected output schema (T8-02).
- **`sdd-populate-tasks/SKILL.md`** — new skill that reads a completed `## Phase N` section from `specs/plan.md` and generates a fully populated `specs/tasks.md` task list with IDs, steps, validation blocks, expected file changes, and dependency fields (T8-04).
- **`sdd-populate-tasks/references/quick-reference.md`** — decomposition algorithm reference for the `sdd-populate-tasks` skill (T8-05).
- **`sdd-populate-tasks/evals/evals.json`** — 6 execution-quality eval prompts covering the full `sdd-populate-tasks` workflow (T8-06).
- **`sdd-populate-tasks/evals/train.json`** — trigger-training eval set for `sdd-populate-tasks` skill activation (T8-07).
- **`specs/phases/phase-06/`** — restored missing Phase 6 snapshot (originally produced at the v1.6.0 tag) (T8-00 / chore).

### Changed
- **`install.sh`** and **`install.ps1`** — `sdd-populate-tasks` added to both install scripts so the skill is included in fresh installs and upgrades (T8-08).
- **`docs/INSTALL.md`** — skill count and skill table updated to include `sdd-populate-tasks` (T8-09).
- **`specs/decisions.md`** — DEC-020 disposition table added recording Go verdicts for `release-changelog-validator` and `release-qa-reviewer`, and Deferred for `release-notes-formatter`, with supporting evidence from Phase 7 eval runs (T8-01).
- **`specs/new-skill-candidates.md`** — Phase 8 re-evaluation results recorded for `sdd-eval-runner` (Deferred), `sdd-review-pr` (Deferred), and `sdd-risk-update` (Deferred); evidence notes added for all three (T8-10–T8-13).
- **`specs/spec-index.md`** — SPEC-043–SPEC-047 registered covering Phase 8 deliverables: `sdd-populate-tasks` skill, persona agents, `release-prepare` and `release-run` subagent guides, and Phase 8 candidate re-evaluations (T8-14).
