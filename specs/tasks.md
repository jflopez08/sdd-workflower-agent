# Current Tasks — SDD Workflow Skills

**Phase:** 3 — Script Modernization & Skill Enhancement

**Version:** v1.2.0 – v1.3.0

**Status:** 🔵 In Progress — Phase 2 complete (v1.2.0 released); Phase 3 execution in progress

---

> **Lifecycle notice**
>
> **At Phase 3 close:** This file will be snapshotted verbatim to `specs/phases/phase-03/tasks.md`
> before any changes are made to the root file.
>
> **Phase 2 tasks** are archived in [`specs/phases/phase-02/tasks.md`](phases/phase-02/tasks.md).

---

## Phase 3 — Script Modernization & Skill Enhancement

### Overview

Phase 3 delivers two complementary goals:

**Script modernization:** The monolithic `scripts/ci-release.sh` from Phase 2 is refactored
into focused, composable scripts following the `external-references/scripts/` patterns. A new
`scripts/cleanup.sh` handles post-release CHANGELOG maintenance. A new `scripts/ci-validate.sh`
separates the lint-only concern so it can be called standalone or from CI without triggering
release steps.

**Skill enhancement:** The three core SDD skills (`sdd-docs`, `rotate-phase-sdd`, `status-sdd`)
are rewritten (≤ 500 lines each) using the `skill-creator` skill. Each gains cross-skill
references, subagent usage guidance, `references/` subfolder documents, and (for `sdd-docs`)
a `templates/` folder. Two agent persona stubs are drafted.

**Phase 3 drivers:**
- `scripts/ci-release.sh` reimplements lint logic instead of delegating — coupling makes it harder to run validation-only locally.
- None of the three SDD skills has a `references/` folder or template stubs; peer skills like `persona-creator` demonstrate this pattern significantly improves usability.
- SKILL.md bodies for all three skills approach or exceed the 500-line quality threshold.
- The `agents/` directory is still empty; two useful subagent personas were identified in Phase 2 planning.

**Workstreams:**
- **A**: Script Modernization — 3 tasks
- **B**: Skill SKILL.md Rewrite — 3 tasks
- **C**: Reference & Template Files — 8 tasks
- **D**: Agent Personas — 2 tasks
- **E**: SDD Docs & Phase Close — 5 tasks

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|-----------|--------|
| T3-01 | Write `scripts/cleanup.sh` | A | [ ] |
| T3-02 | Write `scripts/ci-validate.sh` | A | [ ] |
| T3-03 | Refactor `scripts/ci-release.sh` to delegate to `ci-validate.sh` | A | [ ] |
| T3-04 | Rewrite `sdd-docs/SKILL.md` | B | [ ] |
| T3-05 | Rewrite `rotate-phase-sdd/SKILL.md` | B | [ ] |
| T3-06 | Rewrite `status-sdd/SKILL.md` | B | [ ] |
| T3-07 | Create `sdd-docs/references/` files | C | [ ] |
| T3-08 | Create `sdd-docs/templates/` files | C | [ ] |
| T3-09 | Create `rotate-phase-sdd/references/` files | C | [ ] |
| T3-10 | Create `status-sdd/references/` files | C | [ ] |
| T3-11 | Draft `agents/sdd-snapshot-agent.yaml` | D | [ ] |
| T3-12 | Draft `agents/sdd-status-analyzer.yaml` | D | [ ] |
| T3-13 | Update SDD docs for Phase 3 | E | [x] |
| T3-14 | Snapshot Phase 2 → `specs/phases/phase-02/` | E | [ ] |
| T3-15 | Update `specs/spec-index.md` and `specs/decisions.md` | E | [ ] |
| T3-16 | Cut release `v1.3.0` | E | [ ] |

---

## Workstream A — Script Modernization

### T3-01 — Write `scripts/cleanup.sh`

**Objective:** Create a post-release cleanup script that prepends `release-notes/RELEASE_NOTES.md`
into `CHANGELOG.md`. Modelled on `external-references/scripts/cleanup.sh` but adapted to the
skill repository (no `dist/` or `release/` build artifact directories to remove).

**Expected changes:** `scripts/cleanup.sh` (new file)

**Dependencies:** None

**Steps:**
1. Create `scripts/cleanup.sh` with `#!/usr/bin/env bash` and `set -euo pipefail`.
2. Implement color logging functions (`log_info`, `log_success`, `log_warn`, `log_dry`).
3. Parse `--dry-run` flag into `DRY_RUN=true`.
4. Implement `prepend_changelog()`:
   - If `release-notes/RELEASE_NOTES.md` does not exist, warn and skip (exit 0).
   - If `CHANGELOG.md` does not exist, warn and skip (exit 0).
   - Find the line number of the first `## [` version heading in `CHANGELOG.md`.
   - If none found, append at end.
   - Build: `header + blank + RELEASE_NOTES content + blank + existing entries`.
   - Write via temp file + `mv` (atomic).
5. Implement `main()` calling `prepend_changelog`.
6. Make executable: `chmod +x scripts/cleanup.sh`.

**Verification:**
```bash
chmod +x scripts/cleanup.sh

# Dry-run preview
./scripts/cleanup.sh --dry-run
# Expected: [DRY-RUN] line printed; CHANGELOG.md unchanged

# Live run (requires RELEASE_NOTES.md and CHANGELOG.md)
cp CHANGELOG.md CHANGELOG.md.bak
./scripts/cleanup.sh
head -30 CHANGELOG.md  # Expected: release notes prepended before first ## [
mv CHANGELOG.md.bak CHANGELOG.md  # restore
```

**Gate:** `--dry-run` exits 0 with no file modification; live run correctly prepends notes.

---

### T3-02 — Write `scripts/ci-validate.sh`

**Objective:** Extract the lint-only concern from `ci-release.sh` into a standalone script
that can be run locally or from CI without any release side effects.

**Expected changes:** `scripts/ci-validate.sh` (new file)

**Dependencies:** None (replaces the inline lint code in ci-release.sh; ci-release.sh will call this)

**Steps:**
1. Create `scripts/ci-validate.sh` with `#!/usr/bin/env bash` and `set -euo pipefail`.
2. Accept optional `--fix` flag: when set, run `sync-skill-versions.sh` if only `metadata.version` mismatches are found.
3. Create a temporary Python virtual environment and install `pyyaml` (per DEC-005).
4. For each `SKILL.md` found under `*/SKILL.md` (excluding `.git/`):
   - Verify the YAML frontmatter parses without error.
   - Verify all required fields are present: `name`, `description`, `metadata.author`,
     `metadata.version`, `metadata.display_name`, `metadata.short_description`,
     `metadata.iconName`, `metadata.example_prompts`.
   - Print `OK:   <file>` or `FAIL: <file> — missing: <fields>`.
5. Exit 0 if all pass; exit 1 if any fail; exit 2 if VERSION file not found.
6. Clean up venv.
7. Make executable: `chmod +x scripts/ci-validate.sh`.

**Verification:**
```bash
chmod +x scripts/ci-validate.sh
./scripts/ci-validate.sh
# Expected: all OK: lines, exit 0

# Negative test
cp git-workflows/SKILL.md git-workflows/SKILL.md.bak
python3 -c "
content = open('git-workflows/SKILL.md').read()
parts = content.split('---', 2)
import re; parts[1] = re.sub(r'  iconName:.*\n', '', parts[1])
open('git-workflows/SKILL.md', 'w').write('---'.join(parts))
"
./scripts/ci-validate.sh; echo "exit: $?"  # Expected: FAIL line, exit 1
cp git-workflows/SKILL.md.bak git-workflows/SKILL.md && rm git-workflows/SKILL.md.bak
```

**Gate:** Exits 0 on clean repo; exits 1 with `FAIL:` line on corrupt SKILL.md.

---

### T3-03 — Refactor `scripts/ci-release.sh`

**Objective:** Refactor `ci-release.sh` so the lint step calls `ci-validate.sh` instead of
reimplementing lint logic. Keep all existing steps and behavior; only change Step 1 (lint).

**Expected changes:** `scripts/ci-release.sh` (modified)

**Dependencies:** T3-02

**Steps:**
1. Replace the `run_lint()` function body with a call to `"${SCRIPT_DIR}/ci-validate.sh"`.
2. Update the step label to `Step 1 / 6 — Metadata validation (ci-validate.sh)`.
3. Preserve all other steps unchanged.
4. Verify `DRY_RUN=true ./scripts/ci-release.sh 1.3.0` still exits 0.

**Verification:**
```bash
DRY_RUN=true ./scripts/ci-release.sh 1.3.0
# Expected: Step 1 calls ci-validate.sh; all six steps print; exit 0

grep 'ci-validate.sh' scripts/ci-release.sh
# Expected: one match in run_lint()
```

**Gate:** `ci-release.sh` no longer contains a Python venv block; Step 1 delegates to `ci-validate.sh`.

---

## Workstream B — Skill SKILL.md Rewrite

> **Prerequisite for all B tasks:** Activate `skill-creator` skill before editing any SKILL.md
> (per `constitution.md` §7.5 and DEC-007).

### T3-04 — Rewrite `sdd-docs/SKILL.md`

**Objective:** Rewrite `sdd-docs/SKILL.md` to ≤ 500 lines while adding cross-skill references,
subagent guidance, links to new `references/` files, and a clear pointer to `templates/`.

**Expected changes:** `sdd-docs/SKILL.md` (modified)

**Dependencies:** T3-07, T3-08 (reference and template files should exist before final links are added)

**Steps:**
1. Activate `skill-creator` skill.
2. Apply the current SKILL.md through the skill-creator review cycle.
3. Trim the "Quick Reference" and "Phase Operations" prose; replace with a concise table + pointers to `references/`.
4. Add `## Companion Skills` section with brief descriptions of: `rotate-phase-sdd`, `status-sdd`, `task-implement`, `task-run`, `task-verify`, `task-commit`, `task-merge`, `release-prepare`, `release-run`.
5. Add `## Subagent Usage` section pointing to `references/subagent-guide.md`.
6. Add `## Templates` section pointing to `templates/` files.
7. Keep frontmatter fields exactly as per `constitution.md` §1.1.
8. Verify line count ≤ 500.

**Verification:**
```bash
wc -l sdd-docs/SKILL.md
# Expected: ≤ 500

grep -c '##' sdd-docs/SKILL.md
# Expected: ≥ 8 sections

grep 'rotate-phase-sdd\|status-sdd\|task-run' sdd-docs/SKILL.md
# Expected: cross-skill references present

grep 'subagent\|spawn_subagent' sdd-docs/SKILL.md
# Expected: at least one subagent reference
```

**Gate:** Line count ≤ 500; cross-skill section present; subagent section present; frontmatter valid.

---

### T3-05 — Rewrite `rotate-phase-sdd/SKILL.md`

**Objective:** Rewrite `rotate-phase-sdd/SKILL.md` to ≤ 500 lines, add cross-skill references,
subagent guidance, and links to `references/` files.

**Expected changes:** `rotate-phase-sdd/SKILL.md` (modified)

**Dependencies:** T3-09

**Steps:**
1. Activate `skill-creator` skill.
2. Trim verbose step prose; replace with numbered checklist + references to external files.
3. Add `## Companion Skills` section: `sdd-docs`, `status-sdd`, `task-run`, `release-prepare`.
4. Add `## Subagent Usage` section: describe when to spawn `sdd-snapshot-agent` for parallel file creation.
5. Add `## References` section pointing to `references/phase-rotation-patterns.md` and `references/subagent-guide.md`.
6. Verify ≤ 500 lines; frontmatter unchanged.

**Verification:**
```bash
wc -l rotate-phase-sdd/SKILL.md
# Expected: ≤ 500

grep 'sdd-snapshot-agent\|spawn_subagent' rotate-phase-sdd/SKILL.md
# Expected: subagent reference present
```

**Gate:** Line count ≤ 500; subagent section present; companion skills section present.

---

### T3-06 — Rewrite `status-sdd/SKILL.md`

**Objective:** Rewrite `status-sdd/SKILL.md` to ≤ 500 lines, add cross-skill references,
and subagent guidance.

**Expected changes:** `status-sdd/SKILL.md` (modified)

**Dependencies:** T3-10

**Steps:**
1. Activate `skill-creator` skill.
2. Tighten step descriptions; add a `## Companion Skills` section: `sdd-docs`, `rotate-phase-sdd`, `task-implement`, `quick-commit`.
3. Add `## Subagent Usage` section: describe when to spawn `sdd-status-analyzer` for large task lists.
4. Add `## References` section pointing to `references/commit-patterns.md`.
5. Verify ≤ 500 lines.

**Verification:**
```bash
wc -l status-sdd/SKILL.md
# Expected: ≤ 500

grep 'sdd-status-analyzer\|Companion Skills' status-sdd/SKILL.md
# Expected: both present
```

**Gate:** Line count ≤ 500; companion skills and subagent sections present.

---

## Workstream C — Reference & Template Files

### T3-07 — Create `sdd-docs/references/` Files

**Objective:** Create the three reference documents for `sdd-docs`.

**Expected changes:**
- `sdd-docs/references/doc-conventions.md` (new)
- `sdd-docs/references/cross-skill-map.md` (new)
- `sdd-docs/references/subagent-guide.md` (new)

**Dependencies:** None

**Steps:**
1. Write `doc-conventions.md`: folder layout rules (specs/, docs/, root), file naming rules, phase snapshot naming, CHANGELOG format, VERSION format, docs/ content types (INSTALL, USAGE, TOOLS, ARCHITECTURE, INTEGRATION, OPERATIONS).
2. Write `cross-skill-map.md`: table of SDD companion skills with brief descriptions and when to invoke each.
3. Write `subagent-guide.md`: when to use `spawn_subagent` in SDD workflows, which tasks benefit (large task list analysis, parallel file creation), how to pass SDD context to a subagent.

**Verification:**
```bash
for f in sdd-docs/references/doc-conventions.md \
          sdd-docs/references/cross-skill-map.md \
          sdd-docs/references/subagent-guide.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** All three files exist and are non-empty.

---

### T3-08 — Create `sdd-docs/templates/` Files

**Objective:** Create template stubs for all five core SDD documents.

**Expected changes:** `sdd-docs/templates/` directory with five template files.

**Dependencies:** None

**Steps:**
1. Create `sdd-docs/templates/requirements.md.template` — full annotated template.
2. Create `sdd-docs/templates/plan.md.template` — multi-phase roadmap template.
3. Create `sdd-docs/templates/tasks.md.template` — task breakdown template with a sample task.
4. Create `sdd-docs/templates/validation.md.template` — gate-based validation template.
5. Create `sdd-docs/templates/constitution.md.template` — governance template with all required sections.

**Verification:**
```bash
ls sdd-docs/templates/
# Expected: five .template files
for f in sdd-docs/templates/*.template; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** All five template files exist and are non-empty.

---

### T3-09 — Create `rotate-phase-sdd/references/` Files

**Expected changes:**
- `rotate-phase-sdd/references/phase-rotation-patterns.md` (new)
- `rotate-phase-sdd/references/subagent-guide.md` (new)

**Steps:**
1. Write `phase-rotation-patterns.md`: common rotation scenarios (clean phase, incomplete tasks, version bump at rotation, multi-workstream phases, phases without a git tag).
2. Write `subagent-guide.md`: how to delegate snapshot file creation to `sdd-snapshot-agent`; `spawn_subagent` call pattern; expected output schema; how to verify results.

**Verification:**
```bash
for f in rotate-phase-sdd/references/phase-rotation-patterns.md \
          rotate-phase-sdd/references/subagent-guide.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** Both files exist and are non-empty.

---

### T3-10 — Create `status-sdd/references/` Files

**Expected changes:**
- `status-sdd/references/commit-patterns.md` (new)
- `status-sdd/references/subagent-guide.md` (new)

**Steps:**
1. Write `commit-patterns.md`: conventional commit format reference, scope examples per SDD workstream, when to use `feat` vs `docs` vs `chore`, multi-scope commit guidance.
2. Write `subagent-guide.md`: how to spawn `sdd-status-analyzer` for repos with >30 tasks; input/output contract; how to merge subagent output into the status commit.

**Verification:**
```bash
for f in status-sdd/references/commit-patterns.md \
          status-sdd/references/subagent-guide.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** Both files exist and are non-empty.

---

## Workstream D — Agent Personas

> **Prerequisite:** Activate `persona-creator` skill before authoring any agent YAML
> (per `constitution.md` §7.6 and DEC-008). Each new persona triggers a MINOR version bump.

### T3-11 — Draft `agents/sdd-snapshot-agent.yaml`

**Objective:** Create the `sdd-snapshot-agent` persona that creates snapshot directories
for a completed SDD phase in parallel.

**Expected changes:** `agents/sdd-snapshot-agent.yaml` (new)

**Steps:**
1. Activate `persona-creator` skill.
2. Identity: "SDD Snapshot Agent — creates phase snapshot directory and frozen artifact files."
3. Tools: `[read, write]`.
4. Output schema: `Phase snapshot created / Files frozen / Notes written / Errors`.
5. Behavior rules: never modify root `specs/` files, only write into `specs/phases/phase-XX/`, always confirm phase number before writing.

**Verification:**
```bash
[ -s agents/sdd-snapshot-agent.yaml ] && echo "OK" || echo "FAIL"
grep 'name:\|tools:\|You are' agents/sdd-snapshot-agent.yaml
# Expected: all three present
```

**Gate:** File exists; `name`, `tools`, and identity opener present.

---

### T3-12 — Draft `agents/sdd-status-analyzer.yaml`

**Objective:** Create the `sdd-status-analyzer` persona that analyzes a large `tasks.md`
file and returns a structured progress summary.

**Expected changes:** `agents/sdd-status-analyzer.yaml` (new)

**Steps:**
1. Activate `persona-creator` skill.
2. Identity: "SDD Status Analyzer — reads tasks.md and produces a structured progress summary."
3. Tools: `[read]`.
4. Output schema: `Total tasks / Complete / In progress / Pending / Blocked / Phase summary`.
5. Behavior rules: read-only, never modify files, report accurately based on checkbox state only.

**Verification:**
```bash
[ -s agents/sdd-status-analyzer.yaml ] && echo "OK" || echo "FAIL"
grep 'name:\|tools:\|read-only' agents/sdd-status-analyzer.yaml
# Expected: all present
```

**Gate:** File exists; read-only constraint present.

---

## Workstream E — SDD Docs & Phase Close

### T3-13 — Update SDD Docs for Phase 3

**Objective:** Bring all root SDD documents up to date for Phase 3.

**Status:** [x] Done (this file and specs/plan.md updated; specs/validation.md replaced)

**Expected changes:** `specs/plan.md` ✅, `specs/tasks.md` ✅ (this file), `specs/validation.md` ✅

---

### T3-14 — Snapshot Phase 2 → `specs/phases/phase-02/`

**Objective:** Freeze the Phase 2 artifacts as an auditable snapshot.

**Expected changes:** `specs/phases/phase-02/` (plan.md, tasks.md, validation.md, notes.md)

**Dependencies:** All Phase 2 gates pass

**Steps:**
1. Create `specs/phases/phase-02/`.
2. Copy relevant Phase 2 plan content → `specs/phases/phase-02/plan.md`.
3. Copy completed Phase 2 tasks → `specs/phases/phase-02/tasks.md`.
4. Copy completed Phase 2 validation → `specs/phases/phase-02/validation.md`.
5. Write `specs/phases/phase-02/notes.md` with deviations, lessons learned, and Phase 3 follow-ups.

**Verification:**
```bash
for f in specs/phases/phase-02/plan.md specs/phases/phase-02/tasks.md \
          specs/phases/phase-02/validation.md specs/phases/phase-02/notes.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** All four phase-02 snapshot files exist and are non-empty.

---

### T3-15 — Update `specs/spec-index.md` and `specs/decisions.md`

**Objective:** Record Phase 3 capabilities and new decisions.

**Expected changes:** `specs/spec-index.md`, `specs/decisions.md`

**Steps:**
1. Add Phase 3 entries to `specs/spec-index.md` (SPEC-024 through SPEC-027).
2. Append DEC-012 (script decomposition), DEC-013 (SKILL.md 500-line limit), DEC-014 (eval-first Phase 4) to `specs/decisions.md`.

**Gate:** `spec-index.md` contains Phase 3 entries; `decisions.md` contains DEC-012.

---

### T3-16 — Cut Release `v1.3.0`

**Objective:** Close Phase 3 with a published GitHub release at tag `v1.3.0`.

**Dependencies:** All Phase 3 exit criteria met (T3-01 through T3-15 complete)

**Steps:**
1. Run `release-prepare` skill to draft `release-notes/RELEASE_NOTES.md`.
2. Update `VERSION` to `1.3.0`.
3. Run `./scripts/ci-release.sh 1.3.0`.
4. Run `./scripts/cleanup.sh` to update `CHANGELOG.md`.

**Verification:**
```bash
cat VERSION           # Expected: 1.3.0
git tag | grep v1.3.0 # Expected: v1.3.0
```

**Gate:** `VERSION` = `1.3.0`; git tag `v1.3.0` exists; GitHub release published.
