# Phase 13 Notes — `git-workflows` Skill Enhancement

> **Snapshot:** Created at phase close. Records deviations, lessons, and follow-ups.

---

## Summary

Phase 13 delivered the `git-workflows` skill enhancement and prepared all deliverables for the
v1.13.0 release. All 19 implementation tasks across workstreams A–H and G were completed.
`git-workflows/SKILL.md` was slimmed to ≤ 500 lines by extracting reference content into four
companion files, three templates, and three scripts. Two headless agent personas were added with a
hard local-vs-remote boundary. Full eval infrastructure was added. The `quick-commit` skill was
updated to delegate to the new shared assets. SDD docs (decisions, risks, validation, spec-index)
were updated.

## Deviations from Plan

- Task titles in Workstream G refer to "Phase 12 snapshot" but the task context is actually the
  Phase 13 rotation. The snapshot for Phase 12 was already present; T13-19 executed the Phase 13
  snapshot and Phase 14 rotation, matching the acceptance criteria precisely.
- T13-20 (Cut Release v1.13.0) is deferred to the next workflow run as it requires the release
  pipeline (sync-skill-versions, CHANGELOG update, and GitHub release).

## Lessons Learned

- The QA-skill enhancement pattern (core skill + references + templates + scripts + persona +
  evals) delivered Phase 13 on schedule with no scope changes.
- Separating local-Git and GitHub-remote concerns into distinct personas (git-workflows-runner vs
  gh-workflows-runner) prevented tool-selection ambiguity and kept each persona's system prompt
  focused.
- Validating evidence before snapshot creation avoids post-rotation PENDING gate issues
  (improvement over Phase 12 lesson).

## Risks Discovered

- R-17 documents hook file overwrite risk for `setup_hooks.sh`; mitigated by backup logic.
- R-18 documents `validate_commit.sh` blocking non-Conventional Commits; mitigated by
  `--advisory` flag.
- R-19 documents divergence between Python and shell commit validators; mitigated by
  `quick-commit` alignment work in Workstream H.

## Follow-ups for Phase 14

- Scope for Phase 14 has not yet been defined. It will be determined at Phase 13 release.
- Consider extending `git-workflows` with a merge-conflict resolution guide (additional reference
  file candidate).

## Metrics

- Tasks completed: 19 / 20 (T13-20 deferred to release workflow)
- Workstreams: 8 (A–H, G)
- Target release: v1.13.0
- `git-workflows/SKILL.md`: ≤ 500 lines
- `git-workflows/evals/evals.json`: ≥ 6 entries
- Reference files: 4 (`branching.md`, `commits.md`, `pull-requests.md`, `troubleshooting.md`)
- Templates: 3 (`commit-message.txt`, `pr-description.md`, `.gitmessage`)
- Scripts: 3 (`setup_hooks.sh`, `validate_commit.sh`, `clean_branches.sh`)
- Agent personas: 2 (`git-workflows-runner.yaml`, `gh-workflows-runner.yaml`)

## References

- [`specs/plan.md §Phase 13`](../../plan.md) — objectives and exit criteria
- [`specs/phases/phase-13/tasks.md`](tasks.md) — completed task record
- [`specs/phases/phase-13/validation.md`](validation.md) — frozen validation record
- [`CHANGELOG.md`](../../../CHANGELOG.md) — v1.13.0 release summary (pending T13-20)
