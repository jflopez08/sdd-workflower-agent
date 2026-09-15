# Validation — Phase 15: `task-merge` Skill Enhancement

**Phase:** 15 — `task-merge` Skill Enhancement
**Status:** 🔲 Planned
**Target tag:** v1.15.0

> **Phase 14 validation** is archived at [`specs/phases/phase-14/validation.md`](phases/phase-14/validation.md).

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `task-merge/SKILL.md` exists and is ≤ 500 lines | T15-01 | ✅ Required | [ ] | `wc -l task-merge/SKILL.md \| awk '$1 <= 500'` |
| `task-merge/SKILL.md` passes CI validation | T15-01 | ✅ Required | [ ] | `./scripts/ci-validate.sh` exits 0 |
| Phase 4 Step 6 uses `git branch --list` before `git branch -d` | T15-02 | ✅ Required | [ ] | `grep -n "git branch --list" task-merge/SKILL.md` |
| `task-merge/references/review-checklist.md` exists | T15-03 | ✅ Required | [ ] | `test -f task-merge/references/review-checklist.md` |
| `task-merge/references/merge-strategies.md` exists | T15-04 | ✅ Required | [ ] | `test -f task-merge/references/merge-strategies.md` |
| `task-merge/references/companion-skills.md` exists | T15-05 | ✅ Required | [ ] | `test -f task-merge/references/companion-skills.md` |
| `task-merge/references/troubleshooting.md` exists | T15-06 | ✅ Required | [ ] | `test -f task-merge/references/troubleshooting.md` |
| `task-merge/templates/review-report.md` exists | T15-07 | ✅ Required | [ ] | `test -f task-merge/templates/review-report.md` |
| `task-merge/templates/final-report.md` exists | T15-08 | ✅ Required | [ ] | `test -f task-merge/templates/final-report.md` |
| Companion skills cross-references present in `task-merge/SKILL.md` | T15-01 | ✅ Required | [ ] | `grep -c "git-workflows\|github-cli\|qa-go\|qa-rust\|qa-python\|release-prepare\|release-publish" task-merge/SKILL.md \| awk '$1 >= 7'` |
| DEC-029 recorded in `specs/decisions.md` | T15-09 | ✅ Required | [ ] | `grep "DEC-029" specs/decisions.md` |
| `agents/task-merge-reviewer.yaml` exists (if DEC-029 warrants new persona) | T15-11 | ⚠️ Conditional | [ ] | `test -f agents/task-merge-reviewer.yaml` (skip if DEC-029 = no-new-persona) |
| `agents/task-merge-reviewer.yaml` passes `scripts/validate_agent.py` (if created) | T15-11 | ⚠️ Conditional | [ ] | `python scripts/validate_agent.py agents/task-merge-reviewer.yaml` (skip if not created) |
| `task-merge/evals/evals.json` contains exactly 6 prompts | T15-12 | ✅ Required | [ ] | `python -c "import json,sys; d=json.load(open('task-merge/evals/evals.json')); sys.exit(0 if len(d)==6 else 1)"` |
| `evals.json` includes local-branch-already-deleted scenario | T15-12 | ✅ Required | [ ] | `grep -i "already.deleted\|branch.*deleted\|deleted.*branch" task-merge/evals/evals.json` |
| `task-merge/evals/train.json` contains ≥ 20 entries | T15-13 | ✅ Required | [ ] | `python -c "import json,sys; d=json.load(open('task-merge/evals/train.json')); sys.exit(0 if len(d)>=20 else 1)"` |
| `scripts/ci-validate.sh` includes `task-merge` in eval pass | T15-14 | ✅ Required | [ ] | `grep "task-merge" scripts/ci-validate.sh` |
| `specs/spec-index.md` updated with SPEC-080–SPEC-084 | T15-15 | ✅ Required | [ ] | `grep "SPEC-080\|SPEC-081\|SPEC-082\|SPEC-083\|SPEC-084" specs/spec-index.md` |
| `specs/tasks.md` updated with all Phase 15 tasks | T15-17 | ✅ Required | [ ] | `grep "T15-" specs/tasks.md \| wc -l \| awk '$1 >= 20'` |
| `specs/validation.md` contains all Phase 15 gate rows | T15-18 | ✅ Required | [ ] | `grep -c "T15-" specs/validation.md \| awk '$1 >= 18'` |
| `specs/phases/phase-14/` snapshot exists with required files | T15-20 | ✅ Required | [ ] | `test -d specs/phases/phase-14 && test -f specs/phases/phase-14/plan.md && test -f specs/phases/phase-14/tasks.md && test -f specs/phases/phase-14/validation.md && test -f specs/phases/phase-14/notes.md` |
| `v1.15.0` tag published | T15-20 | ✅ Required | [ ] | `git tag \| grep v1.15.0` |
| GitHub release visible for `v1.15.0` | T15-20 | ✅ Required | [ ] | `gh release view v1.15.0` |

---

## Merge Readiness Checklist

- [x] All required Phase 15 validation gates pass.
- [x] Phase 15 snapshot committed to `specs/phases/phase-15/`.
- [x] `CHANGELOG.md` updated with Phase 15 entries.
- [x] `v1.15.0` tag published and GitHub release visible.
