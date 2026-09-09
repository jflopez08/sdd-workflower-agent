# SDD Workflow Skills — Multi-Phase Roadmap

## Roadmap Overview

| Phase | Title | Status | Version Range |
|-------|-------|--------|---------------|
| Phase 1 | Skill Metadata Audit & Version Automation | ✅ Complete | v1.0.0 → v1.1.0 |
| Phase 2 | CI/CD Integration, Install Scripts & Skill Distribution | ✅ Complete | v1.1.0 → v1.2.0 |
| Phase 3 | Script Modernization & Skill Enhancement | ✅ Complete | v1.2.0 → v1.3.0 |
| Phase 4 | Eval Infrastructure & Skill Quality Validation | ✅ Complete | v1.3.0 → v1.4.0 |
| Phase 5 | New Skills, Subagent Personas & Workflow Completion | ✅ Complete | v1.4.0 → v1.5.0 |
| Phase 6 | Release Skill Enhancement & Script Templates | ✅ Complete | v1.5.0 → v1.6.0 |

### Phase Dependencies

- Phase 2 depends on Phase 1: the version-sync script must be proven correct locally before
  being wired into GitHub Actions.
- Phase 3 depends on Phase 2: the CI/CD scripts and install scripts must be complete before
  the script modernization workstream refactors them.
- Phase 4 depends on Phase 3: skill SKILL.md enhancements must be complete before eval sets
  can be written against the stabilized content.
- Phase 5 depends on Phase 4: new skills must pass the eval infrastructure before shipping.
- Phase 6 depends on Phase 5: new skills, agent personas, and workflows must pass the eval infrastructure before enhancing the release skills.

---

## Architecture Overview

### System Components

```
sdd-workflow/
├── SKILL.md files          # One per skill directory; frontmatter = metadata contract
├── VERSION                 # Single source of version truth ("1.0.0", no v prefix)
├── CHANGELOG.md            # Keep a Changelog format; updated per release
├── agents/                 # Agent persona YAML files for subagent-enhanced skills
│                           # (use persona-creator skill before authoring — see §7.6)
├── scripts/
│   ├── sync-skill-versions.sh   # [Phase 1] Updates metadata.version in all SKILL.md files
│   ├── ci-lint.sh               # [Phase 2] Metadata completeness + YAML validity lint gate
│   └── ci-release.sh            # [Phase 2] Full release pipeline (tag → sync → push → GH release)
├── install.sh              # [Phase 2] macOS/Linux skill + agent installer
├── install.ps1             # [Phase 2] Windows skill + agent installer
├── docs/
│   └── INSTALL.md          # [Phase 2] Installation guide
├── .github/
│   └── workflows/
│       ├── skill-lint.yml  # [Phase 2] PR gate: metadata lint on every PR
│       └── release.yml     # [Phase 2] Release gate: version sync + GH release on tag push
└── specs/                  # SDD specification documents (this folder)
```

### Component Responsibilities

| Component | Responsibility |
|-----------|----------------|
| `SKILL.md` frontmatter | Declares skill identity, metadata, and trigger patterns |
| `VERSION` file | Single version source of truth for the repository |
| `sync-skill-versions.sh` | Reads VERSION, patches `metadata.version` in every SKILL.md |
| `ci-lint.sh` | Validates metadata completeness + YAML validity; called from CI and locally |
| `ci-release.sh` | Full release pipeline: preflight → sync → tag → push → GitHub release |
| `install.sh` | Installs all skills into `~/.bob/skills/` and agents into `~/.bob/agents/` |
| `install.ps1` | Windows equivalent of `install.sh` |
| `release-prepare` skill | Analyzes git log, proposes version bump, writes RELEASE_NOTES.md |
| `release-publish` skill | Tags the repo, runs build/release scripts |
| `release-run` skill | Orchestrates prepare → review → publish end-to-end |
| `agents/` directory | Holds persona YAML files for skills that use subagents; governed by DEC-008 |

### Data Flow

```
git tag vX.Y.Z
     │
     ▼
release-publish / ci-release.sh runs sync-skill-versions.sh
     │
     ▼
VERSION file read  →  version string extracted
     │
     ▼
Each SKILL.md  →  metadata.version: "X.Y.Z"  (patch-in-place)
     │
     ▼
git commit "chore: sync skill versions to vX.Y.Z"
     │
     ▼
GitHub Actions release.yml uploads GitHub Release (tag-triggered)

━━━━ Install flow ━━━━

User: curl -fsSL .../install.sh | bash
     │
     ▼
Script fetches latest GitHub release tag (or uses $VERSION env var)
     │
     ▼
Clones repository at that tag (or downloads source tarball)
     │
     ▼
Copies skill dirs  →  ~/.bob/skills/<skill-name>/
Copies agents/     →  ~/.bob/agents/
     │
     ▼
Prints confirmation + list of installed skills
```

---

## Data Model

### Entities

#### SKILL.md Frontmatter (required fields)

```yaml
---
name: <kebab-case>               # Unique skill identifier
description: >-                  # One+ sentence; trigger phrases included
  ...
metadata:
  author: <string>               # e.g. "Product Excellence Office"
  version: "<semver>"            # e.g. "1.0.0" — synced by release script
  display_name: <string>         # Human-readable title
  short_description: <string>    # One sentence shown in skill list UI
  iconName: <string>             # Icon identifier (e.g. "notebook", "tools")
  example_prompts:               # 3-5 example invocations
    - "..."
---
```

Optional metadata fields (allowed, not required):
- `argument-hint`: Short hint shown in command palette (e.g. `"[version, e.g. v1.9.0]"`)
- `user-invocable`: Boolean (default true)
- `disable-model-invocation`: Boolean (default false)

#### VERSION File

Plain text, single line, no `v` prefix. Example: `1.0.0`

### Invariants

- `metadata.version` in every SKILL.md must always equal the content of the `VERSION` file
  after a release commit.
- The `---` YAML frontmatter delimiters must always appear on their own lines (no trailing
  content on the same line as `---`).
- `name` must be kebab-case and match the containing directory name.

### Data Lifecycle

1. **Initial authoring**: `metadata.version` is set to `"1.0"` (placeholder) by the author.
2. **First release commit**: `sync-skill-versions.sh` overwrites placeholder with
   authoritative version from VERSION file.
3. **Subsequent releases**: Script applies in-place patch; only the version value changes.

---

## Interfaces & API Contracts

### `scripts/sync-skill-versions.sh` Interface

```bash
# Usage
./scripts/sync-skill-versions.sh [--dry-run]

# Exit codes
0   All SKILL.md files updated (or already up-to-date)
1   VERSION file not found
2   At least one SKILL.md produced invalid YAML after patching

# Dry-run output format
[DRY RUN] Would update: git-workflows/SKILL.md  1.0 -> 1.1.0
```

### SKILL.md Metadata Audit Output

The Phase 1 metadata audit (agent-assisted) produces findings in this format for each file:

```
FILE: <skill-dir>/SKILL.md
  MISSING: metadata.iconName
  MISSING: metadata.example_prompts
  MALFORMED: description (too short, no trigger phrases)
  OK: name, author, version, display_name, short_description
```

### Error Responses

| Condition | Script Behavior |
|-----------|-----------------|
| VERSION file missing | Print error, exit 1 |
| SKILL.md has no frontmatter | Print warning, skip file, continue |
| Post-patch YAML invalid | Print error with file path, exit 2 |
| version: line not found | Print warning, append version line after last metadata field |

---

## Failure Modes & Resilience

### Script Idempotency

The `sync-skill-versions.sh` script must be safe to run multiple times. If the version in
SKILL.md already matches VERSION, the file is not written (no git diff). This is verified
by comparing the `version:` value before and after substitution.

### Partial Failure Handling

If patching fails for one SKILL.md (e.g. invalid YAML produced), the script prints an error
and exits with code 2. It does not roll back already-written files — the caller (release
pipeline) is responsible for running `git checkout -- .` if the release should be aborted.

### Dry-Run Safety

The `--dry-run` flag makes the script completely read-only. It prints what would change but
writes nothing. This allows safe preview before a release commit.

---

## Security & Privacy

### Sensitive Data Handling

- No credentials, tokens, or API keys appear in any SKILL.md file or in the version-sync script.
- The VERSION file contains only a semver string.

### Logging Rules

- The script prints one line per modified file to stdout.
- Errors print to stderr.
- No file contents are printed to stdout (only file paths and version values).

---

## Observability

### Script Logging

```
Syncing skill versions to 1.1.0...
  Updated: git-workflows/SKILL.md
  Skipped (already 1.1.0): sdd-docs/SKILL.md
Done. 11 updated, 1 skipped.
```

### Validation

After every release commit, the CI/CD pipeline (Phase 2) or the release engineer manually
verifies that all SKILL.md files have the correct `metadata.version` using:

```bash
grep -r 'version:' */SKILL.md | grep -v '1.1.0'
# Should produce no output
```

> **pyyaml / virtual environment requirement:** `pyyaml` is not installed by default on
> macOS or many Linux distributions. All YAML validation commands that import `yaml` must
> use a virtual environment:
> ```bash
> VENV_DIR=$(mktemp -d)
> python3 -m venv "$VENV_DIR"
> "$VENV_DIR/bin/pip" install --quiet pyyaml
> # Use "$VENV_DIR/bin/python3" for any "import yaml" commands.
> rm -rf "$VENV_DIR"
> ```
> The `sync-skill-versions.sh` script itself does not import `yaml` — it uses pure regex
> patching — so it does **not** require this virtual environment.

---

## Risks & Tradeoffs

### Technical Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-01 | `sed` behavior differs between macOS and GNU | M | M | Use `sed -i ''` (macOS) with fallback `sed -i` (Linux); or use `python3` for in-place edit |
| R-02 | SKILL.md body accidentally truncated by script | H | L | Script only modifies the `version:` line inside `---` delimiters; validate post-patch with `python3 yaml.safe_load` |
| R-03 | New skills added after Phase 1 audit miss metadata fields | M | M | Add lint check in Phase 2 CI gate |
| R-04 | `version:` appears in SKILL.md body (not just frontmatter) | L | L | Script only operates within first `---...---` block |

### Operational Risks

| ID | Risk | Mitigation |
|----|------|------------|
| R-05 | Release engineer forgets to run sync script | Integrate sync call into `release-publish` skill (Phase 1 exit criteria) |
| R-06 | VERSION file diverges from latest git tag | `release-publish` writes VERSION before tagging; enforced by script |

---

## Phase 6 — Release Skill Enhancement & Script Templates

**Target Release:** v1.6.0
**Status:** ✅ Complete 
**Depends On:** Phase 5 complete (v1.5.0 released)

### Objectives

1. **Enhance the three release skills** (`release-prepare`, `release-publish`, `release-run`)
   with `references/` companion documents that catalog the actual scripts in `scripts/`
   and provide authoritative, language-agnostic guidance for adapting the release workflow
   to different project types (skill repos, Go binaries, Node.js, Python, docs-only).
2. **Make the skills dynamically adaptive** — each skill's SKILL.md is updated to consult
   its `references/` files at runtime so the workflow adjusts based on detected project
   signals rather than assuming a single pipeline.
3. **Add generic install script template references** — produce `references/install-script-guide.md`
   for `release-publish` documenting `install.sh` and `install.ps1` as parameterizable templates
   that work across binary projects, skill repos, and markdown-document codebases. Both scripts
   must always be placed at the repository root. The reference teaches the publish skill how to
   detect whether the project has install scripts and what guidance to give the user post-release.

### Deliverables

#### Workstream A — `release-prepare` Enhancement

- `release-prepare/references/script-reference.md` — catalog of all scripts in `scripts/`
  with interface, environment variables, exit codes, and the correct execution order
- `release-prepare/references/project-detection.md` — detection algorithm for determining
  project type (skill-repo, Go binary, Node.js, Python, docs-only, unknown); adaptation
  table per type; version file priority rules
- Update `release-prepare/SKILL.md` — rewrite Step 0 to use the detection algorithm from
  `references/project-detection.md`; add a `## References` section linking both companion files

#### Workstream B — `release-publish` Enhancement

- `release-publish/references/script-reference.md` — execution path decision tree
  (release.sh path vs. manual path); per-script interface for all scripts used during
  publish; corrected cleanup.sh description (this repo has no `dist/`/`release/` removal);
  project-type adaptation table for publish steps
- `release-publish/references/install-script-guide.md` — generic template reference for
  `install.sh` (bash, macOS/Linux) and `install.ps1` (PowerShell, Windows); documents the
  configurable variables (`REPO`, `GH_HOST`, `VERSION`, `INSTALL_DIR`/`SKILLS_DIR`/`AGENTS_DIR`,
  auth token), the two canonical patterns (binary installer vs. skill/file installer), placement
  rule (always at repository root), and per-project-type adaptation guidance
- Update `release-publish/SKILL.md` — fix stale Path B description (remove Go-only
  assumptions); add project-type adaptive table; add install script awareness section that
  detects `install.sh`/`install.ps1` at root and provides post-release guidance; add
  `## References` section

#### Workstream C — `release-run` Enhancement

- `release-run/references/script-reference.md` — orchestration model diagram; Phase 0
  detection check commands (now including `install.sh`/`install.ps1` presence at root);
  subagent context template with project-type fields; script quick-reference table
- Update `release-run/SKILL.md` — update Phase 0 to capture project type and pass it
  via structured context to both subagents; include `install.sh`/`install.ps1` presence
  in detected context; add `## References` section

#### Workstream D — SDD Docs Phase 6

- Update `specs/plan.md` with Phase 6 section (this entry)
- Update `specs/tasks.md` with Phase 6 task list
- Update `specs/validation.md` with Phase 6 validation gates
- Update `specs/spec-index.md` with SPEC-035, SPEC-036, SPEC-037

### Non-Goals for Phase 6

- No new skills authored in Phase 6.
- No changes to any existing `scripts/` files or existing `install.sh`/`install.ps1` — reference
  docs describe them as templates to be adapted, not modified.
- No eval sets for the release skills (not in scope for this phase).

### Dependencies

- Phase 5 complete (v1.5.0 released).
- The three release skills (`release-prepare`, `release-publish`, `release-run`) are
  in their current v1.5.0 state (no prior rewrites needed).
- `external-references/install.sh` and `external-references/install.ps1` serve as the
  canonical template source for the install script guide.

### Exit Criteria

- [x] `release-prepare/references/script-reference.md` exists and accurately documents all scripts in `scripts/`.
- [x] `release-prepare/references/project-detection.md` exists with detection algorithm and per-type adaptation table.
- [x] `release-prepare/SKILL.md` Step 0 references `references/project-detection.md` and adapts the workflow per detected type.
- [x] `release-publish/references/script-reference.md` exists with corrected cleanup.sh description (no `dist/` removal for this repo).
- [x] `release-publish/references/install-script-guide.md` exists and documents both `install.sh` and `install.ps1` with configurable variables and the two canonical installer patterns.
- [x] `release-publish/SKILL.md` detects `install.sh`/`install.ps1` at root and provides post-release guidance.
- [x] `release-publish/SKILL.md` Path B updated to be language-agnostic (not Go-only).
- [x] `release-run/references/script-reference.md` includes `install.sh`/`install.ps1` presence in Phase 0 detection.
- [x] `release-run/SKILL.md` Phase 0 captures project type and passes it to both subagents.
- [x] All three updated SKILL.md files remain ≤ 500 lines and pass `scripts/ci-validate.sh`.
- [x] Git tag `v1.6.0` created and pushed; GitHub release published.

---
