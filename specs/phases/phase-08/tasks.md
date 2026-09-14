# Current Tasks — SDD Workflow Skills

**Phase:** 8 — Subagent Personas for Release Skills & Deferred Skill Candidates

**Version:** v1.7.0 → v1.8.0

**Target Release:** `v1.8.0`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> **At Phase 8 close:** This file will be snapshotted verbatim to `specs/phases/phase-08/tasks.md`
> before any changes are made to the root file.
>
> **Phase 7 tasks** are archived in [`specs/phases/phase-07/tasks.md`](phases/phase-07/tasks.md).

---

## Phase 8 — Subagent Personas for Release Skills & Deferred Skill Candidates

### Overview

Phase 8 focuses on two major areas. Workstream A evaluates three candidate subagent personas
(`release-changelog-validator`, `release-notes-formatter`, `release-qa-reviewer`) against the
three-criterion framework from DEC-017 and, for each persona rated **Go**, creates the agent
YAML, `references/subagent-guide.md`, and updates the parent SKILL.md. Workstream B delivers
`sdd-populate-tasks`, the P1 deferred skill candidate that translates a `plan.md` phase section
into a fully populated `tasks.md`. Workstream C re-evaluates the remaining deferred candidates
(`sdd-eval-runner`, `sdd-review-pr`, `sdd-risk-update`) and updates their disposition.
Workstream D closes the phase.

**Workstreams:**
- **A**: Subagent Persona Creation — 3+ tasks (count depends on disposition verdicts)
- **B**: `sdd-populate-tasks` New Skill — 6 tasks
- **C**: Deferred Candidate Re-evaluation — 4 tasks
- **D**: SDD Docs & Phase Close — 2 tasks

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|------------|--------|
| T8-01 | Disposition table for candidate personas (DEC-020) | A | [x] |
| T8-02 | Create Go-verdict persona agents and guides | A | [x] |
| T8-03 | Create Conditional-Go reference guides | A | [ ] |
| T8-04 | Create `sdd-populate-tasks/SKILL.md` | B | [x] |
| T8-05 | Create `sdd-populate-tasks/references/quick-reference.md` | B | [x] |
| T8-06 | Create `sdd-populate-tasks/evals/evals.json` | B | [x] |
| T8-07 | Create `sdd-populate-tasks/evals/train.json` | B | [x] |
| T8-08 | Update `install.sh` and `install.ps1` for `sdd-populate-tasks` | B | [x] |
| T8-09 | Update `docs/INSTALL.md` skill count and table | B | [x] |
| T8-10 | Re-evaluate `sdd-eval-runner` against expanded eval corpus | C | [x] |
| T8-11 | Re-evaluate `sdd-review-pr` using Phase 7 `task-merge` usage data | C | [x] |
| T8-12 | Re-evaluate `sdd-risk-update` against `risk-register.md` row count | C | [x] |
| T8-13 | Update `specs/new-skill-candidates.md` with Phase 8 dispositions | C | [x] |
| T8-14 | Update `specs/spec-index.md` with SPEC-043–SPEC-047 | D | [x] |
| T8-15 | Cut Release `v1.8.0` | D | [x] |

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including 7 and 8**
>
> These rules are codified in [`constitution.md §7.5`](constitution.md) and
> [`§7.6`](constitution.md) and enforced at PR review time (§6.2 checklist):
>
> - **Any SKILL.md in a managed skill directory that is created or modified** (including
>   `release-prepare/`, `release-publish/`, `release-run/`, `sdd-populate-tasks/`, and all
>   directories listed in `constitution.md §7.5`) — activate `skill-creator` first:
>   ```
>   use_skill("skill-creator")
>   ```
>
> - **Any agent persona YAML file in `agents/` that is created or modified** — activate
>   `persona-creator` first:
>   ```
>   use_skill("persona-creator")
>   ```
>
> A task that modifies both a SKILL.md and an `agents/` file must activate **both** skills
> before proceeding.

---

## Upcoming Phases

| Phase | Title | Target Release |
|-------|-------|----------------|
| Phase 9 | TBD | **v1.9.0** |

> Phase 9 scope will be defined when Phase 8 is closed and deferred candidates are re-evaluated.

---

## Workstream A — Subagent Persona Creation

### T8-01 — Disposition Table for Candidate Personas (DEC-019)

**Objective:** Evaluate the three candidate subagent personas against the three-criterion
framework from DEC-017 and record go/no-go verdicts in `specs/decisions.md` as DEC-019
(or next available).

**Expected changes:**
- `specs/decisions.md` (new entry: DEC-019 disposition table)

**Dependencies:** Phase 7 eval results must be available (CI eval gate run against all three
release skill `evals/` sets at least once).

**Implementation Steps:**
1. Read `specs/decisions.md` to determine the next available DEC number.
2. Read Phase 7 eval run results (or CI output) to gather evidence for each persona.
3. Evaluate each candidate against the three criteria from DEC-017:
   - **Isolation benefit** — is the work self-contained with summary-back sufficient?
   - **Context size savings** — does delegation reduce parent-skill context meaningfully?
   - **Idempotency** — can the subagent be retried without side effects?
4. Apply disposition rules:
   - **Go** = all three criteria pass AND absence creates a measurable gap in eval results.
   - **Conditional Go** = two of three criteria pass; create reference doc only, no `spawn_subagent`.
   - **Deferred** = fails isolation-benefit criterion.
5. Write a new DEC entry with the verdict table and supporting evidence for all three candidates:
   - `release-changelog-validator`
   - `release-notes-formatter`
   - `release-qa-reviewer`

**Validation:**
```bash
grep 'DEC-019\|release-changelog-validator\|release-notes-formatter\|release-qa-reviewer' specs/decisions.md
# Expected: multiple matches
```

**Gate:** `specs/decisions.md` contains a new DEC entry with go/no-go verdicts for all three
candidate personas, with evidence cited from Phase 7 eval results.

---

### T8-02 — Create Go-Verdict Persona Agents and Guides

**Objective:** For each persona assessed as **Go** in T8-01, create the agent YAML, the
`references/subagent-guide.md` companion, and update the parent SKILL.md.

**Expected changes (per Go persona):**
- `agents/<persona-name>.yaml` (new file)
- `release-<skill>/references/subagent-guide.md` (new file)
- `release-<skill>/SKILL.md` (modified — adds `spawn_subagent` call)

**Dependencies:** T8-01 (disposition verdicts required first)

**Implementation Steps:**
1. Activate the `persona-creator` skill before authoring any `agents/` YAML
   (`use_skill("persona-creator")`).
2. Activate the `skill-creator` skill before modifying any SKILL.md
   (`use_skill("skill-creator")`).
3. For each Go-verdict persona:
   a. Create `agents/<persona-name>.yaml` following the pattern in existing agent YAMLs.
   b. Create `release-<skill>/references/subagent-guide.md` documenting the delegation
      contract: when to spawn, what context to pass, how to handle failure, expected output
      schema. Follow the pattern in `rotate-phase-sdd/references/subagent-guide.md`.
   c. Update the parent SKILL.md to add the `spawn_subagent` call at the appropriate step.
4. If no personas are assessed as Go, this task is a no-op — document that in T8-01's DEC entry.

**Validation:**
```bash
# For each Go persona (adapt to actual verdicts):
ls agents/<persona-name>.yaml
ls release-<skill>/references/subagent-guide.md
grep 'spawn_subagent' release-<skill>/SKILL.md
./scripts/ci-validate.sh && echo PASS || echo FAIL
```

**Gate:** Each Go persona has a `agents/` YAML, a `subagent-guide.md`, and the parent SKILL.md
references `spawn_subagent`; `ci-validate.sh` passes.

---

### T8-03 — Create Conditional-Go Reference Guides

**Objective:** For each persona assessed as **Conditional Go** in T8-01, create the
`references/subagent-guide.md` companion only. Leave `spawn_subagent` activation as a
follow-up task in the next phase.

**Expected changes (per Conditional-Go persona):**
- `release-<skill>/references/subagent-guide.md` (new file)

**Dependencies:** T8-01

**Implementation Steps:**
1. For each Conditional-Go persona, create `release-<skill>/references/subagent-guide.md`
   documenting the delegation contract, clearly noting that `spawn_subagent` activation is
   deferred pending further eval evidence.
2. If no personas are assessed as Conditional Go, this task is a no-op.

**Validation:**
```bash
# For each Conditional-Go persona (adapt to actual verdicts):
ls release-<skill>/references/subagent-guide.md
grep -i 'deferred\|conditional\|follow-up' release-<skill>/references/subagent-guide.md
```

**Gate:** Each Conditional-Go persona has a `subagent-guide.md`; the file explicitly notes
that `spawn_subagent` activation is deferred.

---

## Workstream B — `sdd-populate-tasks` New Skill

### T8-04 — Create `sdd-populate-tasks/SKILL.md`

**Objective:** Author the new `sdd-populate-tasks` skill that reads a completed `## Phase N`
section from `specs/plan.md` and generates a full `specs/tasks.md` task list.

**Expected changes:**
- `sdd-populate-tasks/SKILL.md` (new file)
- `sdd-populate-tasks/` directory (new)

**Dependencies:** None

**Implementation Steps:**
1. Activate the `skill-creator` skill before authoring (constitution.md §7.5):
   `use_skill("skill-creator")`
2. Read `sdd-docs/SKILL.md` to understand the `tasks.md` format this skill must produce.
3. Read `specs/plan.md §Phase 8` (and one prior phase section) to understand typical plan
   structure: Deliverables, Exit Criteria, Dependencies, Non-Goals.
4. Write `sdd-populate-tasks/SKILL.md` covering:
   - **Input**: target phase section in `specs/plan.md` (specified by phase number or heading).
   - **Algorithm**: extract Deliverables → map to tasks with IDs (`T<N>-XX`); extract Exit
     Criteria → map to task validation blocks; infer dependency chains from deliverable order.
   - **Output format**: each task must have Goal (one sentence), Steps, Validation block,
     Expected File Changes, and Dependency field; prepend a Task Index table.
   - **Constraints**: stay ≤ 500 lines; reference `sdd-docs/SKILL.md` for format rules.
5. Verify `wc -l sdd-populate-tasks/SKILL.md` ≤ 500.

**Validation:**
```bash
[ -s sdd-populate-tasks/SKILL.md ] && echo OK || echo FAIL
wc -l sdd-populate-tasks/SKILL.md
# Expected: ≤ 500
./scripts/ci-validate.sh && echo PASS || echo FAIL
```

**Gate:** File exists, passes `ci-validate.sh`, and is ≤ 500 lines.

---

### T8-05 — Create `sdd-populate-tasks/references/quick-reference.md`

**Objective:** Produce a condensed one-page reference for the task decomposition algorithm
and output format rules used by `sdd-populate-tasks`.

**Expected changes:**
- `sdd-populate-tasks/references/quick-reference.md` (new file)
- `sdd-populate-tasks/references/` directory (new)

**Dependencies:** T8-04

**Implementation Steps:**
1. Summarise the decomposition algorithm from T8-04 in a compact reference format:
   - Input structure (plan.md sections read)
   - Mapping rules (Deliverable → Task ID, Steps, Validation)
   - Output format checklist (Index table, fields, line limit)
   - Common edge cases (deferred tasks, 1:N exit-criteria mapping, missing deliverable details)

**Validation:**
```bash
[ -s sdd-populate-tasks/references/quick-reference.md ] && echo OK || echo FAIL
```

**Gate:** File exists and is non-empty; covers algorithm, output format, and edge cases.

---

### T8-06 — Create `sdd-populate-tasks/evals/evals.json`

**Objective:** Create 6 execution-quality eval prompts for `sdd-populate-tasks` covering
the required scenario dimensions.

**Expected changes:**
- `sdd-populate-tasks/evals/evals.json` (new file)
- `sdd-populate-tasks/evals/` directory (new)

**Dependencies:** T8-04

**Implementation Steps:**
1. Read an existing `evals.json` (e.g., `sdd-docs/evals/evals.json`) to match the schema.
2. Write 6 eval prompts covering:
   1. Single-workstream phase with 3 deliverables.
   2. Multi-workstream phase with 5+ workstreams.
   3. Phase with deferred tasks carried forward from a prior phase.
   4. Phase with explicit dependency chains between deliverables.
   5. Phase with exit criteria that map 1:N to tasks.
   6. Edge case: `plan.md` phase section is incomplete — must ask for missing information
      rather than hallucinate task details.

**Validation:**
```bash
[ -s sdd-populate-tasks/evals/evals.json ] && echo OK || echo FAIL
python3 -c "import json; d=json.load(open('sdd-populate-tasks/evals/evals.json')); print(len(d))"
# Expected: 6
```

**Gate:** File exists and is valid JSON with exactly 6 prompts covering all scenario dimensions.

---

### T8-07 — Create `sdd-populate-tasks/evals/train.json`

**Objective:** Create a trigger-training eval set for `sdd-populate-tasks` with at least 20
entries covering documented trigger phrases and near-miss variants.

**Expected changes:**
- `sdd-populate-tasks/evals/train.json` (new file)

**Dependencies:** T8-06

**Implementation Steps:**
1. Read `sdd-populate-tasks/SKILL.md` to extract documented trigger phrases.
2. Read an existing `train.json` to match the schema.
3. Write at least 20 entries covering positive examples (should trigger `sdd-populate-tasks`)
   and negative/near-miss examples (e.g., "update tasks.md" without context about plan.md
   should not blindly trigger this skill).

**Validation:**
```bash
[ -s sdd-populate-tasks/evals/train.json ] && echo OK || echo FAIL
python3 -c "import json; d=json.load(open('sdd-populate-tasks/evals/train.json')); print(len(d))"
# Expected: ≥ 20
```

**Gate:** File exists and is valid JSON with at least 20 entries including positive and
near-miss examples.

---

### T8-08 — Update `install.sh` and `install.ps1` for `sdd-populate-tasks`

**Objective:** Add `sdd-populate-tasks` to the managed skills array in both install scripts
so it is installed alongside the other SDD skills.

**Expected changes:**
- `install.sh` (modified)
- `install.ps1` (modified)

**Dependencies:** T8-04

**Implementation Steps:**
1. Read `install.sh` to find the managed skills array.
2. Add `sdd-populate-tasks` in alphabetical order (or following the existing sort convention).
3. Apply the same change to `install.ps1`.
4. Verify the install scripts are syntactically valid.

**Validation:**
```bash
grep 'sdd-populate-tasks' install.sh && echo OK || echo FAIL
grep 'sdd-populate-tasks' install.ps1 && echo OK || echo FAIL
bash -n install.sh && echo VALID || echo INVALID
```

**Gate:** `sdd-populate-tasks` appears in both install scripts; scripts are syntactically valid.

---

### T8-09 — Update `docs/INSTALL.md` Skill Count and Table

**Objective:** Update the skill count and skill table in `docs/INSTALL.md` to include
`sdd-populate-tasks`.

**Expected changes:**
- `docs/INSTALL.md` (modified)

**Dependencies:** T8-08

**Implementation Steps:**
1. Read `docs/INSTALL.md` to find the skill count figure and the skills table.
2. Increment the skill count by 1.
3. Add a row for `sdd-populate-tasks` with its description, following the existing row format.

**Validation:**
```bash
grep 'sdd-populate-tasks' docs/INSTALL.md && echo OK || echo FAIL
```

**Gate:** `docs/INSTALL.md` includes `sdd-populate-tasks` in the skills table with an accurate count.

---

## Workstream C — Deferred Candidate Re-evaluation

### T8-10 — Re-evaluate `sdd-eval-runner`

**Objective:** Re-evaluate the `sdd-eval-runner` candidate against the expanded eval corpus
now that Phase 7 has added three more skill directories with eval sets.

**Expected changes:**
- `specs/new-skill-candidates.md` (minor update — disposition field for `sdd-eval-runner`)

**Dependencies:** T8-01 (Phase 7 eval corpus must be established)

**Implementation Steps:**
1. Read `specs/new-skill-candidates.md` to review the current `sdd-eval-runner` entry
   and its prior disposition rationale.
2. Count the number of skill directories that now have `evals/` sets (should include the
   three release skills added in Phase 7).
3. If the combined corpus has ≥ 10 skill directories with eval sets: disposition = **Go**.
4. Otherwise: disposition = **Deferred** with updated evidence.
5. Record the finding in the candidate entry (full write in T8-13).

**Validation:**
```bash
# Count eval-equipped skill directories:
find . -name 'evals.json' -path '*/evals/*' | grep -v 'node_modules' | wc -l
```

**Gate:** Re-evaluation completed with evidence recorded; disposition updated in T8-13.

---

### T8-11 — Re-evaluate `sdd-review-pr`

**Objective:** Re-evaluate the `sdd-review-pr` candidate using Phase 7 `task-merge` usage
data from eval runs.

**Expected changes:**
- `specs/new-skill-candidates.md` (minor update — disposition for `sdd-review-pr`)

**Dependencies:** T8-01

**Implementation Steps:**
1. Read `specs/new-skill-candidates.md` to review the current `sdd-review-pr` entry.
2. Check Phase 7 CI eval results for `task-merge` pass rate on SDD-specific PRs.
3. If pass rate on SDD-specific PRs is below 85%: disposition = **Go**.
4. Otherwise: disposition = **Deferred** with updated evidence.

**Validation:**
```bash
grep 'sdd-review-pr' specs/new-skill-candidates.md
```

**Gate:** Re-evaluation completed with evidence; disposition updated in T8-13.

---

### T8-12 — Re-evaluate `sdd-risk-update`

**Objective:** Re-evaluate the `sdd-risk-update` candidate against the current
`specs/risk-register.md` active row count.

**Expected changes:**
- `specs/new-skill-candidates.md` (minor update — disposition for `sdd-risk-update`)

**Dependencies:** None

**Implementation Steps:**
1. Read `specs/risk-register.md` and count rows with active status.
2. If active row count exceeds 10: disposition = **Go**.
3. Otherwise: disposition = **Deferred** with updated count as evidence.

**Validation:**
```bash
grep -c '| R' specs/risk-register.md  # approximate active row count
grep 'sdd-risk-update' specs/new-skill-candidates.md
```

**Gate:** Re-evaluation completed with evidence; disposition updated in T8-13.

---

### T8-13 — Update `specs/new-skill-candidates.md` with Phase 8 Dispositions

**Objective:** Write final Phase 8 disposition verdicts for `sdd-eval-runner`, `sdd-review-pr`,
and `sdd-risk-update` into `specs/new-skill-candidates.md`.

**Expected changes:**
- `specs/new-skill-candidates.md` (modified)

**Dependencies:** T8-10, T8-11, T8-12

**Implementation Steps:**
1. Read `specs/new-skill-candidates.md` in full.
2. For each of the three candidates, update the disposition field and add a Phase 8 evidence
   note with the criteria values observed (eval corpus count, pass rate, active row count).
3. For any candidate promoted to **Go**, note that implementation is deferred to Phase 9
   (Phase 8 scope only covers `sdd-populate-tasks`).

**Validation:**
```bash
grep 'Phase 8\|sdd-eval-runner\|sdd-review-pr\|sdd-risk-update' specs/new-skill-candidates.md
# Expected: multiple matches with Phase 8 evidence entries
```

**Gate:** All three candidates have Phase 8 disposition entries with supporting evidence.

---

## Workstream D — SDD Docs & Phase Close

### T8-14 — Update `specs/spec-index.md` with SPEC-043–SPEC-047

**Objective:** Register Phase 8 deliverables as new capability areas in the spec index.

**Expected changes:**
- `specs/spec-index.md` (modified)

**Dependencies:** None (can run in parallel)

**Implementation Steps:**
1. Add rows to the Capability Index table:
   - SPEC-043: Subagent persona disposition framework (DEC-019) — Planned, Phase 8
   - SPEC-044: `sdd-populate-tasks` skill — Planned, Phase 8
   - SPEC-045: `sdd-populate-tasks` eval set — Planned, Phase 8
   - SPEC-046: Deferred candidate re-evaluation (Phase 8) — Planned, Phase 8
   - SPEC-047: Subagent guide reference docs (Phase 8) — Planned, Phase 8
2. Add a `v2.2` version history entry.

**Validation:**
```bash
grep 'SPEC-043\|SPEC-044\|SPEC-045\|SPEC-046\|SPEC-047' specs/spec-index.md
# Expected: five matches
```

**Gate:** `spec-index.md` contains SPEC-043 through SPEC-047 rows; version history contains
a Phase 8 baseline entry.

---

### T8-15 — Cut Release `v1.8.0`

**Objective:** Tag and publish the `v1.8.0` release after all workstreams are complete.

**Expected changes:**
- `VERSION` file updated to `1.8.0`
- All `*/SKILL.md` `metadata.version` fields updated via `sync-skill-versions.sh`
- `release-notes/RELEASE_NOTES.md` written
- Git tag `v1.8.0` created and pushed
- GitHub release published

**Dependencies:** T8-01 through T8-14 all complete

**Implementation Steps:**
1. Run `/release-prepare` to draft `release-notes/RELEASE_NOTES.md` and bump VERSION.
2. Review and confirm the release notes.
3. Run `/release-publish v1.8.0` to tag, sync, validate, and publish.
4. Run `./scripts/cleanup.sh` to update `CHANGELOG.md`.
5. Snapshot Phase 8 → `specs/phases/phase-08/`.

**Validation:**
```bash
cat VERSION            # Expected: 1.8.0
git tag | grep v1.8.0  # Expected: v1.8.0
./scripts/ci-validate.sh && echo PASS || echo FAIL
```

**Gate:** `VERSION` = `1.8.0`; git tag `v1.8.0` exists; GitHub release `v1.8.0` published
with release notes; `ci-validate.sh` passes on the tagged commit.
