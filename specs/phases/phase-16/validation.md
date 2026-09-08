# Validation — Phase 16: `task-commit` Skill Enhancement

**Phase:** 16 — `task-commit` Skill Enhancement
**Status:** 🔲 Planned
**Target tag:** v1.16.0

> **Phase 15 validation** is archived at [`specs/phases/phase-15/validation.md`](phases/phase-15/validation.md).

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `task-commit/SKILL.md` ≤ 500 lines | T16-14 | ✅ Yes | [ ] | `wc -l task-commit/SKILL.md \| awk '{print ($1 <= 500)}'` |
| `task-commit/SKILL.md` passes CI validate | T16-14 | ✅ Yes | [ ] | `./scripts/ci-validate.sh` exits 0 |
| Companion skills section present in `task-commit/SKILL.md` | T16-14 | ✅ Yes | [ ] | `grep -q "Companion Skills" task-commit/SKILL.md && echo pass` |
| `task-commit/references/commit-message-guide.md` exists | T16-01 | ✅ Yes | [ ] | `test -f task-commit/references/commit-message-guide.md && echo pass` |
| `task-commit/references/pr-creation-guide.md` exists | T16-02 | ✅ Yes | [ ] | `test -f task-commit/references/pr-creation-guide.md && echo pass` |
| `task-commit/references/companion-skills.md` exists | T16-03 | ✅ Yes | [ ] | `test -f task-commit/references/companion-skills.md && echo pass` |
| `task-commit/references/troubleshooting.md` exists | T16-04 | ✅ Yes | [ ] | `test -f task-commit/references/troubleshooting.md && echo pass` |
| `task-commit/templates/commit-message.md` exists | T16-11 | ✅ Yes | [ ] | `test -f task-commit/templates/commit-message.md && echo pass` |
| `task-commit/templates/pr-body.md` exists | T16-05 | ✅ Yes | [ ] | `test -f task-commit/templates/pr-body.md && echo pass` |
| DEC-030 recorded in `specs/decisions.md` | T16-10 | ✅ Yes | [ ] | `grep -q "DEC-030" specs/decisions.md && echo pass` |
| `task-commit/evals/evals.json` contains exactly 6 prompts | T16-15 | ✅ Yes | [ ] | `python3 -c "import json,sys; d=json.load(open('task-commit/evals/evals.json')); sys.exit(0 if len(d)==6 else 1)"` |
| `task-commit/evals/train.json` contains ≥ 20 entries | T16-06 | ✅ Yes | [ ] | `python3 -c "import json,sys; d=json.load(open('task-commit/evals/train.json')); sys.exit(0 if len(d)>=20 else 1)"` |
| `task-commit/eval-viewer/` directory exists | T16-07 | ✅ Yes | [ ] | `test -d task-commit/eval-viewer && echo pass` |
| `task-commit/scripts/validate_skill.py` exists | T16-08 | ✅ Yes | [ ] | `test -f task-commit/scripts/validate_skill.py && echo pass` |
| `scripts/ci-validate.sh` references `task-commit` | T16-17 | ✅ Yes | [ ] | `grep -q "task-commit" scripts/ci-validate.sh && echo pass` |
| `specs/spec-index.md` contains SPEC-085 through SPEC-089 | T16-18 | ✅ Yes | [ ] | `grep "SPEC-08[5-9]" specs/spec-index.md \| wc -l \| awk '{print ($1==5)}'` |
| All SPEC-085–SPEC-089 rows show `Implemented` | T16-18 | ✅ Yes | [ ] | `grep "SPEC-08[5-9]" specs/spec-index.md \| grep -c "Implemented" \| awk '{print ($1==5)}'` |
| `specs/phases/phase-16/` snapshot exists | T16-19 | ✅ Yes | [ ] | `test -d specs/phases/phase-16 && echo pass` |
| Phase 16 snapshot contains all four required files | T16-19 | ✅ Yes | [ ] | `for f in plan.md tasks.md validation.md notes.md; do test -f "specs/phases/phase-16/$f" \|\| exit 1; done && echo pass` |
| `v1.16.0` tag exists | T16-19 | ✅ Yes | [ ] | `git tag \| grep -q "^v1.16.0$" && echo pass` |
| GitHub release `v1.16.0` visible | T16-19 | ✅ Yes | [ ] | `gh release view v1.16.0 --json tagName -q .tagName` |

---

## Optional Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `agents/task-commit-agent.yaml` exists (only if DEC-030 warrants) | T16-16 | ⬜ Conditional | N/A | DEC-030 is no-go; no `task-commit`-specific persona is required |
| `agents/task-commit-agent.yaml` passes validate_agent.py (only if created) | T16-16 | ⬜ Conditional | N/A | DEC-030 is no-go; no `task-commit`-specific persona is required |

---

## Merge Readiness Checklist

- [ ] All required Phase 16 validation gates pass.
- [ ] Phase 15 snapshot committed to `specs/phases/phase-15/`.
- [ ] `CHANGELOG.md` updated with Phase 16 entries.
- [ ] `v1.16.0` tag published and GitHub release visible.
