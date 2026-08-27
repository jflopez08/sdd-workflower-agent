# Current Tasks — SDD Workflow Skills

**Phase:** 4 — Eval Infrastructure & Skill Quality Validation

**Version:** v1.3.0 – v1.4.0

**Target Release:** `v1.4.0`

**Status:** 🔵 Active — Phase 3 complete (v1.3.0 released); Phase 4 execution in progress

---

> **Lifecycle notice**
>
> **At Phase 4 close:** This file will be snapshotted verbatim to `specs/phases/phase-04/tasks.md`
> before any changes are made to the root file.
>
> **Phase 3 tasks** are archived in [`specs/phases/phase-03/tasks.md`](phases/phase-03/tasks.md).

---

## Phase 4 — Eval Infrastructure & Skill Quality Validation

### Overview

Phase 4 builds the eval infrastructure that validates the quality of the three core SDD
skills (`sdd-docs`, `status-sdd`, `rotate-phase-sdd`) and creates a repeatable grading
pipeline modelled on `external-references/persona-creator/`.

**Eval sets:** Each skill gets `evals/evals.json` (6 execution-quality prompts) and
`evals/train.json` (24-query trigger/no-trigger set).

**Grading infrastructure:** A shared `scripts/grade-skill-evals.py` grades eval runs
deterministically. A portable `scripts/validate-skill.sh` validates any skill directory
for correct structure.

**CI integration:** `.github/workflows/skill-eval.yml` wires `validate-skill.sh` into CI
as an optional gate. `ci-validate.sh` is updated to call `validate-skill.sh`.

**Eval-loop reference docs:** Each of the three SDD skills gains `references/testing-workflow.md`
and `references/eval-schemas.md` so the evals directories are actionable in practice.

**Per-skill scripts:** Each skill gets a `scripts/validate_skill.py` thin wrapper. A shared
`scripts/eval-viewer/` provides an HTML review generator.

**New skill candidates survey:** At phase end, `specs/new-skill-candidates.md` documents
gaps found during eval runs and proposes ≥ 2 new skill candidates beyond the Phase 5 pair.

**Phase 4 drivers:**
- Phase 4 delivered SKILL.md rewrites and `references/` directories but no eval sets;
  skill quality is currently unvalidated.
- `scripts/ci-validate.sh` does not yet call a structure validator; per-skill directory
  compliance is checked manually.
- The `persona-creator` pattern (evals + grading + testing-workflow docs) is mature and
  ready to be replicated across SDD skills.

**Workstreams:**
- **A**: Eval Sets — 6 tasks
- **B**: Grading Infrastructure — 2 tasks
- **C**: CI Integration — 2 tasks
- **D**: SDD Docs & Phase Close — 4 tasks
- **E**: Eval-Loop Reference Docs & Per-Skill Eval Infrastructure — 8 tasks
- **F**: New Skill Candidates Survey — 1 task

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|-----------|--------|
| T4-01 | Create `sdd-docs/evals/evals.json` | A | [x] |
| T4-02 | Create `sdd-docs/evals/train.json` | A | [x] |
| T4-03 | Create `rotate-phase-sdd/evals/evals.json` | A | [x] |
| T4-04 | Create `rotate-phase-sdd/evals/train.json` | A | [x] |
| T4-05 | Create `status-sdd/evals/evals.json` | A | [x] |
| T4-06 | Create `status-sdd/evals/train.json` | A | [x] |
| T4-07 | Write `scripts/grade-skill-evals.py` | B | [x] |
| T4-08 | Write `scripts/validate-skill.sh` | B | [x] |
| T4-09 | Create `.github/workflows/skill-eval.yml` | C | [x] |
| T4-10 | Update `scripts/ci-validate.sh` to call `validate-skill.sh` | C | [x] |
| T4-11 | Create `sdd-docs/references/testing-workflow.md` | E | [x] |
| T4-12 | Create `sdd-docs/references/eval-schemas.md` | E | [x] |
| T4-13 | Create `rotate-phase-sdd/references/testing-workflow.md` | E | [x] |
| T4-14 | Create `rotate-phase-sdd/references/eval-schemas.md` | E | [x] |
| T4-15 | Create `status-sdd/references/testing-workflow.md` | E | [x] |
| T4-16 | Create `status-sdd/references/eval-schemas.md` | E | [x] |
| T4-17 | Write per-skill `scripts/validate_skill.py` (all 3 skills) | E | [x] |
| T4-18 | Write `scripts/eval-viewer/generate_review.py` and `viewer.html` | E | [x] |
| T4-19 | Update SDD docs for Phase 4 | D | [x] |
| T4-20 | Snapshot Phase 4 → `specs/phases/phase-03/` | D | [x] |
| T4-21 | Update `specs/spec-index.md` and `specs/decisions.md` | D | [x] |
| T4-22 | Cut release `v1.4.0` | D | [x] |
| T4-23 | Write `specs/new-skill-candidates.md` | F | [ ] |

> **T4-20 pre-completed:** Phase 4 snapshot was created during phase rotation on 2026-08-26.

---

## Workstream A — Eval Sets

### T4-01 — Create `sdd-docs/evals/evals.json`

**Objective:** Author 6 execution-quality eval prompts for the `sdd-docs` skill, modelled
on `external-references/persona-creator/evals/evals.json`. Each prompt should exercise a
distinct skill trigger scenario (e.g., greenfield project setup, requirements update,
brownfield plan.md creation).

**Expected changes:**
- `sdd-docs/evals/evals.json` (new file, 6 prompts, correct schema)

**Dependencies:** None

**Implementation Steps:**
1. Review `external-references/persona-creator/evals/evals.json` for schema reference.
2. Identify 6 distinct trigger scenarios for `sdd-docs`.
3. Author each prompt with an `id`, `prompt`, and `expected_behaviors` array.
4. Validate JSON structure parses cleanly.

**Validation:**
```bash
[ -s sdd-docs/evals/evals.json ] && echo OK || echo FAIL
python3 -c "import json; d=json.load(open('sdd-docs/evals/evals.json')); assert len(d)==6; print('OK')"
```

**Gate:** File exists and is non-empty; contains exactly 6 entries.

---

### T4-02 — Create `sdd-docs/evals/train.json`

**Objective:** Author a 24-query trigger/no-trigger training eval set for `sdd-docs`.
12 queries should trigger the skill; 12 should not.

**Expected changes:**
- `sdd-docs/evals/train.json` (new file, 24 entries, `trigger: true/false` per entry)

**Dependencies:** None

**Implementation Steps:**
1. Review `external-references/persona-creator/evals/train.json` for schema reference.
2. Author 12 queries that should trigger `sdd-docs` with `"trigger": true`.
3. Author 12 queries that should not trigger `sdd-docs` with `"trigger": false`.
4. Validate JSON structure parses cleanly.

**Validation:**
```bash
[ -s sdd-docs/evals/train.json ] && echo OK || echo FAIL
python3 -c "
import json
d = json.load(open('sdd-docs/evals/train.json'))
assert len(d) == 24, f'Expected 24, got {len(d)}'
assert sum(1 for e in d if e['trigger']) == 12, 'Expected 12 trigger=true'
print('OK')
"
```

**Gate:** File exists; contains exactly 24 entries with 12 `trigger: true` and 12 `trigger: false`.

---

### T4-03 — Create `rotate-phase-sdd/evals/evals.json`

**Objective:** Author 6 execution-quality eval prompts for the `rotate-phase-sdd` skill,
covering distinct phase rotation scenarios.

**Expected changes:**
- `rotate-phase-sdd/evals/evals.json` (new file, 6 prompts, correct schema)

**Dependencies:** None

**Implementation Steps:**
1. Review `external-references/persona-creator/evals/evals.json` for schema reference.
2. Identify 6 distinct trigger scenarios for `rotate-phase-sdd`.
3. Author each prompt with an `id`, `prompt`, and `expected_behaviors` array.
4. Validate JSON structure parses cleanly.

**Validation:**
```bash
[ -s rotate-phase-sdd/evals/evals.json ] && echo OK || echo FAIL
python3 -c "import json; d=json.load(open('rotate-phase-sdd/evals/evals.json')); assert len(d)==6; print('OK')"
```

**Gate:** File exists and is non-empty; contains exactly 6 entries.

---

### T4-04 — Create `rotate-phase-sdd/evals/train.json`

**Objective:** Author a 24-query trigger/no-trigger training eval set for `rotate-phase-sdd`.
12 queries should trigger the skill; 12 should not.

**Expected changes:**
- `rotate-phase-sdd/evals/train.json` (new file, 24 entries, `trigger: true/false` per entry)

**Dependencies:** None

**Implementation Steps:**
1. Review `external-references/persona-creator/evals/train.json` for schema reference.
2. Author 12 queries that should trigger `rotate-phase-sdd` with `"trigger": true`.
3. Author 12 queries that should not trigger `rotate-phase-sdd` with `"trigger": false`.
4. Validate JSON structure parses cleanly.

**Validation:**
```bash
[ -s rotate-phase-sdd/evals/train.json ] && echo OK || echo FAIL
python3 -c "
import json
d = json.load(open('rotate-phase-sdd/evals/train.json'))
assert len(d) == 24, f'Expected 24, got {len(d)}'
assert sum(1 for e in d if e['trigger']) == 12, 'Expected 12 trigger=true'
print('OK')
"
```

**Gate:** File exists; contains exactly 24 entries with 12 `trigger: true` and 12 `trigger: false`.

---

### T4-05 — Create `status-sdd/evals/evals.json`

**Objective:** Author 6 execution-quality eval prompts for the `status-sdd` skill,
covering distinct status-update scenarios.

**Expected changes:**
- `status-sdd/evals/evals.json` (new file, 6 prompts, correct schema)

**Dependencies:** None

**Implementation Steps:**
1. Review `external-references/persona-creator/evals/evals.json` for schema reference.
2. Identify 6 distinct trigger scenarios for `status-sdd`.
3. Author each prompt with an `id`, `prompt`, and `expected_behaviors` array.
4. Validate JSON structure parses cleanly.

**Validation:**
```bash
[ -s status-sdd/evals/evals.json ] && echo OK || echo FAIL
python3 -c "import json; d=json.load(open('status-sdd/evals/evals.json')); assert len(d)==6; print('OK')"
```

**Gate:** File exists and is non-empty; contains exactly 6 entries.

---

### T4-06 — Create `status-sdd/evals/train.json`

**Objective:** Author a 24-query trigger/no-trigger training eval set for `status-sdd`.
12 queries should trigger the skill; 12 should not.

**Expected changes:**
- `status-sdd/evals/train.json` (new file, 24 entries, `trigger: true/false` per entry)

**Dependencies:** None

**Implementation Steps:**
1. Review `external-references/persona-creator/evals/train.json` for schema reference.
2. Author 12 queries that should trigger `status-sdd` with `"trigger": true`.
3. Author 12 queries that should not trigger `status-sdd` with `"trigger": false`.
4. Validate JSON structure parses cleanly.

**Validation:**
```bash
[ -s status-sdd/evals/train.json ] && echo OK || echo FAIL
python3 -c "
import json
d = json.load(open('status-sdd/evals/train.json'))
assert len(d) == 24, f'Expected 24, got {len(d)}'
assert sum(1 for e in d if e['trigger']) == 12, 'Expected 12 trigger=true'
print('OK')
"
```

**Gate:** File exists; contains exactly 24 entries with 12 `trigger: true` and 12 `trigger: false`.

---

## Workstream B — Grading Infrastructure

### T4-07 — Write `scripts/grade-skill-evals.py`

**Objective:** Create a deterministic grader adapted from
`external-references/persona-creator/scripts/grade_run.py`. Reads an eval run JSON and
produces a `grading.json` with pass/fail per prompt plus a summary score.

**Expected changes:**
- `scripts/grade-skill-evals.py` (new file)

**Dependencies:** None

**Implementation Steps:**
1. Review `external-references/persona-creator/scripts/grade_run.py` for pattern reference.
2. Implement `--input` argument accepting an eval run JSON path.
3. Implement `--output` argument for `grading.json` destination (default: same directory).
4. Score each prompt entry as pass/fail based on `expected_behaviors` coverage.
5. Write `grading.json` with per-prompt results and a summary `{ total, passed, failed, score }` block.
6. Print a summary table to stdout.

**Validation:**
```bash
[ -s scripts/grade-skill-evals.py ] && echo OK || echo FAIL
python3 scripts/grade-skill-evals.py --help
```

**Gate:** File exists; `--help` exits 0 with usage output.

---

### T4-08 — Write `scripts/validate-skill.sh`

**Objective:** Create a portable validator for any skill directory. Checks: SKILL.md exists,
frontmatter YAML is valid, required metadata fields present, ≤ 500 lines, `references/`
subfolder exists. Must pass on all managed skills and fail on a deliberate test fixture.

**Expected changes:**
- `scripts/validate-skill.sh` (new file)

**Dependencies:** None

**Implementation Steps:**
1. Create `scripts/validate-skill.sh` with `#!/usr/bin/env bash` and `set -euo pipefail`.
2. Accept a single positional argument: skill directory path.
3. Check SKILL.md exists in the given directory.
4. Spin up a temporary Python venv and validate YAML frontmatter parses cleanly.
5. Verify all required metadata fields are present.
6. Check line count ≤ 500 via `wc -l`.
7. Check `references/` subdirectory exists.
8. Print `PASS: <skill>` or `FAIL: <skill> — <reason>` and exit accordingly.
9. Make executable: `chmod +x scripts/validate-skill.sh`.

**Validation:**
```bash
chmod +x scripts/validate-skill.sh
./scripts/validate-skill.sh sdd-docs && echo PASS || echo FAIL
./scripts/validate-skill.sh /tmp/bad-skill-fixture && echo FAIL || echo PASS  # negative test
```

**Gate:** Exits 0 for a valid skill directory; exits non-zero with a `FAIL:` message for a corrupt or missing-field directory.

---

## Workstream C — CI Integration

### T4-09 — Create `.github/workflows/skill-eval.yml`

**Objective:** Create an optional CI workflow that runs `validate-skill.sh` for changed
skill directories on pull requests. Must be valid YAML and use `ubuntu-latest`.

**Expected changes:**
- `.github/workflows/skill-eval.yml` (new file)

**Dependencies:** T4-08

**Implementation Steps:**
1. Create `.github/workflows/skill-eval.yml`.
2. Set trigger: `pull_request` on paths matching `*/SKILL.md`.
3. Detect which skill directories changed using `git diff --name-only`.
4. For each changed skill directory, call `./scripts/validate-skill.sh <dir>`.
5. Fail the workflow step if any skill validation fails.

**Validation:**
```bash
[ -s .github/workflows/skill-eval.yml ] && echo OK || echo FAIL
python3 -c "import yaml; yaml.safe_load(open('.github/workflows/skill-eval.yml')); print('OK')"
```

**Gate:** File exists; YAML parses without error; uses `ubuntu-latest`.

---

### T4-10 — Update `scripts/ci-validate.sh` to call `validate-skill.sh`

**Objective:** Add a `validate-skill.sh` invocation loop to `scripts/ci-validate.sh`
so structure validation runs alongside YAML lint on every CI pass.

**Expected changes:**
- `scripts/ci-validate.sh` (modified)

**Dependencies:** T4-08

**Implementation Steps:**
1. Locate the section in `scripts/ci-validate.sh` where per-skill checks run.
2. After existing YAML lint checks, add a loop over all skill directories.
3. Call `"${SCRIPT_DIR}/validate-skill.sh" "$skill_dir"` for each.
4. Aggregate failures and exit non-zero if any validation fails.

**Validation:**
```bash
./scripts/ci-validate.sh
# Expected: validate-skill.sh called for each skill; all pass; exit 0

grep 'validate-skill.sh' scripts/ci-validate.sh
# Expected: at least one match
```

**Gate:** `ci-validate.sh` exits 0 on a clean repo; `grep` confirms the invocation is present.

---

## Workstream E — Eval-Loop Reference Docs & Per-Skill Eval Infrastructure

### T4-11 — Create `sdd-docs/references/testing-workflow.md`

**Objective:** Create the eval-loop reference document for `sdd-docs` explaining how to
run evals, grade results, interpret `grading.json`, and iterate on the SKILL.md.

**Expected changes:**
- `sdd-docs/references/testing-workflow.md` (new file)

**Dependencies:** T4-01, T4-02, T4-07

**Implementation Steps:**
1. Review `external-references/persona-creator/references/testing-workflow.md` as a pattern.
2. Write sections: Overview, Running Evals, Grading Results, Interpreting `grading.json`, Iteration Loop.
3. Reference `evals/evals.json`, `evals/train.json`, and `scripts/grade-skill-evals.py`.
4. Reference `scripts/eval-viewer/` for HTML review generation.

**Validation:**
```bash
[ -s sdd-docs/references/testing-workflow.md ] && echo OK || echo FAIL
grep 'evals.json\|grade-skill-evals' sdd-docs/references/testing-workflow.md
# Expected: both referenced
```

**Gate:** File exists and is non-empty; references both eval files and the grader script.

---

### T4-12 — Create `sdd-docs/references/eval-schemas.md`

**Objective:** Create the eval schema reference document for `sdd-docs` documenting the
structure of `evals.json` and `train.json` entries.

**Expected changes:**
- `sdd-docs/references/eval-schemas.md` (new file)

**Dependencies:** T4-01, T4-02

**Implementation Steps:**
1. Review `external-references/persona-creator/references/eval-schemas.md` as a pattern.
2. Document the `evals.json` entry schema: `id`, `prompt`, `expected_behaviors`.
3. Document the `train.json` entry schema: `query`, `trigger`, `notes`.
4. Include example entries for each schema.

**Validation:**
```bash
[ -s sdd-docs/references/eval-schemas.md ] && echo OK || echo FAIL
grep 'evals.json\|train.json' sdd-docs/references/eval-schemas.md
# Expected: both schemas documented
```

**Gate:** File exists and is non-empty; both schemas documented with examples.

---

### T4-13 — Create `rotate-phase-sdd/references/testing-workflow.md`

**Objective:** Create the eval-loop reference document for `rotate-phase-sdd` explaining
how to run evals, grade results, interpret `grading.json`, and iterate on the SKILL.md.

**Expected changes:**
- `rotate-phase-sdd/references/testing-workflow.md` (new file)

**Dependencies:** T4-03, T4-04, T4-07

**Implementation Steps:**
1. Follow the same pattern as T4-11, adapted for `rotate-phase-sdd`.
2. Reference `rotate-phase-sdd/evals/evals.json`, `evals/train.json`, and `scripts/grade-skill-evals.py`.
3. Reference `scripts/eval-viewer/` for HTML review generation.

**Validation:**
```bash
[ -s rotate-phase-sdd/references/testing-workflow.md ] && echo OK || echo FAIL
grep 'evals.json\|grade-skill-evals' rotate-phase-sdd/references/testing-workflow.md
# Expected: both referenced
```

**Gate:** File exists and is non-empty; references both eval files and the grader script.

---

### T4-14 — Create `rotate-phase-sdd/references/eval-schemas.md`

**Objective:** Create the eval schema reference document for `rotate-phase-sdd` documenting
the structure of `evals.json` and `train.json` entries.

**Expected changes:**
- `rotate-phase-sdd/references/eval-schemas.md` (new file)

**Dependencies:** T4-03, T4-04

**Implementation Steps:**
1. Follow the same pattern as T4-12, adapted for `rotate-phase-sdd`.
2. Document the `evals.json` and `train.json` schemas with examples drawn from the
   `rotate-phase-sdd` eval files.

**Validation:**
```bash
[ -s rotate-phase-sdd/references/eval-schemas.md ] && echo OK || echo FAIL
grep 'evals.json\|train.json' rotate-phase-sdd/references/eval-schemas.md
# Expected: both schemas documented
```

**Gate:** File exists and is non-empty; both schemas documented with examples.

---

### T4-15 — Create `status-sdd/references/testing-workflow.md`

**Objective:** Create the eval-loop reference document for `status-sdd` explaining how to
run evals, grade results, interpret `grading.json`, and iterate on the SKILL.md.

**Expected changes:**
- `status-sdd/references/testing-workflow.md` (new file)

**Dependencies:** T4-05, T4-06, T4-07

**Implementation Steps:**
1. Follow the same pattern as T4-11, adapted for `status-sdd`.
2. Reference `status-sdd/evals/evals.json`, `evals/train.json`, and `scripts/grade-skill-evals.py`.
3. Reference `scripts/eval-viewer/` for HTML review generation.

**Validation:**
```bash
[ -s status-sdd/references/testing-workflow.md ] && echo OK || echo FAIL
grep 'evals.json\|grade-skill-evals' status-sdd/references/testing-workflow.md
# Expected: both referenced
```

**Gate:** File exists and is non-empty; references both eval files and the grader script.

---

### T4-16 — Create `status-sdd/references/eval-schemas.md`

**Objective:** Create the eval schema reference document for `status-sdd` documenting
the structure of `evals.json` and `train.json` entries.

**Expected changes:**
- `status-sdd/references/eval-schemas.md` (new file)

**Dependencies:** T4-05, T4-06

**Implementation Steps:**
1. Follow the same pattern as T4-12, adapted for `status-sdd`.
2. Document the `evals.json` and `train.json` schemas with examples drawn from the
   `status-sdd` eval files.

**Validation:**
```bash
[ -s status-sdd/references/eval-schemas.md ] && echo OK || echo FAIL
grep 'evals.json\|train.json' status-sdd/references/eval-schemas.md
# Expected: both schemas documented
```

**Gate:** File exists and is non-empty; both schemas documented with examples.

---

### T4-17 — Write per-skill `scripts/validate_skill.py` (all 3 skills)

**Objective:** Create a thin Python wrapper for each skill's `scripts/` directory that
calls `scripts/validate-skill.sh` on its parent skill directory and produces
machine-readable output.

**Expected changes:**
- `sdd-docs/scripts/validate_skill.py` (new file)
- `rotate-phase-sdd/scripts/validate_skill.py` (new file)
- `status-sdd/scripts/validate_skill.py` (new file)

**Dependencies:** T4-08

**Implementation Steps:**
1. Review `external-references/persona-creator/scripts/validate_skill.py` as a pattern.
2. Write a shared wrapper that resolves the skill root from `__file__` and calls
   `scripts/validate-skill.sh` via `subprocess`.
3. Output a JSON result `{ "skill": "...", "passed": true/false, "messages": [...] }`.
4. Copy the wrapper to all three skill `scripts/` directories.

**Validation:**
```bash
python3 sdd-docs/scripts/validate_skill.py
python3 rotate-phase-sdd/scripts/validate_skill.py
python3 status-sdd/scripts/validate_skill.py
# Expected: each prints JSON with "passed": true
```

**Gate:** All three wrappers exist; each exits 0 with JSON output on a valid skill directory.

---

### T4-18 — Write `scripts/eval-viewer/generate_review.py` and `viewer.html`

**Objective:** Create a shared eval-viewer generator adapted from
`external-references/persona-creator/eval-viewer/`. Scans a skill workspace eval run and
produces a self-contained HTML review page.

**Expected changes:**
- `scripts/eval-viewer/generate_review.py` (new file)
- `scripts/eval-viewer/viewer.html` (new file)

**Dependencies:** T4-07

**Implementation Steps:**
1. Review `external-references/persona-creator/eval-viewer/` for pattern reference.
2. Write `generate_review.py` accepting `--skill-dir` and `--output` arguments.
3. Read `evals/evals.json` and a grading run result from the skill directory.
4. Render results into `viewer.html` template and write the output HTML file.
5. Ensure the output HTML is fully self-contained (no external asset dependencies).

**Validation:**
```bash
[ -s scripts/eval-viewer/generate_review.py ] && echo OK || echo FAIL
[ -s scripts/eval-viewer/viewer.html ] && echo OK || echo FAIL
python3 scripts/eval-viewer/generate_review.py --help
```

**Gate:** Both files exist; `--help` exits 0; output HTML is self-contained.

---

## Workstream D — SDD Docs & Phase Close

### T4-19 — Update SDD Docs for Phase 4

**Objective:** Bring all root SDD documents up to date for Phase 4.

**Expected changes:** `specs/plan.md`, `specs/tasks.md` (this file), `specs/validation.md`

**Dependencies:** All T4-01 through T4-18 deliverables defined

**Implementation Steps:**
1. Update `specs/plan.md`: flesh out Phase 4 objectives, deliverables, interfaces, and exit criteria.
2. Replace `specs/tasks.md` with this Phase 4 task list (this file).
3. Replace `specs/validation.md` with Phase 4 validation gates.

**Validation:**
```bash
for f in specs/plan.md specs/tasks.md specs/validation.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** All three spec files exist and are non-empty; each contains Phase 4 content.

---

### T4-20 — Snapshot Phase 4 → `specs/phases/phase-03/` ✅

**Objective:** Freeze the Phase 4 artifacts as an auditable snapshot.

**Expected changes:** `specs/phases/phase-03/` (plan.md, tasks.md, validation.md, notes.md)

**Dependencies:** All Phase 4 gates pass

*(Pre-completed during phase rotation on 2026-08-26.)*
Snapshot files committed: `plan.md`, `tasks.md`, `validation.md`, `notes.md`.

**Validation:**
```bash
for f in specs/phases/phase-03/plan.md specs/phases/phase-03/tasks.md \
          specs/phases/phase-03/validation.md specs/phases/phase-03/notes.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** All four phase-03 snapshot files exist and are non-empty. ✅ Done.

---

### T4-21 — Update `specs/spec-index.md` and `specs/decisions.md`

**Objective:** Record Phase 4 capabilities and new decisions.

**Expected changes:** `specs/spec-index.md`, `specs/decisions.md`

**Dependencies:** T4-19

**Implementation Steps:**
1. Add Phase 4 entries to `specs/spec-index.md` (SPEC-028+).
2. Append DEC-015+ to `specs/decisions.md` for architectural decisions made in Phase 4
   (e.g., shared vs per-skill eval viewer, grader schema choices).

**Validation:**
```bash
grep 'SPEC-028' specs/spec-index.md  # Expected: at least one match
grep 'DEC-015' specs/decisions.md    # Expected: one match
```

**Gate:** `spec-index.md` contains Phase 4 entries; `decisions.md` contains DEC-015+.

---

### T4-22 — Cut Release `v1.4.0`

**Objective:** Close Phase 4 with a published GitHub release at tag `v1.4.0`.

**Expected changes:** `VERSION`, all `*/SKILL.md` `metadata.version` fields, `CHANGELOG.md`, git tag `v1.4.0`

**Dependencies:** All Phase 4 exit criteria met (T4-01 through T4-21 complete)

**Implementation Steps:**
1. Run `release-prepare` skill to draft `release-notes/RELEASE_NOTES.md`.
2. Update `VERSION` to `1.4.0`.
3. Run `DRY_RUN=true ./scripts/ci-release.sh 1.4.0` first, then live.
4. Confirm all SKILL.md files carry `version: "1.4.0"`.
5. Run `./scripts/cleanup.sh` to update `CHANGELOG.md`.

**Validation:**
```bash
cat VERSION            # Expected: 1.4.0
git tag | grep v1.4.0  # Expected: v1.4.0
```

**Gate:** `VERSION` = `1.4.0`; git tag `v1.4.0` exists; GitHub release published.

---

## Workstream F — New Skill Candidates Survey

### T4-23 — Write `specs/new-skill-candidates.md`

**Objective:** After eval runs and gap analysis from Workstreams A–E, produce a structured
recommendation document for new skill candidates.

**Expected changes:**
- `specs/new-skill-candidates.md` (new file)

**Dependencies:** T4-01 through T4-18 (eval runs and gap analysis complete)

**Implementation Steps:**
1. Review eval run results and grading reports from Workstreams A–E.
2. Identify gaps in skill coverage surfaced during evals.
3. Document candidate skill names, descriptions, and trigger phrases.
4. Produce a prioritised shortlist with ≥ 2 candidates beyond the Phase 5 pre-approved pair
   (`sdd-validate`, `sdd-plan-next-phase`).
5. Write a go/no-go rationale for each candidate.

**Validation:**
```bash
[ -s specs/new-skill-candidates.md ] && echo OK || echo FAIL
grep 'sdd-validate\|sdd-plan-next-phase' specs/new-skill-candidates.md
# Expected: Phase 5 pre-approved pair referenced
```

**Gate:** File exists and is non-empty; contains the Phase 5 pre-approved pair and ≥ 2 additional candidates with go/no-go rationale. This document gates Phase 5 Workstream A.
