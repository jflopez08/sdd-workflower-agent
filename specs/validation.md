# Validation — Phase 8: Subagent Personas for Release Skills & Deferred Skill Candidates

**Phase:** 8 — Subagent Personas for Release Skills & Deferred Skill Candidates
**Status:** 🔵 Active
**Target tag:** v1.8.0

> **Phase 7 validation** is archived at [`specs/phases/phase-07/validation.md`](phases/phase-07/validation.md).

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
| V8-03 | T8-02 | For each Go persona: `agents/<name>.yaml` exists | ⬜ PENDING | |
| V8-04 | T8-02 | For each Go persona: `release-<skill>/references/subagent-guide.md` exists | ⬜ PENDING | |
| V8-05 | T8-02 | For each Go persona: parent SKILL.md contains `spawn_subagent` call | ⬜ PENDING | |
| V8-06 | T8-02 | `./scripts/ci-validate.sh` passes after parent SKILL.md updates | ⬜ PENDING | |
| V8-07 | T8-03 | For each Conditional-Go persona: `release-<skill>/references/subagent-guide.md` exists | ⬜ PENDING | |
| V8-08 | T8-03 | Conditional-Go subagent-guide.md notes that `spawn_subagent` activation is deferred | ⬜ PENDING | |
| V8-09 | T8-04 | `sdd-populate-tasks/SKILL.md` exists and is non-empty | ⬜ PENDING | |
| V8-10 | T8-04 | `wc -l sdd-populate-tasks/SKILL.md` ≤ 500 | ⬜ PENDING | |
| V8-11 | T8-04 | `./scripts/ci-validate.sh` passes on `sdd-populate-tasks/SKILL.md` | ⬜ PENDING | |
| V8-12 | T8-05 | `sdd-populate-tasks/references/quick-reference.md` exists and is non-empty | ⬜ PENDING | |
| V8-13 | T8-06 | `sdd-populate-tasks/evals/evals.json` exists and is valid JSON | ⬜ PENDING | |
| V8-14 | T8-06 | `sdd-populate-tasks/evals/evals.json` contains exactly 6 prompts | ⬜ PENDING | |
| V8-15 | T8-07 | `sdd-populate-tasks/evals/train.json` exists and is valid JSON | ⬜ PENDING | |
| V8-16 | T8-07 | `sdd-populate-tasks/evals/train.json` contains at least 20 entries | ⬜ PENDING | |
| V8-17 | T8-08 | `install.sh` includes `sdd-populate-tasks` | ⬜ PENDING | |
| V8-18 | T8-08 | `install.ps1` includes `sdd-populate-tasks` | ⬜ PENDING | |
| V8-19 | T8-08 | Both install scripts are syntactically valid | ⬜ PENDING | |
| V8-20 | T8-09 | `docs/INSTALL.md` includes `sdd-populate-tasks` in the skills table | ⬜ PENDING | |
| V8-21 | T8-10 | `sdd-eval-runner` re-evaluation completed with evidence | ⬜ PENDING | |
| V8-22 | T8-11 | `sdd-review-pr` re-evaluation completed with evidence | ✅ PASS | Deferred; no task-merge eval corpus in repo; promotion condition unmet |
| V8-23 | T8-12 | `sdd-risk-update` re-evaluation completed with evidence | ⬜ PENDING | |
| V8-24 | T8-13 | `specs/new-skill-candidates.md` contains Phase 8 disposition entries for all three candidates | ⬜ PENDING | |
| V8-25 | T8-14 | `specs/spec-index.md` contains SPEC-043 through SPEC-047 | ⬜ PENDING | |
| V8-26 | T8-14 | `specs/spec-index.md` version history contains Phase 8 baseline entry | ⬜ PENDING | |
| V8-27 | T8-15 | `git tag --list v1.8.0` returns `v1.8.0` | ⬜ PENDING | |
| V8-28 | T8-15 | GitHub release `v1.8.0` is published with release notes | ⬜ PENDING | |

---

## Merge Readiness Checklist

Before merging Phase 8 work into `main`:

- [ ] All gates above are `✅ PASS`.
- [ ] Phase 8 snapshot committed to `specs/phases/phase-08/`.
- [ ] No secrets or tokens in any committed file.
- [ ] `CHANGELOG.md` updated.
- [ ] `specs/spec-index.md` updated with SPEC-043–047 and v2.2 version history entry.
