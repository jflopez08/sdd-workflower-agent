# Current Tasks — SDD Workflow Skills

**Phase:** 28 — Rule File Ordering, Skill Metadata & Companion Skills Normalization, CI Enforcement, Installer Redesign, and AGENT.md Scaffolding

**Version:** v1.21.0 → v1.22.0 (patch releases v1.22.1, v1.22.2 tracked in `CHANGELOG.md`)

**Target Release:** `v1.22.0`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> At Phase 28 close, this file will be snapshotted to
> `specs/phases/phase-28/tasks.md` before root rotation.
>
> **Phase 27 tasks** are archived in [`specs/phases/phase-27/tasks.md`](phases/phase-27/tasks.md).

---

## Phase 28 — Rule File Ordering, Skill Metadata & Companion Skills Normalization, CI Enforcement, Installer Redesign, and AGENT.md Scaffolding

### Overview

Phase 28 renames all four rule files in `rules/` to carry zero-padded numeric load-order prefixes, documents the rule naming convention across `specs/constitution.md`, `docs/ARCHITECTURE.md`, and `README.md`, normalizes all `SKILL.md` Companion Skills table cells to plain skill names only, adds a `uses_subagents` YAML boolean to every `SKILL.md` frontmatter `metadata` block, creates `scripts/ci-validate-openers.sh` to enforce the canonical subagent opener in CI, repairs the two non-compliant `subagent-guide.md` files, resolves the missing `release-preflight-*` persona discrepancy, adds `README.md` for the 12 skills currently lacking one, adds a **SDD LIFECYCLE AGENT PERSONAS** section to `modes/sdd-workflower.yaml` `roleDefinition`, documents the mandatory subagent opener in `customInstructions`, redesigns `install.sh` and `install.ps1` with dynamic skill discovery, YAML-aware mode installation, and new flags, refreshes `docs/` and `README.md`, and generates scoped `AGENT.md` files at six repository scopes.

**Workstreams:**
- **A**: Ordered Rule-File Naming — 2 tasks
- **B**: Rule Naming Convention Documentation — 1 task
- **C**: Normalize Companion Skills References — 1 task
- **D**: `uses_subagents` Frontmatter Metadata — 2 tasks
- **E**: Enforce Canonical Subagent Opener in CI — 3 tasks
- **F**: Add Missing Skill READMEs — 1 task
- **G**: SDD Lifecycle Agent Personas in Mode `roleDefinition` — 1 task
- **H**: Document Canonical Subagent Opener in Mode `customInstructions` — 1 task
- **I**: Redesign Installation and Version Selection — 2 tasks
- **J**: Release Rotation for `1.22.0` — 1 task
- **K**: Refresh Codebase-Status Documentation — 1 task
- **L**: AGENT.md via `/init` — 1 task

### Task Index

Tasks are ordered strictly to align with the alphabetical workstream order defined in the phase specifications of `specs/plan.md`.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T28-01 | Rename all four rule files to zero-padded prefixed names | A | — | [x] |
| T28-02 | Update all active file references to prefixed rule filenames | A | T28-01 | [x] |
| T28-03 | Document rule naming convention in constitution, architecture, and README | B | T28-01 | [x] |
| T28-04 | Normalize all Companion Skills table cells to plain skill names | C | — | [x] |
| T28-05 | Add `uses_subagents` boolean to all 17 `SKILL.md` frontmatter blocks | D | — | [x] |
| T28-06 | Update `validate-skill.sh` to enforce `uses_subagents` field and type | D | T28-05 | [x] |
| T28-07 | Resolve missing `release-preflight-*` personas (DEC-NEEDED-P28-01) | E | — | [x] |
| T28-08 | Repair non-compliant canonical openers in two `subagent-guide.md` files | E | T28-07 | [x] |
| T28-09 | Create `ci-validate-openers.sh` with fixtures and `--self-test` flag | E | T28-08 | [x] |
| T28-10 | Create `README.md` for all 12 skills currently missing one | F | — | [x] |
| T28-11 | Add **SDD LIFECYCLE AGENT PERSONAS** section to `modes/sdd-workflower.yaml` `roleDefinition` | G | — | [x] |
| T28-12 | Document mandatory subagent opener in `modes/sdd-workflower.yaml` `customInstructions` | H | T28-11 | [x] |
| T28-13 | Redesign `install.sh` and `install.ps1` with dynamic discovery and new flags | I | — | [x] |
| T28-14 | Validate installer end-to-end across all documented scenarios | I | T28-13 | [x] |
| T28-15 | Refresh `docs/` and `README.md` to reflect post-Phase-28 state | K | T28-01, T28-05, T28-13 | [x] |
| T28-16 | Generate all six scoped `AGENT.md` files via `/init` | L | — | [x] |
| T28-17 | Snapshot Phase 28 and release `v1.22.0` | J | T28-06, T28-09, T28-10, T28-12, T28-14, T28-15, T28-16 | [x] |

---

## Detailed Task Specifications

### Workstream A — Ordered Rule-File Naming

---

#### T28-01 — Rename all four rule files to zero-padded prefixed names

- **Task ID:** `T28-01`
- **Workstream:** A (Ordered Rule-File Naming)
- **Dependencies:** None
- **Files:** `rules/critical.md` → `rules/01-critical.md`, `rules/code-style.md` → `rules/02-code-style.md`, `rules/testing.md` → `rules/03-testing.md`, `rules/documentation.md` → `rules/04-documentation.md`
- **Goal:** Execute all four `git mv` renames to carry zero-padded two-digit numeric load-order prefixes, preserving file content unchanged.

**Steps:**
1. Pre-flight: confirm current state — `ls rules/*.md` lists exactly four unordered files; no prefixed files exist.
2. `git mv rules/critical.md rules/01-critical.md`
3. `git mv rules/code-style.md rules/02-code-style.md`
4. `git mv rules/testing.md rules/03-testing.md`
5. `git mv rules/documentation.md rules/04-documentation.md`
6. Confirm `git status` shows four renames and no other changes.

**Verification:**
- `ls rules/*.md | grep -vE 'rules/[0-9]{2}-'` returns no output (all files prefixed).
- `ls rules/*.md | sed 's|rules/\([0-9]*\)-.*|\1|' | sort | uniq -d` returns no output (no duplicate prefixes).
- File content is byte-for-byte unchanged (confirmed via `git diff HEAD rules/`).

---

#### T28-02 — Update all active file references to prefixed rule filenames

- **Task ID:** `T28-02`
- **Workstream:** A (Ordered Rule-File Naming)
- **Dependencies:** T28-01
- **Files:** `modes/sdd-workflower.yaml` (rule 11 filenames), `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `README.md`, `specs/constitution.md`, `specs/decisions.md` (forward-instruction refs only)
- **Goal:** Replace every reference to the old unordered rule filenames (`critical.md`, `code-style.md`, `testing.md`, `documentation.md`) in all active (non-frozen) files with the corresponding prefixed names.

**Steps:**
1. `grep -rn "rules/critical\|rules/code-style\|rules/testing\|rules/documentation" modes/ docs/ README.md specs/ --include="*.yaml" --include="*.md" | grep -v specs/phases/` — record all hits.
2. Update each file identified, replacing old path with new prefixed path.
3. Verify `specs/phases/` frozen snapshots are not modified (historical references preserved).

**Verification:**
- `grep -rn "rules/critical\|rules/code-style\|rules/testing\|rules/documentation" modes/ docs/ README.md specs/ --include="*.yaml" --include="*.md" | grep -v specs/phases/ | grep -v specs/t26-18 | grep -v specs/plan.md | grep -v specs/tasks.md` returns no output.
- Frozen snapshot files under `specs/phases/` are unchanged.

---

### Workstream B — Rule Naming Convention Documentation

---

#### T28-03 — Document rule naming convention in constitution, architecture, and README

- **Task ID:** `T28-03`
- **Workstream:** B (Rule Naming Convention Documentation)
- **Dependencies:** T28-01
- **Files:** `specs/constitution.md`, `docs/ARCHITECTURE.md`, `README.md`
- **Goal:** Add a subsection to `specs/constitution.md` documenting the zero-padded two-digit prefix format, how load order is determined, how new files are inserted, renumbering compatibility implications, and CI validation. Update `docs/ARCHITECTURE.md` rule files table to show prefixed names and describe ordering. Update `README.md` rule-file path references to use prefixed names.

**Verification:**
- `specs/constitution.md` contains a new rule naming convention subsection with all required elements (format, load order, insertion procedure, renumbering implications, CI validation reference).
- `docs/ARCHITECTURE.md` rule files table lists all four files with prefixed names and ordering description.
- `README.md` rule-file references use prefixed names and no unordered names remain.

---

### Workstream C — Normalize Companion Skills References

---

#### T28-04 — Normalize all Companion Skills table cells to plain skill names

- **Task ID:** `T28-04`
- **Workstream:** C (Normalize Companion Skills References)
- **Dependencies:** None
- **Files:** All 17 `skills/*/SKILL.md` files
- **Goal:** Audit every Companion Skills table cell across all 17 `SKILL.md` files; replace any Markdown link formatting (`[name](path)`) or inline-code backtick formatting (`` `name` ``) with the plain skill name only. No other content in the files is modified.

**Steps:**
1. `grep -n "\[.*\](.*SKILL\.md)" skills/*/SKILL.md` — record all Markdown-linked cells.
2. `grep -n "| \`[a-z-]*\` |" skills/*/SKILL.md` — record all inline-code cells.
3. For each file with hits, replace affected cells with plain text equivalents.
4. Re-run both grep commands to confirm zero output.

**Verification:**
- `grep -n "\[.*\](.*SKILL\.md)" skills/*/SKILL.md` returns no output.
- `grep -n "| \`[a-z-]*\` |" skills/*/SKILL.md` returns no output.
- No other content in any `SKILL.md` is altered by this task.

---

### Workstream D — `uses_subagents` Frontmatter Metadata

---

#### T28-05 — Add `uses_subagents` boolean to all 17 `SKILL.md` frontmatter blocks

- **Task ID:** `T28-05`
- **Workstream:** D (`uses_subagents` Frontmatter Metadata)
- **Dependencies:** None
- **Files:** All 17 `skills/*/SKILL.md` files
- **Goal:** Insert `uses_subagents: true` or `uses_subagents: false` (native YAML boolean, not a quoted string) into the `metadata` block of every `SKILL.md`, immediately after `example_prompts`. Use the canonical value table from `specs/plan.md` Workstream D.

**Steps:**
1. Activate the `skill-creator` skill before modifying any `SKILL.md` (constitution §7.5 requirement).
2. For each skill, locate the `metadata` block in the YAML frontmatter, find `example_prompts`, and insert `uses_subagents: <value>` on the line immediately following the last example prompt entry.
3. Apply the 17 values as specified in `specs/plan.md` §WS-D table.
4. Confirm all 17 frontmatter blocks parse as valid YAML.

**Expected values (from plan):**

| Skill | `uses_subagents` |
|---|---|
| `git-workflows` | `false` |
| `go-qa` | `true` |
| `python-qa` | `true` |
| `quick-commit` | `true` |
| `release-prepare` | `true` |
| `release-publish` | `true` |
| `rust-qa` | `true` |
| `sdd-docs` | `true` |
| `sdd-plan-next-phase` | `true` |
| `sdd-populate-tasks` | `true` |
| `sdd-rotate-phase` | `true` |
| `sdd-status` | `true` |
| `sdd-validate` | `true` |
| `task-commit` | `false` |
| `task-implement` | `false` |
| `task-merge` | `false` |
| `task-verify` | `true` |

**Verification:**
- `grep -L "uses_subagents" skills/*/SKILL.md` returns no output (all 17 files contain the field).
- `grep -n 'uses_subagents: "' skills/*/SKILL.md` returns no output (no quoted string values).
- `python3 -c "import yaml, sys; [yaml.safe_load(open(f)) for f in sys.argv[1:]]" skills/*/SKILL.md` exits 0 (all frontmatter parses cleanly).

---

#### T28-06 — Update `validate-skill.sh` to enforce `uses_subagents` field and type

- **Task ID:** `T28-06`
- **Workstream:** D (`uses_subagents` Frontmatter Metadata)
- **Dependencies:** T28-05
- **Files:** `scripts/validate-skill.sh`, `.github/workflows/skill-lint.yml`
- **Goal:** Update `scripts/validate-skill.sh` to enforce: (1) `uses_subagents` field is present; (2) value is a native YAML boolean (not a quoted string `"true"` / `"false"`); (3) if `uses_subagents: true`, a `spawn_subagent` block must exist in `references/subagent-guide.md`; (4) if `uses_subagents: false`, no `spawn_subagent` call appears in the `SKILL.md` body below the frontmatter fence (warn if found). Confirm `skill-lint.yml` picks up the updated script without additional changes.

**Verification:**
- `bash scripts/validate-skill.sh` exits 0 for all 17 skills after T28-05 is complete.
- A skill with a missing `uses_subagents` field causes `validate-skill.sh` to exit non-zero.
- A skill with `uses_subagents: "true"` (quoted) causes `validate-skill.sh` to exit non-zero.
- A skill with `uses_subagents: false` that contains `spawn_subagent` in its body causes `validate-skill.sh` to emit a MISMATCH warning.
- The consistency check loop from `specs/plan.md` WS-D returns no output when run against the repository.

---

### Workstream E — Enforce Canonical Subagent Opener in CI

---

#### T28-07 — Resolve missing `release-preflight-*` personas (DEC-NEEDED-P28-01)

- **Task ID:** `T28-07`
- **Workstream:** E (Enforce Canonical Subagent Opener in CI)
- **Dependencies:** None
- **Files:** `agent_personas/release-preflight-clean-tree.md`, `agent_personas/release-preflight-tag-check.md`, `agent_personas/release-preflight-test-suite.md` (create), `specs/decisions.md`
- **Goal:** Resolve DEC-NEEDED-P28-01: the three persona names (`release-preflight-clean-tree`, `release-preflight-tag-check`, `release-preflight-test-suite`) referenced in `skills/release-publish/references/subagent-guide.md` are absent from `agent_personas/`. Create the three missing `.md` persona files so the CI opener check can pass for that guide. Record the decision and chosen resolution in `specs/decisions.md`.

**Steps:**
1. Activate the `persona-creator` skill before authoring any agent persona (constitution §7.6 requirement).
2. Inspect `skills/release-publish/references/subagent-guide.md` to understand the expected identity, tools, and behavior for each of the three missing personas.
3. Create `agent_personas/release-preflight-clean-tree.md`, `agent_personas/release-preflight-tag-check.md`, and `agent_personas/release-preflight-test-suite.md` using `persona-creator` structured process.
4. Run `python3 scripts/validate_agent.py` against all three new files and confirm exit 0.
5. Record decision in `specs/decisions.md` as a new entry (DEC-P28-01).

**Verification:**
- `ls agent_personas/release-preflight-clean-tree.md agent_personas/release-preflight-tag-check.md agent_personas/release-preflight-test-suite.md` — all three files exist.
- `python3 scripts/validate_agent.py` exits 0 for all three new persona files with no warnings.
- `specs/decisions.md` contains a new entry for DEC-P28-01 documenting the resolution.

---

#### T28-08 — Repair non-compliant canonical openers in two `subagent-guide.md` files

- **Task ID:** `T28-08`
- **Workstream:** E (Enforce Canonical Subagent Opener in CI)
- **Dependencies:** T28-07
- **Files:** `skills/quick-commit/references/subagent-guide.md`, `skills/sdd-plan-next-phase/references/subagent-guide.md`
- **Goal:** Fix the two `subagent-guide.md` files identified in `specs/plan.md` as using non-canonical openers so both comply with the bold-form pattern `**Act as the <persona> agent persona.**`.

**Steps:**
1. `skills/quick-commit/references/subagent-guide.md` — add `**Act as the quick-commit-agent agent persona.**` as the first non-blank line of the `spawn_subagent` description block (currently opens with plain prose).
2. `skills/sdd-plan-next-phase/references/subagent-guide.md` — replace `"You are git-workflows-runner."` with `**Act as the git-workflows-runner agent persona.**`.
3. Confirm no other guide files have non-canonical openers by scanning all 17 `subagent-guide.md` files (excluding the N/A stub).

**Verification:**
- `grep -n "You are " skills/quick-commit/references/subagent-guide.md skills/sdd-plan-next-phase/references/subagent-guide.md` returns no output.
- Both files' first non-blank line of the description block matches `^\s*\*\*Act as the [a-z][a-z0-9-]+ agent persona\.\*\*\s*$`.
- No other `subagent-guide.md` files are modified by this task.

---

#### T28-09 — Create `ci-validate-openers.sh` with fixtures and `--self-test` flag

- **Task ID:** `T28-09`
- **Workstream:** E (Enforce Canonical Subagent Opener in CI)
- **Dependencies:** T28-08
- **Files:** `scripts/ci-validate-openers.sh` (create), `scripts/tests/fixtures/opener-valid-bold.md` (create), `scripts/tests/fixtures/opener-valid-unbolded.md` (create), `scripts/tests/fixtures/opener-wrong-wording.md` (create), `scripts/tests/fixtures/opener-wrong-persona.md` (create), `scripts/tests/fixtures/opener-wrong-case.md` (create), `scripts/tests/fixtures/opener-not-applicable.md` (create), `scripts/validate-skill.sh` (update), `.github/workflows/skill-lint.yml` (update)
- **Goal:** Create `scripts/ci-validate-openers.sh` that validates canonical opener compliance for all non-stub `subagent-guide.md` files, create the six test fixture files, add a `--self-test` flag, integrate the check into `skill-lint.yml`, and add a local equivalent check to `scripts/validate-skill.sh`.

**Steps:**
1. Create `scripts/ci-validate-openers.sh` with shebang `#!/usr/bin/env bash` and `set -euo pipefail`.
2. Script logic:
   - For each `skills/*/references/subagent-guide.md`:
     - Skip files whose body contains only `Not applicable` (case-insensitive).
     - For each `spawn_subagent` description block, find the first non-blank line.
     - Verify it matches the bold form `^\s*\*\*Act as the [a-z][a-z0-9-]+ agent persona\.\*\*\s*$` or the unbolded form `^\s*Act as the [a-z][a-z0-9-]+ agent persona\.\s*$` (case-sensitive).
     - Extract the persona name (capture group) and verify `agent_personas/<name>.md` exists.
     - On failure: emit `FAIL: <path>: expected opener "Act as the <persona> agent persona." on first non-blank line of spawn_subagent description block, got: "<actual line>"`.
   - Exit non-zero if any file fails; exactly one FAIL line per failing file.
3. Add `--self-test` flag: runs script against the six fixture files and asserts expected pass/fail outcomes; exits 0 only if all assertions pass.
4. Create six fixture files in `scripts/tests/fixtures/` as specified in `specs/plan.md` WS-E.
5. Add opener-compliance step to `.github/workflows/skill-lint.yml` (run `--self-test` first, then main sweep).
6. Add equivalent local check to `scripts/validate-skill.sh`.

**Verification:**
- `bash scripts/ci-validate-openers.sh --self-test` exits 0 (all fixture assertions pass).
- `bash scripts/ci-validate-openers.sh` exits 0 against the full repository after T28-07 and T28-08 are complete.
- `.github/workflows/skill-lint.yml` contains the opener-compliance step with `--self-test` run before the main sweep.
- `bash scripts/validate-skill.sh` includes equivalent opener check and exits 0.

---

### Workstream F — Add Missing Skill READMEs

---

#### T28-10 — Create `README.md` for all 12 skills currently missing one

- **Task ID:** `T28-10`
- **Workstream:** F (Add Missing Skill READMEs)
- **Dependencies:** None
- **Files:** `skills/quick-commit/README.md`, `skills/release-prepare/README.md`, `skills/release-publish/README.md`, `skills/sdd-plan-next-phase/README.md`, `skills/sdd-populate-tasks/README.md`, `skills/sdd-rotate-phase/README.md`, `skills/sdd-status/README.md`, `skills/sdd-validate/README.md`, `skills/task-commit/README.md`, `skills/task-implement/README.md`, `skills/task-merge/README.md`, `skills/task-verify/README.md` (all create)
- **Goal:** Create a `README.md` for each of the 12 skills currently missing one, using `skills/sdd-docs/README.md` as the structural benchmark. Each file must include: skill name (H1), what it does, how to invoke, example output, workflow/structure, companion skills (where applicable), subagent usage consistent with the skill's `uses_subagents` value, and a see-also link to `SKILL.md`.

**Steps:**
1. Read `skills/sdd-docs/README.md` to confirm the canonical section structure.
2. For each of the 12 skills, read `skills/<name>/SKILL.md` to extract the description, invocation patterns, and companion relationships.
3. Author each `README.md` with content grounded in the corresponding `SKILL.md`; do not invent behaviors.
4. Ensure subagent usage section is consistent with the `uses_subagents` value set in T28-05.

**Verification:**
- `for d in skills/*/; do [ -f "${d}README.md" ] || echo "MISSING: $d"; done` returns no output.
- Each new `README.md` contains all required sections (H1, what it does, how to invoke, example output, workflow/structure, companion skills, subagent usage, see-also).
- Content is consistent with the corresponding `SKILL.md` and `uses_subagents` value.

---

### Workstream G — SDD Lifecycle Agent Personas in Mode `roleDefinition`

---

#### T28-11 — Add **SDD LIFECYCLE AGENT PERSONAS** section to `modes/sdd-workflower.yaml` `roleDefinition`

- **Task ID:** `T28-11`
- **Workstream:** G (SDD Lifecycle Agent Personas in Mode `roleDefinition`)
- **Dependencies:** None
- **Files:** `modes/sdd-workflower.yaml`
- **Goal:** Add a **SDD LIFECYCLE AGENT PERSONAS:** bullet-list section to `roleDefinition` in `modes/sdd-workflower.yaml`, immediately after the **SDD LIFECYCLE SKILLS:** section. One entry per persona (10 total) with a one-line delegation-purpose summary. Format mirrors the existing skills section.

**Steps:**
1. Read `modes/sdd-workflower.yaml` to locate the **SDD LIFECYCLE SKILLS:** section and identify the insertion point.
2. List all 10 persona names from `agent_personas/` (`ls agent_personas/*.md`).
3. For each persona, derive a concise one-line delegation-purpose summary from the persona's `.md` file content.
4. Insert the **SDD LIFECYCLE AGENT PERSONAS:** section with all 10 entries immediately after the skills section.
5. Validate YAML parses cleanly: `python3 -c "import yaml; yaml.safe_load(open('modes/sdd-workflower.yaml'))"`.

**Verification:**
- `modes/sdd-workflower.yaml` `roleDefinition` contains a **SDD LIFECYCLE AGENT PERSONAS:** section with exactly 10 entries.
- Persona count in added section equals `ls agent_personas/*.md | wc -l`.
- No duplicate persona entries exist.
- `python3 -c "import yaml; yaml.safe_load(open('modes/sdd-workflower.yaml'))"` exits 0.

---

### Workstream H — Document Canonical Subagent Opener in Mode `customInstructions`

---

#### T28-12 — Document mandatory subagent opener in `modes/sdd-workflower.yaml` `customInstructions`

- **Task ID:** `T28-12`
- **Workstream:** H (Document Canonical Subagent Opener in Mode `customInstructions`)
- **Dependencies:** T28-11
- **Files:** `modes/sdd-workflower.yaml`
- **Goal:** Within the `SUBAGENT DELEGATION` section of `customInstructions` in `modes/sdd-workflower.yaml`, add an explicit **SUBAGENT OPENER — MANDATORY** note stating that every `spawn_subagent` description must begin with `Act as the <agent_persona_name> agent persona.`. The wording must align exactly with the CI rule in Workstream E and with every `subagent-guide.md`.

**Steps:**
1. Locate the `SUBAGENT DELEGATION` section in `modes/sdd-workflower.yaml` `customInstructions`.
2. Insert a **SUBAGENT OPENER — MANDATORY** note with the exact required wording.
3. Validate YAML parses cleanly after the edit.

**Verification:**
- `modes/sdd-workflower.yaml` `customInstructions` contains an explicit **SUBAGENT OPENER — MANDATORY** note in the `SUBAGENT DELEGATION` section.
- The note wording is: `Act as the <agent_persona_name> agent persona.` (matching the CI rule exactly).
- `python3 -c "import yaml; yaml.safe_load(open('modes/sdd-workflower.yaml'))"` exits 0.

---

### Workstream I — Redesign Installation and Version Selection

---

#### T28-13 — Redesign `install.sh` and `install.ps1` with dynamic discovery and new flags

- **Task ID:** `T28-13`
- **Workstream:** I (Redesign Installation and Version Selection)
- **Dependencies:** None
- **Files:** `install.sh`, `install.ps1`, `docs/INSTALL.md`
- **Goal:** Rewrite `install.sh` and `install.ps1` to replace hard-coded `SKILL_DIRS` arrays with dynamic skill discovery, add a `install_mode()` function for YAML-aware mode merge into `~/.bob/settings/custom_modes.yaml`, and implement `--version`/`-Version`, `--help`/`-Help`, `--dry-run`/`-DryRun`, and `--clean`/`-Clean` flags. Implement all behaviors described in `specs/plan.md` WS-I (trusted download handling, tag validation, backup/restore semantics, colorized output, stale-artifact cleanup).

**Steps:**
1. **Dynamic skill discovery:** Replace `SKILL_DIRS` array with `find skills/ -name "SKILL.md" -exec dirname {} \;` (Bash) / equivalent PowerShell glob filtered by `SKILL.md` presence.
2. **Mode install function (`install_mode`):** Read `modes/sdd-workflower.yaml`; backup `~/.bob/settings/custom_modes.yaml` with timestamp; parse with `python3`; replace-or-append `sdd-workflower` slug; write to `.tmp`; validate with `yaml.safe_load`; `os.replace` to real path; restore backup on failure. Skip with WARN if `python3` absent and print manual-merge instructions.
3. **Flags:** Implement `--version <tag>` (query GitHub Releases API, validate tag exists, download tarball to temp dir, copy to destinations), `--help` (print usage), `--dry-run` (print actions without executing), `--clean` (remove stale unordered rule filenames and warn about orphaned skill directories).
4. **Colorized output:** INFO/SUCCESS/WARN/ERROR levels; disable when `NO_COLOR` is set or stdout is not a tty.
5. **Tag validation:** On `--version <tag>`, HTTP 404 or empty release list → `ERROR: tag <tag> not found in GitHub releases`, exit non-zero, no destination files modified. Network failure → abort, destinations unchanged.
6. **Trusted download:** Extract tarball to temp dir before any copy; never `curl … | sh`.
7. Update `docs/INSTALL.md` with mode installation step, new flags, and stale-artifact upgrade note.

**Verification:**
- `bash install.sh --help` prints usage including all four new flags without error.
- `bash install.sh --dry-run` prints all intended actions and exits 0 with no files modified.
- `ls skills/*/SKILL.md | wc -l` matches the number of skills the installer discovers (dynamic discovery parity).
- `install_mode()` function exists in `install.sh` and references `python3` for YAML merge.
- `install.ps1` implements equivalent logic for all four flags.
- `docs/INSTALL.md` documents mode installation step and all new flags.

---

#### T28-14 — Validate installer end-to-end across all documented scenarios

- **Task ID:** `T28-14`
- **Workstream:** I (Redesign Installation and Version Selection)
- **Dependencies:** T28-13
- **Files:** `install.sh`, `install.ps1`, `specs/validation.md` (update with results)
- **Goal:** Validate `install.sh` (and, where feasible in the CI/local environment, `install.ps1`) against every scenario documented in `specs/plan.md` WS-I. Record pass/fail outcomes in `specs/validation.md`.

**Scenarios to validate:**
1. Fresh install (no prior destination directories).
2. Reinstall same version (idempotent; no corruption).
3. Upgrade (newer version replaces older installed files).
4. Downgrade (older version replaces newer installed files).
5. Invalid tag (`--version nonexistent-tag` → error, no destinations modified).
6. Paths with spaces in `$HOME` / destination directory.
7. Missing destination directories (auto-created).
8. Existing unrelated custom modes (preserved after merge).
9. Existing same-slug mode (replaced, not duplicated).
10. Malformed `custom_modes.yaml` (backup restored; error message printed).
11. Interrupted install simulation (`--dry-run` covers intent; note actual interrupt is manual).
12. No-color / noninteractive (`NO_COLOR=1`; stdout not a tty).
13. Dynamic skill discovery (all 17 skills installed; no extra directories copied).
14. `--clean` flag removes unordered rule filenames from destination.

**Verification:**
- All 14 scenarios documented in `specs/validation.md` with pass/fail results.
- `bash install.sh --dry-run` (scenario 12 noninteractive) exits 0.
- `bash install.sh --version nonexistent-tag` exits non-zero and prints `ERROR: tag nonexistent-tag not found in GitHub releases`.
- No destination files are modified by `--dry-run` or invalid-tag runs.

### Workstream K — Refresh Codebase-Status Documentation

---

#### T28-15 — Refresh `docs/` and `README.md` to reflect post-Phase-28 state

- **Task ID:** `T28-15`
- **Workstream:** K (Refresh Codebase-Status Documentation)
- **Dependencies:** T28-01, T28-05, T28-13
- **Files:** `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `specs/constitution.md`, `specs/spec-index.md`
- **Goal:** Update all five files to accurately reflect the post-Phase-28 repository state, as specified in `specs/plan.md` WS-K.

**Changes per file:**

| File | Required changes |
|---|---|
| `README.md` | Prefixed rule file names; `uses_subagents` mention; mode install step; version `1.22.0` |
| `docs/ARCHITECTURE.md` | Rule files table → prefixed names + ordering; agent personas section updated; installer destinations (add mode) |
| `docs/INSTALL.md` | Mode installation step; new flags (`--version`, `--help`, `--dry-run`, `--clean`); stale-artifact upgrade note |
| `specs/constitution.md` | Rule naming convention subsection (from T28-03); `uses_subagents` as required frontmatter field |
| `specs/spec-index.md` | Register any new specs artifacts from Phase 28 |

**Verification:**
- `README.md` mentions prefixed rule file names, `uses_subagents`, mode install step, and version `1.22.0`.
- `docs/ARCHITECTURE.md` rule files table uses prefixed names with ordering description.
- `docs/INSTALL.md` documents mode installation, all four new flags, and stale-artifact upgrade note.
- `specs/constitution.md` includes `uses_subagents` as a required frontmatter field.
- `specs/spec-index.md` registers all Phase 28 new artifacts.

---

### Workstream L — AGENT.md via `/init`

---

#### T28-16 — Generate all six scoped `AGENT.md` files via `/init`

- **Task ID:** `T28-16`
- **Workstream:** L (AGENT.md via `/init`)
- **Dependencies:** None
- **Files:** `AGENT.md` (create), `skills/AGENT.md` (create), `agent_personas/AGENT.md` (create), `rules/AGENT.md` (create), `specs/AGENT.md` (create), `scripts/AGENT.md` (create), `specs/constitution.md` (add governance rule)
- **Goal:** Generate `AGENT.md` at six scopes using the `/init` skill. After generation, review each file against `specs/constitution.md` and record any contradictions as follow-up tasks. Add a governance rule to `specs/constitution.md` §9 requiring `AGENT.md` updates in the same PR as structural changes.

**Scopes and purposes:**

| Scope | Path | Purpose |
|---|---|---|
| Repository root | `./AGENT.md` | Repository identity, key files, entry points, conventions |
| Skills | `./skills/AGENT.md` | `SKILL.md` schema, `validate-skill.sh` checks, reference layout |
| Agent personas | `./agent_personas/AGENT.md` | `.md` extension convention, frontmatter requirements |
| Rules | `./rules/AGENT.md` | Numeric prefix convention, load-order determination |
| Specs | `./specs/AGENT.md` | Document types, rotation policy, frozen vs. active distinction |
| Scripts | `./scripts/AGENT.md` | Shebang, `set -euo pipefail`, exit codes, `--dry-run` requirement |

**Steps:**
1. Invoke the `/init` skill (or equivalent generation procedure) for each of the six scopes.
2. Review each generated file against `specs/constitution.md`; record any contradictions or content that duplicates constitution verbatim as follow-up tasks in `specs/decisions.md`.
3. Confirm no `AGENT.md` file duplicates `specs/constitution.md` content verbatim.
4. Add a governance rule to `specs/constitution.md` §9 requiring `AGENT.md` updates in the same PR as structural changes to their scoped directory.

**Verification:**
- All six `AGENT.md` files exist at their respective paths.
- No `AGENT.md` file duplicates `specs/constitution.md` content verbatim.
- `specs/constitution.md` §9 contains a governance rule requiring `AGENT.md` updates alongside structural changes.
- Any contradictions between generated content and `specs/constitution.md` are recorded as follow-up tasks.

---

### Workstream J — Release Rotation for `1.22.0`

*(Executed last — all other workstreams must be complete)*

---

#### T28-17 — Snapshot Phase 28 and release `v1.22.0`

- **Task ID:** `T28-17`
- **Workstream:** J (Release Rotation for `1.22.0`)
- **Dependencies:** T28-06, T28-09, T28-10, T28-12, T28-14, T28-15, T28-16
- **Files:** `specs/`, `VERSION`, `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md`, `README.md`, `specs/plan.md`
- **Goal:** Snapshot Phase 28 specifications into `specs/phases/phase-28/`, ensure all exit criteria, validation gates, merge readiness checklists, and status fields in the snapshotted/rotated files are marked as Complete (`[x]` / `✅ Complete`), bump repo version to `1.22.0`, run script to sync skill versions, finalize changelog and release notes, update `README.md` and `specs/plan.md`, and push tag `v1.22.0`.

**Steps:**
1. Confirm all Phase 28 exit criteria in `specs/plan.md` are satisfied (run `bash scripts/ci-lint.sh && bash scripts/ci-validate.sh && bash scripts/ci-validate-openers.sh`; all exit 0).
2. Create `specs/phases/phase-28/` and snapshot `plan.md`, `tasks.md`, `validation.md` (and optional `notes.md`).
3. Ensure that across all snapshotted Phase 28 files:
   - All phase exit criteria checkboxes are marked completed (`- [x]`).
   - All validation gates and gate checklist items are marked completed (`[x]`).
   - The merge readiness checklist is marked completed (`- [x]`).
   - Phase status headers and table entries are set to `✅ Complete`.
   - All task statuses in the task index and detailed task specifications are marked as completed (`[x]`).
4. Update root `specs/plan.md` Phase 28 status to `✅ Complete`.
5. Bump `VERSION` file to `1.22.0` and execute `scripts/sync-skill-versions.sh`.
6. Finalize `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` with Phase 28 entries.
7. Update `README.md` to display version `1.22.0` and reflect the post-Phase-28 state.
8. Tag the commit as `v1.22.0` and push to remote.
9. Publish GitHub release for `v1.22.0`.

**Verification:**
- `specs/phases/phase-28/` exists containing `plan.md`, `tasks.md`, `validation.md`, and optionally `notes.md`.
- `grep -r -- "- \[ \]" specs/phases/phase-28/` returns no matches (all checkboxes are `[x]`).
- Root `specs/plan.md` has Phase 28 status marked as `✅ Complete`.
- `cat VERSION` outputs `1.22.0`.
- `README.md` displays version `1.22.0`.
- Git tag `v1.22.0` is successfully published and GitHub release is visible.

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 28**
>
> These rules are codified in [`constitution.md §7.5`](constitution.md) and
> [`§7.6`](constitution.md) and enforced at PR review time (§6.2 checklist):
>
> 1. **Before modifying any `SKILL.md`:** You MUST activate the `skill-creator` skill.
>    Do not write or edit frontmatter or instructions without `skill-creator` active.
> 2. **Before authoring any agent persona (`agent_personas/*.md`):** You MUST activate the
>    `persona-creator` skill. Follow its structured process: identity design, tool selection,
>    output schema, behavioral constraints.
>
> *Violating these rules violates project constitution and will block PR approval.*
