# Current Tasks — SDD Workflow Skills

**Phase:** 5 — New Skills, Subagent Personas & Workflow Completion

**Version:** v1.4.0 – v1.5.0

**Target Release:** `v1.5.0`

**Status:** 🔵 Active — Phase 4 complete (v1.4.0 released); Phase 5 execution in progress

---

> **Lifecycle notice**
>
> **At Phase 5 close:** This file will be snapshotted verbatim to `specs/phases/phase-05/tasks.md`
> before any changes are made to the root file.
>
> **Phase 4 tasks** are archived in [`specs/phases/phase-04/tasks.md`](phases/phase-04/tasks.md).

---

## Phase 5 — New Skills, Subagent Personas & Workflow Completion

### Overview

Phase 5 completes the SDD workflow skills project by delivering two new high-value skills,
upgrading three existing skills with real subagent integration, and updating the install
infrastructure to include all new skills.

**New skills:** Two skills identified during Phase 4 gap analysis are authored:
- **`sdd-validate`** — structural validator for `specs/` documents; reports gaps, missing
  sections, and policy violations against `specs/constitution.md`.
- **`sdd-plan-next-phase`** — guided workflow for drafting the next phase section in
  `specs/plan.md` based on `requirements.md` and current phase exit status.

**Subagent enhancement:** Three existing skills are upgraded to use the agent personas
drafted in Phase 3 (`agents/sdd-snapshot-agent.yaml`, `agents/sdd-status-analyzer.yaml`):
- `rotate-phase-sdd` — delegates parallel snapshot file creation to `sdd-snapshot-agent`.
- `status-sdd` — delegates large task list progress analysis to `sdd-status-analyzer`.

**Install script updates:** `install.sh` and `install.ps1` are updated to include the two
new skills, bringing the total managed skill count to 19.

**Phase 5 drivers:**
- Phase 4 delivered eval infrastructure but the two new skills identified via `new-skill-candidates.md`
  remain unauthored; the gap is now formally tracked.
- The `agents/` personas drafted in Phase 3 have never been activated — subagent calls in
  `rotate-phase-sdd` and `status-sdd` are still placeholder comments.
- Install scripts currently list 17 skills; the two Phase 5 additions require a coordinated
  update to both `install.sh` and `install.ps1`.

**Workstreams:**
- **A**: New Skills — 2 tasks
- **B**: Subagent Enhancement — 2 tasks
- **C**: Install Script Updates — 1 task
- **D**: SDD Docs & Phase Close — 4 tasks

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|-----------|--------|
| T5-01 | Author `sdd-validate/SKILL.md` | A | [x] |
| T5-02 | Author `sdd-plan-next-phase/SKILL.md` | A | [x] |
| T5-03 | Activate subagent calls in `rotate-phase-sdd/SKILL.md` | B | [x] |
| T5-04 | Activate subagent calls in `status-sdd/SKILL.md` | B | [x] |
| T5-05 | Update `install.sh`, `install.ps1`, and `docs/INSTALL.md` | C | [x] |
| T5-06 | Update SDD docs for Phase 5 | D | [ ] |
| T5-07 | Snapshot Phase 4 → `specs/phases/phase-04/` | D | [x] |
| T5-08 | Update `specs/spec-index.md` and `specs/decisions.md` | D | [ ] |
| T5-09 | Cut release `v1.5.0` | D | [ ] |

> **T5-07 pre-completed:** Phase 4 snapshot was created during phase rotation on 2025-01-26.

---

## Workstream A — New Skills

### T5-01 — Author `sdd-validate/SKILL.md`

**Objective:** Author a new `sdd-validate` skill that validates all SDD documents in a
`specs/` folder against the structural rules in `specs/constitution.md`. The skill should
report gaps, missing required sections, and policy violations in a structured checklist.

**Expected changes:**
- `sdd-validate/SKILL.md` (new file, ≤ 500 lines, correct frontmatter)
- `sdd-validate/references/` — at minimum `quick-reference.md`

**Dependencies:** `specs/new-skill-candidates.md` (gap analysis), `specs/constitution.md`

**Implementation Steps:**
1. Activate the `skill-creator` skill for authoring guidance.
2. Review `specs/constitution.md` for the structural rules the skill must enforce.
3. Review `specs/new-skill-candidates.md` for the approved scope of `sdd-validate`.
4. Draft frontmatter: `name`, `description`, `metadata` (including `version: "1.5.0"`).
5. Write skill body: trigger conditions, step-by-step validation workflow, output format.
6. Keep total line count ≤ 500.
7. Create `sdd-validate/references/quick-reference.md` with validation checklist.
8. Run `./scripts/validate-skill.sh sdd-validate` to confirm structure passes.

**Validation:**
```bash
[ -s sdd-validate/SKILL.md ] && echo OK || echo FAIL
wc -l sdd-validate/SKILL.md  # Expected: ≤ 500
./scripts/validate-skill.sh sdd-validate && echo PASS || echo FAIL
```

**Gate:** File exists; line count ≤ 500; `validate-skill.sh` exits 0; `references/` subdirectory present.

---

### T5-02 — Author `sdd-plan-next-phase/SKILL.md`

**Objective:** Author a new `sdd-plan-next-phase` skill that guides the user through
drafting the next phase section in `specs/plan.md`. The skill reads the current phase's
exit status from `specs/tasks.md` and `specs/validation.md`, then scaffolds objectives,
deliverables, and exit criteria for the following phase.

**Expected changes:**
- `sdd-plan-next-phase/SKILL.md` (new file, ≤ 500 lines, correct frontmatter)
- `sdd-plan-next-phase/references/` — at minimum `quick-reference.md`

**Dependencies:** T5-01 (establishes new-skill authoring pattern for Phase 5)

**Implementation Steps:**
1. Activate the `skill-creator` skill for authoring guidance.
2. Review `specs/new-skill-candidates.md` for the approved scope of `sdd-plan-next-phase`.
3. Review `specs/plan.md` Phase 3, 4, and 5 sections as reference examples of the target output format.
4. Draft frontmatter: `name`, `description`, `metadata` (including `version: "1.5.0"`).
5. Write skill body: trigger conditions, discovery workflow (read current exit status, infer next phase shape), output format (objectives, deliverables, exit criteria sections).
6. Keep total line count ≤ 500.
7. Create `sdd-plan-next-phase/references/quick-reference.md` with phase-planning checklist.
8. Run `./scripts/validate-skill.sh sdd-plan-next-phase` to confirm structure passes.

**Validation:**
```bash
[ -s sdd-plan-next-phase/SKILL.md ] && echo OK || echo FAIL
wc -l sdd-plan-next-phase/SKILL.md  # Expected: ≤ 500
./scripts/validate-skill.sh sdd-plan-next-phase && echo PASS || echo FAIL
```

**Gate:** File exists; line count ≤ 500; `validate-skill.sh` exits 0; `references/` subdirectory present.

---

## Workstream B — Subagent Enhancement

### T5-03 — Activate subagent calls in `rotate-phase-sdd/SKILL.md`

**Objective:** Replace the placeholder subagent comment in `rotate-phase-sdd/SKILL.md` with
a real `spawn_subagent` call that delegates parallel snapshot file creation to the
`sdd-snapshot-agent` persona defined in `agents/sdd-snapshot-agent.yaml`.

**Expected changes:**
- `rotate-phase-sdd/SKILL.md` (modified — subagent call activated)
- `agents/sdd-snapshot-agent.yaml` (updated to production-ready persona if needed)

**Dependencies:** T5-01 (pattern for Phase 5 skill edits established), Phase 3 agent stubs present

**Implementation Steps:**
1. Review `agents/sdd-snapshot-agent.yaml` for the current persona definition.
2. Identify the section in `rotate-phase-sdd/SKILL.md` where snapshot creation occurs.
3. Replace the placeholder with a `spawn_subagent` call: pass the list of files to snapshot,
   the source directory, and the destination `specs/phases/phase-XX/` path.
4. Update `agents/sdd-snapshot-agent.yaml` with any production-ready refinements needed for
   the subagent to execute the snapshot task correctly.
5. Document the subagent call in `rotate-phase-sdd/references/subagent-guide.md`.
6. Run `./scripts/validate-skill.sh rotate-phase-sdd` to confirm structure still passes.

**Validation:**
```bash
grep 'spawn_subagent\|sdd-snapshot-agent' rotate-phase-sdd/SKILL.md
# Expected: at least one match
./scripts/validate-skill.sh rotate-phase-sdd && echo PASS || echo FAIL
```

**Gate:** `spawn_subagent` or agent reference present in SKILL.md; `validate-skill.sh` exits 0.

---

### T5-04 — Activate subagent calls in `status-sdd/SKILL.md`

**Objective:** Replace the placeholder subagent comment in `status-sdd/SKILL.md` with a
real `spawn_subagent` call that delegates large task list progress analysis to the
`sdd-status-analyzer` persona defined in `agents/sdd-status-analyzer.yaml`.

**Expected changes:**
- `status-sdd/SKILL.md` (modified — subagent call activated)
- `agents/sdd-status-analyzer.yaml` (updated to production-ready persona if needed)

**Dependencies:** T5-03 (subagent activation pattern established)

**Implementation Steps:**
1. Review `agents/sdd-status-analyzer.yaml` for the current persona definition.
2. Identify the section in `status-sdd/SKILL.md` where task list analysis occurs.
3. Replace the placeholder with a `spawn_subagent` call: pass the task list content and
   request a structured progress summary (completed count, in-progress, blocked, etc.).
4. Update `agents/sdd-status-analyzer.yaml` with any production-ready refinements.
5. Document the subagent call in `status-sdd/references/subagent-guide.md`.
6. Run `./scripts/validate-skill.sh status-sdd` to confirm structure still passes.

**Validation:**
```bash
grep 'spawn_subagent\|sdd-status-analyzer' status-sdd/SKILL.md
# Expected: at least one match
./scripts/validate-skill.sh status-sdd && echo PASS || echo FAIL
```

**Gate:** `spawn_subagent` or agent reference present in SKILL.md; `validate-skill.sh` exits 0.

---

## Workstream C — Install Script Updates

### T5-05 — Update `install.sh`, `install.ps1`, and `docs/INSTALL.md`

**Objective:** Add `sdd-validate` and `sdd-plan-next-phase` to the install scripts, bringing
the total managed skill count from 17 to 19. Update `docs/INSTALL.md` skills table to match.

**Expected changes:**
- `install.sh` (modified — two new skill names added to the skills array)
- `install.ps1` (modified — two new skill names added to the skills array)
- `docs/INSTALL.md` (modified — skills table updated, count updated to 19)

**Dependencies:** T5-01, T5-02 (skills must exist before install scripts reference them)

**Implementation Steps:**
1. Locate the skills array in `install.sh`; add `sdd-validate` and `sdd-plan-next-phase` in alphabetical order.
2. Repeat for `install.ps1`.
3. Update the skills count in both scripts (if hardcoded).
4. Update the skills table in `docs/INSTALL.md`: add two new rows with name, description, and path.
5. Update any "17 skills" references in `docs/INSTALL.md` to "19 skills".
6. Run a dry-run of `install.sh` to confirm the new skills appear in the output without errors.

**Validation:**
```bash
grep 'sdd-validate\|sdd-plan-next-phase' install.sh install.ps1
# Expected: matches in both files

grep -c 'sdd-' install.sh  # Expected: ≥ 19 entries
```

**Gate:** Both install scripts contain the two new skill names; `docs/INSTALL.md` reflects 19 skills.

---

## Workstream D — SDD Docs & Phase Close

### T5-06 — Update SDD Docs for Phase 5

**Objective:** Bring all root SDD documents up to date for Phase 5.

**Expected changes:** `specs/plan.md`, `specs/tasks.md` (this file), `specs/validation.md`

**Dependencies:** All T5-01 through T5-05 deliverables defined

**Implementation Steps:**
1. Update `specs/plan.md`: mark Phase 4 as complete (exit criteria checked), confirm Phase 5 section is accurate.
2. Replace `specs/tasks.md` with this Phase 5 task list (this file).
3. Replace `specs/validation.md` with Phase 5 validation gates.

**Validation:**
```bash
for f in specs/plan.md specs/tasks.md specs/validation.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** All three spec files exist and are non-empty; each contains Phase 5 content.

---

### T5-07 — Snapshot Phase 4 → `specs/phases/phase-04/` ✅

**Objective:** Freeze the Phase 4 artifacts as an auditable snapshot.

**Expected changes:** `specs/phases/phase-04/` (plan.md, tasks.md, validation.md, notes.md)

**Dependencies:** All Phase 4 gates pass

*(Pre-completed during phase rotation on 2025-01-26.)*
Snapshot files committed: `plan.md`, `tasks.md`, `validation.md`, `notes.md`.

**Validation:**
```bash
for f in specs/phases/phase-04/plan.md specs/phases/phase-04/tasks.md \
          specs/phases/phase-04/validation.md specs/phases/phase-04/notes.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** All four phase-04 snapshot files exist and are non-empty. ✅ Done.

---

### T5-08 — Update `specs/spec-index.md` and `specs/decisions.md`

**Objective:** Record Phase 5 capabilities and new decisions.

**Expected changes:** `specs/spec-index.md`, `specs/decisions.md`

**Dependencies:** T5-06

**Implementation Steps:**
1. Add Phase 5 entries to `specs/spec-index.md` (SPEC-030+).
2. Append DEC-016+ to `specs/decisions.md` for architectural decisions made in Phase 5
   (e.g., subagent delegation strategy, new skill scope boundaries).

**Validation:**
```bash
grep 'SPEC-030' specs/spec-index.md  # Expected: at least one match
grep 'DEC-016' specs/decisions.md    # Expected: one match
```

**Gate:** `spec-index.md` contains Phase 5 entries; `decisions.md` contains DEC-016+.

---

### T5-09 — Cut Release `v1.5.0`

**Objective:** Close Phase 5 with a published GitHub release at tag `v1.5.0`.

**Expected changes:** `VERSION`, all `*/SKILL.md` `metadata.version` fields, `CHANGELOG.md`, git tag `v1.5.0`

**Dependencies:** All Phase 5 exit criteria met (T5-01 through T5-08 complete)

**Implementation Steps:**
1. Run `release-prepare` skill to draft `release-notes/RELEASE_NOTES.md`.
2. Update `VERSION` to `1.5.0`.
3. Run `DRY_RUN=true ./scripts/ci-release.sh 1.5.0` first, then live.
4. Confirm all SKILL.md files carry `version: "1.5.0"`.
5. Run `./scripts/cleanup.sh` to update `CHANGELOG.md`.

**Validation:**
```bash
cat VERSION            # Expected: 1.5.0
git tag | grep v1.5.0  # Expected: v1.5.0
```

**Gate:** `VERSION` = `1.5.0`; git tag `v1.5.0` exists; GitHub release published.
