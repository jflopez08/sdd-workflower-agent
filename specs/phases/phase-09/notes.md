# Phase 9 Notes

## Completion Date
2026-09-30

## Summary

Phase 9 elevated `quick-commit` from a single-branch (main-only) utility to a
general-purpose commit-and-push skill that works on any branch. All 13 tasks across 7
workstreams were completed, culminating in the v1.9.0 release.

Workstream A rewrote `quick-commit/SKILL.md` so the target branch is auto-detected via
`git branch --show-current`, with an advisory (not hard-stop) warning when the detected
branch is `main` or `master`. The design rationale was recorded in `specs/decisions.md` as
DEC-021. Workstream B added two reference files (`branch-strategy.md`,
`conventional-commits.md`). Workstream C added a commit-message template
(`templates/commit-message.md`). Workstream D delivered `scripts/validate_commit.py` — a
stdlib-only Python validator for conventional commit messages with advisory-only scope
checking (R-08 mitigation). Workstream E created the `agents/quick-commit-agent.yaml`
headless agent persona with a Go verdict (DEC-022) and an accompanying
`quick-commit/references/subagent-guide.md`. Workstream F added full eval infrastructure:
`evals.json` (6 prompts), `train.json` (≥ 20 entries), `eval-viewer/`, and
`scripts/validate_skill.py`; `scripts/ci-validate.sh` was updated to include `quick-commit`.
Workstream G updated `specs/spec-index.md` with SPEC-048–SPEC-052 and closed the phase with
the `v1.9.0` release.

## Deviations from Plan

- None. All 13 tasks completed as specified.

## Lessons Learned

### What Went Well

- Branch auto-detection via `git branch --show-current` is robust for most workflows and
  required no platform-specific handling — the command behaves identically on macOS and Linux.
- The advisory (not hard-stop) main-branch guard (DEC-021) proved to be the right UX choice:
  it makes the risk visible without breaking legitimate single-contributor or
  documentation-only repo workflows.
- `validate_commit.py` using only Python stdlib (no external dependencies) means it works
  out of the box in any CI environment without a requirements install step.

### What Could Improve

- The validation snapshot (`specs/phases/phase-09/validation.md`) carried several
  `⬜ PENDING` gates even at phase close due to the snapshot being taken from the plan-time
  file rather than the as-executed file. Future phases should update gates inline as each
  task closes rather than leaving them for the final snapshot.
- DEC-022 referenced `tasks.md T9-05` instead of `T9-06` in the Related Docs field
  (the agent persona task was T9-06, not T9-05). A minor numbering slip — decisions
  should be cross-checked against the task index before recording.

### Technical Insights

- The advisory-only scope check in `validate_commit.py` (R-08 mitigation) is the correct
  pattern for any validator that must be portable across projects: report unknown scopes to
  stderr but exit 0 so that project-local naming conventions never break the workflow.
- The `quick-commit-agent` Go verdict (DEC-022) established that even small utility skills
  benefit from a headless persona when the parent skill (`task-run`, `task-commit`) already
  carries significant context — the delegation pays for itself in context-window headroom.

## Risks Discovered

- R-08 (`validate_commit.py` rejects non-standard scopes) — mitigated: scope check is
  advisory only (exit 0 with WARNING on stderr).
- R-09 (advisory guard creates false sense of safety) — accepted: `branch-strategy.md`
  documents that remote branch protection is the authoritative gate; the advisory is a
  supplementary guardrail only.

## Follow-ups for Next Phase

- Phase 10 (`go-qa` skill enhancement) — see `specs/plan.md §Phase 10`.

## Metrics

- Tasks completed: 13 / 13
- Workstreams: 7 (A, B, C, D, E, F, G)
- New files created: 11 (`quick-commit/SKILL.md` rewrite, `references/branch-strategy.md`,
  `references/conventional-commits.md`, `references/subagent-guide.md`,
  `templates/commit-message.md`, `scripts/validate_commit.py`, `scripts/validate_skill.py`,
  `evals/evals.json`, `evals/train.json`, `eval-viewer/` contents,
  `agents/quick-commit-agent.yaml`)
- Modified files: 2 (`specs/decisions.md` DEC-021 + DEC-022, `scripts/ci-validate.sh`)
- Spec index entries added: SPEC-048 – SPEC-052
- Target release: v1.9.0

## References

- [`specs/plan.md §Phase 9`](../../../specs/plan.md) — objectives and exit criteria
- [`specs/decisions.md DEC-021`](../../../specs/decisions.md) — main-branch guard design (advisory vs. hard stop)
- [`specs/decisions.md DEC-022`](../../../specs/decisions.md) — `quick-commit-agent` persona disposition
- [`specs/risk-register.md R-08`](../../../specs/risk-register.md) — `validate_commit.py` scope validation advisory
- [`specs/risk-register.md R-09`](../../../specs/risk-register.md) — advisory guard false-safety acceptance
- [`specs/spec-index.md`](../../../specs/spec-index.md) — SPEC-048 – SPEC-052
