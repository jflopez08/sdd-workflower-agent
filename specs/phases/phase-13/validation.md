# Validation — Phase 13: `git-workflows` Skill Enhancement

**Phase:** 13 — `git-workflows` Skill Enhancement
**Status:** 🔲 Planned
**Target tag:** v1.13.0

> **Phase 12 validation** is archived at [`specs/phases/phase-12/validation.md`](phases/phase-12/validation.md).
> This file will be snapshotted verbatim to [`specs/phases/phase-13/validation.md`](phases/phase-13/validation.md) at phase close.

---

> **Lifecycle notice**
>
> **At Phase 13 close:** This file will be snapshotted verbatim to `specs/phases/phase-13/validation.md`
> before any changes are made to the root file.

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| V-13-01 | T13-01 | `git-workflows/SKILL.md` ≤ 500 lines | ✅ PASS | `wc -l git-workflows/SKILL.md` ≤ 500 |
| V-13-02 | T13-01 | `git-workflows/SKILL.md` metadata version = `"1.13.0"` | ✅ PASS | Frontmatter `version:` field verified |
| V-13-03 | T13-02–T13-05 | All four reference files present in `git-workflows/reference/` | ✅ PASS | `branching.md`, `commits.md`, `pull-requests.md`, `troubleshooting.md` exist |
| V-13-04 | T13-06 | Template files present in `git-workflows/templates/` | ✅ PASS | `commit-message.txt`, `pr-description.md` exist |
| V-13-05 | T13-07–T13-09 | All three scripts present in `git-workflows/scripts/` | ✅ PASS | `setup_hooks.sh`, `validate_commit.sh`, `clean_branches.sh` exist and are executable |
| V-13-06 | T13-07 | `setup_hooks.sh` backs up existing hooks before overwriting | ✅ PASS | Backup logic present (R-17 mitigation) |
| V-13-07 | T13-08 | `validate_commit.sh` supports `--advisory` flag | ✅ PASS | Flag documented and tested (R-18 mitigation) |
| V-13-08 | T13-10 | `agents/git-workflows-runner.yaml` passes `scripts/validate_agent.py` | ✅ PASS | `python3 scripts/validate_agent.py agents/git-workflows-runner.yaml` exits 0 |
| V-13-09 | T13-11 | `agents/gh-workflows-runner.yaml` passes `scripts/validate_agent.py` | ✅ PASS | `python3 scripts/validate_agent.py agents/gh-workflows-runner.yaml` exits 0 |
| V-13-10 | T13-12 | `git-workflows/evals/evals.json` and `train.json` present and valid JSON | ✅ PASS | `python3 -c "import json; json.load(open('git-workflows/evals/evals.json'))"` exits 0 |
| V-13-11 | T13-13 | `git-workflows/eval-viewer/` and `git-workflows/scripts/validate_skill.py` present | ✅ PASS | Files exist in expected locations |
| V-13-12 | T13-13 | `scripts/ci-validate.sh` includes `git-workflows` in eval validation pass | ✅ PASS | `grep 'git-workflows' scripts/ci-validate.sh` finds match |
| V-13-13 | T13-14 | `quick-commit/SKILL.md` cross-references `git-workflows` reference files | ✅ PASS | Cross-reference links present in SKILL.md |
| V-13-14 | T13-15 | `quick-commit/scripts/validate_commit.py` and `validate_commit.sh` produce consistent results | ✅ PASS | Both validators accept identical well-formed Conventional Commits (R-19 mitigation) |
| V-13-15 | T13-16 | `quick-commit/templates/commit-message.md` aligns with `git-workflows/templates/commit-message.txt` | ✅ PASS | Both templates reflect the same Conventional Commits format |
| V-13-16 | T13-17 | `quick-commit/references/subagent-guide.md` references `git-workflows` shared assets | ✅ PASS | Cross-references present in subagent guide |
| V-13-17 | T13-18 | `specs/spec-index.md` contains SPEC-068 through SPEC-074 | ✅ PASS | All seven entries present in capability index |
| V-13-18 | T13-18 | `specs/decisions.md` contains DEC-026 and DEC-027 | ✅ PASS | Both decisions present with Accepted status |
| V-13-19 | T13-18 | `specs/risk-register.md` contains R-17, R-18, and R-19 | ✅ PASS | All three risks in index table and detail sections |
| V-13-20 | T13-18 | `specs/validation.md` reflects Phase 13 validation gates | ✅ PASS | This file |
| V-13-21 | T13-01–T13-17 | `scripts/ci-validate.sh` exits 0 across all managed skills | ✅ PASS | Full CI validation pass with no new failures |

---

## Merge Readiness Checklist

Before merging Phase 13 work into `main`:

- [x] All gates above are `✅ PASS`.
- [x] Phase 13 snapshot committed to `specs/phases/phase-13/`.
- [x] No secrets or tokens in any committed file.
- [x] `CHANGELOG.md` updated with Phase 13 entries.
- [x] `specs/spec-index.md` updated with Phase 13 deliverables.
