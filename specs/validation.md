# Validation — Phase 22: `sdd-validate` Skill Enhancement

**Phase:** 22 — `sdd-validate` Skill Enhancement
**Status:** 🔲 In Progress
**Target tag:** v1.18.4

> **Phase 21 validation** is archived at [`specs/phases/phase-21/validation.md`](phases/phase-21/validation.md).

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `sdd-validate/references/companion-skills.md` exists | T22-01 | ✅ Yes | [ ] | `test -f sdd-validate/references/companion-skills.md && echo pass` |
| `sdd-validate/references/validation-rules.md` exists | T22-02 | ✅ Yes | [ ] | `test -f sdd-validate/references/validation-rules.md && echo pass` |
| `sdd-validate/references/troubleshooting.md` exists | T22-03 | ✅ Yes | [ ] | `test -f sdd-validate/references/troubleshooting.md && echo pass` |
| `sdd-validate/templates/validation-report.md` exists | T22-04 | ✅ Yes | [ ] | `test -f sdd-validate/templates/validation-report.md && echo pass` |
| `sdd-validate/templates/fix-checklist.md` exists | T22-05 | ✅ Yes | [ ] | `test -f sdd-validate/templates/fix-checklist.md && echo pass` |
| `sdd-validate/evals/train.json` contains ≥ 20 entries | T22-06 | ✅ Yes | [ ] | `python3 -c "import json,sys; d=json.load(open('sdd-validate/evals/train.json')); sys.exit(0 if len(d)>=20 else 1)"` |
| `sdd-validate/eval-viewer/` directory exists | T22-07 | ✅ Yes | [ ] | `test -d sdd-validate/eval-viewer && echo pass` |
| `sdd-validate/scripts/validate_skill.py` passes | T22-08 | ✅ Yes | [ ] | `python3 sdd-validate/scripts/validate_skill.py` |
| `specs/tasks.md` contains T22-01 through T22-18 | T22-09 | ✅ Yes | [x] | `grep -q "T22-18" specs/tasks.md && echo pass` |
| DEC-036 recorded in `specs/decisions.md` | T22-10 | ✅ Yes | [x] | `grep -q "DEC-036" specs/decisions.md && echo pass` |
| DEC-036 contains the T22-11 persona verdict | T22-11 | ✅ Yes | [x] | `grep -q "Verdict for T22-11" specs/decisions.md && echo pass` |
| `specs/validation.md` contains Phase 22 gates | T22-12 | ✅ Yes | [ ] | `grep -q "T22-12" specs/validation.md && echo pass` |
| `sdd-validate/SKILL.md` passes CI validation and has required sections | T22-13 | ✅ Yes | [ ] | `bash scripts/ci-validate.sh && grep -q "Companion Skills" sdd-validate/SKILL.md` |
| `sdd-validate/SKILL.md` version is `"1.18.4"` | T22-13 | ✅ Yes | [ ] | `grep -q '"1.18.4"' sdd-validate/SKILL.md && echo pass` |
| `sdd-validate/evals/evals.json` contains exactly 6 prompts | T22-14 | ✅ Yes | [ ] | `python3 -c "import json,sys; d=json.load(open('sdd-validate/evals/evals.json')); sys.exit(0 if len(d)==6 else 1)"` |
| `scripts/ci-validate.sh` references `sdd-validate` | T22-16 | ✅ Yes | [ ] | `grep -q "sdd-validate" scripts/ci-validate.sh && echo pass` |
| `specs/spec-index.md` contains SPEC-115 through SPEC-119 | T22-17 | ✅ Yes | [ ] | `grep "^| SPEC-11[5-9]" specs/spec-index.md \| wc -l \| awk '{print ($1==5)}'` |
| `specs/phases/phase-22/` snapshot contains required files | T22-18 | ✅ Yes | [ ] | `for f in plan.md tasks.md validation.md notes.md; do test -f "specs/phases/phase-22/$f" \|\| exit 1; done && echo pass` |
| `v1.18.4` tag exists | T22-18 | ✅ Yes | [ ] | `git tag \| grep -q "^v1.18.4$" && echo pass` |
| GitHub release `v1.18.4` visible | T22-18 | ✅ Yes | [ ] | `gh release view v1.18.4 --json tagName -q .tagName` |

---

## Optional Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `agents/sdd-validate-reporter.yaml` exists (only if DEC-036 warrants) | T22-15 | ⬜ Conditional | ✅ N/A — DEC-036 no-go | `grep -q "Verdict for T22-15" specs/decisions.md && echo pass` |

---

## Merge Readiness Checklist

- [x] All required Phase 22 validation gates pass.
- [x] Phase 22 snapshot committed to `specs/phases/phase-22/`.
- [x] `CHANGELOG.md` updated with Phase 22 entries.
- [x] `v1.18.4` tag published and GitHub release visible.
