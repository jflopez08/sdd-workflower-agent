# Tasks — Phase 1: Skill Metadata Audit & Version Automation

**Phase:** 1 — Skill Metadata Audit & Version Automation
**Version range:** v1.0.0 → v1.1.0
**Status:** 🔧 IN PROGRESS

---

> **Lifecycle notice**
>
> **At Phase 1 close:** This file will be snapshotted verbatim to `specs/phases/phase-01/tasks.md`
> (with all task checkboxes in their final state) before any changes are made to the root file.
>
> **Post-Phase-1 purpose:** The root `tasks.md` will be replaced with a fresh file for Phase 2
> tracking (CI/CD integration and eval infrastructure).

---

## Phase 1 — Workstream A: Metadata Audit & Patch

### T1-01: Metadata audit — produce findings table

- **Goal:** Read every SKILL.md in the repository and identify missing or malformed required
  metadata fields.
- **Phase:** 1 | **Req:** REQ-1 (metadata completeness)
- **Expected changes:** No file changes; findings table produced as output only.

**Steps:**

1. List all `SKILL.md` files: `find . -name 'SKILL.md' -not -path './.git/*'`
2. For each file, read the frontmatter block (between `---` delimiters).
3. Check for the presence and non-emptiness of each required field:
   - `name` (kebab-case, matches directory name)
   - `description` (multi-line string with trigger phrases)
   - `metadata.author`
   - `metadata.version`
   - `metadata.display_name`
   - `metadata.short_description`
   - `metadata.iconName`
   - `metadata.example_prompts` (list, ≥ 3 items)
4. Produce a findings table:

   | Skill | Missing Fields | Notes |
   |-------|----------------|-------|
   | `gh-workflows` | — | All fields present |
   | `git-workflows` | — | All fields present |
   | ... | ... | ... |

**Verification:**
- The findings table covers all SKILL.md files found by the `find` command.
- Each row has an explicit status (no empty cells).

**Dependencies:** None.

---

### T1-02: Patch `gh-workflows/SKILL.md` metadata

- **Goal:** Apply any missing metadata fields identified in T1-01 to `gh-workflows/SKILL.md`.
- **Phase:** 1 | **Req:** REQ-1
- **Status:** ✅ Complete — no changes needed (all required fields present per T1-01 findings)

**Steps:**
1. Read T1-01 findings for `gh-workflows`.
2. If all fields are present and non-empty, mark task complete (no changes needed).
3. Otherwise, apply targeted `apply_diff` patches for each missing field only.
4. Verify YAML validity using a virtual environment (pyyaml is not installed by default):
   ```bash
   VENV_DIR=$(mktemp -d)
   python3 -m venv "$VENV_DIR"
   "$VENV_DIR/bin/pip" install --quiet pyyaml
   "$VENV_DIR/bin/python3" -c "import yaml; yaml.safe_load(open('gh-workflows/SKILL.md').read().split('---')[1])"
   echo "Exit: $?"
   rm -rf "$VENV_DIR"
   ```

**Verification:**
- `grep -A 20 '^---' gh-workflows/SKILL.md` shows all required fields.
- YAML parse command exits 0.

**Dependencies:** T1-01

---

### T1-03: Patch `git-workflows/SKILL.md` metadata

- **Goal:** Apply any missing metadata fields to `git-workflows/SKILL.md`.
- **Phase:** 1 | **Req:** REQ-1
- **Status:** ✅ Complete — no changes needed (all required fields present per T1-01 findings)

**Steps:** Same pattern as T1-02, applied to `git-workflows/SKILL.md`.

**Verification:** Same as T1-02 with path `git-workflows/SKILL.md`.

**Dependencies:** T1-01

---

### T1-04: Patch `go-qa/SKILL.md` metadata

- **Goal:** Apply any missing metadata fields to `go-qa/SKILL.md`.
- **Phase:** 1 | **Req:** REQ-1
- **Status:** ✅ Complete — no changes needed (all required fields present per T1-01 findings)

**Steps:** Same pattern as T1-02, applied to `go-qa/SKILL.md`.

**Verification:** Same as T1-02 with path `go-qa/SKILL.md`.

**Dependencies:** T1-01

---

### T1-05: Patch `python-qa/SKILL.md` metadata

- **Goal:** Apply any missing metadata fields to `python-qa/SKILL.md`.
- **Phase:** 1 | **Req:** REQ-1
- **Status:** ✅ Complete — no changes needed (all required fields present per T1-01 findings)

**Steps:** Same pattern as T1-02, applied to `python-qa/SKILL.md`.

**Verification:** Same as T1-02 with path `python-qa/SKILL.md`.

**Dependencies:** T1-01

---

### T1-06: Patch `rust-qa/SKILL.md` metadata

- **Goal:** Apply any missing metadata fields to `rust-qa/SKILL.md`.
- **Phase:** 1 | **Req:** REQ-1
- **Status:** ✅ Complete — no changes needed (all required fields present per T1-01 findings)

**Steps:** Same pattern as T1-02, applied to `rust-qa/SKILL.md`.

**Verification:** Same as T1-02 with path `rust-qa/SKILL.md`.

**Dependencies:** T1-01

---

### T1-07: Patch `release-prepare/SKILL.md` metadata

- **Goal:** Apply any missing metadata fields to `release-prepare/SKILL.md`.
- **Phase:** 1 | **Req:** REQ-1
- **Status:** ✅ Complete — no changes needed (all required fields present per T1-01 findings)

**Steps:** Same pattern as T1-02, applied to `release-prepare/SKILL.md`.

**Verification:** Same as T1-02 with path `release-prepare/SKILL.md`.

**Dependencies:** T1-01

---

### T1-08: Patch `release-publish/SKILL.md` metadata

- **Goal:** Apply any missing metadata fields to `release-publish/SKILL.md`.
- **Phase:** 1 | **Req:** REQ-1

**Steps:** Same pattern as T1-02, applied to `release-publish/SKILL.md`.

**Verification:** Same as T1-02 with path `release-publish/SKILL.md`.

**Dependencies:** T1-01

---

### T1-09: Patch `release-run/SKILL.md` metadata

- **Goal:** Apply any missing metadata fields to `release-run/SKILL.md`.
- **Phase:** 1 | **Req:** REQ-1
- **Status:** ✅ Complete — no changes needed (all required fields present per T1-01 findings)

**Steps:** Same pattern as T1-02, applied to `release-run/SKILL.md`.

**Verification:** Same as T1-02 with path `release-run/SKILL.md`.

**Dependencies:** T1-01

---

### T1-10: Patch `rotate-phase-sdd/SKILL.md` metadata

- **Goal:** Apply any missing metadata fields to `rotate-phase-sdd/SKILL.md`.
- **Phase:** 1 | **Req:** REQ-1
- **Status:** ✅ Complete — no changes needed (all required fields present per T1-01 findings)

**Steps:** Same pattern as T1-02, applied to `rotate-phase-sdd/SKILL.md`.

**Verification:** Same as T1-02 with path `rotate-phase-sdd/SKILL.md`.

**Dependencies:** T1-01

---

### T1-11: Patch `sdd-docs/SKILL.md` metadata

- **Goal:** Apply any missing metadata fields to `sdd-docs/SKILL.md`.
- **Phase:** 1 | **Req:** REQ-1
- **Status:** ✅ Complete — no changes needed (all required fields present per T1-01 findings)

**Steps:** Same pattern as T1-02, applied to `sdd-docs/SKILL.md`.

**Verification:** Same as T1-02 with path `sdd-docs/SKILL.md`.

**Dependencies:** T1-01

---

### T1-12: Patch `status-sdd/SKILL.md`, `task-commit/SKILL.md`, `task-implement/SKILL.md`, `task-merge/SKILL.md`, `task-run/SKILL.md`, `task-verify/SKILL.md`, `quick-commit/SKILL.md` metadata

- **Goal:** Apply any missing metadata fields to the remaining seven task-workflow and direct-commit skill files.
- **Phase:** 1 | **Req:** REQ-1
- **Status:** ✅ Complete — no changes needed (all required fields present per T1-01 findings)

**Steps:** Same pattern as T1-02, applied to each of the seven files in sequence.

**Verification:**
- All seven files pass the YAML parse check.
- `find . -name 'SKILL.md' | xargs grep -L 'iconName'` produces no output.

**Dependencies:** T1-01

---

### T1-13: Commit Workstream A changes

- **Goal:** Create a single commit for all metadata patch changes.
- **Phase:** 1

**Steps:**
1. Verify there are no unintended changes outside the SKILL.md files: `git diff --name-only`
2. Stage all modified SKILL.md files: `git add '*/SKILL.md'`
3. Commit: `git commit -m "feat(skills): complete metadata audit — fill missing frontmatter fields"`

**Verification:**
- `git show --stat HEAD` shows only SKILL.md files changed.
- `git diff HEAD~1..HEAD -- '*/SKILL.md' | grep '^+' | grep -v '+++' | grep -v 'metadata\|version\|display\|short_desc\|iconName\|example'` should be empty (only metadata lines added).

**Dependencies:** T1-02 through T1-12

---

## Phase 1 — Workstream B: Version Sync Script

### T1-14: Write `scripts/sync-skill-versions.sh`

- **Goal:** Implement a portable shell script that reads the VERSION file and patches
  `metadata.version` in every SKILL.md.
- **Phase:** 1 | **Req:** REQ-2 (version synchronization)
- **Expected changes:** `scripts/sync-skill-versions.sh` (new file)

**Steps:**

1. Create `scripts/` directory if it does not exist.
2. Write `scripts/sync-skill-versions.sh` with:
   - `--dry-run` flag support.
   - Reads `VERSION` file from repository root.
   - Finds all `SKILL.md` files (excluding `.git/`).
   - For each file: reads frontmatter, replaces `version: "..."` value with new version.
   - Uses `python3` for in-place edit (portable across macOS and Linux).
   - Prints one line per file: `Updated: <path>` or `Skipped (already <ver>): <path>`.
   - Exits 1 if VERSION file not found; exits 2 if any post-patch YAML is invalid.
3. Make the script executable: `chmod +x scripts/sync-skill-versions.sh`

**Verification:**
```bash
# Script exists and is executable
ls -la scripts/sync-skill-versions.sh

# Dry-run lists all SKILL.md files
./scripts/sync-skill-versions.sh --dry-run

# Dry-run exits 0
echo $?
```

**Dependencies:** T1-13

---

### T1-15: Validate dry-run output

- **Goal:** Confirm `--dry-run` output is correct and complete.
- **Phase:** 1

**Steps:**
1. Run `./scripts/sync-skill-versions.sh --dry-run 2>&1`
2. Verify: all SKILL.md files appear in output.
3. Verify: no files are written (`git status` shows no changes after dry-run).

**Verification:**
```bash
./scripts/sync-skill-versions.sh --dry-run
git status --porcelain
# Expected: no output (no file changes)
```

**Dependencies:** T1-14

---

### T1-16: Run version sync live and validate

- **Goal:** Run the script live against the current VERSION value and verify all SKILL.md
  files are updated correctly.
- **Phase:** 1

**Steps:**
1. Note the current VERSION: `cat VERSION`
2. Run `./scripts/sync-skill-versions.sh`
3. Verify all SKILL.md files have the correct version:
   ```bash
   VERSION=$(cat VERSION)
   grep -r "version:" */SKILL.md | grep -v "$VERSION"
   # Expected: no output
   ```
4. Validate YAML for each SKILL.md using a virtual environment (pyyaml is not installed by
   default):
   ```bash
   VENV_DIR=$(mktemp -d)
   python3 -m venv "$VENV_DIR"
   "$VENV_DIR/bin/pip" install --quiet pyyaml
   for f in $(find . -name 'SKILL.md' -not -path './.git/*'); do
     "$VENV_DIR/bin/python3" -c "import yaml; yaml.safe_load(open('$f').read().split('---')[1])" && echo "OK: $f" || echo "FAIL: $f"
   done
   rm -rf "$VENV_DIR"
   ```
5. Run script a second time; verify no files changed (idempotency):
   ```bash
   ./scripts/sync-skill-versions.sh
   git status --porcelain
   # Expected: no output
   ```

**Verification:**
- `grep -r "version:" */SKILL.md | grep -v "$VERSION"` produces no output.
- All YAML parse commands exit 0.
- Second run produces no git diff.

**Dependencies:** T1-15

---

### T1-17: Commit Workstream B — version sync script

- **Goal:** Commit the sync script and updated SKILL.md version fields.
- **Phase:** 1

**Steps:**
1. Stage: `git add scripts/sync-skill-versions.sh '*/SKILL.md'`
2. Commit: `git commit -m "feat(scripts): add sync-skill-versions.sh; sync all skills to $(cat VERSION)"`

**Verification:**
- `git show --stat HEAD` includes `scripts/sync-skill-versions.sh` and SKILL.md files.

**Dependencies:** T1-16

---

## Phase 1 — Workstream C: Release Integration

### T1-18: Update `release-publish/SKILL.md` to call sync script

- **Goal:** Integrate the version sync script call into the `release-publish` skill workflow
  so it runs automatically on every release.
- **Phase:** 1 | **Req:** REQ-2

**Expected changes:** `release-publish/SKILL.md` — add sync script step.

**Steps:**
1. Read `release-publish/SKILL.md` to locate the step where VERSION is written.
2. Add a step immediately after VERSION is written and before the git tag push:
   ```markdown
   ### Step N — Sync skill versions
   Run the sync script to update `metadata.version` in all SKILL.md files:
   ```bash
   ./scripts/sync-skill-versions.sh
   ```
   Then stage and include in the release commit:
   ```bash
   git add '*/SKILL.md'
   ```
   ```
3. Apply the diff with `apply_diff`.

**Verification:**
- `grep -A 5 'sync-skill' release-publish/SKILL.md` shows the new step.
- YAML parse (use a virtual environment — pyyaml is not installed by default):
  ```bash
  VENV_DIR=$(mktemp -d)
  python3 -m venv "$VENV_DIR"
  "$VENV_DIR/bin/pip" install --quiet pyyaml
  "$VENV_DIR/bin/python3" -c "import yaml; yaml.safe_load(open('release-publish/SKILL.md').read().split('---')[1])"
  echo "Exit: $?"
  rm -rf "$VENV_DIR"
  ```

**Dependencies:** T1-17

---

### T1-19: Update `release-run/SKILL.md` to reflect sync step

- **Goal:** Update the pipeline description in `release-run/SKILL.md` to mention the sync step.
- **Phase:** 1 | **Req:** REQ-2

**Expected changes:** `release-run/SKILL.md` — update pipeline summary.

**Steps:**
1. Read `release-run/SKILL.md` pipeline overview section.
2. Add a note that `release-publish` now includes a skill version sync step.
3. Apply `apply_diff`.

**Verification:**
- `grep 'sync' release-run/SKILL.md` shows at least one reference.

**Dependencies:** T1-18

---

### T1-20: Commit Workstream C — release integration

- **Goal:** Commit the release skill updates.
- **Phase:** 1

**Steps:**
1. Stage: `git add release-publish/SKILL.md release-run/SKILL.md`
2. Commit: `git commit -m "feat(release): integrate skill version sync into release-publish workflow"`

**Verification:**
- `git show --stat HEAD` shows only `release-publish/SKILL.md` and `release-run/SKILL.md`.

**Dependencies:** T1-19

---

## Phase 1 — Workstream D: SDD Docs

### T1-21: Create `specs/` SDD documentation suite

- **Goal:** Write the complete SDD spec suite in `specs/` for this repository.
- **Phase:** 1 | **Validation:** V-21
- **Status:** ✅ Complete — all nine `specs/` documents written and committed

**Expected changes:**
- `specs/requirements.md` (new)
- `specs/plan.md` (new)
- `specs/tasks.md` (this file, new)
- `specs/validation.md` (new)
- `specs/constitution.md` (new)
- `specs/decisions.md` (new)
- `specs/risk-register.md` (new)
- `specs/spec-index.md` (new)
- `specs/phases/README.md` (new)

**Steps:**
1. Write each document following the SDD Docs skill guidelines.
2. Cross-reference documents with consistent IDs (REQ-*, T1-*, DEC-*, R-*).
3. Commit: `docs(specs): initialize Phase 1 SDD documentation`

**Verification:**
- `ls specs/` lists all nine documents.
- Each document is non-empty and has a title heading.

**Dependencies:** None (parallel with other workstreams).

---


## Phase 1 — Workstream E: Tag Release

### T1-22: Tag release v1.1.0 and update all skill `metadata.version` fields

- **Goal:** After all Phase 1 workstreams (A–D) are complete and the Phase 1 snapshot is
  committed, cut the `v1.1.0` release and confirm every `metadata.version` field in every
  SKILL.md is updated to `1.1.0`.
- **Phase:** 1 | **Req:** REQ-2 (version synchronization)
- **Expected changes:**
  - `VERSION` file updated to `1.1.0`
  - All `SKILL.md` files — `metadata.version: "1.1.0"`
  - `CHANGELOG.md` — Phase 1 entry added
  - Git tag `v1.1.0` created and pushed

**Steps:**

1. Confirm all Phase 1 completion-gate items (T1-01 through T1-21 and the phase snapshot)
   are checked before proceeding.
2. Run `release-prepare` to draft `release-notes/RELEASE_NOTES.md` and confirm the
   proposed version bump is `1.1.0`.
3. Update `VERSION` to `1.1.0`:
   ```bash
   echo "1.1.0" > VERSION
   ```
4. Run the version sync script to stamp all SKILL.md files:
   ```bash
   ./scripts/sync-skill-versions.sh
   ```
5. Verify all skills now carry `1.1.0`:
   ```bash
   VENV_DIR=$(mktemp -d)
   python3 -m venv "$VENV_DIR"
   "$VENV_DIR/bin/pip" install --quiet pyyaml
   VERSION=$(cat VERSION)
   for f in $(find . -name 'SKILL.md' -not -path './.git/*'); do
     "$VENV_DIR/bin/python3" -c "
   import yaml, sys
   with open('$f') as fh:
       content = fh.read()
   parts = content.split('---', 2)
   if len(parts) < 3:
       print('FAIL (no frontmatter): $f'); sys.exit(1)
   fm = yaml.safe_load(parts[1])
   ver = (fm.get('metadata') or {}).get('version', '')
   if ver != '$VERSION':
       print(f'VERSION MISMATCH: $f — got {ver}')
   else:
       print(f'OK: $f ({ver})')
   "
   done
   rm -rf "$VENV_DIR"
   ```
   Expected: all lines print `OK: ... (1.1.0)`.
6. Update `CHANGELOG.md` with the Phase 1 entry.
7. Stage, commit, tag, and push:
   ```bash
   git add VERSION '*/SKILL.md' CHANGELOG.md
   git commit -m "chore(release): release v1.1.0"
   git tag v1.1.0
   git push origin main --tags
   ```
8. Create the GitHub release (via `release-publish` skill or `gh release create`).

**Verification:**
- `cat VERSION` returns `1.1.0`.
- `grep -r 'version:' */SKILL.md | grep -v '"1.1.0"'` produces no output.
- `git tag -l 'v1.1.0'` returns `v1.1.0`.
- GitHub release `v1.1.0` visible in the repository.

**Dependencies:** T1-20, T1-21, Phase 1 snapshot committed.

---


## Phase 1 — Completion Gate

All of the following must be true before Phase 1 is marked complete:

- [x] T1-01: Findings table produced and covers all SKILL.md files.
- [x] T1-02 through T1-12: All SKILL.md files pass metadata completeness check.
- [x] T1-13: Workstream A commit created.
- [x] T1-14: `scripts/sync-skill-versions.sh` exists and is executable.
- [x] T1-15: Dry-run confirms no file writes occur.
- [x] T1-16: Live run updates all SKILL.md `metadata.version` fields; YAML valid; idempotent.
- [x] T1-17: Workstream B commit created.
- [x] T1-18: `release-publish/SKILL.md` includes sync script step.
- [x] T1-19: `release-run/SKILL.md` mentions sync step.
- [x] T1-20: Workstream C commit created.
- [x] T1-21: All `specs/` documents committed.
- [x] Phase 1 snapshot created in `specs/phases/phase-01/`.
- [x] T1-22: `VERSION` set to `1.1.0`; all SKILL.md `metadata.version` fields read `"1.1.0"`; git tag `v1.1.0` created and pushed; GitHub release published.
