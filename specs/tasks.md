# Current Tasks — SDD Workflow Skills

**Phase:** 3 — Script Modernization & Skill Enhancement

**Version:** v1.2.0 – v1.3.0

**Target Release:** `v1.3.0`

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
- **A**: Script Modernization — 5 tasks
- **B**: Skill SKILL.md Rewrite — 3 tasks
- **C**: Reference & Template Files — 6 tasks
- **D**: Agent Personas — 2 tasks
- **E**: SDD Docs & Phase Close — 5 tasks

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|-----------|--------|
| T3-01 | Write `scripts/cleanup.sh` | A | [x] |
| T3-02 | Write `scripts/ci-validate.sh` | A | [ ] |
| T3-03 | Replace `scripts/ci-release.sh` with composable `scripts/release.sh` + thin orchestrator | A | [ ] |
| T3-04 | Write `scripts/ci-test.sh` | A | [ ] |
| T3-05 | Rewrite `sdd-docs/SKILL.md` | B | [ ] |
| T3-06 | Rewrite `rotate-phase-sdd/SKILL.md` | B | [ ] |
| T3-07 | Rewrite `status-sdd/SKILL.md` | B | [ ] |
| T3-08 | Create `sdd-docs/references/` files | C | [ ] |
| T3-09 | Create `sdd-docs/templates/` files (core 5) | C | [ ] |
| T3-10 | Create `sdd-docs/templates/` files (supplemental 4) | C | [ ] |
| T3-11 | Create `rotate-phase-sdd/references/` files | C | [ ] |
| T3-12 | Create `status-sdd/references/` files | C | [ ] |
| T3-13 | Create `rotate-phase-sdd/templates/` files | C | [ ] |
| T3-14 | Draft `agents/sdd-snapshot-agent.yaml` | D | [ ] |
| T3-15 | Draft `agents/sdd-status-analyzer.yaml` | D | [ ] |
| T3-16 | Update SDD docs for Phase 3 | E | [x] |
| T3-17 | Snapshot Phase 2 → `specs/phases/phase-02/` | E | [ ] |
| T3-18 | Update `specs/spec-index.md` and `specs/decisions.md` | E | [ ] |
| T3-19 | Cut release `v1.3.0` | E | [ ] |

> **Phase 4 forward-reference:** Full eval-loop consistency with `persona-creator` (per-skill
> `references/testing-workflow.md`, `references/eval-schemas.md`, per-skill `scripts/validate_skill.py`,
> and shared `scripts/eval-viewer/`) is tracked in `specs/plan.md` Phase 4 — Workstream E.
> These tasks will appear in the Phase 4 `tasks.md` generated at Phase 3 close.

---

## Workstream A — Script Modernization

### T3-01 — Write `scripts/cleanup.sh`

**Objective:** Create a post-release cleanup script that prepends `release-notes/RELEASE_NOTES.md`
into `CHANGELOG.md`. Modelled on `external-references/scripts/cleanup.sh` but adapted to the
skill repository (no `dist/` or `release/` build artifact directories to remove).

**Expected changes:** `scripts/cleanup.sh` (new file)

**Dependencies:** None

**Implementation Steps:**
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

**Validation:**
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

**Implementation Steps:**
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

**Validation:**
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

### T3-03 — Replace `scripts/ci-release.sh` with Composable Scripts

**Objective:** Decompose the monolithic `scripts/ci-release.sh` into two focused, composable
scripts following the `external-references/scripts/build-release.sh` orchestrator pattern:

1. **`scripts/release.sh`** — owns the release-publishing concern (validate → sync versions →
   commit → tag → push → GitHub release). Replaces the step logic currently embedded in
   `ci-release.sh`. Modelled on `external-references/scripts/build-release.sh` but adapted for
   this skill repository (no Go build/package steps; calls `ci-validate.sh` and
   `sync-skill-versions.sh` instead).
2. **`scripts/ci-release.sh`** — becomes a thin backward-compatibility shim that simply
   delegates to `scripts/release.sh "$@"`. Preserves the existing CLI contract so any scripts
   or docs that already call `ci-release.sh` continue to work without changes.

**Expected changes:**
- `scripts/release.sh` (new file)
- `scripts/ci-release.sh` (rewritten as thin shim)

**Dependencies:** T3-01, T3-02

**Implementation Steps:**
1. Create `scripts/release.sh` with `#!/usr/bin/env bash` and `set -euo pipefail`.
2. Copy the color/logging helpers, `SCRIPT_DIR`/`PROJECT_ROOT` setup, and argument parsing
   (`VERSION`, `TAG`, `DRY_RUN`, `GH_HOST`) from the current `ci-release.sh`.
3. Implement `preflight()` — same logic as current `ci-release.sh` (clean tree, tag absent,
   VERSION file match, with `DRY_RUN` prompt-skip).
4. Implement `run_validate()` — calls `"${SCRIPT_DIR}/ci-validate.sh"` (Step 1 / 5).
5. Implement `run_sync()` — calls `"${SCRIPT_DIR}/sync-skill-versions.sh"` (Step 2 / 5).
6. Implement `commit_sync()` — stages `SKILL.md` files + `VERSION`, commits if dirty (Step 3 / 5).
7. Implement `create_tag()` — annotated `git tag -a "${TAG}" -m "Release ${TAG}"` (Step 4 / 5).
8. Implement `push_tag()` — `git push origin "${TAG}"` (Step 5 / 5).
9. Implement `create_gh_release()` — `gh release create` with `--notes-file` or
   `--generate-notes` fallback; `DRY_RUN`-safe (Step 6 / 5 → renumber to Step 5 / 5, dropping
   the old step numbering).
10. Implement `print_summary()` with next-steps hint pointing to `./scripts/cleanup.sh`.
11. Implement `main()` calling all steps in order.
12. Make executable: `chmod +x scripts/release.sh`.
13. Rewrite `scripts/ci-release.sh` as a one-liner shim:
    ```bash
    #!/usr/bin/env bash
    # ci-release.sh — backward-compat shim; delegates to release.sh
    set -euo pipefail
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    exec "${SCRIPT_DIR}/release.sh" "$@"
    ```
14. Keep `scripts/ci-release.sh` executable.

**Validation:**
```bash
# Shim delegates correctly
DRY_RUN=true ./scripts/ci-release.sh 1.3.0
# Expected: all steps print via release.sh; exit 0

# Direct call also works
DRY_RUN=true ./scripts/release.sh 1.3.0
# Expected: same output; exit 0

# ci-validate.sh is called in Step 1
grep 'ci-validate.sh' scripts/release.sh
# Expected: one match in run_validate()

# ci-release.sh is now a shim
wc -l scripts/ci-release.sh
# Expected: ≤ 8 lines
```

**Gate:** `release.sh` exists and passes DRY_RUN; `ci-release.sh` is ≤ 8 lines and delegates to `release.sh`; no Python venv block remains in either file.

---

### T3-04 — Write `scripts/ci-test.sh`

**Objective:** Create a CI test runner that exercises all automated checks available in the
repository. Modelled on `external-references/scripts/ci-test.sh` but adapted for this skill
repository (no Go test suite; the primary automated check is `ci-validate.sh` metadata
validation, plus shell script syntax checking via `bash -n`).

**Expected changes:** `scripts/ci-test.sh` (new file)

**Dependencies:** T3-02

**Implementation Steps:**
1. Create `scripts/ci-test.sh` with `#!/usr/bin/env bash` and `set -euo pipefail`.
2. Accept an optional `TEST_TYPE` argument (default `all`). Supported values:
   - `validate` — run `ci-validate.sh` only (SKILL.md metadata checks).
   - `syntax`   — run `bash -n` on every `.sh` file under `scripts/`.
   - `all`      — run `validate` then `syntax` (default).
3. Implement color logging helpers (`log_info`, `log_success`, `log_warn`, `log_error`).
4. Implement `run_validate()` — calls `"${SCRIPT_DIR}/ci-validate.sh"`; exits non-zero on failure.
5. Implement `run_syntax()`:
   - For each `scripts/*.sh`, run `bash -n "$f"`.
   - Print `OK:   <file>` or `FAIL: <file>`.
   - Fail if any file has a syntax error.
6. Implement `main()` with a `case` on `TEST_TYPE`.
7. Make executable: `chmod +x scripts/ci-test.sh`.

**Validation:**
```bash
chmod +x scripts/ci-test.sh

# Default (all checks)
./scripts/ci-test.sh
# Expected: validate + syntax both pass; exit 0

# Syntax check only
./scripts/ci-test.sh syntax
# Expected: OK: for every scripts/*.sh; exit 0

# Validate only
./scripts/ci-test.sh validate
# Expected: delegates to ci-validate.sh; exit 0

# Negative: break a script temporarily
echo 'if [' >> /tmp/broken.sh && bash -n /tmp/broken.sh; echo $?
# Expected: non-zero (confirms syntax check works)
```

**Gate:** `./scripts/ci-test.sh` exits 0 on a clean repo; exits non-zero when a `.sh` file has a syntax error or `ci-validate.sh` reports a failure.

---

## Workstream B — Skill SKILL.md Rewrite

> **Prerequisite for all B tasks:** Activate `skill-creator` skill before editing any SKILL.md
> (per `constitution.md` §7.5 and DEC-007).

### T3-05 — Rewrite `sdd-docs/SKILL.md`

**Objective:** Rewrite `sdd-docs/SKILL.md` to ≤ 500 lines while adding cross-skill references,
subagent guidance, links to new `references/` files, and a clear pointer to `templates/`.

**Expected changes:** `sdd-docs/SKILL.md` (modified)

**Dependencies:** T3-08, T3-09 (reference and template files should exist before final links are added)

> **Note:** T3-10 (supplemental templates) is also a soft dependency if all nine template files should exist before links are finalized.

**Implementation Steps:**
1. Activate `skill-creator` skill.
2. Apply the current SKILL.md through the skill-creator review cycle.
3. Trim the "Quick Reference" and "Phase Operations" prose; replace with a concise table + pointers to `references/`.
4. Add `## Companion Skills` section with brief descriptions of: `rotate-phase-sdd`, `status-sdd`, `task-implement`, `task-run`, `task-verify`, `task-commit`, `task-merge`, `quick-commit`, `release-prepare`, `release-publish`, `release-run`, `release-notes`, `git-workflows`, `github-cli`.
   - For each skill, note the scenario where it would be invoked from within the SDD workflow (e.g. `github-cli` for opening PRs after a phase commit, `release-notes` for drafting changelogs at phase close, `git-workflows` for branch strategy decisions).
5. Add `## Subagent Usage` section pointing to `references/subagent-guide.md`.
6. Add `## Templates` section pointing to `templates/` files.
7. Keep frontmatter fields exactly as per `constitution.md` §1.1.
8. Verify line count ≤ 500.

**Validation:**
```bash
wc -l sdd-docs/SKILL.md
# Expected: ≤ 500

grep -c '##' sdd-docs/SKILL.md
# Expected: ≥ 8 sections

grep 'rotate-phase-sdd\|status-sdd\|task-run' sdd-docs/SKILL.md
# Expected: cross-skill references present

grep 'github-cli\|release-notes\|git-workflows\|release-publish' sdd-docs/SKILL.md
# Expected: all four workspace skills referenced

grep 'subagent\|spawn_subagent' sdd-docs/SKILL.md
# Expected: at least one subagent reference
```

**Gate:** Line count ≤ 500; cross-skill section present with all workspace skills; subagent section present; frontmatter valid.

---

### T3-06 — Rewrite `rotate-phase-sdd/SKILL.md`

**Objective:** Rewrite `rotate-phase-sdd/SKILL.md` to ≤ 500 lines, add cross-skill references,
subagent guidance, and links to `references/` files.

**Expected changes:** `rotate-phase-sdd/SKILL.md` (modified)

**Dependencies:** T3-11

**Implementation Steps:**
1. Activate `skill-creator` skill.
2. Trim verbose step prose; replace with numbered checklist + references to external files.
3. Add `## Companion Skills` section: `sdd-docs`, `status-sdd`, `task-run`, `task-implement`, `release-prepare`, `release-publish`, `release-run`, `release-notes`, `git-workflows`, `github-cli`.
   - Note specific touchpoints: `github-cli` for creating the phase-completion PR and pushing the version tag; `release-notes` for drafting the phase-close changelog entry; `release-publish` for cutting the version tag when the phase carries a release; `git-workflows` for branch strategy at phase boundaries.
4. Add `## Subagent Usage` section: describe when to spawn `sdd-snapshot-agent` for parallel file creation.
5. Add `## References` section pointing to `references/phase-rotation-patterns.md` and `references/subagent-guide.md`.
6. Verify ≤ 500 lines; frontmatter unchanged.

**Validation:**
```bash
wc -l rotate-phase-sdd/SKILL.md
# Expected: ≤ 500

grep 'sdd-snapshot-agent\|spawn_subagent' rotate-phase-sdd/SKILL.md
# Expected: subagent reference present

grep 'github-cli\|release-notes\|git-workflows\|release-publish' rotate-phase-sdd/SKILL.md
# Expected: all four workspace skills referenced
```

**Gate:** Line count ≤ 500; subagent section present; companion skills section present with all workspace skills.

---

### T3-07 — Rewrite `status-sdd/SKILL.md`

**Objective:** Rewrite `status-sdd/SKILL.md` to ≤ 500 lines, add cross-skill references,
and subagent guidance.

**Expected changes:** `status-sdd/SKILL.md` (modified)

**Dependencies:** T3-12

**Implementation Steps:**
1. Activate `skill-creator` skill.
2. Tighten step descriptions; add a `## Companion Skills` section: `sdd-docs`, `rotate-phase-sdd`, `task-implement`, `task-run`, `task-commit`, `quick-commit`, `git-workflows`, `github-cli`.
   - Note specific touchpoints: `github-cli` for creating PRs after a status commit when working on a feature branch; `git-workflows` for branching decisions during active development; `task-commit` as the preferred alternative when a task is fully complete rather than just in progress.
3. Add `## Subagent Usage` section: describe when to spawn `sdd-status-analyzer` for large task lists.
4. Add `## References` section pointing to `references/commit-patterns.md`.
5. Verify ≤ 500 lines.

**Validation:**
```bash
wc -l status-sdd/SKILL.md
# Expected: ≤ 500

grep 'sdd-status-analyzer\|Companion Skills' status-sdd/SKILL.md
# Expected: both present

grep 'github-cli\|git-workflows' status-sdd/SKILL.md
# Expected: both workspace skills referenced
```

**Gate:** Line count ≤ 500; companion skills and subagent sections present; `github-cli` and `git-workflows` referenced.

---

## Workstream C — Reference & Template Files

### T3-08 — Create `sdd-docs/references/` Files

**Objective:** Create the three reference documents for `sdd-docs`.

**Expected changes:**
- `sdd-docs/references/doc-conventions.md` (new)
- `sdd-docs/references/cross-skill-map.md` (new)
- `sdd-docs/references/subagent-guide.md` (new)

**Dependencies:** None

**Implementation Steps:**
1. Write `doc-conventions.md`: folder layout rules (specs/, docs/, root), file naming rules, phase snapshot naming, CHANGELOG format, VERSION format, docs/ content types (INSTALL, USAGE, TOOLS, ARCHITECTURE, INTEGRATION, OPERATIONS).
2. Write `cross-skill-map.md`: table of SDD companion skills with brief descriptions and when to invoke each.
3. Write `subagent-guide.md`: when to use `spawn_subagent` in SDD workflows, which tasks benefit (large task list analysis, parallel file creation), how to pass SDD context to a subagent.

**Validation:**
```bash
for f in sdd-docs/references/doc-conventions.md \
          sdd-docs/references/cross-skill-map.md \
          sdd-docs/references/subagent-guide.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** All three files exist and are non-empty.

---

### T3-09 — Create `sdd-docs/templates/` Files

**Objective:** Create template stubs for all five core SDD documents.

**Expected changes:** `sdd-docs/templates/` directory with five template files.

**Dependencies:** None

**Implementation Steps:**
1. Create `sdd-docs/templates/requirements.md.template` — full annotated template.
2. Create `sdd-docs/templates/plan.md.template` — multi-phase roadmap template.
3. Create `sdd-docs/templates/tasks.md.template` — task breakdown template with a sample task.
4. Create `sdd-docs/templates/validation.md.template` — gate-based validation template.
5. Create `sdd-docs/templates/constitution.md.template` — governance template with all required sections.

**Validation:**
```bash
ls sdd-docs/templates/
# Expected: five .template files
for f in sdd-docs/templates/*.template; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** All five template files exist and are non-empty.

---

### T3-10 — Create `sdd-docs/templates/` Supplemental Files

**Objective:** Create template stubs for four supplemental SDD documents not covered by T3-09: the decision register, risk register, spec index, and install-test report.

**Expected changes:** Four new `.template` files added to `sdd-docs/templates/`.

**Dependencies:** T3-09 (the `sdd-docs/templates/` directory must already exist)

**Implementation Steps:**
1. Create `sdd-docs/templates/decisions.md.template` — decision register template with:
   - Header block (project name, purpose paragraph)
   - `## Purpose` — three-bullet "use this file to answer" block
   - `## Status Legend` — four statuses: Accepted, Superseded, Deferred, Proposed
   - `## Decision Template` — fenced entry stub with fields: Date, Status, Scope, Deciders, Context, Decision, Alternatives Considered, Consequences, Follow-up
   - `## DEC-001: <First Decision>` — one fully-filled sample entry using placeholder text
2. Create `sdd-docs/templates/risk-register.md.template` — risk register template with:
   - Header block (project name, version/date placeholder, scope, review cycle)
   - `## Status Legend` — five statuses with emoji: 🟢 Mitigated, 🟡 Monitored, 🔵 Accepted, 🔴 Open, ⏸ Deferred
   - `## Severity & Probability Scale` — H/M/L table
   - `## Risk Index` — summary table with columns: ID, Title, Severity, Probability, Status, Mitigating Task(s), Validation Gate
   - `## R-001: <First Risk>` — one sample entry with fields: Description, Trigger, Impact, Mitigation, Validation Gate
3. Create `sdd-docs/templates/spec-index.md.template` — specification index template with:
   - Header block (project name, purpose paragraph linking to the five core SDD docs)
   - `## Purpose` — "use this file to quickly answer" block
   - `## Status Legend` — Implemented / In Progress / Planned / Deprecated
   - `## Capability Index` — table with columns: Spec ID, Capability Area, Phase Introduced, Status, Key Documents
   - One sample row (SPEC-001) with placeholder values
   - `## SPEC-001: <Capability Area>` — sample detail entry with sub-sections: Summary, Requirements, Plan Reference, Tasks, Validation, Notes
4. Create `sdd-docs/templates/install-test-report.md.template` — install/test report template with:
   - Header block (tested by, date, scripts under test, version under test — all as placeholders)
   - `## Summary Table` — platform × script matrix table (macOS arm64/amd64, Linux amd64/arm64, Windows amd64)
   - `## Test Details` section with one sample platform sub-section containing: platform detection block, checksum verification block, binary smoke-test block, result line
   - `## Known Gaps` — freeform section for platforms not live-tested
   - Inline `<!-- -->` comments on each section explaining what to fill in

**Validation:**
```bash
for f in sdd-docs/templates/decisions.md.template \
          sdd-docs/templates/risk-register.md.template \
          sdd-docs/templates/spec-index.md.template \
          sdd-docs/templates/install-test-report.md.template; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** All four template files exist and are non-empty.

---

### T3-11 — Create `rotate-phase-sdd/references/` Files

**Objective:** Create the two reference documents for `rotate-phase-sdd`.

**Expected changes:**
- `rotate-phase-sdd/references/phase-rotation-patterns.md` (new)
- `rotate-phase-sdd/references/subagent-guide.md` (new)

**Implementation Steps:**
1. Write `phase-rotation-patterns.md`: common rotation scenarios (clean phase, incomplete tasks, version bump at rotation, multi-workstream phases, phases without a git tag).
2. Write `subagent-guide.md`: how to delegate snapshot file creation to `sdd-snapshot-agent`; `spawn_subagent` call pattern; expected output schema; how to verify results.

**Validation:**
```bash
for f in rotate-phase-sdd/references/phase-rotation-patterns.md \
          rotate-phase-sdd/references/subagent-guide.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** Both files exist and are non-empty.

---

### T3-12 — Create `status-sdd/references/` Files

**Objective:** Create the two reference documents for `status-sdd`.

**Expected changes:**
- `status-sdd/references/commit-patterns.md` (new)
- `status-sdd/references/subagent-guide.md` (new)

**Implementation Steps:**
1. Write `commit-patterns.md`: conventional commit format reference, scope examples per SDD workstream, when to use `feat` vs `docs` vs `chore`, multi-scope commit guidance.
2. Write `subagent-guide.md`: how to spawn `sdd-status-analyzer` for repos with >30 tasks; input/output contract; how to merge subagent output into the status commit.

**Validation:**
```bash
for f in status-sdd/references/commit-patterns.md \
          status-sdd/references/subagent-guide.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** Both files exist and are non-empty.

---

### T3-13 — Create `rotate-phase-sdd/templates/` Files

**Objective:** Create a template stub for the `phases/phase-xx/notes.md` file that
`rotate-phase-sdd` produces at rotation. This is the only rotation artifact not covered
by the five core SDD templates in `sdd-docs/templates/`.

**Expected changes:**
- `rotate-phase-sdd/templates/notes.md.template` (new)

**Dependencies:** T3-11 (references/ should exist so the template can cross-reference them)

**Implementation Steps:**
1. Create `rotate-phase-sdd/templates/notes.md.template` with annotated sections:
   - `## Phase XX — Notes` heading with placeholder instructions
   - `## Deviations from plan` — what changed vs the phase plan, with placeholder text
   - `## Lessons learned` — retrospective observations
   - `## Risks discovered` — risks surfaced during execution
   - `## Follow-ups for Phase XX+1` — carry-forward items and recommendations
   - Inline comments (HTML `<!-- -->` style) explaining each section's intent

**Validation:**
```bash
[ -s rotate-phase-sdd/templates/notes.md.template ] \
  && echo "OK" || echo "FAIL"

grep -c '##' rotate-phase-sdd/templates/notes.md.template
# Expected: ≥ 5 (one per section)
```

**Gate:** File exists and is non-empty; all five sections present.

---

## Workstream D — Agent Personas

> **Prerequisite:** Activate `persona-creator` skill before authoring any agent YAML
> (per `constitution.md` §7.6 and DEC-008). Each new persona triggers a MINOR version bump.

### T3-14 — Draft `agents/sdd-snapshot-agent.yaml`

**Objective:** Create the `sdd-snapshot-agent` persona that creates snapshot directories
for a completed SDD phase in parallel.

**Expected changes:** `agents/sdd-snapshot-agent.yaml` (new)

**Implementation Steps:**
1. Activate `persona-creator` skill.
2. Identity: "SDD Snapshot Agent — creates phase snapshot directory and frozen artifact files."
3. Tools: `[read, write]`.
4. Output schema: `Phase snapshot created / Files frozen / Notes written / Errors`.
5. Behavior rules: never modify root `specs/` files, only write into `specs/phases/phase-XX/`, always confirm phase number before writing.

**Validation:**
```bash
[ -s agents/sdd-snapshot-agent.yaml ] && echo "OK" || echo "FAIL"
grep 'name:\|tools:\|You are' agents/sdd-snapshot-agent.yaml
# Expected: all three present
```

**Gate:** File exists; `name`, `tools`, and identity opener present.

---

### T3-15 — Draft `agents/sdd-status-analyzer.yaml`

**Objective:** Create the `sdd-status-analyzer` persona that analyzes a large `tasks.md`
file and returns a structured progress summary.

**Expected changes:** `agents/sdd-status-analyzer.yaml` (new)

**Implementation Steps:**
1. Activate `persona-creator` skill.
2. Identity: "SDD Status Analyzer — reads tasks.md and produces a structured progress summary."
3. Tools: `[read]`.
4. Output schema: `Total tasks / Complete / In progress / Pending / Blocked / Phase summary`.
5. Behavior rules: read-only, never modify files, report accurately based on checkbox state only.

**Validation:**
```bash
[ -s agents/sdd-status-analyzer.yaml ] && echo "OK" || echo "FAIL"
grep 'name:\|tools:\|read-only' agents/sdd-status-analyzer.yaml
# Expected: all present
```

**Gate:** File exists; read-only constraint present.

---

## Workstream F — Phase 4 Forward Notice

> **Phase 4 task — not scheduled for Phase 3.**
>
> **T4-F1 — New Skill Candidates Survey** will be authored during Phase 4 (see
> [`specs/plan.md` Phase 4 Workstream F](plan.md)). It will produce
> `specs/new-skill-candidates.md` — a structured recommendation of new skills that
> would enhance the SDD workflow, drawn from eval results and gap analysis.
> This document gates Phase 5 Workstream A (New Skills).

---

## Workstream E — SDD Docs & Phase Close

### T3-16 — Update SDD Docs for Phase 3

**Objective:** Bring all root SDD documents up to date for Phase 3.

**Expected changes:** `specs/plan.md` ✅, `specs/tasks.md` ✅ (this file), `specs/validation.md` ✅

**Dependencies:** All T3-01 through T3-15 deliverables defined

**Implementation Steps:**
1. Update `specs/plan.md`: flesh out Phase 3 objectives, deliverables, interfaces, and exit criteria. ✅ Done.
2. Replace `specs/tasks.md` with this Phase 3 task list. ✅ Done (this file).
3. Replace `specs/validation.md` with Phase 3 validation gates.

**Validation:**
```bash
for f in specs/plan.md specs/tasks.md specs/validation.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** All three spec files exist and are non-empty; each contains Phase 3 content. ✅ Done.


---

### T3-17 — Snapshot Phase 2 → `specs/phases/phase-02/`

**Objective:** Freeze the Phase 2 artifacts as an auditable snapshot.

**Expected changes:** `specs/phases/phase-02/` (plan.md, tasks.md, validation.md, notes.md)

**Dependencies:** All Phase 2 gates pass

**Implementation Steps:**
1. Create `specs/phases/phase-02/`.
2. Copy relevant Phase 2 plan content → `specs/phases/phase-02/plan.md`.
3. Copy completed Phase 2 tasks → `specs/phases/phase-02/tasks.md`.
4. Copy completed Phase 2 validation → `specs/phases/phase-02/validation.md`.
5. Write `specs/phases/phase-02/notes.md` with deviations, lessons learned, and Phase 3 follow-ups.

**Validation:**
```bash
for f in specs/phases/phase-02/plan.md specs/phases/phase-02/tasks.md \
          specs/phases/phase-02/validation.md specs/phases/phase-02/notes.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

**Gate:** All four phase-02 snapshot files exist and are non-empty.

---

### T3-18 — Update `specs/spec-index.md` and `specs/decisions.md`

**Objective:** Record Phase 3 capabilities and new decisions.

**Expected changes:** `specs/spec-index.md`, `specs/decisions.md`

**Dependencies:** T3-16

**Implementation Steps:**
1. Add Phase 3 entries to `specs/spec-index.md` (SPEC-024 through SPEC-027).
2. Append DEC-012 (script decomposition), DEC-013 (SKILL.md 500-line limit), DEC-014 (eval-first Phase 4) to `specs/decisions.md`.

**Validation:**
```bash
grep -c 'SPEC-02[4-7]' specs/spec-index.md  # Expected: ≥ 4
grep 'DEC-012' specs/decisions.md            # Expected: one match
```

**Gate:** `spec-index.md` contains Phase 3 entries; `decisions.md` contains DEC-012.

---

### T3-19 — Cut Release `v1.3.0`

**Objective:** Close Phase 3 with a published GitHub release at tag `v1.3.0`.

**Expected changes:** `VERSION`, all `*/SKILL.md` `metadata.version` fields, `CHANGELOG.md`, git tag `v1.3.0`

**Dependencies:** All Phase 3 exit criteria met (T3-01 through T3-18 complete)

**Implementation Steps:**
1. Run `release-prepare` skill to draft `release-notes/RELEASE_NOTES.md`.
2. Update `VERSION` to `1.3.0`.
3. Run `./scripts/release.sh 1.3.0` (or equivalently `./scripts/ci-release.sh 1.3.0`).
4. Run `./scripts/cleanup.sh` to update `CHANGELOG.md`.

**Validation:**
```bash
cat VERSION           # Expected: 1.3.0
git tag | grep v1.3.0 # Expected: v1.3.0
```

**Gate:** `VERSION` = `1.3.0`; git tag `v1.3.0` exists; GitHub release published.
