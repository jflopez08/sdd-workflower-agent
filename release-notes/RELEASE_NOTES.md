## [v1.7.0] - 2026-08-28

### Added
- **`release-prepare/references/changelog-format.md`** — canonical Keep a Changelog format reference, used by `validate-changelog.sh` and as an authoritative guide for release notes authors (T7-01).
- **`scripts/validate-changelog.sh`** — validates `release-notes/RELEASE_NOTES.md` for correct Keep a Changelog structure before prepending to `CHANGELOG.md`; called automatically by `cleanup.sh` (T7-02).
- **`release-prepare/evals/evals.json`** — 6 execution-quality eval prompts covering the full release-prepare workflow (T7-05).
- **`release-prepare/evals/train.json`** — trigger-training eval set for release-prepare skill activation (T7-06).
- **`release-publish/evals/evals.json`** — 6 execution-quality eval prompts covering the full release-publish workflow (T7-07).
- **`release-publish/evals/train.json`** — trigger-training eval set for release-publish skill activation (T7-08).
- **`release-run/evals/evals.json`** — 6 execution-quality eval prompts covering the full release-run orchestration workflow (T7-09).
- **`release-run/evals/train.json`** — trigger-training eval set for release-run skill activation (T7-10).
- **`*/eval-viewer/`** — interactive eval result viewer added to all three release skill directories (`release-prepare/`, `release-publish/`, `release-run/`) (T7-11).
- **`*/scripts/validate_skill.py`** — skill validation script added to all three release skill directories (T7-12).
- **`release-prepare/references/testing-workflow.md`** — eval testing workflow reference for release-prepare (T7-14).
- **`release-prepare/references/eval-schemas.md`** — eval schema reference for release-prepare (T7-15).
- **`release-publish/references/testing-workflow.md`** — eval testing workflow reference for release-publish (T7-16).
- **`release-publish/references/eval-schemas.md`** — eval schema reference for release-publish (T7-17).
- **`release-run/references/testing-workflow.md`** — eval testing workflow reference for release-run (T7-18).
- **`release-run/references/eval-schemas.md`** — eval schema reference for release-run (T7-19).
- **`specs/spec-index.md`** — SPEC-038–SPEC-042 registered covering eval infrastructure and CHANGELOG format enforcement (T7-20).

### Changed
- **`scripts/cleanup.sh`** — now calls `validate-changelog.sh` as a pre-flight check before prepending `release-notes/RELEASE_NOTES.md` to `CHANGELOG.md`; aborts with a non-zero exit code if validation fails (T7-03).
- **`release-prepare/SKILL.md`** — `## Format Requirements` section added documenting the mandatory Keep a Changelog structure, valid section headings, and linking to `changelog-format.md` (T7-04).
- **`scripts/ci-validate.sh`** — structure validation extended to cover all three release skill directories (`release-prepare/`, `release-publish/`, `release-run/`), including their `evals/`, `eval-viewer/`, and `scripts/` sub-directories (T7-13).
