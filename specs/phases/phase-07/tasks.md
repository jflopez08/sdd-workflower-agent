# Current Tasks — SDD Workflow Skills

**Phase:** 7 — CHANGELOG Format Enforcement & Release Skill Eval Infrastructure

**Version:** v1.6.0 → v1.7.0

**Target Release:** `v1.7.0`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> **At Phase 7 close:** This file will be snapshotted verbatim to `specs/phases/phase-07/tasks.md`
> before any changes are made to the root file.
>
> **Phase 6 tasks** are archived in [`specs/phases/phase-06/tasks.md`](phases/phase-06/tasks.md).

---

## Phase 7 — CHANGELOG Format Enforcement & Release Skill Eval Infrastructure

### Overview

Phase 7 brings two major areas of improvement: CHANGELOG format enforcement and release skill
eval infrastructure. Workstream A adds a `validate-changelog.sh` script and a canonical
`changelog-format.md` reference so that every `cleanup.sh` run validates the release notes
before prepending them. Workstream B builds full eval parity for the three release skills by
adding `evals/evals.json`, `evals/train.json`, `eval-viewer/`, and `scripts/validate_skill.py`
to each skill directory. Workstream C adds eval reference docs (`testing-workflow.md` and
`eval-schemas.md`) to each skill's `references/` directory. Workstream D closes the phase.

**Workstreams:**
- **A**: CHANGELOG Format Enforcement — 4 tasks
- **B**: Release Skill Eval Infrastructure — 9 tasks
- **C**: Eval Reference Docs — 6 tasks
- **D**: SDD Docs & Phase Close — 2 tasks

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|------------|--------|
| T7-01 | Create `release-prepare/references/changelog-format.md` | A | [x] |
| T7-02 | Create `scripts/validate-changelog.sh` | A | [x] |
| T7-03 | Update `scripts/cleanup.sh` to call `validate-changelog.sh` | A | [x] |
| T7-04 | Update `release-prepare/SKILL.md` with format requirements section | A | [x] |
| T7-05 | Create `release-prepare/evals/evals.json` | B | [x] |
| T7-06 | Create `release-prepare/evals/train.json` | B | [x] |
| T7-07 | Create `release-publish/evals/evals.json` | B | [x] |
| T7-08 | Create `release-publish/evals/train.json` | B | [x] |
| T7-09 | Create `release-run/evals/evals.json` | B | [x] |
| T7-10 | Create `release-run/evals/train.json` | B | [x] |
| T7-11 | Add `eval-viewer/` to all three release skill directories | B | [x] |
| T7-12 | Add `scripts/validate_skill.py` to all three release skill directories | B | [x] |
| T7-13 | Update `scripts/ci-validate.sh` to include all three release skills | B | [x] |
| T7-14 | Create `release-prepare/references/testing-workflow.md` | C | [x] |
| T7-15 | Create `release-prepare/references/eval-schemas.md` | C | [x] |
| T7-16 | Create `release-publish/references/testing-workflow.md` | C | [x] |
| T7-17 | Create `release-publish/references/eval-schemas.md` | C | [x] |
| T7-18 | Create `release-run/references/testing-workflow.md` | C | [x] |
| T7-19 | Create `release-run/references/eval-schemas.md` | C | [x] |
| T7-20 | Update `specs/spec-index.md` with SPEC-038–SPEC-042 | D | [x] |
| T7-21 | Cut `v1.7.0` release | D | [x] |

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
| Phase 8 | Subagent Personas for Release Skills & Deferred Skill Candidates | **v1.8.0** |

> See [`plan.md §Phase 8`](plan.md) for objectives, deliverables, and exit criteria.
> Tasks for Phase 8 will be populated here when Phase 7 is closed and the root file is rotated.

---

## Workstream A — CHANGELOG Format Enforcement

### T7-01 — Create `release-prepare/references/changelog-format.md`

**Objective:** Produce the canonical reference document describing the `CHANGELOG.md` format
used in this repository: Keep a Changelog header block, version heading pattern, allowed section
headings, blank-line rules, and examples of conforming vs. non-conforming entries.

**Expected changes:**
- `release-prepare/references/changelog-format.md` (new file)

**Dependencies:** None

**Implementation Steps:**
1. Read the current `CHANGELOG.md` to extract the exact format conventions in use:
   version heading pattern (`## [vX.Y.Z] - YYYY-MM-DD`), allowed `### <Section>` headings
   (`Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, `Security`), blank-line rules.
2. Document the Keep a Changelog header block (preamble lines at top of file).
3. Write a "conforming entry" example and a "non-conforming entry" example with annotations
   showing what is wrong and how to fix it.
4. Document the allowed section headings — exactly the six standard Keep a Changelog sections
   already in use; no new headings may be added.
5. Document blank-line discipline: one blank line between the version heading and first section,
   one blank line between sections, no trailing blank lines before the next `## [` entry.
6. Note that `release-notes/RELEASE_NOTES.md` must begin with a conforming version heading
   so `validate-changelog.sh` (T7-02) and `cleanup.sh` (T7-03) can validate and prepend it.

**Validation:**
```bash
[ -s release-prepare/references/changelog-format.md ] && echo OK || echo FAIL
grep -c 'Added\|Changed\|Deprecated\|Removed\|Fixed\|Security' \
  release-prepare/references/changelog-format.md
# Expected: ≥ 6 matches
grep '\[vX\.Y\.Z\]\|YYYY-MM-DD' release-prepare/references/changelog-format.md
# Expected: at least one match (version heading pattern)
```

**Gate:** File exists and is non-empty; all six allowed section headings documented; version
heading pattern documented; conforming and non-conforming examples present; blank-line rules documented.

---

### T7-02 — Create `scripts/validate-changelog.sh`

**Objective:** Create an idempotent shell script that validates a release notes file against
the CHANGELOG format. The script is called by `cleanup.sh` (T7-03) as a pre-flight gate.

**Expected changes:**
- `scripts/validate-changelog.sh` (new file, executable)

**Dependencies:** T7-01 (format reference must be written first to establish the rules)

**Implementation Steps:**
1. Accept two arguments: `<release-notes-file>` and `<changelog-file>` (both paths).
2. Validate the release notes file:
   - Starts with a `## [vX.Y.Z] - YYYY-MM-DD` heading (first non-blank line).
   - Contains only allowed `### <Section>` headings (`Added`, `Changed`, `Deprecated`,
     `Removed`, `Fixed`, `Security`).
   - No trailing blank lines at the end of the file.
3. Exit non-zero with a human-readable error message indicating which check failed and
   what the expected format is; reference `release-prepare/references/changelog-format.md`.
4. Exit 0 on success with a brief confirmation message.
5. Support `--dry-run` flag: validate only, print result, do not mutate anything.
6. Make the script executable (`chmod +x`).

**Validation:**
```bash
[ -x scripts/validate-changelog.sh ] && echo OK || echo FAIL

# Conforming file should pass
echo -e "## [v1.7.0] - 2026-09-01\n\n### Added\n\n- Something" > /tmp/good.md
./scripts/validate-changelog.sh /tmp/good.md CHANGELOG.md && echo PASS || echo FAIL
# Expected: PASS

# Non-conforming file should fail
echo -e "# v1.7.0 Release\n\n- Something" > /tmp/bad.md
./scripts/validate-changelog.sh /tmp/bad.md CHANGELOG.md && echo PASS || echo FAIL
# Expected: non-zero exit (FAIL expected)
```

**Gate:** Script exists and is executable; passes with a conforming `RELEASE_NOTES.md`; fails
with non-zero exit and a human-readable error on a non-conforming file; `--dry-run` flag works
without mutation.

---

### T7-03 — Update `scripts/cleanup.sh` to call `validate-changelog.sh`

**Objective:** Add a pre-flight call to `validate-changelog.sh` in `cleanup.sh` so that a
malformed release notes file causes `cleanup.sh` to exit non-zero with remediation guidance
rather than silently writing a malformed CHANGELOG.

**Expected changes:**
- `scripts/cleanup.sh` (modified)

**Dependencies:** T7-02

**Implementation Steps:**
1. Read `scripts/cleanup.sh` to understand its current structure and where it prepends
   the release notes to `CHANGELOG.md`.
2. Add a call to `./scripts/validate-changelog.sh "$RELEASE_NOTES_FILE" CHANGELOG.md`
   immediately before the `prepend_changelog()` call (or equivalent prepend step).
3. If `validate-changelog.sh` exits non-zero, `cleanup.sh` must exit non-zero with a
   message: "CHANGELOG validation failed. Fix the release notes format before running
   cleanup.sh. See release-prepare/references/changelog-format.md for the required format."
4. Do not change any other behavior of `cleanup.sh`.

**Validation:**
```bash
# cleanup.sh should fail when release notes are malformed
echo -e "# bad format\n\n- item" > release-notes/RELEASE_NOTES.md
./scripts/cleanup.sh && echo PASS || echo "EXPECTED FAIL — OK"
# Expected: non-zero exit

./scripts/ci-validate.sh && echo PASS || echo FAIL
# Expected: PASS
```

**Gate:** `cleanup.sh` calls `validate-changelog.sh` before prepending; malformed release
notes cause `cleanup.sh` to exit non-zero; `ci-validate.sh` still passes.

---

### T7-04 — Update `release-prepare/SKILL.md` with format requirements section

**Objective:** Add a "RELEASE_NOTES.md format requirements" section referencing
`references/changelog-format.md` so the agent always drafts conforming release notes, and
add the `validate-changelog.sh` invocation to the pre-publish checklist.

**Expected changes:**
- `release-prepare/SKILL.md` (modified)

**Dependencies:** T7-01, T7-02

**Implementation Steps:**
1. Activate the `skill-creator` skill before making changes (constitution.md §7.5).
2. Add a "RELEASE_NOTES.md format requirements" section (or subsection within the relevant
   step) that:
   - States that `RELEASE_NOTES.md` must begin with `## [vX.Y.Z] - YYYY-MM-DD`.
   - Lists the allowed `### <Section>` headings.
   - References `references/changelog-format.md` for full details and examples.
3. Add `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md`
   to the pre-publish validation checklist in the skill (before the publish step).
4. Update the `## References` section to include:
   ```
   - [CHANGELOG Format](references/changelog-format.md) — version heading, section headings, blank-line rules
   ```
5. Verify `wc -l release-prepare/SKILL.md` ≤ 500.

**Validation:**
```bash
grep 'changelog-format\|changelog_format' release-prepare/SKILL.md
# Expected: at least one match

grep 'validate-changelog' release-prepare/SKILL.md
# Expected: at least one match

wc -l release-prepare/SKILL.md
# Expected: ≤ 500

./scripts/ci-validate.sh && echo PASS || echo FAIL
```

**Gate:** `release-prepare/SKILL.md` references `references/changelog-format.md`; includes
`validate-changelog.sh` in pre-publish checklist; `## References` section updated; line count
≤ 500; `ci-validate.sh` exits 0.

---

## Workstream B — Release Skill Eval Infrastructure

### T7-05 — Create `release-prepare/evals/evals.json`

**Objective:** Create 6 execution-quality eval prompts for `release-prepare` covering the
required scenario dimensions.

**Expected changes:**
- `release-prepare/evals/evals.json` (new file)
- `release-prepare/evals/` directory (new)

**Dependencies:** T7-04 (SKILL.md must be up to date before authoring evals)

**Implementation Steps:**
1. Read an existing `evals.json` (e.g., `sdd-docs/evals/evals.json`) to match the schema.
2. Write 6 eval prompts covering: (1) first-time prepare on a skill-repo, (2) Go binary
   project with existing tag, (3) Node.js project, (4) Python project, (5) malformed VERSION
   file (error path), (6) unknown/mixed project type (fallback to `ask_followup_question`).
3. Each eval must include a `prompt`, `expected_behavior`, and `rubric` field (or equivalent
   schema used by the eval runner).

**Validation:**
```bash
[ -s release-prepare/evals/evals.json ] && echo OK || echo FAIL
python3 -c "import json; d=json.load(open('release-prepare/evals/evals.json')); print(len(d))"
# Expected: 6
```

**Gate:** File exists and is valid JSON; contains exactly 6 eval prompts; all six scenario
dimensions are covered.

---

### T7-06 — Create `release-prepare/evals/train.json`

**Objective:** Create a trigger-training eval set with at least 20 entries covering all
documented trigger phrases and near-miss variants for `release-prepare`.

**Expected changes:**
- `release-prepare/evals/train.json` (new file)

**Dependencies:** T7-05

**Implementation Steps:**
1. Read `release-prepare/SKILL.md` to extract the documented trigger phrases.
2. Read an existing `train.json` to match the schema.
3. Write at least 20 entries including positive examples (phrases that should trigger
   `release-prepare`) and negative/near-miss examples (e.g., "cut a release" should route
   to `release-run`, not `release-prepare`; "publish the release" → `release-publish`).

**Validation:**
```bash
[ -s release-prepare/evals/train.json ] && echo OK || echo FAIL
python3 -c "import json; d=json.load(open('release-prepare/evals/train.json')); print(len(d))"
# Expected: ≥ 20
```

**Gate:** File exists and is valid JSON; contains at least 20 entries; includes both positive
and negative/near-miss examples.

---

### T7-07 — Create `release-publish/evals/evals.json`

**Objective:** Create 6 execution-quality eval prompts for `release-publish`.

**Expected changes:**
- `release-publish/evals/evals.json` (new file)
- `release-publish/evals/` directory (new)

**Dependencies:** None (can run in parallel with T7-05)

**Implementation Steps:**
1. Write 6 eval prompts covering: (1) Path A (`release.sh` present), (2) Path B (manual,
   skill-repo), (3) Path B (manual, binary project), (4) install script absent (fallback
   guidance), (5) `cleanup.sh` validation failure path, (6) version tag already exists (abort path).

**Validation:**
```bash
[ -s release-publish/evals/evals.json ] && echo OK || echo FAIL
python3 -c "import json; d=json.load(open('release-publish/evals/evals.json')); print(len(d))"
# Expected: 6
```

**Gate:** File exists and is valid JSON; contains exactly 6 eval prompts covering all required
scenario dimensions.

---

### T7-08 — Create `release-publish/evals/train.json`

**Objective:** Create a trigger-training eval set for `release-publish`.

**Expected changes:**
- `release-publish/evals/train.json` (new file)

**Dependencies:** T7-07

**Implementation Steps:**
1. Write at least 20 entries covering documented trigger phrases and near-miss variants
   for `release-publish`.

**Validation:**
```bash
[ -s release-publish/evals/train.json ] && echo OK || echo FAIL
python3 -c "import json; d=json.load(open('release-publish/evals/train.json')); print(len(d))"
# Expected: ≥ 20
```

**Gate:** File exists and is valid JSON; contains at least 20 entries.

---

### T7-09 — Create `release-run/evals/evals.json`

**Objective:** Create 6 execution-quality eval prompts for `release-run`.

**Expected changes:**
- `release-run/evals/evals.json` (new file)
- `release-run/evals/` directory (new)

**Dependencies:** None (can run in parallel with T7-05 and T7-07)

**Implementation Steps:**
1. Write 6 eval prompts covering: (1) happy-path skill-repo release, (2) Go binary release
   with subagent delegation, (3) user aborts at review pause, (4) prepare subagent returns
   error, (5) publish subagent returns error, (6) project type unknown (detection fallback).

**Validation:**
```bash
[ -s release-run/evals/evals.json ] && echo OK || echo FAIL
python3 -c "import json; d=json.load(open('release-run/evals/evals.json')); print(len(d))"
# Expected: 6
```

**Gate:** File exists and is valid JSON; contains exactly 6 eval prompts covering all required
scenario dimensions.

---

### T7-10 — Create `release-run/evals/train.json`

**Objective:** Create a trigger-training eval set for `release-run`.

**Expected changes:**
- `release-run/evals/train.json` (new file)

**Dependencies:** T7-09

**Implementation Steps:**
1. Write at least 20 entries covering documented trigger phrases and near-miss variants
   for `release-run`.

**Validation:**
```bash
[ -s release-run/evals/train.json ] && echo OK || echo FAIL
python3 -c "import json; d=json.load(open('release-run/evals/train.json')); print(len(d))"
# Expected: ≥ 20
```

**Gate:** File exists and is valid JSON; contains at least 20 entries.

---

### T7-11 — Add `eval-viewer/` to all three release skill directories

**Objective:** Copy or symlink the shared eval-viewer pattern into each release skill's
`eval-viewer/` subdirectory; document the copy vs. symlink decision in `decisions.md`.

**Expected changes:**
- `release-prepare/eval-viewer/` (new directory with viewer files)
- `release-publish/eval-viewer/` (new directory with viewer files)
- `release-run/eval-viewer/` (new directory with viewer files)
- `specs/decisions.md` (new entry: copy vs. symlink decision)

**Dependencies:** T7-05, T7-07, T7-09 (evals/ must exist first)

**Implementation Steps:**
1. Read `scripts/eval-viewer/` (or the equivalent shared path) to identify the files
   to copy: `generate_review.py` and `viewer.html` (or equivalent).
2. Decide: copy files to each skill directory, or symlink to the shared path. Document
   the decision in `specs/decisions.md` with rationale (e.g., symlinks break in some CI
   environments; copies ensure each skill is self-contained).
3. Place the chosen pattern in each of the three `eval-viewer/` directories.

**Validation:**
```bash
[ -d release-prepare/eval-viewer ] && echo OK || echo FAIL
[ -d release-publish/eval-viewer ] && echo OK || echo FAIL
[ -d release-run/eval-viewer ] && echo OK || echo FAIL
grep 'eval-viewer\|symlink\|copy' specs/decisions.md
# Expected: at least one match
```

**Gate:** All three `eval-viewer/` directories exist and contain viewer files; copy vs. symlink
decision documented in `specs/decisions.md`.

---

### T7-12 — Add `scripts/validate_skill.py` to all three release skill directories

**Objective:** Add per-skill Python validation wrappers to `release-prepare/scripts/`,
`release-publish/scripts/`, and `release-run/scripts/`, matching the pattern in
`sdd-docs/scripts/validate_skill.py`.

**Expected changes:**
- `release-prepare/scripts/validate_skill.py` (new file)
- `release-publish/scripts/validate_skill.py` (new file)
- `release-run/scripts/validate_skill.py` (new file)

**Dependencies:** None (can run in parallel)

**Implementation Steps:**
1. Read `sdd-docs/scripts/validate_skill.py` to understand the pattern.
2. Create a copy for each release skill directory, updating the skill name and any
   skill-specific checks as needed.

**Validation:**
```bash
[ -s release-prepare/scripts/validate_skill.py ] && echo OK || echo FAIL
[ -s release-publish/scripts/validate_skill.py ] && echo OK || echo FAIL
[ -s release-run/scripts/validate_skill.py ] && echo OK || echo FAIL
python3 release-prepare/scripts/validate_skill.py && echo PASS || echo FAIL
python3 release-publish/scripts/validate_skill.py && echo PASS || echo FAIL
python3 release-run/scripts/validate_skill.py && echo PASS || echo FAIL
```

**Gate:** All three `validate_skill.py` files exist and run without error.

---

### T7-13 — Update `scripts/ci-validate.sh` to include all three release skills

**Objective:** Add `release-prepare`, `release-publish`, and `release-run` to the CI eval
gate so format regressions in these skills are caught automatically.

**Expected changes:**
- `scripts/ci-validate.sh` (modified)

**Dependencies:** T7-12

**Implementation Steps:**
1. Read `scripts/ci-validate.sh` to understand the current validation pass structure.
2. Add the three release skill directories to the YAML metadata pass and the eval structure
   validation pass.
3. Ensure `scripts/ci-validate.sh` still exits 0 on the current state of the repository.

**Validation:**
```bash
./scripts/ci-validate.sh && echo PASS || echo FAIL
# Expected: PASS, with release-prepare, release-publish, release-run included
grep 'release-prepare\|release-publish\|release-run' scripts/ci-validate.sh
# Expected: at least three matches
```

**Gate:** `ci-validate.sh` includes all three release skill directories; exits 0 on the
current repository state.

---

## Workstream C — Eval Reference Docs

### T7-14 — Create `release-prepare/references/testing-workflow.md`

**Objective:** Document the eval-loop reference for `release-prepare`: how to author prompts,
run the grader, interpret scores, and iterate on the SKILL.md.

**Expected changes:**
- `release-prepare/references/testing-workflow.md` (new file)

**Dependencies:** T7-05, T7-06

**Implementation Steps:**
1. Read an existing `testing-workflow.md` (e.g., from `sdd-docs/references/` or
   `persona-creator/references/`) to match the pattern.
2. Write the document covering: eval authoring guidelines, how to run the grader against
   `evals/evals.json` and `evals/train.json`, how to interpret scores, and how to iterate.

**Validation:**
```bash
[ -s release-prepare/references/testing-workflow.md ] && echo OK || echo FAIL
```

**Gate:** File exists and is non-empty; covers eval authoring, grader invocation, score
interpretation, and iteration guidance.

---

### T7-15 — Create `release-prepare/references/eval-schemas.md`

**Objective:** Document the `evals.json` and `train.json` schema for `release-prepare`.

**Expected changes:**
- `release-prepare/references/eval-schemas.md` (new file)

**Dependencies:** T7-05, T7-06

**Implementation Steps:**
1. Read an existing `eval-schemas.md` to match the pattern.
2. Document the schema for both `evals.json` (execution-quality fields) and `train.json`
   (trigger-training fields) as used by the eval runner for `release-prepare`.

**Validation:**
```bash
[ -s release-prepare/references/eval-schemas.md ] && echo OK || echo FAIL
```

**Gate:** File exists and is non-empty; documents both `evals.json` and `train.json` schemas.

---

### T7-16 — Create `release-publish/references/testing-workflow.md`

**Objective:** Eval-loop reference document for `release-publish`.

**Expected changes:**
- `release-publish/references/testing-workflow.md` (new file)

**Dependencies:** T7-07, T7-08

**Implementation Steps:**
1. Follow the same pattern as T7-14, adapted for `release-publish`.

**Validation:**
```bash
[ -s release-publish/references/testing-workflow.md ] && echo OK || echo FAIL
```

**Gate:** File exists and is non-empty.

---

### T7-17 — Create `release-publish/references/eval-schemas.md`

**Objective:** Schema reference for `release-publish` evals.

**Expected changes:**
- `release-publish/references/eval-schemas.md` (new file)

**Dependencies:** T7-07, T7-08

**Implementation Steps:**
1. Follow the same pattern as T7-15, adapted for `release-publish`.

**Validation:**
```bash
[ -s release-publish/references/eval-schemas.md ] && echo OK || echo FAIL
```

**Gate:** File exists and is non-empty; documents both `evals.json` and `train.json` schemas.

---

### T7-18 — Create `release-run/references/testing-workflow.md`

**Objective:** Eval-loop reference document for `release-run`.

**Expected changes:**
- `release-run/references/testing-workflow.md` (new file)

**Dependencies:** T7-09, T7-10

**Implementation Steps:**
1. Follow the same pattern as T7-14, adapted for `release-run`.

**Validation:**
```bash
[ -s release-run/references/testing-workflow.md ] && echo OK || echo FAIL
```

**Gate:** File exists and is non-empty.

---

### T7-19 — Create `release-run/references/eval-schemas.md`

**Objective:** Schema reference for `release-run` evals.

**Expected changes:**
- `release-run/references/eval-schemas.md` (new file)

**Dependencies:** T7-09, T7-10

**Implementation Steps:**
1. Follow the same pattern as T7-15, adapted for `release-run`.

**Validation:**
```bash
[ -s release-run/references/eval-schemas.md ] && echo OK || echo FAIL
```

**Gate:** File exists and is non-empty; documents both `evals.json` and `train.json` schemas.

---

## Workstream D — SDD Docs & Phase Close

### T7-20 — Update `specs/spec-index.md` with SPEC-038–SPEC-042

**Objective:** Register the Phase 7 deliverables as new capability areas in the spec index.

**Expected changes:**
- `specs/spec-index.md` (modified)

**Dependencies:** None (can run in parallel)

**Implementation Steps:**
1. Add rows to the Capability Index table:
   - SPEC-038: CHANGELOG format reference (`changelog-format.md`) — Planned, Phase 7
   - SPEC-039: CHANGELOG validation script (`validate-changelog.sh`) — Planned, Phase 7
   - SPEC-040: Release skill eval sets (`evals.json` + `train.json`, all three skills) — Planned, Phase 7
   - SPEC-041: Release skill eval infrastructure (`eval-viewer/`, `validate_skill.py`) — Planned, Phase 7
   - SPEC-042: Release skill eval reference docs (`testing-workflow.md`, `eval-schemas.md`) — Planned, Phase 7
2. Add a `v2.1` version history entry.

**Validation:**
```bash
grep 'SPEC-038\|SPEC-039\|SPEC-040\|SPEC-041\|SPEC-042' specs/spec-index.md
# Expected: five matches
```

**Gate:** `spec-index.md` contains SPEC-038 through SPEC-042 rows; version history contains
a Phase 7 baseline entry.

---

### T7-21 — Cut Release `v1.7.0`

**Objective:** Tag and publish the `v1.7.0` release after all workstreams are complete.

**Expected changes:**
- `VERSION` file updated to `1.7.0`
- All `*/SKILL.md` `metadata.version` fields updated via `sync-skill-versions.sh`
- `release-notes/RELEASE_NOTES.md` written
- Git tag `v1.7.0` created and pushed
- GitHub release published

**Dependencies:** T7-01 through T7-20 all complete

**Implementation Steps:**
1. Run `/release-prepare` to draft `release-notes/RELEASE_NOTES.md` and bump VERSION.
2. Review and confirm the release notes.
3. Run `/release-publish v1.7.0` to tag, sync, validate, and publish.
4. Run `./scripts/cleanup.sh` to update `CHANGELOG.md`.
5. Snapshot Phase 7 → `specs/phases/phase-07/`.

**Validation:**
```bash
cat VERSION            # Expected: 1.7.0
git tag | grep v1.7.0  # Expected: v1.7.0
./scripts/ci-validate.sh && echo PASS || echo FAIL
```

**Gate:** `VERSION` = `1.7.0`; git tag `v1.7.0` exists; GitHub release `v1.7.0` published
with release notes; `ci-validate.sh` passes on the tagged commit.
