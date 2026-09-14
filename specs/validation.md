# Validation — Phase 20: `sdd-plan-next-phase` Skill Enhancement

**Phase:** 20 — `sdd-plan-next-phase` Skill Enhancement
**Status:** 🔲 In Progress
**Target tag:** v1.18.2

> **Phase 19 validation** is archived at [`specs/phases/phase-19/validation.md`](phases/phase-19/validation.md).

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `sdd-plan-next-phase/references/companion-skills.md` exists | T20-01 | ✅ Yes | [x] | `test -f sdd-plan-next-phase/references/companion-skills.md && echo pass` |
| `sdd-plan-next-phase/references/phase-structure-guide.md` exists | T20-02 | ✅ Yes | [x] | `test -f sdd-plan-next-phase/references/phase-structure-guide.md && echo pass` |
| `sdd-plan-next-phase/references/troubleshooting.md` exists | T20-03 | ✅ Yes | [x] | `test -f sdd-plan-next-phase/references/troubleshooting.md && echo pass` |
| `sdd-plan-next-phase/templates/phase-section.md` exists | T20-04 | ✅ Yes | [x] | `test -f sdd-plan-next-phase/templates/phase-section.md && echo pass` |
| `sdd-plan-next-phase/templates/exit-criteria-checklist.md` exists | T20-05 | ✅ Yes | [x] | `test -f sdd-plan-next-phase/templates/exit-criteria-checklist.md && echo pass` |
| `sdd-plan-next-phase/evals/train.json` contains ≥ 20 entries | T20-06 | ✅ Yes | [x] | `python3 -c "import json,sys; d=json.load(open('sdd-plan-next-phase/evals/train.json')); sys.exit(0 if len(d)>=20 else 1)"` |
| `sdd-plan-next-phase/eval-viewer/` directory exists | T20-07 | ✅ Yes | [x] | `test -d sdd-plan-next-phase/eval-viewer && echo pass` |
| `sdd-plan-next-phase/scripts/validate_skill.py` exists | T20-08 | ✅ Yes | [x] | `test -f sdd-plan-next-phase/scripts/validate_skill.py && echo pass` |
| `specs/tasks.md` contains T20-01 through T20-18 | T20-09 | ✅ Yes | [x] | `grep -q "T20-18" specs/tasks.md && echo pass` |
| DEC-034 recorded in `specs/decisions.md` | T20-10 | ✅ Yes | [x] | `grep -q "DEC-034" specs/decisions.md && echo pass` |
| DEC-034 section contains persona evaluation verdict | T20-11 | ✅ Yes | [x] | `grep -q "Verdict for T20-15" specs/decisions.md && echo pass` |
| `specs/validation.md` contains Phase 20 gates | T20-12 | ✅ Yes | [x] | `grep -q "T20-12" specs/validation.md && echo pass` |
| `sdd-plan-next-phase/SKILL.md` passes `ci-validate.sh` | T20-13 | ✅ Yes | [x] | `bash scripts/ci-validate.sh sdd-plan-next-phase && echo pass` |
| Companion skills section present in `sdd-plan-next-phase/SKILL.md` | T20-13 | ✅ Yes | [x] | `grep -q "Companion Skills" sdd-plan-next-phase/SKILL.md && echo pass` |
| `sdd-plan-next-phase/SKILL.md` version is `"1.18.2"` | T20-13 | ✅ Yes | [x] | `grep -q '"1.18.2"' sdd-plan-next-phase/SKILL.md && echo pass` |
| `sdd-plan-next-phase/evals/evals.json` contains exactly 6 prompts | T20-14 | ✅ Yes | [x] | `python3 -c "import json,sys; d=json.load(open('sdd-plan-next-phase/evals/evals.json')); sys.exit(0 if len(d)==6 else 1)"` |
| `scripts/ci-validate.sh` references `sdd-plan-next-phase` | T20-16 | ✅ Yes | [x] | `grep -q "sdd-plan-next-phase" scripts/ci-validate.sh && echo pass` |
| `specs/spec-index.md` contains SPEC-105 through SPEC-109 | T20-17 | ✅ Yes | [x] | `grep "SPEC-10[5-9]" specs/spec-index.md \| wc -l \| awk '{print ($1==5)}'` |
| `specs/phases/phase-20/` snapshot exists | T20-18 | ✅ Yes | [x] | `test -d specs/phases/phase-20 && echo pass` |
| Phase 20 snapshot contains all four required files | T20-18 | ✅ Yes | [x] | `for f in plan.md tasks.md validation.md notes.md; do test -f "specs/phases/phase-20/$f" \|\| exit 1; done && echo pass` |
| `v1.18.2` tag exists | T20-18 | ✅ Yes | [ ] | `git tag \| grep -q "^v1.18.2$" && echo pass` |
| GitHub release `v1.18.2` visible | T20-18 | ✅ Yes | [ ] | `gh release view v1.18.2 --json tagName -q .tagName` |

---

## Optional Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `agents/sdd-plan-next-phase-drafter.yaml` exists (only if DEC-034 warrants) | T20-15 | ⬜ Conditional | N/A | DEC-034 No-go — no drafter persona created; direct reuse of existing personas confirmed. |

---

## Merge Readiness Checklist

- [ ] All required Phase 20 validation gates pass.
- [x] Phase 20 snapshot committed to `specs/phases/phase-20/`.
- [ ] `CHANGELOG.md` updated with Phase 20 entries.
- [ ] `v1.18.2` tag published and GitHub release visible.
