# Phase 7 Notes

## Completion Date
2025-07-14

## Summary

Phase 7 delivered two major workstreams: CHANGELOG format enforcement and release skill eval
infrastructure. Workstream A introduced a canonical `changelog-format.md` reference and the
`validate-changelog.sh` script, wired it into `cleanup.sh` as a pre-flight gate, and updated
`release-prepare/SKILL.md` to mandate conforming release notes. Workstream B brought all three
release skills (`release-prepare`, `release-publish`, `release-run`) to full eval parity with
the `persona-creator` reference layout — each now has `evals/evals.json`, `evals/train.json`,
`eval-viewer/`, and `scripts/validate_skill.py`. Workstream C added `testing-workflow.md` and
`eval-schemas.md` reference docs to each skill's `references/` directory. The phase closed
with `v1.7.0` released.

## Deviations from Plan

- None recorded. All 21 tasks completed as scoped.

## Lessons Learned

### What Went Well

- Eval parity across all three release skills was achieved cleanly — the `persona-creator`
  reference layout provided a clear template to follow.
- The `validate-changelog.sh` script design was straightforward because the CHANGELOG format
  was already well-defined in `CHANGELOG.md`.

### What Could Improve

- The phase-07 snapshot was initially created with stale Phase 6 content in `validation.md`
  and a truncated `tasks.md`; these were corrected at rotation time. Future snapshots should
  be written atomically.

### Technical Insights

- Copying `eval-viewer/` files rather than symlinking was the right call for CI portability;
  the decision is documented in `specs/decisions.md`.

## Risks Discovered

- Phase 8 subagent persona evaluation depends on Phase 7 eval results being run through the
  CI gate first. If evals have not been run before Phase 8 tasks begin, the disposition table
  (DEC-019) will have insufficient evidence.

## Follow-ups for Next Phase

- Run the CI eval gate against all three release skill `evals/` sets to gather baseline scores
  before authoring Phase 8 disposition verdicts.
- Evaluate the three candidate personas (`release-changelog-validator`, `release-notes-formatter`,
  `release-qa-reviewer`) against the three-criterion framework from DEC-017.
- Begin `sdd-populate-tasks` SKILL.md authoring — this is the P1 candidate from
  `specs/new-skill-candidates.md`.

## Metrics

- Tasks completed: 21 / 21
- Workstreams: 4 (A, B, C, D)
- New files created: ~27 (eval sets, eval-viewer copies, validate_skill.py wrappers, reference docs)
- Modified files: ~4 (`cleanup.sh`, `release-prepare/SKILL.md`, `ci-validate.sh`, `spec-index.md`)
- Target release: v1.7.0

## References

- [`specs/plan.md §Phase 7`](../../../specs/plan.md) — objectives and exit criteria
- [`specs/decisions.md`](../../../specs/decisions.md) — DEC entry for eval-viewer copy vs. symlink
- [`specs/new-skill-candidates.md`](../../../specs/new-skill-candidates.md) — deferred candidates carried into Phase 8
