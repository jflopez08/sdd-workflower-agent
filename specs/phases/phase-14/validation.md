# Validation — Phase 14: `task-run` Skill Enhancement

**Phase:** 14 — `task-run` Skill Enhancement
**Status:** ✅ Complete
**Target tag:** v1.14.0

> **Phase 13 validation** is archived at [`specs/phases/phase-13/validation.md`](phases/phase-13/validation.md).
> This file is the frozen Phase 14 validation snapshot.

---

> **Snapshot note**
>
> This document records the evidence available when Phase 14 closed. Root validation documents
> have been rotated forward to Phase 15.

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| G14-01 | `task-run/SKILL.md` ≤ 500 lines | ✅ Required | ✅ PASS | `wc -l task-run/SKILL.md` → 190 |
| G14-02 | `task-run/SKILL.md` passes `./scripts/ci-validate.sh` | ✅ Required | ✅ PASS | `./scripts/ci-validate.sh` exits 0 |
| G14-03 | Companion Skills section present in `task-run/SKILL.md` | ✅ Required | ✅ PASS | `grep -i "Companion Skills" task-run/SKILL.md` |
| G14-04 | Frontmatter `metadata.version` = `"1.14.0"` in `task-run/SKILL.md` | ✅ Required | ✅ PASS | `grep 'version:.*1.14.0' task-run/SKILL.md` |
| G14-05 | `task-run/references/pipeline-overview.md` exists | ✅ Required | ✅ PASS | `test -f task-run/references/pipeline-overview.md` |
| G14-06 | `task-run/references/companion-skills.md` exists | ✅ Required | ✅ PASS | `test -f task-run/references/companion-skills.md` |
| G14-07 | `task-run/references/verify-phase-guide.md` exists | ✅ Required | ✅ PASS | `test -f task-run/references/verify-phase-guide.md` |
| G14-08 | `task-run/references/troubleshooting.md` exists | ✅ Required | ✅ PASS | `test -f task-run/references/troubleshooting.md` |
| G14-09 | `task-run/templates/confirmation-pause.md` exists | ✅ Required | ✅ PASS | `test -f task-run/templates/confirmation-pause.md` |
| G14-10 | `task-run/templates/final-report.md` exists | ✅ Required | ✅ PASS | `test -f task-run/templates/final-report.md` |
| G14-11 | DEC-028 recorded in `specs/decisions.md` | ✅ Required | ✅ PASS | `grep "DEC-028" specs/decisions.md` |
| G14-12 | `task-run/evals/evals.json` contains exactly 6 prompts | ✅ Required | ✅ PASS | `python3` JSON check → 6 |
| G14-13 | `task-run/evals/train.json` contains ≥ 20 entries | ✅ Required | ✅ PASS | `python3` JSON check → 30 |
| G14-14 | `task-run/eval-viewer/` directory exists | ✅ Required | ✅ PASS | `test -d task-run/eval-viewer` |
| G14-15 | `task-run/scripts/validate_skill.py` exists and compiles | ✅ Required | ✅ PASS | `python3 -m py_compile` and wrapper → pass |
| G14-16 | `scripts/ci-validate.sh` includes `task-run` | ✅ Required | ✅ PASS | `grep "task-run" scripts/ci-validate.sh` |
| G14-17 | `agents/task-run-orchestrator.yaml` exists and validates (if DEC-028 = go) | ⚠️ Conditional | N/A | DEC-028 is no-go; no orchestrator is required |
| G14-18 | SPEC-075 – SPEC-079 updated to `Implemented` in `specs/spec-index.md` | ✅ Required | ✅ PASS | 5 matching rows in `specs/spec-index.md` |
| G14-19 | `specs/phases/phase-13/` snapshot committed | ✅ Required | ✅ PASS | `test -d specs/phases/phase-13` and required files present |
| G14-20 | `CHANGELOG.md` updated with Phase 14 entries | ✅ Required | ✅ PASS | Manual review of `CHANGELOG.md` |
| G14-21 | `v1.14.0` tag published and GitHub release visible | ✅ Required | ✅ PASS | Tag and published release verified |

---

## Non-Functional Checks

| Check | Required | Result | Notes |
|-------|----------|--------|-------|
| No secrets or API tokens in any committed file | ✅ Required | ✅ PASS | Manual pattern review of `task-run/`; no credentials or tokens found |
| All new Markdown files are valid UTF-8 | ✅ Required | ✅ PASS | `file task-run/references/*.md task-run/templates/*.md` → UTF-8 text |
| Line counts for reference files are ≤ 300 lines each | ⚠️ Advisory | ✅ PASS | `wc -l task-run/references/*.md` → each file ≤ 300 lines |

---

## Edge Case & Negative Tests

| Test | Task | Result | Notes |
|------|------|--------|-------|
| Skill triggers correctly on "run T14-01" but not on "run my unit tests" | T14-11 | ✅ PASS | Positive and negative examples verified in `train.json` |
| `evals.json` prompt 3: model aborts when user says "no" at Confirmation Pause | T14-10 | ✅ PASS | Prompt 3 expectations require stopping before commit, push, or PR |
| `evals.json` prompt 5: model blocks pipeline when dependency task is incomplete | T14-10 | ✅ PASS | Prompt 5 expectations require stopping before branch creation or edits |
| `task-run/SKILL.md` does not duplicate content already in reference files | T14-01 | ✅ PASS | Manual review confirms procedural detail is delegated to references |

---

## Merge Readiness Checklist

Before merging Phase 14 work into `main`:

- [x] All **Required** gates above are `✅ PASS`.
- [x] Conditional gate G14-17 is marked `N/A` because DEC-028 is no-go.
- [x] Phase 14 snapshot committed to `specs/phases/phase-14/`.
- [x] No secrets or tokens in any committed file.
- [x] `CHANGELOG.md` updated with Phase 14 entries.
- [x] `specs/spec-index.md` updated with SPEC-075 – SPEC-079 set to `Implemented`.
- [x] `specs/decisions.md` contains DEC-028.
- [x] `./scripts/ci-validate.sh` exits 0 with `task-run` included.
