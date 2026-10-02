# Validation — Phase 6: Release Skill Enhancement & Script Templates

**Phase:** 6 — Release Skill Enhancement & Script Templates
**Status:** ✅ Complete
**Target tag:** v1.6.0

> **Phase 5 validation** is archived at [`specs/phases/phase-05/validation.md`](phases/phase-05/validation.md).

---

> **Lifecycle notice**
>
> **At Phase 6 close:** This file will be snapshotted verbatim to `specs/phases/phase-06/validation.md`
> before any changes are made to the root file.

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| V6-01 | T6-01 | `release-prepare/references/script-reference.md` exists and is non-empty | [x] | 442 lines |
| V6-02 | T6-01 | All scripts in `scripts/` are documented in script-reference.md | [x] | All 9 scripts covered |
| V6-03 | T6-01 | Script presence matrix covers all five project types | [x] | Table present |
| V6-04 | T6-02 | `release-prepare/references/project-detection.md` exists and is non-empty | [x] | 221 lines |
| V6-05 | T6-02 | Detection signals documented for all five project types | [x] | All five types covered |
| V6-06 | T6-02 | Adaptation table covers all required columns | [x] | Table present |
| V6-07 | T6-03 | `release-prepare/SKILL.md` contains `PROJECT_TYPE` in Step 0 | [x] | 15 occurrences |
| V6-08 | T6-03 | `release-prepare/SKILL.md` contains `## References` section | [x] | Section present |
| V6-09 | T6-03 | `wc -l release-prepare/SKILL.md` ≤ 500 | [x] | 273 lines |
| V6-10 | T6-04 | `release-publish/references/script-reference.md` exists and is non-empty | [x] | |
| V6-11 | T6-04 | cleanup.sh section explicitly states it does NOT remove `dist/` or `release/` | [x] | |
| V6-12 | T6-04 | Execution path decision tree covers `release.sh` present and absent cases | [x] | |
| V6-13 | T6-05 | `release-publish/references/install-script-guide.md` exists and is non-empty | [x] | 182 lines |
| V6-14 | T6-05 | File documents both binary installer and file/skill installer patterns | [x] | Both patterns present |
| V6-15 | T6-05 | File explicitly states placement rule (root of repository) | [x] | Placement rule documented |
| V6-16 | T6-05 | Per-project-type adaptation table covers binary, skill-repo, and docs-only | [x] | Table present |
| V6-17 | T6-05 | "When no install scripts exist" section is present | [x] | Section present |
| V6-18 | T6-06 | `release-publish/SKILL.md` cleanup section does not claim `dist/`/`release/` removal | [x] | Corrected |
| V6-19 | T6-06 | `release-publish/SKILL.md` detects `install.sh`/`install.ps1` at root | [x] | 4 occurrences |
| V6-20 | T6-06 | `release-publish/SKILL.md` contains `## References` section | [x] | Section present |
| V6-21 | T6-06 | `wc -l release-publish/SKILL.md` ≤ 500 | [x] | 331 lines |
| V6-22 | T6-06 | No reference to `specs/release-scripts-conventions.md` in `release-publish/SKILL.md` | [x] | Not referenced |
| V6-23 | T6-07 | `release-run/references/script-reference.md` exists and is non-empty | [x] | 233 lines |
| V6-24 | T6-07 | File contains Phase 1 and Phase 2 subagent context templates | [x] | Both templates present |
| V6-25 | T6-07 | Context template includes `INSTALL_SH_PRESENT` and `INSTALL_PS1_PRESENT` fields | [x] | Fields present |
| V6-26 | T6-07 | All five project types covered in detection rules table | [x] | Table present |
| V6-27 | T6-08 | `release-run/SKILL.md` contains `PROJECT_TYPE` in Phase 0 section | [x] | 5 occurrences |
| V6-28 | T6-08 | `release-run/SKILL.md` Phase 0 checks for `install.sh`/`install.ps1` at root | [x] | Checks present |
| V6-29 | T6-08 | `release-run/SKILL.md` contains `## References` section | [x] | Section present |
| V6-30 | T6-08 | `wc -l release-run/SKILL.md` ≤ 500 | [x] | 241 lines |
| V6-31 | T6-09 | `specs/spec-index.md` contains SPEC-035, SPEC-036, SPEC-037 rows | [x] | 5 matches (rows + header) |
| V6-32 | T6-09 | `specs/spec-index.md` version history contains Phase 6 baseline entry | [x] | Entry present |
| V6-33 | T6-10 | `./scripts/ci-validate.sh` passes on all three updated SKILL.md files | [x] | 20/20 YAML, 3/3 structure |
| V6-34 | T6-10 | `git tag --list v1.6.0` returns `v1.6.0` | [x] | Tag v1.6.0 pushed |
| V6-35 | T6-10 | GitHub release `v1.6.0` is published with release notes | [x] | GitHub release published |

---

## Merge Readiness Checklist

Before merging Phase 6 work into `main`:

- [x] All gates above are `✅ PASS`.
- [x] Phase 6 snapshot committed to `specs/phases/phase-06/`.
- [x] No secrets or tokens in any committed file.
- [x] `CHANGELOG.md` updated.
- [x] `specs/spec-index.md` updated with SPEC-035–037 and v2.0 version history entry.
