# Current Tasks — SDD Workflow Skills

**Phase:** 6 — Release Skill Enhancement & Script Templates

**Version:** v1.5.0 → v1.6.0

**Target Release:** `v1.6.0`

**Status:** 🔵 Active — Phase 5 complete (v1.5.0 released); Phase 6 execution in progress

---

> **Lifecycle notice**
>
> **At Phase 6 close:** This file will be snapshotted verbatim to `specs/phases/phase-06/tasks.md`
> before any changes are made to the root file.
>
> **Phase 5 tasks** are archived in [`specs/phases/phase-05/tasks.md`](phases/phase-05/tasks.md).

---

## Phase 6 — Release Skill Enhancement & Script Templates

### Overview

Phase 6 enriches the three release skills with authoritative reference documents and
project-type-adaptive logic. Each skill gains a `references/` subdirectory containing
script interface catalogs, project detection algorithms, and installer pattern guides.
The skill bodies are updated to consume those references rather than embedding
assumptions inline.

**New reference documents:**
- **`release-prepare/references/`** — script catalog and project detection algorithm,
  consumed by an updated Step 0 that captures `PROJECT_TYPE` for downstream steps.
- **`release-publish/references/`** — publish-phase execution decision tree and
  installer pattern guide covering binary and file/skill installer patterns.
- **`release-run/references/`** — orchestration model and subagent context template
  that carries `PROJECT_TYPE` and install script presence flags to both subagents.

**Skill body updates:** Three existing SKILL.md files are revised to branch on
`PROJECT_TYPE`, remove stale Go-only assumptions, correct `cleanup.sh` documentation,
and add a `## References` section.

**Workstreams:**
- **A**: `release-prepare` enhancement — 3 tasks
- **B**: `release-publish` enhancement — 3 tasks
- **C**: `release-run` enhancement — 2 tasks
- **D**: SDD Docs & Phase Close — 2 tasks

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|------------|--------|
| T6-01 | Create `release-prepare/references/script-reference.md` | A | [x] |
| T6-02 | Create `release-prepare/references/project-detection.md` | A | [x] |
| T6-03 | Update `release-prepare/SKILL.md` | A | [x] |
| T6-04 | Create `release-publish/references/script-reference.md` | B | [x] |
| T6-05 | Create `release-publish/references/install-script-guide.md` | B | [x] |
| T6-06 | Update `release-publish/SKILL.md` | B | [x] |
| T6-07 | Create `release-run/references/script-reference.md` | C | [x] |
| T6-08 | Update `release-run/SKILL.md` | C | [x] |
| T6-09 | Update `specs/spec-index.md` with SPEC-035–037 | D | [x] |
| T6-10 | Cut `v1.6.0` release | D | [ ] |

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
| Phase 7 | CHANGELOG Format Enforcement & Release Skill Eval Infrastructure | **v1.7.0** |
| Phase 8 | Subagent Personas for Release Skills & Deferred Skill Candidates | **v1.8.0** |

> See [`plan.md §Phase 7`](plan.md) and [`plan.md §Phase 8`](plan.md) for objectives,
> deliverables, and exit criteria. Tasks for each phase will be populated here when
> Phase 6 is closed and the root file is rotated.

---

## Workstream A — `release-prepare` Enhancement

### T6-01 — Create `release-prepare/references/script-reference.md`

**Objective:** Produce a reference document cataloging every script in `scripts/` with its
interface, environment variables, and exit codes, as seen from the prepare phase.

**Expected changes:**
- `release-prepare/references/script-reference.md` (new file)

**Dependencies:** None

**Implementation Steps:**
1. Read every script in `scripts/` (`release.sh`, `ci-release.sh`, `cleanup.sh`,
   `ci-validate.sh`, `ci-test.sh`, `sync-skill-versions.sh`) to extract interface,
   env vars, and exit codes.
2. Write the reference document with: usage, arguments, environment variables, exit codes,
   execution order in the release pipeline, and a "script presence matrix by project type"
   table showing which scripts are expected in skill-repo vs Go vs Node.js vs Python vs docs.
3. Include the `VERSION` file and `release-notes/` directory conventions.

**Validation:**
```bash
[ -s release-prepare/references/script-reference.md ] && echo OK || echo FAIL
```

**Gate:** File exists and is non-empty; all scripts in `scripts/` are documented; script presence matrix covers all five project types.

---

### T6-02 — Create `release-prepare/references/project-detection.md`

**Objective:** Document the algorithm for detecting project type and the resulting workflow
adaptations — the authoritative reference for Step 0 detection logic.

**Expected changes:**
- `release-prepare/references/project-detection.md` (new file)

**Dependencies:** T6-01 (script names must match what's documented in `script-reference.md`)

**Implementation Steps:**
1. Define detection signals for each project type (skill-repo, Go binary, Node.js,
   Python, docs-only, unknown/mixed).
2. Write a detection algorithm section: ordered checks, first-match wins.
3. Write an adaptation table: per project type, document which test command, version
   file, build step, archive step, release script, and post-release cleanup to use.
4. Document version file priority rules (when multiple version sources exist).
5. Document the fallback for unknown/mixed projects (use `ask_followup_question`).

**Validation:**
```bash
[ -s release-prepare/references/project-detection.md ] && echo OK || echo FAIL
grep -c 'skill-repo\|go.mod\|package.json\|pyproject' \
  release-prepare/references/project-detection.md
# Expected: ≥ 4 matches
```

**Gate:** File exists and is non-empty; detection signals documented for all five project types; adaptation table covers all columns (test command, version file, build, archive, release script, skill version sync, post-release cleanup).

---

### T6-03 — Update `release-prepare/SKILL.md`

**Objective:** Rewrite Step 0 to use the project-detection algorithm from `references/`
and add a `## References` section at the bottom.

**Expected changes:**
- `release-prepare/SKILL.md` (modified)

**Dependencies:** T6-01, T6-02

**Implementation Steps:**
1. Activate the `skill-creator` skill before making changes.
2. Rewrite the existing Step 0 block to:
   - Check for project type signals (`SKILL.md` files, `go.mod`, `package.json`, `pyproject.toml`)
     in addition to the existing script presence check.
   - Record `PROJECT_TYPE` and carry it through subsequent steps.
   - Reference `references/project-detection.md` for the detection algorithm.
3. Update Steps 2–8 to branch on `PROJECT_TYPE` where the behavior differs (e.g., Step 6
   VERSION update varies by project type; Step 7 SKILL.md sync is skill-repo only).
4. Add a `## References` section at the end:
   ```
   - [Script Reference](references/script-reference.md) — interfaces, env vars, exit codes
   - [Project Detection Guide](references/project-detection.md) — detection algorithm and adaptation table
   ```
5. Verify SKILL.md remains ≤ 500 lines.

**Validation:**
```bash
grep 'PROJECT_TYPE' release-prepare/SKILL.md
# Expected: at least one match

grep '## References' release-prepare/SKILL.md
# Expected: one match

wc -l release-prepare/SKILL.md
# Expected: ≤ 500

./scripts/ci-validate.sh && echo PASS || echo FAIL
```

**Gate:** `PROJECT_TYPE` present in Step 0; `## References` section present; line count ≤ 500; `ci-validate.sh` exits 0.

---

## Workstream B — `release-publish` Enhancement

### T6-04 — Create `release-publish/references/script-reference.md`

**Objective:** Produce a reference document focused on the publish phase: execution path
decision tree, per-script interface for scripts used during publish, and the corrected
`cleanup.sh` behavior (this repo has no `dist/`/`release/` removal).

**Expected changes:**
- `release-publish/references/script-reference.md` (new file)

**Dependencies:** None

**Implementation Steps:**
1. Read `scripts/release.sh`, `scripts/cleanup.sh`, `scripts/ci-validate.sh`, and
   `scripts/sync-skill-versions.sh` to verify their actual behavior.
2. Write an execution path decision tree: `release.sh` path vs. manual path, and
   when each applies.
3. Document each script's interface (usage, args, env vars, exit codes, what it does
   and explicitly what it does NOT do).
4. Correct the `cleanup.sh` description: this repo does NOT remove `dist/` or `release/`
   directories — only the changelog update applies.
5. Write a project-type adaptation table for the publish phase.

**Validation:**
```bash
[ -s release-publish/references/script-reference.md ] && echo OK || echo FAIL
grep 'does not\|does NOT\|no.*dist\|no.*release' \
  release-publish/references/script-reference.md
# Expected: at least one match confirming the cleanup.sh correction
```

**Gate:** File exists and is non-empty; `cleanup.sh` section explicitly states it does NOT remove `dist/` or `release/`; execution path decision tree covers both `release.sh` present and absent cases.

---

### T6-05 — Create `release-publish/references/install-script-guide.md`

**Objective:** Document `install.sh` and `install.ps1` as generic, parameterizable templates
that work across binary projects, skill repos, and markdown-document codebases. Both files
must always live at the repository root.

**Expected changes:**
- `release-publish/references/install-script-guide.md` (new file)

**Dependencies:** T6-04 (script-reference.md must be written first so terminology is consistent)

**Implementation Steps:**
1. Read `external-references/install.sh` and `external-references/install.ps1` (binary
   installer pattern — downloads platform archives, verifies SHA256, extracts binary).
2. Read `install.sh` and `install.ps1` at the repo root (skill/file installer pattern —
   downloads release archive, copies skill directories and agent YAML files to `~/.bob/`).
3. Document the **two canonical installer patterns**:
   - **Binary installer** (`external-references/install.sh` model): detects OS/arch, resolves
     version via GitHub Releases API, downloads `<binary>-<version>-<platform>.tar.gz` or
     `.zip`, verifies SHA256SUMS.txt, extracts binary, ensures `INSTALL_DIR` is on PATH.
   - **File/skill installer** (this repo's `install.sh` model): resolves version, downloads
     a release archive, extracts a specific list of directories/files to a target path
     (e.g., `~/.bob/skills/`, `~/.bob/agents/`). No binary, no checksum of individual files
     beyond the archive itself.
4. Document the configurable variables for each pattern:
   - `REPO`, `GH_HOST`, `VERSION`, auth token (`GH_TOKEN` / `GHE_TOKEN`)
   - Binary pattern: `INSTALL_DIR`, `BINARY_NAME`
   - File/skill pattern: `SKILLS_DIR`, `AGENTS_DIR` (or equivalent target directories)
5. Document the **placement rule**: both `install.sh` and `install.ps1` must always be placed
   at the repository root. They are the entry point users curl/pipe directly.
6. Write a per-project-type adaptation table showing which pattern applies and what
   variables to customize for: binary project, skill repo, docs repo, mixed (skills + agent YAML).
7. Include a "when no install scripts exist" section — guidance the skill gives post-release
   if neither `install.sh` nor `install.ps1` is found at root.

**Validation:**
```bash
[ -s release-publish/references/install-script-guide.md ] && echo OK || echo FAIL
grep 'binary installer\|file.*installer\|skill installer' \
  release-publish/references/install-script-guide.md
# Expected: matches for both installer patterns
grep 'repository root\|repo root' \
  release-publish/references/install-script-guide.md
# Expected: at least one match for the placement rule
```

**Gate:** File exists and is non-empty; both installer patterns documented; placement rule (root of repository) stated; per-project-type table covers binary, skill-repo, and docs-only; "when no install scripts exist" section present.

---

### T6-06 — Update `release-publish/SKILL.md`

**Objective:** Fix stale Path B (Go-only assumptions), add project-type adaptive guidance,
add install script awareness, and add a `## References` section.

**Expected changes:**
- `release-publish/SKILL.md` (modified)

**Dependencies:** T6-04, T6-05

**Implementation Steps:**
1. Activate the `skill-creator` skill before making changes.
2. Fix Path B (manual steps): replace Go-specific build fallback with a project-type
   adaptive section covering non-binary projects (docs, skills, Python, Node.js).
3. Fix the post-release cleanup description in both Path A and Path B:
   remove the claim that `cleanup.sh` deletes `dist/` and `release/`.
4. Rewrite the "Install Script Awareness" section using `references/install-script-guide.md`:
   - Check for `install.sh` and `install.ps1` at the repository root.
   - If present: note which installer pattern is in use (binary vs. file/skill) and remind
     the user to verify archive naming matches what the install script expects.
   - If absent: suggest creating them from the template patterns in the guide, or
     documenting manual install steps in `README.md`.
5. Remove the reference to `specs/release-scripts-conventions.md` (file does not exist).
6. Add a `## References` section at the end linking all three companion files.
7. Verify SKILL.md remains ≤ 500 lines.

**Validation:**
```bash
grep 'dist/ and release/\|dist/.*release/' release-publish/SKILL.md
# Expected: no matches (stale claim removed)

grep 'install.sh\|install.ps1' release-publish/SKILL.md
# Expected: at least one match

grep '## References' release-publish/SKILL.md
# Expected: one match

wc -l release-publish/SKILL.md
# Expected: ≤ 500

./scripts/ci-validate.sh && echo PASS || echo FAIL
```

**Gate:** No stale `dist/`/`release/` claim in cleanup section; install script detection present; `## References` section present; line count ≤ 500; `ci-validate.sh` exits 0.

---

## Workstream C — `release-run` Enhancement

### T6-07 — Create `release-run/references/script-reference.md`

**Objective:** Document the orchestration model: how Phase 0 detection results are structured
and passed to both subagents via a canonical context template — including install script presence.

**Expected changes:**
- `release-run/references/script-reference.md` (new file)

**Dependencies:** T6-01, T6-05

**Implementation Steps:**
1. Write the orchestration model (release-run delegates to prepare subagent → pause →
   publish subagent).
2. Document the Phase 0 detection checks (exact commands to run), including:
   - Script presence checks (`scripts/release.sh`, `scripts/build.sh`, etc.)
   - Project type signals (`go.mod`, `package.json`, `pyproject.toml`, `*/SKILL.md`)
   - Install script presence check: `ls install.sh install.ps1 2>/dev/null`
3. Write the subagent context template for Phase 1 (prepare) and Phase 2 (publish),
   including all `PROJECT_TYPE`, script-presence fields, and install script presence flags.
4. Include a project type detection rules table.
5. Include a script quick-reference table (role in release-run, which subagent calls it).

**Validation:**
```bash
[ -s release-run/references/script-reference.md ] && echo OK || echo FAIL
grep 'INSTALL_SH_PRESENT\|INSTALL_PS1_PRESENT' \
  release-run/references/script-reference.md
# Expected: at least one match
grep 'Phase 1\|Phase 2' release-run/references/script-reference.md
# Expected: both subagent context templates present
```

**Gate:** File exists and is non-empty; Phase 1 and Phase 2 subagent context templates present; `INSTALL_SH_PRESENT` and `INSTALL_PS1_PRESENT` fields included; all five project types covered in the detection rules table.

---

### T6-08 — Update `release-run/SKILL.md`

**Objective:** Update Phase 0 to capture `PROJECT_TYPE` and pass it as structured context
to both subagents; add a `## References` section.

**Expected changes:**
- `release-run/SKILL.md` (modified)

**Dependencies:** T6-07

**Implementation Steps:**
1. Activate the `skill-creator` skill before making changes.
2. Expand Phase 0 detection to capture `PROJECT_TYPE` alongside the existing script
   presence checks (add: SKILL.md glob, `go.mod`, `package.json`, `pyproject.toml` checks).
3. Add install script presence check: `ls install.sh install.ps1 2>/dev/null`.
4. Add a "Record for subagents" block after Phase 0 listing all values to carry forward,
   including `INSTALL_SH_PRESENT` and `INSTALL_PS1_PRESENT`.
5. Update the Phase 1 subagent message template to include `PROJECT_TYPE` and script
   presence as structured fields (using the template from `references/script-reference.md`).
6. Update the Phase 2 subagent message template similarly.
7. Add a `## References` section at the end.
8. Verify SKILL.md remains ≤ 500 lines.

**Validation:**
```bash
grep 'PROJECT_TYPE' release-run/SKILL.md
# Expected: at least one match

grep 'install.sh\|install.ps1\|INSTALL_SH_PRESENT' release-run/SKILL.md
# Expected: at least one match

grep '## References' release-run/SKILL.md
# Expected: one match

wc -l release-run/SKILL.md
# Expected: ≤ 500

./scripts/ci-validate.sh && echo PASS || echo FAIL
```

**Gate:** `PROJECT_TYPE` present in Phase 0 section; install script presence check present; `## References` section present; line count ≤ 500; `ci-validate.sh` exits 0.

---

## Workstream D — SDD Docs & Phase Close

### T6-09 — Update `specs/spec-index.md` with SPEC-035–037

**Objective:** Register the three workstream deliverables as new capability areas.

**Expected changes:**
- `specs/spec-index.md` (modified)

**Dependencies:** None (can run in parallel with T6-01 through T6-08)

**Implementation Steps:**
1. Add three rows to the Capability Index table:
   - SPEC-035: `release-prepare` enhancement (references/ + adaptive Step 0) — Planned, Phase 6
   - SPEC-036: `release-publish` enhancement (references/ + corrected paths) — Planned, Phase 6
   - SPEC-037: `release-run` enhancement (references/ + project-type context passing) — Planned, Phase 6
2. Add a `v2.0` version history entry.

**Validation:**
```bash
grep 'SPEC-035\|SPEC-036\|SPEC-037' specs/spec-index.md
# Expected: three matches
```

**Gate:** `spec-index.md` contains SPEC-035, SPEC-036, SPEC-037 rows; version history contains a Phase 6 baseline entry.

---

### T6-10 — Cut Release `v1.6.0`

**Objective:** Tag and publish the `v1.6.0` release after all workstreams are complete.

**Expected changes:**
- `VERSION` file updated to `1.6.0`
- All `*/SKILL.md` `metadata.version` fields updated via `sync-skill-versions.sh`
- `release-notes/RELEASE_NOTES.md` written
- Git tag `v1.6.0` created and pushed
- GitHub release published

**Dependencies:** T6-01 through T6-09 all complete

**Implementation Steps:**
1. Run `/release-prepare` to draft `release-notes/RELEASE_NOTES.md` and bump VERSION.
2. Review and confirm the release notes.
3. Run `/release-publish v1.6.0` to tag, sync, validate, and publish.
4. Run `./scripts/cleanup.sh` to update `CHANGELOG.md`.
5. Snapshot Phase 6 → `specs/phases/phase-06/`.

**Validation:**
```bash
cat VERSION            # Expected: 1.6.0
git tag | grep v1.6.0  # Expected: v1.6.0
./scripts/ci-validate.sh && echo PASS || echo FAIL
```

**Gate:** `VERSION` = `1.6.0`; git tag `v1.6.0` exists; GitHub release `v1.6.0` published with release notes; `ci-validate.sh` passes on the tagged commit.
