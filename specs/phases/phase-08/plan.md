## Phase 8 — Subagent Personas for Release Skills & Deferred Skill Candidates

**Target Release:** v1.8.0
**Status:** ✅ Complete — 2026-08-31 — Snapshot: `specs/phases/phase-08/`
**Depends On:** Phase 7 complete (v1.7.0 released)

### Objectives

- Evaluate and, where justified, introduce agent personas that can be delegated to by the
  release skills via `spawn_subagent`, making release workflows more robust and composable.
- Deliver the highest-priority deferred skill candidate from `specs/new-skill-candidates.md`:
  `sdd-populate-tasks` (P1 — translate `plan.md` deliverables into a populated `tasks.md`).
- Evaluate the remaining deferred candidates (`sdd-eval-runner`, `sdd-review-pr`,
  `sdd-risk-update`) and produce a go/no-go disposition for each, updating
  `specs/new-skill-candidates.md`.

### Subagent Evaluation Framework

Before introducing any new agent persona, each candidate must be assessed against three
criteria derived from DEC-017 (subagent delegation strategy):

1. **Isolation benefit** — is the work sufficiently self-contained that a summary back
   to the parent skill is all that's needed (no deep context sharing required)?
2. **Context size savings** — would delegating reduce parent-skill context length
   meaningfully (e.g., large file reads, multi-step loops)?
3. **Idempotency** — can the subagent be retried on failure without side effects?

#### Candidate Personas for Evaluation

| Persona | Delegated By | Delegation Rationale |
|---------|-------------|---------------------|
| `release-changelog-validator` | `release-prepare`, `cleanup.sh` integration | Validates `RELEASE_NOTES.md` format against `references/changelog-format.md`; returns structured pass/fail with line-level errors. Isolated — reads two files, produces a report. |
| `release-notes-formatter` | `release-prepare` | Given raw commit log or partial notes, drafts a conforming `RELEASE_NOTES.md` section. Self-contained — input is a commit range, output is formatted markdown. |
| `release-qa-reviewer` | `release-run` | Post-publish QA check: verifies tag pushed, GitHub release visible, `CHANGELOG.md` updated, install scripts reference the new version. Read-only; can be retried safely. |

#### Disposition Rules

- A persona is **Go** if it passes all three criteria AND its absence creates a measurable
  gap in the release skill eval set results (from Phase 7 eval runs).
- A persona is **Conditional Go** if two of three criteria pass; implement as a reference
  doc first (e.g., `references/subagent-guide.md`) and activate the `spawn_subagent`
  call only after an eval-loop iteration confirms improvement.
- A persona is **Deferred** if it fails the isolation-benefit criterion — the work is
  better done inline in the parent skill.

### Deliverables

#### Workstream A — Subagent Persona Creation (post-evaluation)

- **A1** — Disposition table in `specs/decisions.md` (DEC-019 or next available) recording
  the go/no-go verdict for each candidate persona with evidence from Phase 7 eval results.

- **A2** — For each persona assessed as **Go**:
  - Create `agents/<persona-name>.yaml` — activate the `persona-creator` skill
    (`use_skill("persona-creator")`) before authoring (constitution.md §7.6).
  - Create `release-<skill>/references/subagent-guide.md` documenting the delegation
    contract: when to spawn, what context to pass, how to handle failure, expected output
    schema (following the pattern in `rotate-phase-sdd/references/subagent-guide.md`).
  - Update the parent SKILL.md to include the `spawn_subagent` call — activate the
    `skill-creator` skill (`use_skill("skill-creator")`) before making changes (§7.5).

- **A3** — For each persona assessed as **Conditional Go**:
  - Create the `references/subagent-guide.md` companion file only.
  - Leave `spawn_subagent` activation as a follow-up task in the next phase.

#### Workstream B — `sdd-populate-tasks` New Skill

- **B1 — `sdd-populate-tasks/SKILL.md`** — new skill (activate `skill-creator` before
  authoring) that reads a completed `## Phase N` section in `specs/plan.md` and generates
  a full `specs/tasks.md` task list. Must:
  - Extract Deliverables and Exit Criteria from the target phase section.
  - Generate task entries with IDs (`T<N>-XX`), goals (one sentence), sequential steps,
    verification blocks, expected file changes, and dependency chains.
  - Prepend a task index table.
  - Respect the `tasks.md` format defined in `sdd-docs/SKILL.md`.
  - Stay ≤ 500 lines.

- **B2 — `sdd-populate-tasks/references/quick-reference.md`** — condensed one-page
  reference for the task decomposition algorithm and output format rules.

- **B3 — `sdd-populate-tasks/evals/evals.json`** — 6 execution-quality eval prompts
  covering: (1) single-workstream phase with 3 deliverables, (2) multi-workstream phase
  with 5+ workstreams, (3) phase with deferred tasks carried forward from prior phase,
  (4) phase with explicit dependency chains between deliverables, (5) phase with exit
  criteria that map 1:N to tasks, (6) edge case where plan.md phase section is incomplete
  (error path: must ask for missing information rather than hallucinate).

- **B4 — `sdd-populate-tasks/evals/train.json`** — trigger-training eval set.

- **B5 — Update `install.sh` and `install.ps1`** — add `sdd-populate-tasks` to the
  managed skills array.

- **B6 — Update `docs/INSTALL.md`** — update skill count and table.

#### Workstream C — Deferred Candidate Re-evaluation

- **C1** — Re-evaluate `sdd-eval-runner` against the expanded eval corpus (which now
  includes `release-prepare`, `release-publish`, `release-run` from Phase 7). If the
  combined corpus size exceeds 10 skill directories with eval sets, promote to **Go**.

- **C2** — Re-evaluate `sdd-review-pr` using Phase 7 `task-merge` usage data from
  eval runs. If `task-merge` eval pass rate on SDD-specific PRs is below 85%, promote
  to **Go**.

- **C3** — Re-evaluate `sdd-risk-update` against current `specs/risk-register.md` row
  count. Promote to **Go** if row count exceeds 10 active rows by Phase 8 start.

- **C4** — Update `specs/new-skill-candidates.md` with Phase 8 disposition verdicts.

#### Workstream D — SDD Docs Phase 8

- Update `specs/spec-index.md` with SPEC-043–SPEC-047 (or next available).
- Update `specs/tasks.md` with Phase 8 tasks.
- Update `specs/validation.md` with Phase 8 validation gates.
- Snapshot Phase 7 → `specs/phases/phase-07/` and rotate root files.
- Cut `v1.8.0` release.

### Non-Goals for Phase 8

- Do **not** create agent personas that are assessed as **Deferred** under the evaluation
  framework above — defer to the next phase with updated evidence.
- Do **not** change the SKILL.md content of `release-prepare/`, `release-publish/`, or
  `release-run/` beyond the targeted `spawn_subagent` additions for activated personas.
- Do **not** create `sdd-eval-runner`, `sdd-review-pr`, or `sdd-risk-update` in this phase
  unless the re-evaluation criteria in Workstream C are met.
- Do **not** add new project-type support to the release skills (that is Phase 6 scope).

### Dependencies

- Phase 7 must be complete: all three release skill `evals/` sets must exist and have
  been run at least once through the CI eval gate.
- DEC-017 (subagent delegation strategy) from `decisions.md` governs persona authoring;
  all new agents must pass the three-criterion evaluation before being created.
- **`skill-creator` skill** must be activated (`use_skill("skill-creator")`) before any
  SKILL.md file in a managed skill directory is created or modified — this includes
  `sdd-populate-tasks/SKILL.md` and any parent SKILL.md updated in Workstream A
  (constitution.md §7.5).
- **`persona-creator` skill** must be activated (`use_skill("persona-creator")`) before
  any agent persona YAML file in `agents/` is created or modified (constitution.md §7.6).

### Exit Criteria

- [x] `specs/decisions.md` contains a DEC entry recording go/no-go verdicts for all three
      candidate personas with evidence from Phase 7 eval results.
- [x] For each persona rated **Go**: `agents/<name>.yaml` exists, `references/subagent-guide.md`
      exists, parent SKILL.md updated with active `spawn_subagent` call.
- [x] `sdd-populate-tasks/SKILL.md` exists, passes `./scripts/ci-validate.sh`, and is ≤ 500 lines.
- [x] `sdd-populate-tasks/evals/evals.json` contains 6 prompts and all pass the grader.
- [x] `install.sh` and `install.ps1` include `sdd-populate-tasks`.
- [x] `specs/new-skill-candidates.md` updated with Phase 8 disposition verdicts for
      `sdd-eval-runner`, `sdd-review-pr`, and `sdd-risk-update`.
- [x] `v1.8.0` tag published and GitHub release visible.

**Status:** ✅ Complete — 2026-08-31

