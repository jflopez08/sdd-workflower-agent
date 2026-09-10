# Validation — Phase 18: `task-verify` Skill Enhancement

**Phase:** 18 — `task-verify` Skill Enhancement
**Status:** ✅ Complete
**Target tag:** v1.18.0

> Snapshot created at phase close.
>
> **Phase 17 validation** is archived at [`specs/phases/phase-17/validation.md`](../phase-17/validation.md).

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `task-verify/references/toolchain-detection.md` exists | T18-01 | ✅ Yes | [x] | `test -f task-verify/references/toolchain-detection.md && echo pass` |
| `task-verify/references/parallel-verification.md` exists | T18-02 | ✅ Yes | [x] | `test -f task-verify/references/parallel-verification.md && echo pass` |
| `task-verify/references/companion-skills.md` exists | T18-03 | ✅ Yes | [x] | `test -f task-verify/references/companion-skills.md && echo pass` |
| `task-verify/references/troubleshooting.md` exists | T18-04 | ✅ Yes | [x] | `test -f task-verify/references/troubleshooting.md && echo pass` |
| `task-verify/templates/verification-report.md` exists | T18-05 | ✅ Yes | [x] | `test -f task-verify/templates/verification-report.md && echo pass` |
| `task-verify/SKILL.md` ≤ 500 lines | T18-13 | ✅ Yes | [x] | `wc -l task-verify/SKILL.md \| awk '{print ($1 <= 500)}'` |
| `task-verify/SKILL.md` passes `ci-validate.sh` | T18-13 | ✅ Yes | [x] | `bash scripts/ci-validate.sh task-verify && echo pass` |
| Companion skills section present in `task-verify/SKILL.md` | T18-13 | ✅ Yes | [x] | `grep -q "Companion Skills" task-verify/SKILL.md && echo pass` |
| `task-verify/SKILL.md` version is `"1.18.0"` | T18-13 | ✅ Yes | [x] | `grep -q '"1.18.0"' task-verify/SKILL.md && echo pass` |
| `task-verify/SKILL.md` lists all seven companion skill references | T18-13 | ✅ Yes | [x] | `for s in qa-go qa-rust qa-python git-workflows github-cli release-prepare release-publish; do grep -q "$s" task-verify/SKILL.md \|\| exit 1; done && echo pass` |
| `task-verify/evals/train.json` contains ≥ 20 entries | T18-06 | ✅ Yes | [x] | `python3 -c "import json,sys; d=json.load(open('task-verify/evals/train.json')); sys.exit(0 if len(d)>=20 else 1)"` |
| `task-verify/eval-viewer/` directory exists | T18-07 | ✅ Yes | [x] | `test -d task-verify/eval-viewer && echo pass` |
| `task-verify/scripts/validate_skill.py` exists | T18-08 | ✅ Yes | [x] | `test -f task-verify/scripts/validate_skill.py && echo pass` |
| DEC-032 recorded in `specs/decisions.md` | T18-10 | ✅ Yes | [x] | `grep -q "DEC-032" specs/decisions.md && echo pass` |
| DEC-032 covers all four candidate personas | T18-11 | ✅ Yes | [x] | `for p in go-qa-runner rust-qa-runner python-qa-runner git-workflows-runner; do grep -q "$p" specs/decisions.md \|\| exit 1; done && echo pass` |
| DEC-032 contains a go/no-go verdict for T18-15 | T18-11 | ✅ Yes | [x] | `grep -E "go\|no-go" specs/decisions.md \| grep -q "DEC-032" && echo pass` |
| `task-verify/evals/evals.json` contains exactly 6 prompts | T18-14 | ✅ Yes | [x] | `python3 -c "import json,sys; d=json.load(open('task-verify/evals/evals.json')); sys.exit(0 if len(d)==6 else 1)"` |
| `scripts/ci-validate.sh` references `task-verify` | T18-16 | ✅ Yes | [x] | `grep -q "task-verify" scripts/ci-validate.sh && echo pass` |
| `specs/spec-index.md` contains SPEC-095 through SPEC-099 | T18-17 | ✅ Yes | [x] | `grep "SPEC-09[5-9]" specs/spec-index.md \| wc -l \| awk '{print ($1==5)}'` |
| All SPEC-095–SPEC-099 rows show `Implemented` | T18-17 | ✅ Yes | [x] | `grep "SPEC-09[5-9]" specs/spec-index.md \| grep -c "Implemented" \| awk '{print ($1==5)}'` |
| `specs/phases/phase-18/` snapshot exists | T18-18 | ✅ Yes | [x] | `test -d specs/phases/phase-18 && echo pass` |
| Phase 18 snapshot contains all four required files | T18-18 | ✅ Yes | [x] | `for f in plan.md tasks.md validation.md notes.md; do test -f "specs/phases/phase-18/$f" \|\| exit 1; done && echo pass` |
| `v1.18.0` tag exists | T18-18 | ✅ Yes | [x] | `git tag \| grep -q "^v1.18.0$" && echo pass` |
| GitHub release `v1.18.0` visible | T18-18 | ✅ Yes | [x] | `gh release view v1.18.0 --json tagName -q .tagName` |

---

## Optional Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `agents/task-verify-coordinator.yaml` exists (only if DEC-032 warrants) | T18-15 | ⬜ Conditional | N/A | `test -f agents/task-verify-coordinator.yaml && echo pass` |
| `agents/task-verify-coordinator.yaml` passes validate_agent.py (only if created) | T18-15 | ⬜ Conditional | N/A | `python3 scripts/validate_agent.py agents/task-verify-coordinator.yaml && echo pass` |

---

## Merge Readiness Checklist

- [x] All required Phase 18 validation gates pass.
- [x] Phase 17 snapshot committed to `specs/phases/phase-17/`.
- [x] `CHANGELOG.md` updated with Phase 18 entries.
- [x] `v1.18.0` tag published and GitHub release visible.
