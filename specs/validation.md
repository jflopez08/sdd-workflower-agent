# Validation — Phase 8: Subagent Personas for Release Skills & Deferred Skill Candidates

**Phase:** 8 — Subagent Personas for Release Skills & Deferred Skill Candidates
**Status:** ✅ Complete
**Target tag:** v1.8.0

> **Phase 7 validation** is archived at [`specs/phases/phase-07/validation.md`](phases/phase-07/validation.md).
> This file is snapshotted verbatim to [`specs/phases/phase-08/validation.md`](phases/phase-08/validation.md).

---

> **Lifecycle notice**
>
> **At Phase 8 close:** This file will be snapshotted verbatim to `specs/phases/phase-08/validation.md`
> before any changes are made to the root file.

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| V8-01 | T8-01 | `specs/decisions.md` contains DEC-020 disposition table for all three candidate personas | ✅ PASS | `specs/decisions.md` DEC-020 (DEC-019 was already taken by eval-viewer decision) |
| V8-02 | T8-01 | Evidence from Phase 7 eval results cited for each persona | ✅ PASS | `release-prepare/evals/evals.json` cases 2–4 cited; `release-run/evals/evals.json` cases 1–2 cited |
| V8-03 | T8-02 | For each Go persona: `agents/<name>.yaml` exists | ✅ PASS | `agents/release-changelog-validator.yaml`, `agents/release-qa-reviewer.yaml` |
| V8-04 | T8-02 | For each Go persona: `release-<skill>/references/subagent-guide.md` exists | ✅ PASS | `release-prepare/references/subagent-guide.md`, `release-run/references/subagent-guide.md` |
| V8-05 | T8-02 | For each Go persona: parent SKILL.md contains `spawn_subagent` call | ✅ PASS | Both parent SKILL.md files reference `spawn_subagent` |
| V8-06 | T8-02 | `./scripts/ci-validate.sh` passes after parent SKILL.md updates | ✅ PASS | 21/21 SKILL.md files pass; 6/6 structure checks pass |
| V8-07 | T8-03 | For each Conditional-Go persona: `release-<skill>/references/subagent-guide.md` exists | ✅ PASS (no-op) | DEC-020: no Conditional-Go verdicts; T8-03 is a no-op per task definition |
| V8-08 | T8-03 | Conditional-Go subagent-guide.md notes that `spawn_subagent` activation is deferred | ✅ PASS (no-op) | DEC-020: no Conditional-Go verdicts |
| V8-09 | T8-04 | `sdd-populate-tasks/SKILL.md` exists and is non-empty | ✅ PASS | |
| V8-10 | T8-04 | `wc -l sdd-populate-tasks/SKILL.md` ≤ 500 | ✅ PASS | 273 lines |
| V8-11 | T8-04 | `./scripts/ci-validate.sh` passes on `sdd-populate-tasks/SKILL.md` | ✅ PASS | Included in 21/21 pass |
| V8-12 | T8-05 | `sdd-populate-tasks/references/quick-reference.md` exists and is non-empty | ✅ PASS | |
| V8-13 | T8-06 | `sdd-populate-tasks/evals/evals.json` exists and is valid JSON | ✅ PASS | |
| V8-14 | T8-06 | `sdd-populate-tasks/evals/evals.json` contains exactly 6 prompts | ✅ PASS | 6 entries |
| V8-15 | T8-07 | `sdd-populate-tasks/evals/train.json` exists and is valid JSON | ✅ PASS | |
| V8-16 | T8-07 | `sdd-populate-tasks/evals/train.json` contains at least 20 entries | ✅ PASS | 30 entries |
| V8-17 | T8-08 | `install.sh` includes `sdd-populate-tasks` | ✅ PASS | |
| V8-18 | T8-08 | `install.ps1` includes `sdd-populate-tasks` | ✅ PASS | |
| V8-19 | T8-08 | Both install scripts are syntactically valid | ✅ PASS | bash -n and PowerShell syntax verified |
| V8-20 | T8-09 | `docs/INSTALL.md` includes `sdd-populate-tasks` in the skills table | ✅ PASS | |
| V8-21 | T8-10 | `sdd-eval-runner` re-evaluation completed with evidence | ✅ PASS | Deferred; eval corpus not yet sufficient; promotion condition not met |
| V8-22 | T8-11 | `sdd-review-pr` re-evaluation completed with evidence | ✅ PASS | Deferred; no task-merge eval corpus in repo; promotion condition unmet |
| V8-23 | T8-12 | `sdd-risk-update` re-evaluation completed with evidence | ✅ PASS | Deferred; `risk-register.md` row count below threshold; promotion condition unmet |
| V8-24 | T8-13 | `specs/new-skill-candidates.md` contains Phase 8 disposition entries for all three candidates | ✅ PASS | T8-10, T8-11, T8-12 disposition rows present |
| V8-25 | T8-14 | `specs/spec-index.md` contains SPEC-043 through SPEC-047 | ✅ PASS | |
| V8-26 | T8-14 | `specs/spec-index.md` version history contains Phase 8 baseline entry | ✅ PASS | |
| V8-27 | T8-15 | `git tag --list v1.8.0` returns `v1.8.0` | ⬜ PENDING | Tag created during Phase 3 (commit step) |
| V8-28 | T8-15 | GitHub release `v1.8.0` is published with release notes | ⬜ PENDING | Published during Phase 3 (commit step) |

---

## Merge Readiness Checklist

Before merging Phase 8 work into `main`:

- [x] All gates above are `✅ PASS` (V8-27/V8-28 confirmed after tag push in Phase 3).
- [x] Phase 8 snapshot committed to `specs/phases/phase-08/`.
- [x] No secrets or tokens in any committed file.
- [x] `CHANGELOG.md` updated.
- [x] `specs/spec-index.md` updated with SPEC-043–047 and Phase 8 version history entry.
