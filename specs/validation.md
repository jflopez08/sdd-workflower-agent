# Validation — Phase 18: `task-verify` Skill Enhancement

**Phase:** 18 — `task-verify` Skill Enhancement
**Status:** 🔲 Planned
**Target tag:** v1.18.0

> **Phase 17 validation** is archived at [`specs/phases/phase-17/validation.md`](phases/phase-17/validation.md).

---

## Validation Gates

> ⚠️ Validation gates will be populated by the Phase 18 tasks file at phase start.

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `task-verify/references/toolchain-detection.md` exists | T18-xx | ✅ Yes | [ ] | `test -f task-verify/references/toolchain-detection.md && echo pass` |
| `task-verify/references/parallel-verification.md` exists | T18-xx | ✅ Yes | [ ] | `test -f task-verify/references/parallel-verification.md && echo pass` |
| `task-verify/references/companion-skills.md` exists | T18-xx | ✅ Yes | [ ] | `test -f task-verify/references/companion-skills.md && echo pass` |
| `task-verify/references/troubleshooting.md` exists | T18-xx | ✅ Yes | [ ] | `test -f task-verify/references/troubleshooting.md && echo pass` |
| `task-verify/templates/verification-report.md` exists | T18-xx | ✅ Yes | [ ] | `test -f task-verify/templates/verification-report.md && echo pass` |
| `task-verify/SKILL.md` ≤ 500 lines | T18-xx | ✅ Yes | [ ] | `wc -l task-verify/SKILL.md \| awk '{print ($1 <= 500)}'` |
| Companion skills section present in `task-verify/SKILL.md` | T18-xx | ✅ Yes | [ ] | `grep -q "Companion Skills" task-verify/SKILL.md && echo pass` |
| `task-verify/SKILL.md` version is `"1.18.0"` | T18-xx | ✅ Yes | [ ] | `grep -q '"1.18.0"' task-verify/SKILL.md && echo pass` |
| `task-verify/evals/train.json` contains ≥ 20 entries | T18-xx | ✅ Yes | [ ] | `python3 -c "import json,sys; d=json.load(open('task-verify/evals/train.json')); sys.exit(0 if len(d)>=20 else 1)"` |
| `task-verify/eval-viewer/` directory exists | T18-xx | ✅ Yes | [ ] | `test -d task-verify/eval-viewer && echo pass` |
| `task-verify/scripts/validate_skill.py` exists | T18-xx | ✅ Yes | [ ] | `test -f task-verify/scripts/validate_skill.py && echo pass` |
| DEC-032 recorded in `specs/decisions.md` | T18-xx | ✅ Yes | [ ] | `grep -q "DEC-032" specs/decisions.md && echo pass` |
| `task-verify/evals/evals.json` contains exactly 6 prompts | T18-xx | ✅ Yes | [ ] | `python3 -c "import json,sys; d=json.load(open('task-verify/evals/evals.json')); sys.exit(0 if len(d)==6 else 1)"` |
| `scripts/ci-validate.sh` references `task-verify` | T18-xx | ✅ Yes | [ ] | `grep -q "task-verify" scripts/ci-validate.sh && echo pass` |
| `specs/spec-index.md` contains SPEC-095 through SPEC-099 | T18-xx | ✅ Yes | [ ] | `grep "SPEC-09[5-9]" specs/spec-index.md \| wc -l \| awk '{print ($1==5)}'` |
| All SPEC-095–SPEC-099 rows show `Implemented` | T18-xx | ✅ Yes | [ ] | `grep "SPEC-09[5-9]" specs/spec-index.md \| grep -c "Implemented" \| awk '{print ($1==5)}'` |
| `specs/phases/phase-18/` snapshot exists | T18-xx | ✅ Yes | [ ] | `test -d specs/phases/phase-18 && echo pass` |
| Phase 18 snapshot contains all four required files | T18-xx | ✅ Yes | [ ] | `for f in plan.md tasks.md validation.md notes.md; do test -f "specs/phases/phase-18/$f" \|\| exit 1; done && echo pass` |
| `v1.18.0` tag exists | T18-xx | ✅ Yes | [ ] | `git tag \| grep -q "^v1.18.0$" && echo pass` |
| GitHub release `v1.18.0` visible | T18-xx | ✅ Yes | [ ] | `gh release view v1.18.0 --json tagName -q .tagName` |

---

## Optional Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `agents/task-verify-coordinator.yaml` exists (only if DEC-032 warrants) | T18-xx | ⬜ Conditional | [ ] | `test -f agents/task-verify-coordinator.yaml && echo pass` |
| `agents/task-verify-coordinator.yaml` passes validate_agent.py (only if created) | T18-xx | ⬜ Conditional | [ ] | `python3 scripts/validate_agent.py agents/task-verify-coordinator.yaml && echo pass` |

---

## Merge Readiness Checklist

- [ ] All required Phase 18 validation gates pass.
- [ ] Phase 17 snapshot committed to `specs/phases/phase-17/`.
- [ ] `CHANGELOG.md` updated with Phase 18 entries.
- [ ] `v1.18.0` tag published and GitHub release visible.
