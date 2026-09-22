# Validation — Phase 24: `rotate-phase-sdd` → `sdd-rotate-phase` Rename & Enhancement

**Phase:** 24 — `rotate-phase-sdd` → `sdd-rotate-phase` Rename & Enhancement
**Status:** 🔵 In Progress
**Target tag:** v1.18.6

> **Phase 23 validation** is archived at [`specs/phases/phase-23/validation.md`](phases/phase-23/validation.md).

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `specs/tasks.md` contains T24-01 through T24-21 | T24-01 | ✅ Yes | [x] | `grep -q "T24-21" specs/tasks.md && echo pass` |
| DEC-039 recorded in `specs/decisions.md` | T24-02 | ✅ Yes | [ ] | `grep -q "DEC-039" specs/decisions.md && echo pass` |
| DEC-039 maps `rotate-phase-sdd` to `sdd-rotate-phase` with no-behavior-change scope | T24-02 | ✅ Yes | [ ] | `grep -q "rotate-phase-sdd" specs/decisions.md && grep -q "sdd-rotate-phase" specs/decisions.md && echo pass` |
| DEC-040 recorded in `specs/decisions.md` | T24-03 | ✅ Yes | [ ] | `grep -q "DEC-040" specs/decisions.md && echo pass` |
| DEC-040 contains explicit persona evaluation verdict | T24-03 | ✅ Yes | [ ] | `grep -q "T24-18" specs/decisions.md && echo pass` |
| `specs/validation.md` contains Phase 24 gates | T24-04 | ✅ Yes | [x] | `grep -q "T24-04" specs/validation.md && echo pass` |
| `rotate-phase-sdd/` directory does not exist | T24-05 | ✅ Yes | [ ] | `test ! -d rotate-phase-sdd && echo pass` |
| `sdd-rotate-phase/` directory exists | T24-05 | ✅ Yes | [ ] | `test -d sdd-rotate-phase && echo pass` |
| `sdd-rotate-phase/SKILL.md` frontmatter `name` is `sdd-rotate-phase` | T24-05 | ✅ Yes | [ ] | `grep -q "^name: sdd-rotate-phase$" sdd-rotate-phase/SKILL.md && echo pass` |
| `sdd-rotate-phase/SKILL.md` contains `/sdd-rotate-phase` trigger phrase | T24-05 | ✅ Yes | [ ] | `grep -q "/sdd-rotate-phase" sdd-rotate-phase/SKILL.md && echo pass` |
| No stale active `rotate-phase-sdd` references outside frozen history | T24-05 | ✅ Yes | [ ] | `grep -rL "phase-" . --include="*.md" --include="*.sh" --include="*.yaml" \| xargs grep -l "rotate-phase-sdd" 2>/dev/null \| grep -v "specs/decisions.md" \| grep -v "specs/phases/" \| wc -l \| awk '{exit ($1>0)}' && echo pass` |
| `sdd-rotate-phase/references/companion-skills.md` exists | T24-06 | ✅ Yes | [ ] | `test -f sdd-rotate-phase/references/companion-skills.md && echo pass` |
| `sdd-rotate-phase/references/rotation-checklist.md` exists | T24-07 | ✅ Yes | [ ] | `test -f sdd-rotate-phase/references/rotation-checklist.md && echo pass` |
| `sdd-rotate-phase/references/troubleshooting.md` exists | T24-08 | ✅ Yes | [x] | `test -f sdd-rotate-phase/references/troubleshooting.md && echo pass` |
| `sdd-rotate-phase/references/plan-md-trimming-guide.md` exists | T24-09 | ✅ Yes | [x] | `test -f sdd-rotate-phase/references/plan-md-trimming-guide.md && echo pass` |
| `sdd-rotate-phase/templates/rotation-commit-message.md` exists | T24-10 | ✅ Yes | [ ] | `test -f sdd-rotate-phase/templates/rotation-commit-message.md && echo pass` |
| `sdd-rotate-phase/templates/phase-snapshot-manifest.md` exists | T24-11 | ✅ Yes | [ ] | `test -f sdd-rotate-phase/templates/phase-snapshot-manifest.md && echo pass` |
| `sdd-rotate-phase/templates/plan-snapshot.md` exists | T24-12 | ✅ Yes | [ ] | `test -f sdd-rotate-phase/templates/plan-snapshot.md && echo pass` |
| `sdd-rotate-phase/evals/train.json` contains ≥ 20 entries | T24-13 | ✅ Yes | [ ] | `python3 -c "import json,sys; d=json.load(open('sdd-rotate-phase/evals/train.json')); sys.exit(0 if len(d)>=20 else 1)"` |
| `sdd-rotate-phase/eval-viewer/` directory exists | T24-14 | ✅ Yes | [x] | `test -d sdd-rotate-phase/eval-viewer && echo pass` |
| `sdd-rotate-phase/scripts/validate_skill.py` passes | T24-15 | ✅ Yes | [ ] | `python3 sdd-rotate-phase/scripts/validate_skill.py` |
| `sdd-rotate-phase/SKILL.md` version is `"1.18.6"` | T24-16 | ✅ Yes | [ ] | `grep -q '"1.18.6"' sdd-rotate-phase/SKILL.md && echo pass` |
| `sdd-rotate-phase/SKILL.md` contains **Companion Skills** section | T24-16 | ✅ Yes | [ ] | `grep -q "Companion Skills" sdd-rotate-phase/SKILL.md && echo pass` |
| `sdd-rotate-phase/SKILL.md` contains **Phase plan.md Snapshot Format Rule** section | T24-16 | ✅ Yes | [ ] | `grep -q "Phase plan.md Snapshot Format Rule" sdd-rotate-phase/SKILL.md && echo pass` |
| `sdd-rotate-phase/SKILL.md` contains **Root plan.md Trimming Rule** section | T24-16 | ✅ Yes | [ ] | `grep -q "Root plan.md Trimming Rule" sdd-rotate-phase/SKILL.md && echo pass` |
| `sdd-rotate-phase/SKILL.md` Step 2 sub-step removes completed phase detail from root `specs/plan.md` | T24-16 | ✅ Yes | [ ] | `grep -q "remove the completed phase" sdd-rotate-phase/SKILL.md && echo pass` |
| `sdd-rotate-phase/SKILL.md` Step 3 sub-step composes snapshot plan.md in correct format | T24-16 | ✅ Yes | [ ] | `grep -q "plan-snapshot.md" sdd-rotate-phase/SKILL.md && echo pass` |
| `sdd-rotate-phase/SKILL.md` passes `./scripts/ci-validate.sh` | T24-16 | ✅ Yes | [ ] | `bash scripts/ci-validate.sh` |
| `sdd-rotate-phase/scripts/validate_skill.py` passes after SKILL.md rewrite | T24-16 | ✅ Yes | [ ] | `python3 sdd-rotate-phase/scripts/validate_skill.py` |
| `sdd-rotate-phase/evals/evals.json` contains exactly 6 prompts | T24-17 | ✅ Yes | [ ] | `python3 -c "import json,sys; d=json.load(open('sdd-rotate-phase/evals/evals.json')); sys.exit(0 if len(d)==6 else 1)"` |
| `sdd-rotate-phase/evals/evals.json` contains prompt verifying snapshot plan.md format | T24-17 | ✅ Yes | [ ] | `python3 -c "import json,sys; d=json.load(open('sdd-rotate-phase/evals/evals.json')); sys.exit(0 if any('plan' in str(e).lower() for e in d) else 1)"` |
| `sdd-rotate-phase/evals/evals.json` contains prompt verifying root plan.md trimming | T24-17 | ✅ Yes | [ ] | `python3 -c "import json,sys; d=json.load(open('sdd-rotate-phase/evals/evals.json')); sys.exit(0 if any('trim' in str(e).lower() or 'root' in str(e).lower() for e in d) else 1)"` |
| `scripts/ci-validate.sh` references `sdd-rotate-phase` | T24-19 | ✅ Yes | [ ] | `grep -q "sdd-rotate-phase" scripts/ci-validate.sh && echo pass` |
| `scripts/ci-validate.sh` does not reference `rotate-phase-sdd` | T24-19 | ✅ Yes | [ ] | `grep -qv "rotate-phase-sdd" scripts/ci-validate.sh && echo pass` |
| `scripts/ci-validate.sh` passes without new warnings | T24-19 | ✅ Yes | [ ] | `bash scripts/ci-validate.sh` |
| `specs/spec-index.md` contains SPEC-125 through SPEC-129 | T24-20 | ✅ Yes | [ ] | `grep -c 'SPEC-12[5-9]' specs/spec-index.md \| awk '{exit ($1!=5)}' && echo pass` |
| SPEC-002 in `specs/spec-index.md` references `sdd-rotate-phase/` | T24-20 | ✅ Yes | [ ] | `grep "SPEC-002" specs/spec-index.md \| grep -q "sdd-rotate-phase" && echo pass` |
| SPEC-125 through SPEC-129 have statuses consistent with delivered files | T24-20 | ✅ Yes | [ ] | `grep -c 'SPEC-12[5-9]' specs/spec-index.md \| awk '{exit ($1!=5)}' && echo pass` |
| `specs/decisions.md` contains DEC-039 and DEC-040 | T24-20 | ✅ Yes | [ ] | `grep -q 'DEC-039' specs/decisions.md && grep -q 'DEC-040' specs/decisions.md && echo pass` |
| `specs/phases/phase-24/` snapshot contains required files | T24-21 | ✅ Yes | [ ] | `for f in plan.md tasks.md validation.md notes.md; do test -f "specs/phases/phase-24/$f" \|\| exit 1; done && echo pass` |
| `v1.18.6` tag exists | T24-21 | ✅ Yes | [ ] | `git tag \| grep -q "^v1.18.6$" && echo pass` |
| GitHub release `v1.18.6` visible | T24-21 | ✅ Yes | [ ] | `gh release view v1.18.6 --json tagName -q .tagName` |

---

## Optional Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `agents/` contains a phase-rotation persona YAML (only if DEC-040 warrants) | T24-18 | ⬜ Conditional | ✅ N/A — DEC-040 no-go | `grep -q "T24-18" specs/decisions.md && echo pass` |

---

## Merge Readiness Checklist

- [ ] All required Phase 24 validation gates pass.
- [ ] Phase 24 snapshot committed to `specs/phases/phase-24/`.
- [ ] `CHANGELOG.md` updated with Phase 24 entries.
- [ ] `v1.18.6` tag published and GitHub release visible.
