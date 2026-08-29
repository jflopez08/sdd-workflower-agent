# Validation — Phase 7: CHANGELOG Format Enforcement & Release Skill Eval Infrastructure

**Phase:** 7 — CHANGELOG Format Enforcement & Release Skill Eval Infrastructure
**Status:** ✅ Complete
**Target tag:** v1.7.0

> **Phase 6 validation** is archived at [`specs/phases/phase-06/validation.md`](../phase-06/validation.md).

---

> **Lifecycle notice**
>
> This file is a frozen snapshot of `specs/validation.md` as of Phase 7 close.
> It will not be modified after this point.

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| V7-01 | T7-01 | `release-prepare/references/changelog-format.md` exists and is non-empty | ✅ PASS | |
| V7-02 | T7-01 | All six allowed section headings documented | ✅ PASS | |
| V7-03 | T7-01 | Version heading pattern (`## [vX.Y.Z] - YYYY-MM-DD`) documented | ✅ PASS | |
| V7-04 | T7-01 | Conforming and non-conforming examples present | ✅ PASS | |
| V7-05 | T7-02 | `scripts/validate-changelog.sh` exists and is executable | ✅ PASS | |
| V7-06 | T7-02 | Script passes with a conforming `RELEASE_NOTES.md` | ✅ PASS | |
| V7-07 | T7-02 | Script exits non-zero on a non-conforming file | ✅ PASS | |
| V7-08 | T7-03 | `cleanup.sh` calls `validate-changelog.sh` before prepending | ✅ PASS | |
| V7-09 | T7-03 | Malformed release notes cause `cleanup.sh` to exit non-zero | ✅ PASS | |
| V7-10 | T7-04 | `release-prepare/SKILL.md` references `references/changelog-format.md` | ✅ PASS | |
| V7-11 | T7-04 | `release-prepare/SKILL.md` includes `validate-changelog.sh` in pre-publish checklist | ✅ PASS | |
| V7-12 | T7-04 | `wc -l release-prepare/SKILL.md` ≤ 500 | ✅ PASS | |
| V7-13 | T7-05 | `release-prepare/evals/evals.json` exists and is valid JSON with 6 prompts | ✅ PASS | |
| V7-14 | T7-06 | `release-prepare/evals/train.json` exists with ≥ 20 entries | ✅ PASS | |
| V7-15 | T7-07 | `release-publish/evals/evals.json` exists and is valid JSON with 6 prompts | ✅ PASS | |
| V7-16 | T7-08 | `release-publish/evals/train.json` exists with ≥ 20 entries | ✅ PASS | |
| V7-17 | T7-09 | `release-run/evals/evals.json` exists and is valid JSON with 6 prompts | ✅ PASS | |
| V7-18 | T7-10 | `release-run/evals/train.json` exists with ≥ 20 entries | ✅ PASS | |
| V7-19 | T7-11 | `release-prepare/eval-viewer/`, `release-publish/eval-viewer/`, `release-run/eval-viewer/` all exist | ✅ PASS | |
| V7-20 | T7-11 | Copy vs. symlink decision documented in `specs/decisions.md` | ✅ PASS | |
| V7-21 | T7-12 | `release-prepare/scripts/validate_skill.py` exists and runs without error | ✅ PASS | |
| V7-22 | T7-12 | `release-publish/scripts/validate_skill.py` exists and runs without error | ✅ PASS | |
| V7-23 | T7-12 | `release-run/scripts/validate_skill.py` exists and runs without error | ✅ PASS | |
| V7-24 | T7-13 | `scripts/ci-validate.sh` includes all three release skill directories | ✅ PASS | |
| V7-25 | T7-13 | `scripts/ci-validate.sh` exits 0 | ✅ PASS | |
| V7-26 | T7-14 | `release-prepare/references/testing-workflow.md` exists and is non-empty | ✅ PASS | |
| V7-27 | T7-15 | `release-prepare/references/eval-schemas.md` exists and is non-empty | ✅ PASS | |
| V7-28 | T7-16 | `release-publish/references/testing-workflow.md` exists and is non-empty | ✅ PASS | |
| V7-29 | T7-17 | `release-publish/references/eval-schemas.md` exists and is non-empty | ✅ PASS | |
| V7-30 | T7-18 | `release-run/references/testing-workflow.md` exists and is non-empty | ✅ PASS | |
| V7-31 | T7-19 | `release-run/references/eval-schemas.md` exists and is non-empty | ✅ PASS | |
| V7-32 | T7-20 | `specs/spec-index.md` contains SPEC-038 through SPEC-042 | ✅ PASS | |
| V7-33 | T7-20 | `specs/spec-index.md` version history contains Phase 7 baseline entry | ✅ PASS | |
| V7-34 | T7-21 | `git tag --list v1.7.0` returns `v1.7.0` | ✅ PASS | |
| V7-35 | T7-21 | GitHub release `v1.7.0` is published with release notes | ✅ PASS | |

---

## Merge Readiness Checklist

- [x] All gates above are `✅ PASS`.
- [x] Phase 7 snapshot committed to `specs/phases/phase-07/`.
- [x] No secrets or tokens in any committed file.
- [x] `CHANGELOG.md` updated.
- [x] `specs/spec-index.md` updated with SPEC-038–042 and version history entry.
