# Validation — Phase 14: `task-run` Skill Enhancement

**Phase:** 14 — `task-run` Skill Enhancement
**Status:** ✅ Complete
**Target tag:** v1.14.0

> **Phase 13 validation** is archived at [`specs/phases/phase-13/validation.md`](phases/phase-13/validation.md).
> This file will be snapshotted verbatim to [`specs/phases/phase-14/validation.md`](phases/phase-14/validation.md) at phase close.

---

> **Lifecycle notice**
>
> **At Phase 14 close:** This file will be snapshotted verbatim to `specs/phases/phase-14/validation.md`
> before any changes are made to the root file.

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| G14-01 | `task-run/SKILL.md` ≤ 500 lines | ✅ Required | 🔲 | `wc -l task-run/SKILL.md` → ≤ 500 |
| G14-02 | `task-run/SKILL.md` passes `./scripts/ci-validate.sh` | ✅ Required | 🔲 | `./scripts/ci-validate.sh` exits 0 |
| G14-03 | Companion Skills section present in `task-run/SKILL.md` | ✅ Required | 🔲 | `grep -i "Companion Skills" task-run/SKILL.md` |
| G14-04 | Frontmatter `metadata.version` = `"1.14.0"` in `task-run/SKILL.md` | ✅ Required | 🔲 | `grep 'version:.*1.14.0' task-run/SKILL.md` |
| G14-05 | `task-run/references/pipeline-overview.md` exists | ✅ Required | 🔲 | `test -f task-run/references/pipeline-overview.md` |
| G14-06 | `task-run/references/companion-skills.md` exists | ✅ Required | 🔲 | `test -f task-run/references/companion-skills.md` |
| G14-07 | `task-run/references/verify-phase-guide.md` exists | ✅ Required | 🔲 | `test -f task-run/references/verify-phase-guide.md` |
| G14-08 | `task-run/references/troubleshooting.md` exists | ✅ Required | 🔲 | `test -f task-run/references/troubleshooting.md` |
| G14-09 | `task-run/templates/confirmation-pause.md` exists | ✅ Required | 🔲 | `test -f task-run/templates/confirmation-pause.md` |
| G14-10 | `task-run/templates/final-report.md` exists | ✅ Required | 🔲 | `test -f task-run/templates/final-report.md` |
| G14-11 | DEC-028 recorded in `specs/decisions.md` | ✅ Required | 🔲 | `grep "DEC-028" specs/decisions.md` |
| G14-12 | `task-run/evals/evals.json` contains exactly 6 prompts | ✅ Required | 🔲 | `python -c "import json; d=json.load(open('task-run/evals/evals.json')); assert len(d)==6"` |
| G14-13 | `task-run/evals/train.json` contains ≥ 20 entries | ✅ Required | 🔲 | `python -c "import json; d=json.load(open('task-run/evals/train.json')); assert len(d)>=20"` |
| G14-14 | `task-run/eval-viewer/` directory exists | ✅ Required | 🔲 | `test -d task-run/eval-viewer` |
| G14-15 | `task-run/scripts/validate_skill.py` exists and compiles | ✅ Required | 🔲 | `python -m py_compile task-run/scripts/validate_skill.py` |
| G14-16 | `scripts/ci-validate.sh` includes `task-run` | ✅ Required | 🔲 | `grep "task-run" scripts/ci-validate.sh` |
| G14-17 | `agents/task-run-orchestrator.yaml` exists and validates (if DEC-028 = go) | ⚠️ Conditional | 🔲 | `python scripts/validate_agent.py agents/task-run-orchestrator.yaml` exits 0 |
| G14-18 | SPEC-075 – SPEC-079 updated to `Implemented` in `specs/spec-index.md` | ✅ Required | 🔲 | `grep "SPEC-07[5-9]" specs/spec-index.md \| grep "Implemented"` → 5 rows |
| G14-19 | `specs/phases/phase-13/` snapshot committed | ✅ Required | 🔲 | `test -d specs/phases/phase-13` |
| G14-20 | `CHANGELOG.md` updated with Phase 14 entries | ✅ Required | 🔲 | Manual review |
| G14-21 | `v1.14.0` tag published and GitHub release visible | ✅ Required | 🔲 | `git tag \| grep v1.14.0`; GitHub release page |

---

## Non-Functional Checks

| Check | Required | Result | Notes |
|-------|----------|--------|-------|
| No secrets or API tokens in any committed file | ✅ Required | 🔲 | `grep -r "sk-\|ghp_\|token" task-run/` returns nothing sensitive |
| All new Markdown files are valid UTF-8 | ✅ Required | 🔲 | `file task-run/references/*.md task-run/templates/*.md` → UTF-8 text |
| Line counts for reference files are ≤ 300 lines each | ⚠️ Advisory | 🔲 | `wc -l task-run/references/*.md` |

---

## Edge Case & Negative Tests

| Test | Task | Result | Notes |
|------|------|--------|-------|
| Skill triggers correctly on "run T14-01" but not on "run my unit tests" | T14-11 | 🔲 | Verified via `train.json` negative examples |
| `evals.json` prompt 3: model aborts when user says "no" at Confirmation Pause | T14-10 | 🔲 | Eval run via `validate_skill.py` |
| `evals.json` prompt 5: model blocks pipeline when dependency task is incomplete | T14-10 | 🔲 | Eval run via `validate_skill.py` |
| `task-run/SKILL.md` does not duplicate content already in reference files | T14-01 | 🔲 | Manual review for duplication |

---

## Merge Readiness Checklist

Before merging Phase 14 work into `main`:

- [ ] All **Required** gates above are `✅ PASS`.
- [ ] Conditional gate G14-17 is `✅ PASS` (if DEC-028 = go) or marked `N/A` (if DEC-028 = no-go).
- [ ] Phase 13 snapshot committed to `specs/phases/phase-13/`.
- [ ] No secrets or tokens in any committed file.
- [ ] `CHANGELOG.md` updated with Phase 14 entries.
- [ ] `specs/spec-index.md` updated with SPEC-075 – SPEC-079 set to `Implemented`.
- [ ] `specs/decisions.md` contains DEC-028.
- [ ] `./scripts/ci-validate.sh` exits 0 with `task-run` included.
