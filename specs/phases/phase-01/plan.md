# SDD Workflow Skills — Multi-Phase Roadmap

## Roadmap Overview

| Phase | Title | Status | Version Range |
|-------|-------|--------|---------------|
| Phase 1 | Skill Metadata Audit & Version Automation | ✅ Complete | v1.0.0 → v1.1.0 |

### Phase Dependencies

N/A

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

## Phase 1 — Skill Metadata Audit & Version Automation

**Target Release:** v1.1.0
**Status:** ✅ Complete 
**Depends On:** —

### Objectives

1. Audit all SKILL.md files in the repository against the required metadata schema.
2. Patch any missing or malformed metadata fields to bring every skill into compliance.
3. Write and validate `scripts/sync-skill-versions.sh` — the version-sync script.
4. Integrate the sync script call into the `release-publish` skill workflow.
5. Set the initial `metadata.version` for all skills to the current repository VERSION.

### Deliverables

#### Workstream A — Metadata Audit & Patch

- Read each SKILL.md and compare against required schema from `persona-creator`.
- Produce a findings table (see `tasks.md` T1-01).
- Apply targeted `apply_diff` patches for each missing field (T1-02 through T1-12, one per skill).
- Commit: `feat(skills): complete metadata audit and fill missing frontmatter fields`.

#### Workstream B — Version Sync Script

- Write `scripts/sync-skill-versions.sh` with `--dry-run` support (T1-13).
- Run the script in dry-run mode; verify output lists all skills (T1-14).
- Run the script live; verify all `metadata.version` fields updated (T1-15).
- Add YAML validity check post-patch (T1-16).
- Commit: `feat(scripts): add sync-skill-versions.sh for tag-triggered version sync`.

#### Workstream C — Release Integration

- Update `release-publish/SKILL.md` to call `sync-skill-versions.sh` after VERSION is written
  and before the git tag is pushed (T1-17).
- Update `release-run/SKILL.md` to reflect the sync step in its pipeline description (T1-18).
- Commit: `feat(release): integrate skill version sync into release-publish workflow`.

#### Workstream D — SDD Docs

- Write the full SDD spec suite in `specs/` (this document and its siblings) (T1-19).
- Commit: `docs(specs): initialize Phase 1 SDD documentation`.

### Non-Goals for Phase 1

- CI/CD wiring (GitHub Actions workflow) — deferred to Phase 2.
- Per-skill independent versioning — all skills share the repository version.
- Automated content generation for SKILL.md bodies — only frontmatter metadata is patched.
- Skill eval infrastructure — deferred to Phase 2.

### Dependencies

- `persona-creator/SKILL.md` at `~/.bob/skills/persona-creator/SKILL.md` — source of truth
  for required metadata schema.
- `VERSION` file at repository root — source of truth for the current version.
- `release-publish/SKILL.md` — must be updated to call the sync script.

### Script Cross-Platform Portability

The `sync-skill-versions.sh` script must run on both macOS (`sed -i ''`) and GNU Linux
(`sed -i`). The recommended approach is to use `python3` for the in-place substitution, which
is portable and avoids `sed` flag differences:

```python
import re, sys

def patch_version(filepath, new_version):
    with open(filepath) as f:
        content = f.read()
    # Only patch inside first ---...--- block
    parts = content.split('---', 2)
    if len(parts) < 3:
        return False
    frontmatter = re.sub(
        r'(version:\s*)["\']?[\d.]+["\']?',
        f'\\1"{new_version}"',
        parts[1]
    )
    patched = '---' + frontmatter + '---' + parts[2]
    with open(filepath, 'w') as f:
        f.write(patched)
    return True
```

### SKILL.md Frontmatter Parsing

The frontmatter is the content between the first `---` and the second `---` (lines 1 and N).
The body follows after the second `---`. Scripts must split on `---` as a standalone line
(regex: `^---$` in multiline mode) rather than any occurrence of `---`.

### Version Format Decision

See `specs/decisions.md` DEC-001 for the decision on version format (`"1.0"` vs `"1.0.0"`).
The outcome of Phase 1 determines the canonical format going forward.

### Exit Criteria

- [x] All SKILL.md files pass metadata completeness audit (zero missing required fields).
- [x] `scripts/sync-skill-versions.sh --dry-run` lists all skill files without error.
- [x] `scripts/sync-skill-versions.sh` (live) updates all `metadata.version` fields to the
      current VERSION value.
- [x] All modified SKILL.md files parse as valid YAML frontmatter.
- [x] `release-publish/SKILL.md` references the sync script in its pipeline steps.
- [x] `specs/` documents are committed and complete.
- [x] Git tag `v1.1.0` created and pushed; all SKILL.md files carry `metadata.version: "1.1.0"`;
      GitHub release `v1.1.0` published.

---