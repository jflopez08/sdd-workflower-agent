# Current Tasks — SDD Workflow Skills

**Phase:** 6 — Release Skill Enhancement & Script Templates

**Version:** v1.5.0 → v1.6.0

**Target Release:** v1.6.0

**Status:** 🔵 Active — Phase 5 complete (v1.5.0 released); Phase 6 in planning

---

> **Lifecycle notice**
>
> **At Phase 6 close:** This file will be snapshotted verbatim to `specs/phases/phase-06/tasks.md`
> before any changes are made to the root file.
>
> **Phase 5 tasks** are archived in [`specs/phases/phase-05/tasks.md`](phases/phase-05/tasks.md).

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

## Phase 6 — Release Skill Enhancement & Script Templates

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|------------|--------|
| T6-01 | Create `release-prepare/references/script-reference.md` | A | ✅ Complete |
| T6-02 | Create `release-prepare/references/project-detection.md` | A | ⬜ Pending |
| T6-03 | Update `release-prepare/SKILL.md` | A | ✅ Complete |
| T6-04 | Create `release-publish/references/script-reference.md` | B | ⬜ Pending |
| T6-05 | Create `release-publish/references/install-script-guide.md` | B | ⬜ Pending |
| T6-06 | Update `release-publish/SKILL.md` | B | ⬜ Pending |
| T6-07 | Create `release-run/references/script-reference.md` | C | ⬜ Pending |
| T6-08 | Update `release-run/SKILL.md` | C | ⬜ Pending |
| T6-09 | Update `specs/spec-index.md` with SPEC-035–037 | D | ⬜ Pending |
| T6-10 | Cut `v1.6.0` release | D | ⬜ Pending |

---

### T6-01 — Create `release-prepare/references/script-reference.md`

**Goal:** Produce a reference document cataloging every script in `scripts/` with its
interface, environment variables, and exit codes, as seen from the prepare phase.

**Phase:** 6 — Workstream A
**Links:** [`plan.md §Phase 6 Workstream A`](plan.md)

**Expected changes:**
- Create `release-prepare/references/script-reference.md` (new file)

**Steps:**
1. Read every script in `scripts/` (`release.sh`, `ci-release.sh`, `cleanup.sh`,
   `ci-validate.sh`, `ci-test.sh`, `sync-skill-versions.sh`) to extract interface,
   env vars, and exit codes.
2. Write the reference document with: usage, arguments, environment variables, exit codes,
   execution order in the release pipeline, and a "script presence matrix by project type"
   table showing which scripts are expected in skill-repo vs Go vs Node.js vs Python vs docs.
3. Include the `VERSION` file and `release-notes/` directory conventions.

**Verification:**
- `release-prepare/references/script-reference.md` exists and is non-empty.
- All scripts listed in `scripts/` are documented.
- The script presence matrix covers all five project types.

**Dependencies:** None

---

### T6-02 — Create `release-prepare/references/project-detection.md`

**Goal:** Document the algorithm for detecting project type and the resulting workflow
adaptations — the authoritative reference for Step 0 detection logic.

**Phase:** 6 — Workstream A
**Links:** [`plan.md §Phase 6 Workstream A`](plan.md)

**Expected changes:**
- Create `release-prepare/references/project-detection.md` (new file)

**Steps:**
1. Define detection signals for each project type (skill-repo, Go binary, Node.js,
   Python, docs-only, unknown/mixed).
2. Write a detection algorithm section: ordered checks, first-match wins.
3. Write an adaptation table: per project type, document which test command, version
   file, build step, archive step, release script, and post-release cleanup to use.
4. Document version file priority rules (when multiple version sources exist).
5. Document the fallback for unknown/mixed projects (use `ask_followup_question`).

**Verification:**
- `release-prepare/references/project-detection.md` exists and is non-empty.
- Detection signals are documented for all five project types.
- The adaptation table covers all columns: test command, version file, build, archive,
  release script, skill version sync, post-release cleanup.

**Dependencies:** T6-01 (script names must match what's documented in script-reference.md)

---

### T6-03 — Update `release-prepare/SKILL.md`

**Goal:** Rewrite Step 0 to use the project-detection algorithm from `references/`
and add a `## References` section at the bottom.

**Phase:** 6 — Workstream A
**Links:** [`plan.md §Phase 6 Workstream A`](plan.md)

**Expected changes:**
- Modify `release-prepare/SKILL.md`

**Steps:**
1. Activate the `skill-creator` skill before making changes.
2. Rewrite the existing Step 0 block to:
   - Check for project type signals (SKILL.md files, go.mod, package.json, pyproject.toml)
     in addition to the existing script presence check.
   - Record `PROJECT_TYPE` and carry it through subsequent steps.
   - Reference `references/project-detection.md` for the detection algorithm.
3. Update Steps 2–8 to branch on `PROJECT_TYPE` where the behavior differs (e.g. Step 6
   VERSION update varies by project type; Step 7 SKILL.md sync is skill-repo only).
4. Add a `## References` section at the end:
   ```
   - [Script Reference](references/script-reference.md) — interfaces, env vars, exit codes
   - [Project Detection Guide](references/project-detection.md) — detection algorithm and adaptation table
   ```
5. Verify SKILL.md remains ≤ 500 lines.

**Verification:**
- `release-prepare/SKILL.md` contains "PROJECT_TYPE" in Step 0.
- `release-prepare/SKILL.md` contains a `## References` section.
- `wc -l release-prepare/SKILL.md` returns ≤ 500.
- `./scripts/ci-validate.sh` passes for `release-prepare/SKILL.md`.

**Dependencies:** T6-01, T6-02

---

### T6-04 — Create `release-publish/references/script-reference.md`

**Goal:** Produce a reference document focused on the publish phase: execution path
decision tree, per-script interface for scripts used during publish, and the
corrected cleanup.sh behavior (this repo has no `dist/`/`release/` removal).

**Phase:** 6 — Workstream B
**Links:** [`plan.md §Phase 6 Workstream B`](plan.md)

**Expected changes:**
- Create `release-publish/references/script-reference.md` (new file)

**Steps:**
1. Read `scripts/release.sh`, `scripts/cleanup.sh`, `scripts/ci-validate.sh`, and
   `scripts/sync-skill-versions.sh` to verify their actual behavior.
2. Write an execution path decision tree: `release.sh` path vs. manual path, and
   when each applies.
3. Document each script's interface (usage, args, env vars, exit codes, what it does
   and explicitly what it does NOT do).
4. Correct the `cleanup.sh` description: this repo does NOT remove `dist/` or `release/`
   directories — only the changelog update applies.
5. Write a project-type adaptation table for the publish phase.

**Verification:**
- `release-publish/references/script-reference.md` exists and is non-empty.
- The cleanup.sh section explicitly states it does NOT remove `dist/` or `release/`.
- The execution path decision tree covers both `release.sh` present and absent cases.

**Dependencies:** None

---

### T6-05 — Create `release-publish/references/install-script-guide.md`

**Goal:** Document `install.sh` and `install.ps1` as generic, parameterizable templates
that work across binary projects, skill repos, and markdown-document codebases. Both files
must always live at the repository root.

**Phase:** 6 — Workstream B
**Links:** [`plan.md §Phase 6 Workstream B`](plan.md)

**Expected changes:**
- Create `release-publish/references/install-script-guide.md` (new file)

**Steps:**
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
   if neither `install.sh` nor `install.ps1` is found at root (e.g., suggest creating them
   from the template, or manually document install steps in README.md).

**Verification:**
- `release-publish/references/install-script-guide.md` exists and is non-empty.
- File documents both the binary installer and file/skill installer patterns.
- File explicitly states the placement rule (root of repository).
- Per-project-type adaptation table covers at least: binary, skill-repo, docs-only.
- "When no install scripts exist" section is present.

**Dependencies:** T6-04 (script-reference.md must be written first so terminology is consistent)

---

### T6-06 — Update `release-publish/SKILL.md`

**Goal:** Fix stale Path B (Go-only assumptions), add project-type adaptive guidance,
add install script awareness, and add a `## References` section.

**Phase:** 6 — Workstream B
**Links:** [`plan.md §Phase 6 Workstream B`](plan.md)

**Expected changes:**
- Modify `release-publish/SKILL.md`

**Steps:**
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

**Verification:**
- `release-publish/SKILL.md` does not contain "dist/ and release/" in the cleanup section.
- `release-publish/SKILL.md` contains install script detection (checks for `install.sh`/`install.ps1` at root).
- `release-publish/SKILL.md` contains a `## References` section.
- `wc -l release-publish/SKILL.md` returns ≤ 500.
- `./scripts/ci-validate.sh` passes.

**Dependencies:** T6-04, T6-05

---

### T6-07 — Create `release-run/references/script-reference.md`

**Goal:** Document the orchestration model: how Phase 0 detection results are structured
and passed to both subagents via a canonical context template — including install script presence.

**Phase:** 6 — Workstream C
**Links:** [`plan.md §Phase 6 Workstream C`](plan.md)

**Expected changes:**
- Create `release-run/references/script-reference.md` (new file)

**Steps:**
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

**Verification:**
- `release-run/references/script-reference.md` exists and is non-empty.
- The file contains a Phase 1 and Phase 2 subagent context template.
- The context template includes `INSTALL_SH_PRESENT` and `INSTALL_PS1_PRESENT` fields.
- All five project types are covered in the detection rules table.

**Dependencies:** T6-01, T6-05

---

### T6-08 — Update `release-run/SKILL.md`

**Goal:** Update Phase 0 to capture `PROJECT_TYPE` and pass it as structured context
to both subagents; add a `## References` section.

**Phase:** 6 — Workstream C
**Links:** [`plan.md §Phase 6 Workstream C`](plan.md)

**Expected changes:**
- Modify `release-run/SKILL.md`

**Steps:**
1. Activate the `skill-creator` skill before making changes.
2. Expand Phase 0 detection to capture `PROJECT_TYPE` alongside the existing script
   presence checks (add: SKILL.md glob, go.mod, package.json, pyproject.toml checks).
3. Add install script presence check: `ls install.sh install.ps1 2>/dev/null`.
4. Add a "Record for subagents" block after Phase 0 listing all values to carry forward,
   including `INSTALL_SH_PRESENT` and `INSTALL_PS1_PRESENT`.
5. Update the Phase 1 subagent message template to include `PROJECT_TYPE` and script
   presence as structured fields (using the template from `references/script-reference.md`).
6. Update the Phase 2 subagent message template similarly.
7. Add a `## References` section at the end.
8. Verify SKILL.md remains ≤ 500 lines.

**Verification:**
- `release-run/SKILL.md` contains `PROJECT_TYPE` in the Phase 0 section.
- `release-run/SKILL.md` Phase 0 checks for `install.sh`/`install.ps1` at root.
- `release-run/SKILL.md` contains a `## References` section.
- `wc -l release-run/SKILL.md` returns ≤ 500.
- `./scripts/ci-validate.sh` passes.

**Dependencies:** T6-07

---

### T6-09 — Update `specs/spec-index.md` with SPEC-035–037

**Goal:** Register the three workstream deliverables as new capability areas.

**Phase:** 6 — Workstream D
**Links:** [`plan.md §Phase 6 Workstream D`](plan.md)

**Expected changes:**
- Modify `specs/spec-index.md`

**Steps:**
1. Add three rows to the Capability Index table:
   - SPEC-035: `release-prepare` enhancement (references/ + adaptive Step 0) — Planned, Phase 6
   - SPEC-036: `release-publish` enhancement (references/ + corrected paths) — Planned, Phase 6
   - SPEC-037: `release-run` enhancement (references/ + project-type context passing) — Planned, Phase 6
2. Add a `v2.0` version history entry.

**Verification:**
- `specs/spec-index.md` contains SPEC-035, SPEC-036, SPEC-037 rows.
- Version history contains a Phase 6 baseline entry.

**Dependencies:** None (can run in parallel with T6-01 through T6-08)

---

### T6-10 — Cut `v1.6.0` Release

**Goal:** Tag and publish the `v1.6.0` release after all workstreams are complete.

**Phase:** 6 — Workstream D
**Links:** [`plan.md §Phase 6 Exit Criteria`](plan.md)

**Expected changes:**
- `VERSION` file updated to `1.6.0`
- All `*/SKILL.md` `metadata.version` fields updated via `sync-skill-versions.sh`
- `release-notes/RELEASE_NOTES.md` written
- Git tag `v1.6.0` created and pushed
- GitHub release published

**Steps:**
1. Run `/release-prepare` to draft `release-notes/RELEASE_NOTES.md` and bump VERSION.
2. Review and confirm the release notes.
3. Run `/release-publish v1.6.0` to tag, sync, validate, and publish.
4. Run `./scripts/cleanup.sh` to update `CHANGELOG.md`.
5. Snapshot Phase 6 → `specs/phases/phase-06/`.

**Verification:**
- `git tag --list v1.6.0` returns `v1.6.0`.
- GitHub release `v1.6.0` is visible and has release notes.
- `./scripts/ci-validate.sh` passes on the tagged commit.

**Dependencies:** T6-01 through T6-09 all complete
