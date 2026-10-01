# Current Tasks — SDD Workflow Skills

**Phase:** 25 — Repository Restructure, Architecture Documentation & `sdd-workflower` Mode

**Version:** v1.18.6 → v1.19.0

**Target Release:** `v1.19.0`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> At Phase 25 close, this file will be snapshotted to
> `specs/phases/phase-25/tasks.md` before root rotation.
>
> **Phase 24 tasks** are archived in [`specs/phases/phase-24/tasks.md`](phases/phase-24/tasks.md).

---

## Phase 25 — Repository Restructure, Architecture Documentation & `sdd-workflower` Mode

### Overview

Phase 25 restructures the repository by renaming it to `sdd-workflower-agent`, renaming the
`agents/` directory to `agent_personas/`, and consolidating all 19 skill directories under a new
root `skills/` directory. It documents the complete workflow in `docs/ARCHITECTURE.md`, creates
a `sdd-workflower` Bob mode that absorbs the pipelines of `task-run` and `release-run`, and
removes those two skills after validating full coverage.

**Workstreams:**
- **G**: SDD Docs Phase 25 — 3 tasks (governance, validation update, snapshot/release)
- **A**: Repository Rename — 6 tasks
- **B**: Agent Personas Directory Rename — 11 tasks
- **C**: Skills Directory Consolidation — 14 tasks
- **D**: Architecture Documentation — 5 tasks
- **E**: `sdd-workflower` Mode — 7 tasks
- **F**: Skill Deprecation — 11 tasks

### Task Index

Tasks are ordered by dependency depth: no-dependency tasks first, then tasks grouped by increasing
number of internal dependencies.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T25-00 | Update `specs/tasks.md` (this file) | G | — | [x] |
| T25-01 | Record DEC-041 (repository rename decision) | A | — | [x] |
| T25-07 | Record DEC-042 (`agents/` → `agent_personas/` rename decision) | B | — | [x] |
| T25-33 | Update `specs/validation.md` with Phase 25 gates | G | T25-00 | [x] |
| T25-02 | Rename GitHub remote repository | A | T25-01 | [x] |
| T25-04 | Audit all `sdd-workflow` string references | A | T25-01 | [x] |
| T25-08 | `git mv agents agent_personas` | B | T25-07 | [x] |
| T25-03 | Update local git remote URL | A | T25-02 | [x] |
| T25-05 | Update all active `sdd-workflow` references | A | T25-04 | [x] |
| T25-09 | Audit all `agents/` references | B | T25-08 | [x] |
| T25-06 | Run CI lint after Goal A changes | A | T25-05 | [x] |
| T25-10 | Update `install.sh` and `install.ps1` for `agent_personas/` | B | T25-09 | [x] |
| T25-11 | Update `specs/plan.md` Architecture Overview for `agent_personas/` | B | T25-09 | [x] |
| T25-12 | Update `specs/spec-index.md` SPEC-023 for `agent_personas/` | B | T25-09 | [x] |
| T25-13 | Update `specs/decisions.md` DEC-008 for `agent_personas/` | B | T25-09 | [x] |
| T25-14 | Update `specs/constitution.md` §7.6 for `agent_personas/` | B | T25-09 | [x] |
| T25-15 | Update `docs/INSTALL.md` for `agent_personas/` | B | T25-09 | [x] |
| T25-54 | Update `companion-skills.md` and SKILL.md files referencing `agents/` | B | T25-09 | [x] |
| T25-16 | Run CI lint after Goal B changes | B | T25-10 – T25-15, T25-54 | [x] |
| T25-17 | Create root `skills/` directory | C | T25-06, T25-16 | [x] |
| T25-18 | `git mv` all 19 skill directories into `skills/` | C | T25-17 | [x] |
| T25-19 | Audit all bare skill-directory path references | C | T25-18 | [x] |
| T25-20 | Update `install.sh` for `skills/` source paths | C | T25-19 | [x] |
| T25-21 | Update `install.ps1` for `skills/` source paths | C | T25-19 | [x] |
| T25-22 | Update CI/CD scripts for `skills/` paths | C | T25-19 | [x] |
| T25-23 | Update `.github/workflows/` for `skills/` paths | C | T25-19 | [x] |
| T25-24 | Update `specs/plan.md` Architecture Overview for `skills/` | C | T25-19 | [x] |
| T25-25 | Update `specs/spec-index.md` Primary Docs links for `skills/` | C | T25-19 | [x] |
| T25-26 | Update `specs/constitution.md` managed-directories list | C | T25-19 | [x] |
| T25-27 | Update `specs/decisions.md` skill-dir path references | C | T25-19 | [x] |
| T25-28 | Update `README.md` repository layout for `skills/` | C | T25-19 | [x] |
| T25-29 | Update `docs/INSTALL.md` for `skills/` layout | C | T25-19 | [x] |
| T25-30 | Run CI lint and validate after Goal C changes | C | T25-20 – T25-29 | [x] |
| T25-31 | Read all SKILL.md files in `skills/` | D | T25-30 | [x] |
| T25-32 | Read all persona YAML files in `agent_personas/` | D | T25-30 | [x] |
| T25-34 | Author `docs/ARCHITECTURE.md` | D | T25-31, T25-32 | [x] |
| T25-35 | Verify all skills and personas mentioned in `docs/ARCHITECTURE.md` | D | T25-34 | [x] |
| T25-36 | Create `modes/` directory | E | T25-35 | [x] |
| T25-37 | Activate `create-mode` skill and read reference materials | E | T25-36 | [x] |
| T25-38 | Read `docs/ARCHITECTURE.md`, schema, and example mode | E | T25-37 | [x] |
| T25-39 | Author `modes/sdd-workflower.yaml` | E | T25-38 | [x] |
| T25-40 | Validate `modes/sdd-workflower.yaml` YAML syntax | E | T25-39 | [x] |
| T25-41 | Update `README.md` to document `sdd-workflower` mode | E | T25-40 | [x] |
| T25-42 | Commit `modes/sdd-workflower.yaml` | E | T25-41 | [x] |
| T25-43 | Record DEC-043 (task-run and release-run deprecation) | F | T25-42 | [x] |
| T25-44 | `git rm -r skills/task-run skills/release-run` | F | T25-43 | [x] |
| T25-45 | Remove `task-run` and `release-run` from `install.sh` | F | T25-44 | [x] |
| T25-46 | Remove from `install.ps1` | F | T25-44 | [x] |
| T25-47 | Remove from `scripts/ci-validate.sh` | F | T25-44 | [x] |
| T25-48 | Update `specs/plan.md` Architecture Overview (remove deprecated skills) | F | T25-44 | [x] |
| T25-49 | Update `specs/spec-index.md` SPEC-008 and SPEC-011 to Removed | F | T25-44 | [x] |
| T25-50 | Update `specs/constitution.md` managed-directories list | F | T25-44 | [x] |
| T25-51 | Update `companion-skills.md` files referencing `task-run` or `release-run` | F | T25-44 | [x] |
| T25-55 | Remove `task-run` and `release-run` sections from `README.md` and `docs/INSTALL.md` | F | T25-44 | [x] |
| T25-52 | Run CI lint and validate after Goal F changes | F | T25-45 – T25-51, T25-55 | [x] |
| T25-53 | Snapshot Phase 25 and cut `v1.19.0` release | G | T25-01 – T25-52 | [x] |

---

## Detailed Task Specifications

### Workstream G — SDD Docs Phase 25

---

#### T25-00 — Update `specs/tasks.md` (this file)

- **Task ID:** `T25-00`
- **Workstream:** G (SDD Docs Phase 25)
- **Dependencies:** None
- **Files:** `specs/tasks.md`
- **Goal:** Initialize `specs/tasks.md` with the complete Phase 25 task index and detailed task
  specifications before any implementation begins.

**Verification:**
- `specs/tasks.md` contains T25-00 through T25-53.
- The phase, version transition, target release, workstreams, and dependencies match Phase 25 in
  `specs/plan.md`.

---

#### T25-33 — Update `specs/validation.md` with Phase 25 gates

- **Task ID:** `T25-33`
- **Workstream:** G (SDD Docs Phase 25)
- **Dependencies:** T25-00
- **Files:** `specs/validation.md`
- **Goal:** Replace root `specs/validation.md` with Phase 25 acceptance gates before any
  implementation tasks begin.

**Context & requirements:**
- Must cover all six Phase 25 goals: repository rename, `agent_personas/` rename, `skills/`
  consolidation, architecture documentation, `sdd-workflower` mode, and skill deprecation.
- Include functional, structural, and merge-readiness checks aligned with `specs/plan.md` Phase 25
  exit criteria.

**Verification:**
- `test -f specs/validation.md` passes.
- `grep -q "Phase 25" specs/validation.md` passes.
- File contains at least one acceptance gate per goal (Goals 1–6).

---

### Workstream A — Repository Rename

---

#### T25-01 — Record DEC-041 (repository rename decision)

- **Task ID:** `T25-01`
- **Workstream:** A (Repository Rename)
- **Dependencies:** None
- **Files:** `specs/decisions.md`
- **Goal:** Preserve the rationale for renaming `sdd-workflow` to `sdd-workflower-agent` before
  executing the rename.

**Context & requirements:**
- Record motivation (naming alignment with the new `sdd-workflower` mode identity), scope
  (GitHub remote + local remote + all active in-repo string references), and consequences
  (GitHub redirect period, dependent users must update remotes, CI badge URLs break immediately).
- Identify frozen `specs/phases/` snapshots as intentionally excluded from the string update;
  add a note to `phases/README.md` explaining the rename instead.

**Verification:**
- `specs/decisions.md` contains a `DEC-041` heading with an accepted rename decision.
- DEC-041 documents old name, new name, scope, consequences, and alternatives considered.

---

#### T25-02 — Rename GitHub remote repository

- **Task ID:** `T25-02`
- **Workstream:** A (Repository Rename)
- **Dependencies:** T25-01
- **Files:** GitHub remote (no local files)
- **Goal:** Rename the GitHub repository from `sdd-workflow` to `sdd-workflower-agent`.

**Steps:**
1. Run: `gh repo rename sdd-workflower-agent --yes`
2. Confirm: `gh repo view --json name -q .name`

**Verification:**
- `gh repo view --json name -q .name` returns `sdd-workflower-agent`.

---

#### T25-03 — Update local git remote URL

- **Task ID:** `T25-03`
- **Workstream:** A (Repository Rename)
- **Dependencies:** T25-02
- **Files:** Local `.git/config`
- **Goal:** Point the local `origin` remote to the renamed GitHub repository.

**Steps:**
1. Determine new URL: `gh repo view --json url -q .url`
2. Run: `git remote set-url origin <new-url>`

**Verification:**
- `git remote -v | grep -q "sdd-workflower-agent"` passes.

---

#### T25-04 — Audit all `sdd-workflow` string references

- **Task ID:** `T25-04`
- **Workstream:** A (Repository Rename)
- **Dependencies:** T25-01
- **Files:** Audit only; no changes
- **Goal:** Identify every file containing the old repository name before updating.

**Steps:**
1. Run: `grep -r "sdd-workflow" . --include="*.md" --include="*.sh" --include="*.yaml" --include="*.yml" --include="*.ps1" -l`
2. Document the list; exclude `specs/phases/` from update scope.

**Audit results (active files — exclude `specs/phases/` from updates):**
- `release-prepare/references/script-reference.md`
- `specs/requirements.md`
- `specs/validation.md`
- `specs/tasks.md`
- `specs/plan.md`
- `specs/spec-index.md`
- `specs/decisions.md`
- `install.sh`
- `install.ps1`
- `external-references/phase-25-prompt.md`
- `sdd-rotate-phase/templates/plan-snapshot.md`
- `docs/INSTALL.md`
- `scripts/ci-test.sh`
- `scripts/release.sh`
- `scripts/cleanup.sh`
- `release-publish/references/install-script-guide.md`
- `sdd-populate-tasks/references/companion-skills.md`
- `sdd-status/references/companion-skills.md`

**Frozen snapshot files (excluded from updates):**
- All files under `specs/phases/` (29 phase plan.md files + `specs/phases/README.md`)

**Verification:**
- Audit command completes and produces a file list.

---

#### T25-05 — Update all active `sdd-workflow` references

- **Task ID:** `T25-05`
- **Workstream:** A (Repository Rename)
- **Dependencies:** T25-04
- **Files:** `README.md`, `CONTRIBUTING.md`, `docs/INSTALL.md`, `install.sh`, `install.ps1`,
  `specs/plan.md`, `specs/spec-index.md`, `specs/decisions.md`, `specs/constitution.md`,
  `specs/requirements.md`, `scripts/ci-release.sh`, `.github/workflows/release.yml`,
  `.github/workflows/skill-lint.yml`, `specs/phases/README.md` (note only)
- **Goal:** Replace `sdd-workflow` with `sdd-workflower-agent` in all active (non-frozen) files.

**Steps:**
1. For each file from T25-04 (excluding `specs/phases/` subdirectories), replace `sdd-workflow`
   with `sdd-workflower-agent`.
2. Create `specs/phases/README.md` if it does not already exist, then add the note: "This
   repository was renamed from `sdd-workflow` to `sdd-workflower-agent` in Phase 25 (v1.19.0).
   Snapshot files retain the original name."

**Verification:**
- `grep -r "sdd-workflow" . --include="*.md" --include="*.sh" --include="*.yaml" --include="*.yml" --include="*.ps1" | grep -v "specs/phases/"` returns no matches.
- `test -f specs/phases/README.md` passes.
- `specs/phases/README.md` contains the rename note.
- `grep -E "badge|shield|img\.shields" README.md | grep -q "sdd-workflower-agent"` passes (badge URLs updated).

---

#### T25-06 — Run CI lint after Workstream A changes

- **Task ID:** `T25-06`
- **Workstream:** A (Repository Rename)
- **Dependencies:** T25-05
- **Files:** None (CI check only)
- **Goal:** Confirm no CI/CD regressions from Workstream A file updates.

**Verification:**
- `bash scripts/ci-lint.sh` exits 0 with no new warnings.

---

### Workstream B — Agent Personas Directory Rename

---

#### T25-07 — Record DEC-042 (`agents/` → `agent_personas/` rename decision)

- **Task ID:** `T25-07`
- **Workstream:** B (Agent Personas Directory Rename)
- **Dependencies:** None
- **Files:** `specs/decisions.md`
- **Goal:** Document the rationale for renaming `agents/` to `agent_personas/` before executing
  the rename.

**Context & requirements:**
- Record motivation (naming clarity: the directory holds Bob agent persona YAML files, not
  general-purpose agents), and consequences (Bob install target `~/.bob/agents/` is unchanged;
  only the source directory in the repository changes).

**Verification:**
- `specs/decisions.md` contains a `DEC-042` heading with an accepted rename decision.
- DEC-042 explicitly notes that `~/.bob/agents/` is the unchanged install destination.

---

#### T25-08 — `git mv agents agent_personas`

- **Task ID:** `T25-08`
- **Workstream:** B (Agent Personas Directory Rename)
- **Dependencies:** T25-07
- **Files:** `agents/` → `agent_personas/` (all 10 persona YAML files)
- **Goal:** Rename the directory in git history.

**Steps:**
1. Run: `git mv agents agent_personas`

**Verification:**
- `test -d agent_personas && test ! -d agents` passes.

---

#### T25-09 — Audit all `agents/` references

- **Task ID:** `T25-09`
- **Workstream:** B (Agent Personas Directory Rename)
- **Dependencies:** T25-08
- **Files:** Audit only; no changes
- **Goal:** Identify every file containing the old directory path before updating.

**Steps:**
1. Run: `grep -r "agents/" . --include="*.md" --include="*.sh" --include="*.yaml" --include="*.yml" --include="*.ps1" | grep -v "specs/phases/" | grep -v '~/.bob/agents'`

**Verification:**
- Audit command completes and produces a file list.

---

#### T25-10 — Update `install.sh` and `install.ps1` for `agent_personas/`

- **Task ID:** `T25-10`
- **Workstream:** B (Agent Personas Directory Rename)
- **Dependencies:** T25-09
- **Files:** `install.sh`, `install.ps1`
- **Goal:** Point the install scripts to the renamed directory while preserving the Bob install
  target (`~/.bob/agents/`).

**Context & requirements:**
- Source path changes from `agents/` to `agent_personas/`. Destination `~/.bob/agents/` must
  not change.

**Verification:**
- `grep -q "agent_personas" install.sh` passes.
- `grep -q "agent_personas" install.ps1` passes.

---

#### T25-11 — Update `specs/plan.md` Architecture Overview for `agent_personas/`

- **Task ID:** `T25-11`
- **Workstream:** B (Agent Personas Directory Rename)
- **Dependencies:** T25-09
- **Files:** `specs/plan.md`
- **Goal:** Reflect the renamed directory in the Architecture Overview component table.

**Verification:**
- `grep -q "agent_personas" specs/plan.md` passes.

---

#### T25-12 — Update `specs/spec-index.md` SPEC-023 for `agent_personas/`

- **Task ID:** `T25-12`
- **Workstream:** B (Agent Personas Directory Rename)
- **Dependencies:** T25-09
- **Files:** `specs/spec-index.md`
- **Goal:** Update SPEC-023 description and links to reference `agent_personas/`.

**Verification:**
- `grep "SPEC-023" specs/spec-index.md | grep -q "agent_personas"` passes.

---

#### T25-13 — Update `specs/decisions.md` DEC-008 for `agent_personas/`

- **Task ID:** `T25-13`
- **Workstream:** B (Agent Personas Directory Rename)
- **Dependencies:** T25-09
- **Files:** `specs/decisions.md`
- **Goal:** Update DEC-008 and any subsequent decisions that reference `agents/` path.

**Verification:**
- `grep -v "specs/phases/" specs/decisions.md | grep -c "agents/"` returns 0.

---

#### T25-14 — Update `specs/constitution.md` §7.6 for `agent_personas/`

- **Task ID:** `T25-14`
- **Workstream:** B (Agent Personas Directory Rename)
- **Dependencies:** T25-09
- **Files:** `specs/constitution.md`
- **Goal:** Update the governing rule for the persona directory path.

**Verification:**
- `grep -q "agent_personas" specs/constitution.md` passes.

---

#### T25-15 — Update `docs/INSTALL.md` for `agent_personas/`

- **Task ID:** `T25-15`
- **Workstream:** B (Agent Personas Directory Rename)
- **Dependencies:** T25-09
- **Files:** `docs/INSTALL.md`
- **Goal:** Reflect the directory rename in user-facing installation documentation.

**Context & requirements:**
- Replace source-path references `agents/` with `agent_personas/`; retain `~/.bob/agents/` as
  the install destination description.

**Verification:**
- `grep -q "agent_personas" docs/INSTALL.md` passes.

---

#### T25-54 — Update `companion-skills.md` and SKILL.md files referencing `agents/`

- **Task ID:** `T25-54`
- **Workstream:** B (Agent Personas Directory Rename)
- **Dependencies:** T25-09
- **Files:** Any `skills/*/references/companion-skills.md` or `skills/*/SKILL.md` that contains
  a cross-reference to the `agents/` source path
- **Goal:** Replace `agents/` source-path references in companion and skill files with
  `agent_personas/`, keeping `~/.bob/agents/` install-target references unchanged.

**Steps:**
1. Run: `grep -rl "agents/" skills/ --include="*.md" --include="*.yaml" | grep -v '~/.bob/agents'`
2. For each returned file, replace bare `agents/` source-path references with `agent_personas/`.

**Verification:**
- `grep -rl "agents/" skills/ --include="*.md" --include="*.yaml" | grep -v '~/.bob/agents'`
  returns no files.

---

#### T25-16 — Run CI lint after Workstream B changes

- **Task ID:** `T25-16`
- **Workstream:** B (Agent Personas Directory Rename)
- **Dependencies:** T25-10, T25-11, T25-12, T25-13, T25-14, T25-15, T25-54
- **Files:** None (CI check only)
- **Goal:** Confirm no CI/CD regressions from Workstream B updates.

**Verification:**
- `bash scripts/ci-lint.sh` exits 0 with no new warnings.

---

### Workstream C — Skills Directory Consolidation

---

#### T25-17 — Create root `skills/` directory

- **Task ID:** `T25-17`
- **Workstream:** C (Skills Directory Consolidation)
- **Dependencies:** T25-06, T25-16
- **Files:** New `skills/` directory at repository root
- **Goal:** Create the `skills/` directory as the consolidated home for all skill directories.

**Verification:**
- `test -d skills` passes.

---

#### T25-18 — `git mv` all 19 skill directories into `skills/`

- **Task ID:** `T25-18`
- **Workstream:** C (Skills Directory Consolidation)
- **Dependencies:** T25-17
- **Files:** All 19 skill directories relocated to `skills/<name>/`
- **Goal:** Move all skill directories under `skills/` while preserving git history.

**Steps:**
1. For each skill (`git-workflows`, `go-qa`, `python-qa`, `quick-commit`, `release-prepare`,
   `release-publish`, `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`,
   `sdd-rotate-phase`, `sdd-status`, `sdd-validate`, `rust-qa`, `task-commit`,
   `task-implement`, `task-merge`, `task-run`, `task-verify`, `release-run`), run:
   `git mv <skill> skills/<skill>`

**Verification:**
- `test -d skills/git-workflows && test -d skills/task-verify && test -d skills/release-run`
  passes.
- No skill directories remain at repository root.

---

#### T25-19 — Audit all bare skill-directory path references

- **Task ID:** `T25-19`
- **Workstream:** C (Skills Directory Consolidation)
- **Dependencies:** T25-18
- **Files:** Audit only; no changes
- **Goal:** Identify every file containing bare skill-directory names that now need a `skills/`
  prefix.

**Steps:**
1. Run the audit grep across all non-frozen files for the 19 skill directory names.

**Verification:**
- Audit command completes; file list documented before proceeding to T25-20.

---

#### T25-20 — Update `install.sh` for `skills/` source paths

- **Task ID:** `T25-20`
- **Workstream:** C (Skills Directory Consolidation)
- **Dependencies:** T25-19
- **Files:** `install.sh`
- **Goal:** Make `install.sh` copy skill directories from `skills/<name>/` instead of `<name>/`.

**Context & requirements:**
- Source path prefix changes to `skills/`; destination `~/.bob/skills/<skill>` remains unchanged.

**Verification:**
- `grep -q "skills/" install.sh` passes.

---

#### T25-21 — Update `install.ps1` for `skills/` source paths

- **Task ID:** `T25-21`
- **Workstream:** C (Skills Directory Consolidation)
- **Dependencies:** T25-19
- **Files:** `install.ps1`
- **Goal:** Apply the same `skills/` source path update to the Windows install script.

**Verification:**
- `grep -q "skills/" install.ps1` passes.

---

#### T25-22 — Update CI/CD scripts for `skills/` paths

- **Task ID:** `T25-22`
- **Workstream:** C (Skills Directory Consolidation)
- **Dependencies:** T25-19
- **Files:** `scripts/sync-skill-versions.sh`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`,
  `scripts/ci-release.sh`
- **Goal:** Update all scripts in `scripts/` that discover or reference skill directories.

**Context & requirements:**
- Shell globs like `*/SKILL.md` must become `skills/*/SKILL.md` or they will silently find zero
  files.

**Verification:**
- `grep -q "skills/" scripts/sync-skill-versions.sh` passes.
- `grep -q "skills/" scripts/ci-lint.sh` passes.
- `grep -q "skills/" scripts/ci-validate.sh` passes.
- `grep -q "skills/" scripts/ci-release.sh` passes.

---

#### T25-23 — Update `.github/workflows/` for `skills/` paths

- **Task ID:** `T25-23`
- **Workstream:** C (Skills Directory Consolidation)
- **Dependencies:** T25-19
- **Files:** `.github/workflows/skill-lint.yml`, `.github/workflows/release.yml`
- **Goal:** Update GitHub Actions workflow files that reference skill directories.

**Verification:**
- `grep -q "skills/" .github/workflows/skill-lint.yml` passes.
- `grep -q "skills/" .github/workflows/release.yml` passes.

---

#### T25-24 — Update `specs/plan.md` Architecture Overview for `skills/`

- **Task ID:** `T25-24`
- **Workstream:** C (Skills Directory Consolidation)
- **Dependencies:** T25-19
- **Files:** `specs/plan.md`
- **Goal:** Ensure the Architecture Overview Component Responsibilities table reflects the
  `skills/` prefix for all skill entries.

**Verification:**
- `grep -q "skills/" specs/plan.md` passes.

---

#### T25-25 — Update `specs/spec-index.md` Primary Docs links for `skills/`

- **Task ID:** `T25-25`
- **Workstream:** C (Skills Directory Consolidation)
- **Dependencies:** T25-19
- **Files:** `specs/spec-index.md`
- **Goal:** Update the ~129 `Primary Docs` relative links from `../git-workflows/` to
  `../skills/git-workflows/` (and all equivalent skill paths).

**Steps:**
1. For each of the 19 skills, replace `../<skill>/` with `../skills/<skill>/` in
   `specs/spec-index.md`. A scripted sed substitution is recommended.

**Verification:**
- `grep -q "../skills/git-workflows/" specs/spec-index.md` passes.
- `grep -q "\.\./sdd-rotate-phase/" specs/spec-index.md` returns no matches (all updated).

---

#### T25-26 — Update `specs/constitution.md` managed-directories list

- **Task ID:** `T25-26`
- **Workstream:** C (Skills Directory Consolidation)
- **Dependencies:** T25-19
- **Files:** `specs/constitution.md`
- **Goal:** Update the managed-directories list in §7.5 to read `skills/<name>` instead of
  bare `<name>`.

**Verification:**
- `grep -q "skills/git-workflows\|skills/sdd-docs" specs/constitution.md` passes.

---

#### T25-27 — Update `specs/decisions.md` skill-dir path references

- **Task ID:** `T25-27`
- **Workstream:** C (Skills Directory Consolidation)
- **Dependencies:** T25-19
- **Files:** `specs/decisions.md`
- **Goal:** Update any decision entries that contain relative paths to skill directories.

**Verification:**
- `grep -c "\.\./git-workflows\b" specs/decisions.md` returns 0.

---

#### T25-28 — Update `README.md` repository layout for `skills/`

- **Task ID:** `T25-28`
- **Workstream:** C (Skills Directory Consolidation)
- **Dependencies:** T25-19
- **Files:** `README.md`
- **Goal:** Update the repository layout diagram in `README.md` to show `skills/` as the parent
  of all skill directories.

**Verification:**
- `grep -q "skills/" README.md` passes.

---

#### T25-29 — Update `docs/INSTALL.md` for `skills/` layout

- **Task ID:** `T25-29`
- **Workstream:** C (Skills Directory Consolidation)
- **Dependencies:** T25-19
- **Files:** `docs/INSTALL.md`
- **Goal:** Update the install guide to reflect the new `skills/` directory structure.

**Verification:**
- `grep -q "skills/" docs/INSTALL.md` passes.

---

#### T25-30 — Run CI lint and validate after Workstream C changes

- **Task ID:** `T25-30`
- **Workstream:** C (Skills Directory Consolidation)
- **Dependencies:** T25-20, T25-21, T25-22, T25-23, T25-24, T25-25, T25-26, T25-27, T25-28, T25-29
- **Files:** None (CI check only)
- **Goal:** Confirm no CI/CD regressions from Workstream C restructuring.

**Verification:**
- `bash scripts/ci-lint.sh` exits 0 with no new warnings.
- `bash scripts/ci-validate.sh` exits 0 with no new warnings.

---

### Workstream D — Architecture Documentation

---

#### T25-31 — Read all SKILL.md files in `skills/`

- **Task ID:** `T25-31`
- **Workstream:** D (Architecture Documentation)
- **Dependencies:** T25-30
- **Files:** Read-only; no changes
- **Goal:** Collect trigger phrases, descriptions, and workflow steps from every skill before
  authoring the architecture document.

**Verification:**
- `ls skills/*/SKILL.md | wc -l` returns ≥ 17 (after Workstream F removes task-run and
  release-run, the count is 17; at this point before F it is 19).

---

#### T25-32 — Read all persona YAML files in `agent_personas/`

- **Task ID:** `T25-32`
- **Workstream:** D (Architecture Documentation)
- **Dependencies:** T25-30
- **Files:** Read-only; no changes
- **Goal:** Collect delegation roles and owning skills from every agent persona before authoring
  the architecture document.

**Verification:**
- `ls agent_personas/*.yaml | wc -l` returns ≥ 10.

---

#### T25-34 — Author `docs/ARCHITECTURE.md`

- **Task ID:** `T25-34`
- **Workstream:** D (Architecture Documentation)
- **Dependencies:** T25-31, T25-32
- **Files:** `docs/ARCHITECTURE.md` (new file)
- **Goal:** Produce a comprehensive architecture document describing the full repository workflow.

**Context & requirements:**
- Required sections: Overview, Directory Layout (post-Phase-25), Skill Inventory (table of all
  skills with trigger phrases and description), Agent Persona Inventory (table of all personas
  with owning skill and delegation role), Workflow Diagrams (at minimum: task execution pipeline,
  release pipeline, QA pipelines), Skill Interactions, Governance references.

**Verification:**
- `test -f docs/ARCHITECTURE.md` passes.
- File contains sections for: overview, skill inventory, agent persona inventory, at least one
  workflow diagram, and directory layout.

---

#### T25-35 — Verify all skills and personas mentioned in `docs/ARCHITECTURE.md`

- **Task ID:** `T25-35`
- **Workstream:** D (Architecture Documentation)
- **Dependencies:** T25-34
- **Files:** `docs/ARCHITECTURE.md` (edits if coverage gaps found)
- **Goal:** Confirm completeness of the architecture document before proceeding to mode creation.

**Steps:**
1. Run a coverage check: all 19 skill names and all 10 persona names must appear in
   `docs/ARCHITECTURE.md`.
2. Fix any gaps.

**Verification:**
- Every skill directory name appears in `docs/ARCHITECTURE.md`.
- Every persona YAML filename (without extension) appears in `docs/ARCHITECTURE.md`.

---

### Workstream E — `sdd-workflower` Mode

---

#### T25-36 — Create `modes/` directory

- **Task ID:** `T25-36`
- **Workstream:** E (`sdd-workflower` Mode)
- **Dependencies:** T25-35
- **Files:** New `modes/` directory at repository root
- **Goal:** Create the `modes/` directory as the home for Bob mode YAML files.

**Verification:**
- `test -d modes` passes.

---

#### T25-37 — Activate `create-mode` skill and read reference materials

- **Task ID:** `T25-37`
- **Workstream:** E (`sdd-workflower` Mode)
- **Dependencies:** T25-36
- **Files:** None (skill activation only)
- **Goal:** Prepare to author the mode YAML by loading the `create-mode` skill instructions and
  the mode YAML schema.

**Steps:**
1. Activate `create-mode` skill.
2. Read `external-references/custom_modes.yaml` for the mode YAML schema.
3. Read `external-references/spec-driven-dev-spec-kit.yaml` for a reference example.

**Verification:**
- `create-mode` skill is active in context.

---

#### T25-38 — Read `docs/ARCHITECTURE.md`, schema, and example mode

- **Task ID:** `T25-38`
- **Workstream:** E (`sdd-workflower` Mode)
- **Dependencies:** T25-37
- **Files:** Read-only
- **Goal:** Gather all inputs needed to write the mode YAML.

**Verification:**
- All three inputs (`docs/ARCHITECTURE.md`, schema reference, example mode) have been read
  before authoring begins.

---

#### T25-39 — Author `modes/sdd-workflower.yaml`

- **Task ID:** `T25-39`
- **Workstream:** E (`sdd-workflower` Mode)
- **Dependencies:** T25-38
- **Files:** `modes/sdd-workflower.yaml` (new file)
- **Goal:** Create the `sdd-workflower` Bob mode YAML incorporating the `task-run` and
  `release-run` pipeline workflows, including explicit `ask_followup_question` gates, as well as guidance on using `spawn_subagent` (strictly of type `general`) and `start_subtask` when needed.

**Context & requirements:**
- Required fields: `slug: sdd-workflower`, `name` with icon prefix, `roleDefinition` (expert
  SDD orchestrator covering the full lifecycle), `whenToUse` (includes all trigger phrases from
  `task-run` and `release-run`), `description`.
- The `whenToUse` field must explicitly describe handling of: "implement task", "run task",
  "task-run", "start the next task", "release", "run release", "release-run", "cut a release".
- The `roleDefinition` must explicitly state that the agent **must call `ask_followup_question`**
  to obtain user confirmation before any destructive or irreversible action. The enumerated gates are:
  - Before committing changes (presenting the proposed commit message for approval).
  - Before opening a pull request (presenting the PR title and description for approval).
  - Before merging a PR (presenting the merge plan for approval).
  - Before tagging a release or running the release pipeline (presenting the version and release notes for approval).
  - Before pushing to a remote branch.
- The `roleDefinition` must document when and how to use `spawn_subagent` and `start_subtask`:
  - When delegating focused, self-contained subtasks or running isolated helper routines, use `spawn_subagent` and ensure the spawned subagents are always configured with `name: "general"`.
  - When tracking complex, multi-step subtasks with dedicated instructions and UI breadcrumbs, use `start_subtask`.
- The `roleDefinition` or system prompt must explicitly instruct the agent to always use the `date` command whenever new content associated with a timestamp is added to a file (e.g. `RELEASE_NOTES.md` entries, release tag dates in `CHANGELOG.md`, snapshot notes).

**Verification:**
- `test -f modes/sdd-workflower.yaml` passes.
- `grep -q "sdd-workflower" modes/sdd-workflower.yaml` passes.
- `grep -q "roleDefinition" modes/sdd-workflower.yaml` passes.
- `grep -q "whenToUse" modes/sdd-workflower.yaml` passes.
- `grep -q "ask_followup_question" modes/sdd-workflower.yaml` passes.
- `grep -q "spawn_subagent" modes/sdd-workflower.yaml` passes.
- `grep -q "start_subtask" modes/sdd-workflower.yaml` passes.
- `grep -q "date" modes/sdd-workflower.yaml` passes.

---

#### T25-40 — Validate `modes/sdd-workflower.yaml` YAML syntax

- **Task ID:** `T25-40`
- **Workstream:** E (`sdd-workflower` Mode)
- **Dependencies:** T25-39
- **Files:** `modes/sdd-workflower.yaml` (fixes if invalid)
- **Goal:** Confirm the mode YAML is valid before committing.

**Verification:**
- `python3 -c "import yaml; yaml.safe_load(open('modes/sdd-workflower.yaml'))"` exits 0.

---

#### T25-41 — Update `README.md` to document `sdd-workflower` mode

- **Task ID:** `T25-41`
- **Workstream:** E (`sdd-workflower` Mode)
- **Dependencies:** T25-40
- **Files:** `README.md`
- **Goal:** Make the mode discoverable to repository users.

**Verification:**
- `grep -q "sdd-workflower" README.md` passes.

---

#### T25-42 — Confirm and commit `modes/sdd-workflower.yaml`

- **Task ID:** `T25-42`
- **Workstream:** E (`sdd-workflower` Mode)
- **Dependencies:** T25-41
- **Files:** Git commit
- **Goal:** Present the final diff and commit message to the user for approval via
  `ask_followup_question`, then commit the new mode file and README update.

**Steps:**
1. Use `ask_followup_question` to present:
   - A summary of all files changed (e.g., `modes/sdd-workflower.yaml`, `README.md`).
   - The proposed commit message: `feat: add sdd-workflower mode`.
   - Offer "Proceed with commit" and "Cancel / revise" as answer options.
2. If the user confirms, run:
   - `git add modes/sdd-workflower.yaml README.md`
   - `git commit -m "feat: add sdd-workflower mode"`
3. If the user requests changes, address them before re-presenting the confirmation.

**Verification:**
- `ask_followup_question` was called before `git commit` to present the commit message.
- `git log --oneline -1 | grep -q "sdd-workflower"` passes.

---

### Workstream F — Skill Deprecation

---

#### T25-43 — Record DEC-043 (task-run and release-run deprecation)

- **Task ID:** `T25-43`
- **Workstream:** F (Skill Deprecation)
- **Dependencies:** T25-42
- **Files:** `specs/decisions.md`
- **Goal:** Document the rationale for removing `task-run` and `release-run` before removing them.

**Context & requirements:**
- Record coverage proof: mode YAML contains explicit `task-run` and `release-run` pipeline steps
  and trigger phrases.
- Record consequences: backward-compatible trigger phrases preserved in mode `whenToUse`;
  migration path documented in CHANGELOG.

**Verification:**
- `specs/decisions.md` contains a `DEC-043` heading with an accepted deprecation decision.
- DEC-043 references the coverage proof checks from `specs/validation.md`.

---

#### T25-44 — `git rm -r skills/task-run skills/release-run`

- **Task ID:** `T25-44`
- **Workstream:** F (Skill Deprecation)
- **Dependencies:** T25-43
- **Files:** `skills/task-run/` removed, `skills/release-run/` removed
- **Goal:** Delete the deprecated skill directories from the repository.

**Steps:**
1. Verify all four functional coverage gates in `specs/validation.md` Goal 6 table pass.
2. Run: `git rm -r skills/task-run skills/release-run`

**Verification:**
- `test ! -d skills/task-run && test ! -d skills/release-run` passes.

---

#### T25-45 — Remove `task-run` and `release-run` from `install.sh`

- **Task ID:** `T25-45`
- **Workstream:** F (Skill Deprecation)
- **Dependencies:** T25-44
- **Files:** `install.sh`
- **Goal:** Prevent the install script from referencing removed skill directories.

**Verification:**
- `grep -q "task-run" install.sh` fails (no match).
- `grep -q "release-run" install.sh` fails (no match).

---

#### T25-46 — Remove from `install.ps1`

- **Task ID:** `T25-46`
- **Workstream:** F (Skill Deprecation)
- **Dependencies:** T25-44
- **Files:** `install.ps1`
- **Goal:** Apply the same removal to the Windows install script.

**Verification:**
- `grep -q "task-run" install.ps1` fails (no match).
- `grep -q "release-run" install.ps1` fails (no match).

---

#### T25-47 — Remove from `scripts/ci-validate.sh`

- **Task ID:** `T25-47`
- **Workstream:** F (Skill Deprecation)
- **Dependencies:** T25-44
- **Files:** `scripts/ci-validate.sh`
- **Goal:** Remove `task-run` and `release-run` validation entries from the CI validation script.

**Verification:**
- `grep -q "task-run" scripts/ci-validate.sh` fails (no match).
- `grep -q "release-run" scripts/ci-validate.sh` fails (no match).

---

#### T25-48 — Update `specs/plan.md` Architecture Overview (post-removal)

- **Task ID:** `T25-48`
- **Workstream:** F (Skill Deprecation)
- **Dependencies:** T25-44
- **Files:** `specs/plan.md`
- **Goal:** Remove `task-run` and `release-run` from the Architecture Overview component table;
  note `sdd-workflower` mode as their replacement.

**Verification:**
- Component Responsibilities table does not list `task-run` or `release-run` as active skills.
- A note references `sdd-workflower` mode as the replacement.

---

#### T25-49 — Update `specs/spec-index.md` SPEC-008 and SPEC-011 to Removed

- **Task ID:** `T25-49`
- **Workstream:** F (Skill Deprecation)
- **Dependencies:** T25-44
- **Files:** `specs/spec-index.md`
- **Goal:** Mark `task-run` (SPEC-008) and `release-run` (SPEC-011) as Removed in the
  specification index; update Primary Docs links to reference DEC-043.

**Verification:**
- `grep "SPEC-008" specs/spec-index.md | grep -q "Removed"` passes.
- `grep "SPEC-011" specs/spec-index.md | grep -q "Removed"` passes.

---

#### T25-50 — Update `specs/constitution.md` managed-directories list

- **Task ID:** `T25-50`
- **Workstream:** F (Skill Deprecation)
- **Dependencies:** T25-44
- **Files:** `specs/constitution.md`
- **Goal:** Remove `skills/task-run` and `skills/release-run` from the managed-directories list.

**Verification:**
- `grep -q "skills/task-run\|skills/release-run" specs/constitution.md` fails (no match).

---

#### T25-51 — Update `companion-skills.md` files referencing `task-run` or `release-run`

- **Task ID:** `T25-51`
- **Workstream:** F (Skill Deprecation)
- **Dependencies:** T25-44
- **Files:** Any `skills/*/references/companion-skills.md` that references `task-run` or
  `release-run`
- **Goal:** Replace cross-references to deprecated skills with a note pointing to
  `sdd-workflower` mode.

**Verification:**
- `grep -rl "task-run\|release-run" skills/*/references/companion-skills.md` returns no files.

---

#### T25-55 — Remove `task-run` and `release-run` sections from `README.md` and `docs/INSTALL.md`

- **Task ID:** `T25-55`
- **Workstream:** F (Skill Deprecation)
- **Dependencies:** T25-44
- **Files:** `README.md`, `docs/INSTALL.md`
- **Goal:** Remove or redirect all `task-run` and `release-run` user-facing documentation in
  `README.md` and `docs/INSTALL.md`, replacing them with a reference to the `sdd-workflower` mode.

**Context & requirements:**
- Any section, list item, or table row that describes or links `task-run` or `release-run` as
  installable skills should be removed or updated to point users to the `sdd-workflower` mode.
- The install destination path (`~/.bob/skills/`) description is unchanged; only the skill-name
  entries are removed.

**Verification:**
- `grep -q "task-run\|release-run" README.md` fails (no match, excluding any `DEC-043` or
  `sdd-workflower` context lines).
- `grep -q "task-run\|release-run" docs/INSTALL.md` fails (no match, excluding migration notes).

---

#### T25-52 — Run CI lint and validate after Workstream F changes

- **Task ID:** `T25-52`
- **Workstream:** F (Skill Deprecation)
- **Dependencies:** T25-45, T25-46, T25-47, T25-48, T25-49, T25-50, T25-51, T25-55
- **Files:** None (CI check only)
- **Goal:** Confirm no CI/CD regressions after removing `task-run` and `release-run`.

**Verification:**
- `bash scripts/ci-lint.sh` exits 0 with no new warnings.
- `bash scripts/ci-validate.sh` exits 0 with no new warnings.

---

### Workstream G — SDD Docs Phase 25 (continued)

---

#### T25-53 — Snapshot Phase 25 and cut `v1.19.0` release

- **Task ID:** `T25-53`
- **Workstream:** G (SDD Docs Phase 25)
- **Dependencies:** T25-01 through T25-52
- **Pre-condition:** All Phase 25 exit criteria pass; Phase 24 is already archived under
  `specs/phases/phase-24/`.
- **Files:** `specs/phases/phase-25/`, `VERSION`, `CHANGELOG.md`, git tag `v1.19.0`

**Steps:**
1. Activate `sdd-rotate-phase` (using the globally installed skill at `~/.bob/skills/sdd-rotate-phase`); snapshot the executed Phase 25 `plan.md`, `tasks.md`,
   `validation.md`, and `notes.md` into `specs/phases/phase-25/`, then rotate root phase-scoped
   files and trim root `specs/plan.md`.
2. Update `VERSION` to `1.19.0` and run `bash scripts/sync-skill-versions.sh`.
3. Update `CHANGELOG.md` with Phase 25 entries including migration notes for the repo rename,
   `agents/` rename, `skills/` path change, and `task-run`/`release-run` removal.
4. Activate and execute `release-run` (using the globally installed skill at `~/.bob/skills/release-run`) for `v1.19.0`; let it generate release outputs, update
   version metadata, tag, and publish.
5. Confirm the tag and GitHub release are visible.

**Acceptance criteria:**
- `specs/phases/phase-25/` contains `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.
- Snapshot `specs/phases/phase-25/plan.md` matches the canonical snapshot format.
- Root `specs/plan.md` has completed Phase 25 detail pruned.
- `git tag | grep -q '^v1.19.0$'` exits 0.
- `gh release view v1.19.0 --json tagName -q .tagName` returns `v1.19.0`.

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 25**
>
> All workflow skills invoked during task execution (e.g., `sdd-rotate-phase`, `release-run`, `create-mode`, `skill-creator`, `persona-creator`) are the globally installed Bob skills (located in `~/.bob/skills/`), not the working copy within this repository.
>
> These rules are codified in [`constitution.md §7.5`](constitution.md) and
> [`§7.6`](constitution.md) and enforced at PR review time (§6.2 checklist):
>
> 1. **Before modifying any `SKILL.md`:** You MUST activate the `skill-creator` skill.
>    Do not write or edit frontmatter or instructions without `skill-creator` active.
> 2. **Before authoring any agent persona (`agent_personas/*.yaml`):** You MUST activate the
>    `persona-creator` skill. Follow its structured process: identity design, tool selection,
>    output schema, behavioral constraints.
>
> *Violating these rules violates project constitution and will block PR approval.*
