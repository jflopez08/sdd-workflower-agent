# Validation — Phase 23: `status-sdd` → `sdd-status` Rename & Enhancement

**Phase:** 23 — `status-sdd` → `sdd-status` Rename & Enhancement
**Status:** 🔲 In Progress
**Target tag:** v1.18.5

> **Phase 22 validation** is archived at [`specs/phases/phase-22/validation.md`](phases/phase-22/validation.md).

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `specs/tasks.md` contains T23-01 through T23-19 | T23-01 | ✅ Yes | [ ] | `grep -q "T23-19" specs/tasks.md && echo pass` |
| DEC-037 recorded in `specs/decisions.md` | T23-02 | ✅ Yes | [ ] | `grep -q "DEC-037" specs/decisions.md && echo pass` |
| DEC-037 maps `status-sdd` to `sdd-status` with no-behavior-change scope | T23-02 | ✅ Yes | [ ] | `grep -q "status-sdd" specs/decisions.md && grep -q "sdd-status" specs/decisions.md && echo pass` |
| DEC-038 recorded in `specs/decisions.md` | T23-03 | ✅ Yes | [ ] | `grep -q "DEC-038" specs/decisions.md && echo pass` |
| DEC-038 contains explicit verdict on new persona | T23-03 | ✅ Yes | [ ] | `grep -q "T23-16" specs/decisions.md && echo pass` |
| `specs/validation.md` contains Phase 23 gates | T23-04 | ✅ Yes | [ ] | `grep -q "T23-04" specs/validation.md && echo pass` |
| `sdd-status/` directory exists and `status-sdd/` does not | T23-05 | ✅ Yes | [ ] | `test -d sdd-status && test ! -d status-sdd && echo pass` |
| `sdd-status/SKILL.md` frontmatter `name` is `sdd-status` | T23-05 | ✅ Yes | [ ] | `grep -q "^name: sdd-status$" sdd-status/SKILL.md && echo pass` |
| `sdd-status/SKILL.md` contains `/sdd-status` trigger phrase | T23-05 | ✅ Yes | [ ] | `grep -q "/sdd-status" sdd-status/SKILL.md && echo pass` |
| No stale active `status-sdd` references outside frozen history | T23-05 | ✅ Yes | [ ] | `grep -rL "phase-" . --include="*.md" --include="*.sh" --include="*.yaml" \| xargs grep -l "status-sdd" 2>/dev/null \| grep -v "specs/decisions.md" \| grep -v "specs/phases/" \| wc -l \| awk '{exit ($1>0)}'  && echo pass` |
| `sdd-status/references/companion-skills.md` exists | T23-06 | ✅ Yes | [x] | `test -f sdd-status/references/companion-skills.md && echo pass` |
| `sdd-status/references/status-commit-guide.md` exists | T23-07 | ✅ Yes | [x] | `test -f sdd-status/references/status-commit-guide.md && echo pass` |
| `sdd-status/references/troubleshooting.md` exists | T23-08 | ✅ Yes | [x] | `test -f sdd-status/references/troubleshooting.md && echo pass` |
| `sdd-status/templates/status-commit-message.md` exists | T23-09 | ✅ Yes | [x] | `test -f sdd-status/templates/status-commit-message.md && echo pass` |
| `sdd-status/templates/status-report.md` exists | T23-10 | ✅ Yes | [ ] | `test -f sdd-status/templates/status-report.md && echo pass` |
| `sdd-status/evals/train.json` contains ≥ 20 entries | T23-11 | ✅ Yes | [ ] | `python3 -c "import json,sys; d=json.load(open('sdd-status/evals/train.json')); sys.exit(0 if len(d)>=20 else 1)"` |
| `sdd-status/eval-viewer/` directory exists | T23-12 | ✅ Yes | [ ] | `test -d sdd-status/eval-viewer && echo pass` |
| `sdd-status/scripts/validate_skill.py` passes | T23-13 | ✅ Yes | [ ] | `python3 sdd-status/scripts/validate_skill.py` |
| `sdd-status/SKILL.md` `name` is `sdd-status` | T23-14 | ✅ Yes | [ ] | `grep -q "^name: sdd-status$" sdd-status/SKILL.md && echo pass` |
| `sdd-status/SKILL.md` version is `"1.18.5"` | T23-14 | ✅ Yes | [ ] | `grep -q '"1.18.5"' sdd-status/SKILL.md && echo pass` |
| `sdd-status/SKILL.md` contains **Companion Skills** section | T23-14 | ✅ Yes | [ ] | `grep -q "Companion Skills" sdd-status/SKILL.md && echo pass` |
| `sdd-status/scripts/validate_skill.py` passes after SKILL.md rewrite | T23-14 | ✅ Yes | [ ] | `python3 sdd-status/scripts/validate_skill.py` |
| `sdd-status/evals/evals.json` contains exactly 6 prompts | T23-15 | ✅ Yes | [ ] | `python3 -c "import json,sys; d=json.load(open('sdd-status/evals/evals.json')); sys.exit(0 if len(d)==6 else 1)"` |
| `scripts/ci-validate.sh` references `sdd-status` | T23-17 | ✅ Yes | [ ] | `grep -q "sdd-status" scripts/ci-validate.sh && echo pass` |
| `scripts/ci-validate.sh` does not reference `status-sdd` | T23-17 | ✅ Yes | [ ] | `grep -qv "status-sdd" scripts/ci-validate.sh && echo pass` |
| `scripts/ci-validate.sh` passes without new warnings | T23-17 | ✅ Yes | [ ] | `bash scripts/ci-validate.sh` |
| `specs/spec-index.md` contains SPEC-120 through SPEC-124 | T23-18 | ✅ Yes | [ ] | `grep -c "^| SPEC-12[0-4]" specs/spec-index.md \| awk '{exit ($1!=5)}' && echo pass` |
| SPEC-003 in `specs/spec-index.md` references `sdd-status/` | T23-18 | ✅ Yes | [ ] | `grep "SPEC-003" specs/spec-index.md \| grep -q "sdd-status" && echo pass` |
| `specs/phases/phase-23/` snapshot contains required files | T23-19 | ✅ Yes | [ ] | `for f in plan.md tasks.md validation.md notes.md; do test -f "specs/phases/phase-23/$f" \|\| exit 1; done && echo pass` |
| `v1.18.5` tag exists | T23-19 | ✅ Yes | [ ] | `git tag \| grep -q "^v1.18.5$" && echo pass` |
| GitHub release `v1.18.5` visible | T23-19 | ✅ Yes | [ ] | `gh release view v1.18.5 --json tagName -q .tagName` |

---

## Optional Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `agents/status-commit-agent.yaml` exists (only if DEC-038 warrants) | T23-16 | ⬜ Conditional | ✅ N/A — DEC-038 no-go | `grep -q "T23-16" specs/decisions.md && echo pass` |

---

## Merge Readiness Checklist

- [ ] All required Phase 23 validation gates pass.
- [ ] Phase 23 snapshot committed to `specs/phases/phase-23/`.
- [ ] `CHANGELOG.md` updated with Phase 23 entries.
- [ ] `v1.18.5` tag published and GitHub release visible.
