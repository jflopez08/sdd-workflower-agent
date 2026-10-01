# sdd-workflower Agent for Bob — Requirements

## Problem Statement

The `sdd-workflower-agent` repository ships the **sdd-workflower agent for Bob** — a coherent
bundle of a custom mode, a skills collection, and agent personas for subagents — that guides
spec-driven development workflows. Phase 1 addressed metadata completeness and version
synchronization. Phase 2 addresses two new problems:

1. **No install mechanism** — Users who want to use these skills must manually clone the
   repository and copy directories by hand into `~/.bob/skills/`. There is no one-command
   installer and no documented install path.

2. **No CI enforcement** — There are no GitHub Actions workflows to gate pull requests on
   metadata completeness or to automate the release process. The release pipeline relies
   entirely on the `release-publish` skill being invoked correctly by the engineer.

### Phase 1 Problem Statement (retained for context)

1. **Incomplete metadata** — Some skills were missing fields that the `persona-creator` skill
   standard defines as required (e.g. `display_name`, `short_description`, `iconName`,
   `example_prompts`). ✅ Resolved in Phase 1.

2. **Version drift** — The `metadata.version` field in every SKILL.md was hand-set and out of
   sync with git tag releases. ✅ Resolved in Phase 1 via `sync-skill-versions.sh`.

## Users & Personas

### Primary Users

1. **Skill consumers** — Bob users who trigger skills from the `sdd-workflower-agent` package. They
   rely on `display_name`, `short_description`, and `example_prompts` being complete and
   accurate for discoverability and correct skill activation.

2. **Skill authors / maintainers** — Engineers who add or update skills in this repository.
   They need a clear metadata contract to follow and an automated version-sync mechanism so
   they do not have to manually update version fields in every SKILL.md on each release.

3. **Automated release tooling** — The `release-prepare` and `release-publish` skills (and any
   CI/CD scripts) that produce new git tags. These need a reliable hook to propagate the new
   version into all SKILL.md metadata blocks. The end-to-end release pipeline is orchestrated
   by the `sdd-workflower` mode.

## Goals

### Functional Goals

#### Phase 1 Goals (✅ Complete)

1. **Metadata completeness** — Every SKILL.md in this repository must contain all required
   frontmatter fields.

2. **Version synchronization** — Each time a git tag release is created, the `metadata.version`
   field in every SKILL.md is updated to match the new tag.

3. **Audit trail** — A CHANGELOG.md entry is written for each tag.

#### Phase 2 Goals

4. **One-command install** — Any Bob user on macOS, Linux, or Windows can install all skills
   and agents from this repository into their local Bob environment with a single command:
   ```bash
   curl -fsSL https://raw.githubusercontent.com/<org>/sdd-workflower-agent/main/install.sh | bash
   ```
   This copies all skill directories to `~/.bob/skills/<name>/` and all agent YAML files to
   `~/.bob/agents/`.

5. **CI metadata gate** — Every pull request to `main` is automatically checked for metadata
   completeness and YAML validity via a GitHub Actions workflow. Failing PRs cannot be merged.

6. **Automated release pipeline** — The release pipeline (`scripts/ci-release.sh`) automates
   the sequence: version sync → commit → tag → push → GitHub release creation, replacing
   the manual `release-publish` skill workflow for tag-cut operations.

### Non-Functional Goals

1. **Minimal surface area** — The version-sync mechanism should touch only `metadata.version`
   in each SKILL.md; it must not reformat, reorder, or otherwise alter any other frontmatter
   fields.

2. **Idempotency** — Running the install script or version-sync script against the same tag
   twice produces no net change.

3. **Correctness** — All automated changes to SKILL.md files must preserve valid YAML
   frontmatter (the `--- ... ---` delimiters must remain intact and parseable).

4. **Cross-platform install** — The `install.sh` script must work on macOS (zsh/bash) and
   Linux (bash). The `install.ps1` script must work on Windows PowerShell 5.1+.

## Non-Goals

1. **Semantic per-skill versioning** — Each skill does not carry its own independent version
   history. All skills in the repository share the same version, derived from the repository
   git tag.

2. **Automated content rewrites** — Phase 1 audits metadata completeness by hand (agent-assisted)
   and applies targeted patch diffs. There is no general-purpose SKILL.md content generator.

3. **Cross-repository propagation** — Only skills within this repository (`sdd-workflower-agent`) are
   in scope. Skills installed in `~/.bob/skills/` from other repositories are not touched.

4. **Skill eval infrastructure** — Deferred to Phase 3. No eval runner or eval sets are
   produced in Phase 2.

5. **Binary distribution** — The install scripts copy source files (SKILL.md + supporting
   markdown), not compiled binaries. There are no compiled artifacts in this repository.

6. **Registry publishing** — Skills are not submitted to any skill registry or package
   manager in Phase 2.

## Primary User Flows

### Flow 1: Skill metadata audit and patch (Phase 1 — complete)

1. An agent reads each SKILL.md in the repository.
2. It compares the frontmatter against the required metadata schema (from `persona-creator`).
3. For each missing or malformed field it computes the correct value and applies a targeted diff.
4. The patched SKILL.md files are committed.

### Flow 2: Tag-triggered version update (Phase 1 — complete)

1. A maintainer creates a new git tag (e.g. `v1.1.0`) via `release-publish` or the `sdd-workflower` mode release pipeline.
2. The version-sync script reads the VERSION file (or the new tag) to determine the new version.
3. The script updates `metadata.version` in every SKILL.md to the new version string.
4. The updated files are staged and committed as part of the release commit.

### Flow 5: Install skills via one-liner (Phase 2)

1. A Bob user visits the repository README or runs the install command:
   ```bash
   curl -fsSL https://raw.githubusercontent.com/<org>/sdd-workflower-agent/main/install.sh | bash
   ```
2. The script auto-detects the latest GitHub release tag (or uses `$VERSION`).
3. The repository is cloned at that tag into a temporary directory.
4. All skill directories are copied to `~/.bob/skills/<skill-name>/`.
5. All agent YAML files are copied to `~/.bob/agents/`.
6. The script prints a summary of installed skills and their versions.
7. The user can immediately use the skills in Bob without restarting.

### Flow 6: Upgrade skills to a new version (Phase 2)

1. A Bob user re-runs the install command (or sets `VERSION=v1.2.0`).
2. The script overwrites the existing skill directories with the new version.
3. No manual cleanup is required; the install is idempotent.

### Flow 7: CI PR gate enforces metadata completeness (Phase 2)

1. A contributor opens a pull request to `main`.
2. GitHub Actions triggers the `skill-lint` workflow.
3. `scripts/ci-lint.sh` is run against all SKILL.md files.
4. If any required field is missing or YAML is invalid, the check fails and the PR is blocked.
5. The contributor fixes the metadata and pushes; the check passes on re-run.

### Flow 8: Automated release via ci-release.sh (Phase 2)

1. A maintainer runs `./scripts/ci-release.sh 1.2.0` (or equivalent via `release-publish` skill).
2. Preflight checks pass (clean tree, VERSION file matches, tag does not exist).
3. `sync-skill-versions.sh` updates all `metadata.version` fields to `"1.2.0"`.
4. Changes are committed as `chore: sync skill versions to v1.2.0`.
5. Annotated tag `v1.2.0` is created and pushed.
6. GitHub release `v1.2.0` is created with `RELEASE_NOTES.md` as the body.

---

### Flow 3: Skill creation and modification in managed directories (Phase 1 — ongoing)

1. A contributor creates or modifies a SKILL.md in one of the managed skill directories
   (see `constitution.md` §7.5 for the authoritative list).
2. Before making any changes, the contributor **activates the `skill-creator` skill** to
   ensure the frontmatter schema, description quality, and `example_prompts` standards are
   applied correctly.
3. They follow `skill-creator` guidance during authoring or editing.
4. After the change, they run the V-01 metadata completeness check to confirm no required
   fields were inadvertently dropped.
5. For new skills, `metadata.version` is set to `"1.0"` (the initial placeholder) and will
   be overwritten by the version-sync script at the next tag release.

### Flow 4: Agent persona creation for subagent-enhanced skills (Phase 1 — ongoing)

1. A skill author decides to enhance an existing skill to leverage subagents (e.g. to
   reduce main-context token usage or parallelize work across focused agents).
2. Before authoring any agent persona YAML file, the contributor **activates the
   `persona-creator` skill** (`use_skill("persona-creator")`) to ensure identity design,
   system prompt structure, tool selection, output schema, and behavior constraints are
   correctly defined.
3. They follow the `persona-creator` guided workflow: identity design → system prompt →
   tool selection → output schema → behavior constraints.
4. The resulting YAML file is placed in `agents/` at the repository root.
5. The enhancement is treated as a `MINOR` version bump per `constitution.md` §8.1.

---

## Constraints

### Skill Modification Constraint

- **Managed skill directories:** Whenever any file in the skill directories listed in
  `constitution.md` §7.5 is created, modified, or enhanced, the `skill-creator` skill must
  be activated prior to making changes. This applies to agents and human contributors alike.
- **Rationale:** `skill-creator` enforces the metadata schema defined in §1.1 of the
  constitution, preventing drift in `display_name`, `short_description`, `iconName`, and
  `example_prompts` that would otherwise require a future audit pass.

### Agent Persona Constraint

- **Agent persona directory:** Whenever any agent persona YAML file is created or modified
  in `agents/`, the `persona-creator` skill must be activated prior to making changes.
  This applies to agents and human contributors alike.
- **Rationale:** `persona-creator` enforces correct identity design, system prompt structure,
  minimal tool selection, canonical output schema, and behavior constraints — ensuring
  subagent personas introduced by skill enhancements are reliable and consistent.
- **Reference:** `constitution.md` §7.6, `decisions.md` DEC-008.

### Platform Constraints

- **Shell environment**: macOS (zsh) and Linux (bash). Scripts must be POSIX-compatible or
  explicitly target bash 3.2+.
- **Dependencies**: Only tools available in a standard macOS developer environment are permitted
  (`git`, `sed`, `awk`, `grep`, `python3`). No external package managers.
- **YAML parsing**: Frontmatter is delimited by `---` on its own line. Scripts must handle both
  `version: "1.0"` (quoted) and `version: 1.0` (unquoted) formats.

### Operational Constraints

- **Non-destructive edits**: The version-sync script must never truncate a SKILL.md body. It
  only modifies the `version:` line inside the frontmatter block.
- **Dry-run mode**: The version-sync script and release script must support a `--dry-run` flag
  that prints changes without writing them.
- **Install idempotency**: The install scripts must be safe to run multiple times. Re-running
  upgrades skills to the requested version without leaving stale files.
- **No side effects outside target directories**: The install scripts must only write to
  `SKILLS_DIR` and `AGENTS_DIR`. They must not modify shell rc files or system paths.

## Success Criteria

### Phase 1 Success Criteria (✅ Complete)

1. **Metadata completeness**: Running a metadata audit against all SKILL.md files produces zero
   missing-field findings.
2. **Version sync correctness**: After the version-sync script runs for tag `v1.1.0`, every
   SKILL.md has `metadata.version: "1.1.0"` in its frontmatter.
3. **YAML validity**: All modified SKILL.md files parse as valid YAML frontmatter.
4. **No content corruption**: The body of every SKILL.md is byte-for-byte identical after a
   version-only sync.
5. **Idempotency**: Running the script twice in a row produces no second commit.

### Phase 2 Success Criteria

6. **Install works on macOS/Linux**: Running `bash install.sh` installs all 17 skill directories
   to `~/.bob/skills/` and any agents to `~/.bob/agents/` without error.
7. **Install works on Windows**: Running `install.ps1` installs all 17 skill directories to
   `$HOME\.bob\skills\` and any agents to `$HOME\.bob\agents\` without error.
8. **CI lint gate blocks bad PRs**: A PR that introduces a SKILL.md missing a required field
   fails the `skill-lint` GitHub Actions check.
9. **ci-release.sh dry-run succeeds**: `DRY_RUN=true ./scripts/ci-release.sh 1.2.0` exits 0.
10. **Release tag v1.2.0 published**: After Phase 2, git tag `v1.2.0` exists and all SKILL.md
    files carry `metadata.version: "1.2.0"`.

## Open Questions

- [ ] Should `install.sh` also verify that `~/.bob/` exists and warn if it does not (indicating
  Bob is not installed)? **Decision pending — see DEC-009.**
- [ ] Should the `release.yml` workflow also update the `install.sh` default `REPO` variable
  automatically, or should that be a one-time setup? **Assumed one-time setup for Phase 2.**

### Resolved Questions (Phase 1)

- ✅ `metadata.version` uses three-part semver `"1.1.0"` — see DEC-001.
- ✅ Version-sync is triggered explicitly by the release skill — see DEC-002.
- ✅ No skills opt out of repository-wide version sync.

## Version History

- **Phase 1 baseline** (initial): Requirements drafted for skill metadata audit and version sync.
- **Phase 1 amendment**: Added Flows 3 and 4; added Skill Modification and Agent Persona
  Constraints.
- **Phase 2 baseline**: Rewrote Problem Statement, added Goals 4–6, added Flows 5–8, updated
  Non-Goals, added Phase 2 Success Criteria, updated Constraints.
