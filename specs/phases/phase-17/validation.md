# Validation — Phase 17: `task-implement` Skill Enhancement

**Phase:** 17 — `task-implement` Skill Enhancement
**Status:** ✅ Complete
**Target tag:** v1.17.0

> Snapshot created at phase close.
>
> **Phase 16 validation** is archived at [`specs/phases/phase-16/validation.md`](../phase-16/validation.md).

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `task-implement/references/implementation-guide.md` exists | T17-01 | ✅ Yes | [ ] | `test -f task-implement/references/implementation-guide.md && echo pass` |
| `task-implement/references/dependency-checking.md` exists | T17-02 | ✅ Yes | [ ] | `test -f task-implement/references/dependency-checking.md && echo pass` |
| `task-implement/references/companion-skills.md` exists | T17-03 | ✅ Yes | [ ] | `test -f task-implement/references/companion-skills.md && echo pass` |
| `task-implement/references/troubleshooting.md` exists | T17-04 | ✅ Yes | [ ] | `test -f task-implement/references/troubleshooting.md && echo pass` |
| `task-implement/templates/todo-list.md` exists | T17-05 | ✅ Yes | [ ] | `test -f task-implement/templates/todo-list.md && echo pass` |
| `task-implement/evals/train.json` contains ≥ 20 entries | T17-06 | ✅ Yes | [ ] | `python3 -c "import json,sys; d=json.load(open('task-implement/evals/train.json')); sys.exit(0 if len(d)>=20 else 1)"` |
| `task-implement/eval-viewer/` directory exists | T17-07 | ✅ Yes | [ ] | `test -d task-implement/eval-viewer && echo pass` |
| `task-implement/scripts/validate_skill.py` exists | T17-08 | ✅ Yes | [ ] | `test -f task-implement/scripts/validate_skill.py && echo pass` |
| DEC-031 recorded in `specs/decisions.md` | T17-10 | ✅ Yes | [ ] | `grep -q "DEC-031" specs/decisions.md && echo pass` |
| `task-implement/templates/completion-report.md` exists | T17-11 | ✅ Yes | [ ] | `test -f task-implement/templates/completion-report.md && echo pass` |
| `task-implement/SKILL.md` ≤ 500 lines | T17-14 | ✅ Yes | [ ] | `wc -l task-implement/SKILL.md \| awk '{print ($1 <= 500)}'` |
| Companion skills section present in `task-implement/SKILL.md` | T17-14 | ✅ Yes | [ ] | `grep -q "Companion Skills" task-implement/SKILL.md && echo pass` |
| `task-implement/SKILL.md` version is `"1.17.0"` | T17-14 | ✅ Yes | [ ] | `grep -q '"1.17.0"' task-implement/SKILL.md && echo pass` |
| `task-implement/evals/evals.json` contains exactly 6 prompts | T17-15 | ✅ Yes | [ ] | `python3 -c "import json,sys; d=json.load(open('task-implement/evals/evals.json')); sys.exit(0 if len(d)==6 else 1)"` |
| `scripts/ci-validate.sh` references `task-implement` | T17-17 | ✅ Yes | [ ] | `grep -q "task-implement" scripts/ci-validate.sh && echo pass` |
| `specs/spec-index.md` contains SPEC-090 through SPEC-094 | T17-18 | ✅ Yes | [ ] | `grep "SPEC-09[0-4]" specs/spec-index.md \| wc -l \| awk '{print ($1==5)}'` |
| All SPEC-090–SPEC-094 rows show `Implemented` | T17-18 | ✅ Yes | [ ] | `grep "SPEC-09[0-4]" specs/spec-index.md \| grep -c "Implemented" \| awk '{print ($1==5)}'` |
| `specs/phases/phase-17/` snapshot exists | T17-19 | ✅ Yes | [ ] | `test -d specs/phases/phase-17 && echo pass` |
| Phase 17 snapshot contains all four required files | T17-19 | ✅ Yes | [ ] | `for f in plan.md tasks.md validation.md notes.md; do test -f "specs/phases/phase-17/$f" \|\| exit 1; done && echo pass` |
| `v1.17.0` tag exists | T17-19 | ✅ Yes | [ ] | `git tag \| grep -q "^v1.17.0$" && echo pass` |
| GitHub release `v1.17.0` visible | T17-19 | ✅ Yes | [ ] | `gh release view v1.17.0 --json tagName -q .tagName` |

---

## Optional Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `agents/task-implement-assistant.yaml` exists (only if DEC-031 warrants) | T17-16 | ⬜ Conditional | [ ] | `test -f agents/task-implement-assistant.yaml && echo pass` |
| `agents/task-implement-assistant.yaml` passes validate_agent.py (only if created) | T17-16 | ⬜ Conditional | [ ] | `python3 scripts/validate_agent.py agents/task-implement-assistant.yaml && echo pass` |

---

## Merge Readiness Checklist

- [ ] All required Phase 17 validation gates pass.
- [ ] Phase 16 snapshot committed to `specs/phases/phase-16/`.
- [ ] `CHANGELOG.md` updated with Phase 17 entries.
- [ ] `v1.17.0` tag published and GitHub release visible.
