# Validation — Phase 21: `sdd-populate-tasks` Skill Enhancement

**Phase:** 21 — `sdd-populate-tasks` Skill Enhancement
**Status:** 🔲 In Progress
**Target tag:** v1.18.3

> **Phase 20 validation** is archived at [`specs/phases/phase-20/validation.md`](phases/phase-20/validation.md).

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `sdd-populate-tasks/references/task-ordering-guide.md` exists | T21-01 | ✅ Yes | [x] | `test -f sdd-populate-tasks/references/task-ordering-guide.md && echo pass` |
| `sdd-populate-tasks/references/companion-skills.md` exists | T21-02 | ✅ Yes | [x] | `test -f sdd-populate-tasks/references/companion-skills.md && echo pass` |
| `sdd-populate-tasks/references/troubleshooting.md` exists | T21-03 | ✅ Yes | [x] | `test -f sdd-populate-tasks/references/troubleshooting.md && echo pass` |
| `sdd-populate-tasks/templates/task-block.md` exists | T21-04 | ✅ Yes | [x] | `test -f sdd-populate-tasks/templates/task-block.md && echo pass` |
| `sdd-populate-tasks/templates/tasks-populated.md` exists | T21-05 | ✅ Yes | [x] | `test -f sdd-populate-tasks/templates/tasks-populated.md && echo pass` |
| `sdd-populate-tasks/evals/train.json` contains ≥ 20 entries | T21-06 | ✅ Yes | [x] | `python3 -c "import json,sys; d=json.load(open('sdd-populate-tasks/evals/train.json')); sys.exit(0 if len(d)>=20 else 1)"` |
| `sdd-populate-tasks/eval-viewer/` directory exists | T21-07 | ✅ Yes | [x] | `test -d sdd-populate-tasks/eval-viewer && echo pass` |
| `sdd-populate-tasks/scripts/validate_skill.py` passes | T21-08 | ✅ Yes | [x] | `python3 sdd-populate-tasks/scripts/validate_skill.py` |
| `specs/tasks.md` contains T21-01 through T21-18 | T21-09 | ✅ Yes | [x] | `grep -q "T21-18" specs/tasks.md && echo pass` |
| DEC-035 recorded in `specs/decisions.md` | T21-10 | ✅ Yes | [x] | `grep -q "DEC-035" specs/decisions.md && echo pass` |
| DEC-035 contains the T21-15 persona verdict | T21-11 | ✅ Yes | [x] | `grep -q "Verdict for T21-15" specs/decisions.md && echo pass` |
| `specs/validation.md` contains Phase 21 gates | T21-12 | ✅ Yes | [x] | `grep -q "T21-12" specs/validation.md && echo pass` |
| `sdd-populate-tasks/SKILL.md` passes CI validation and has required sections | T21-13 | ✅ Yes | [x] | `bash scripts/ci-validate.sh && grep -q "Companion Skills" sdd-populate-tasks/SKILL.md && grep -q "Task Ordering Rule" sdd-populate-tasks/SKILL.md` |
| `sdd-populate-tasks/SKILL.md` version is `"1.18.3"` | T21-13 | ✅ Yes | [x] | `grep -q '"1.18.3"' sdd-populate-tasks/SKILL.md && echo pass` |
| `sdd-populate-tasks/evals/evals.json` contains exactly 6 prompts | T21-14 | ✅ Yes | [x] | `python3 -c "import json,sys; d=json.load(open('sdd-populate-tasks/evals/evals.json')); sys.exit(0 if len(d)==6 else 1)"` |
| `scripts/ci-validate.sh` references `sdd-populate-tasks` | T21-16 | ✅ Yes | [x] | `grep -q "sdd-populate-tasks" scripts/ci-validate.sh && echo pass` |
| `specs/spec-index.md` contains SPEC-110 through SPEC-114 | T21-17 | ✅ Yes | [x] | `grep "^| SPEC-11[0-4]" specs/spec-index.md \| wc -l \| awk '{print ($1==5)}'` |
| `specs/phases/phase-21/` snapshot contains required files | T21-18 | ✅ Yes | [x] | `for f in plan.md tasks.md validation.md notes.md; do test -f "specs/phases/phase-21/$f" \|\| exit 1; done && echo pass` |
| `v1.18.3` tag exists | T21-18 | ✅ Yes | [x] | `git tag \| grep -q "^v1.18.3$" && echo pass` |
| GitHub release `v1.18.3` visible | T21-18 | ✅ Yes | [x] | `gh release view v1.18.3 --json tagName -q .tagName` |

---

## Optional Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `agents/sdd-populate-tasks-populator.yaml` exists (only if DEC-035 warrants) | T21-15 | ⬜ Conditional | N/A | DEC-035 No-go — reuse existing Git and GitHub runners; no populator persona is created. |

---

## Merge Readiness Checklist

- [x] All required Phase 21 validation gates pass.
- [x] Phase 21 snapshot committed to `specs/phases/phase-21/`.
- [x] `CHANGELOG.md` updated with Phase 21 entries.
- [x] `v1.18.3` tag published and GitHub release visible.
