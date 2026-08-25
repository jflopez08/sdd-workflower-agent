# SDD Workflow Skills — Requirements

## Problem Statement

The `sdd-workflow` repository ships a suite of Bob skills (SKILL.md files) that guide
spec-driven development workflows. Currently several skills have inconsistent or missing
frontmatter metadata fields, and no mechanism exists to keep the `metadata.version` field
in each SKILL.md synchronized with the repository's git tag releases.

Two concrete problems exist:

1. **Incomplete metadata** — Some skills are missing fields that the `persona-creator` skill
   standard defines as required (e.g. `display_name`, `short_description`, `iconName`,
   `example_prompts`). This causes inconsistent behavior in skill discovery, rendering, and
   triggering.

2. **Version drift** — The `metadata.version` field in every SKILL.md is hand-set and quickly
   falls out of sync with git tag releases. There is no automated mechanism to update it when
   a new version is tagged.

## Users & Personas

### Primary Users

1. **Skill consumers** — Bob users who trigger skills from the `sdd-workflow` package. They
   rely on `display_name`, `short_description`, and `example_prompts` being complete and
   accurate for discoverability and correct skill activation.

2. **Skill authors / maintainers** — Engineers who add or update skills in this repository.
   They need a clear metadata contract to follow and an automated version-sync mechanism so
   they do not have to manually update version fields in every SKILL.md on each release.

3. **Automated release tooling** — The `release-prepare`, `release-publish`, and `release-run`
   skills (and any CI/CD scripts) that produce new git tags. These need a reliable hook to
   propagate the new version into all SKILL.md metadata blocks.

## Goals

### Functional Goals

1. **Metadata completeness** — Every SKILL.md in this repository must contain all required
   frontmatter fields as defined by the skill metadata standard (`persona-creator` reference):
   `name`, `description`, `metadata.author`, `metadata.version`, `metadata.display_name`,
   `metadata.short_description`, `metadata.iconName`, `metadata.example_prompts`.

2. **Version synchronization** — Each time a git tag release is created, the `metadata.version`
   field in every SKILL.md is updated to match the new tag. The version is stored without the
   `v` prefix to match the existing pattern (e.g. `"1.0.0"`).

3. **Audit trail** — A CHANGELOG.md entry is written for each tag that records which skill
   versions changed.

### Non-Functional Goals

1. **Minimal surface area** — The version-sync mechanism should touch only `metadata.version`
   in each SKILL.md; it must not reformat, reorder, or otherwise alter any other frontmatter
   fields.

2. **Idempotency** — Running the version-sync script against the same tag twice produces no
   net change.

3. **Correctness** — All automated changes to SKILL.md files must preserve valid YAML
   frontmatter (the `--- ... ---` delimiters must remain intact and parseable).

## Non-Goals

1. **Semantic per-skill versioning** — Each skill does not carry its own independent version
   history. All skills in the repository share the same version, derived from the repository
   git tag.

2. **Automated content rewrites** — Phase 1 audits metadata completeness by hand (agent-assisted)
   and applies targeted patch diffs. There is no general-purpose SKILL.md content generator.

3. **CI/CD pipeline setup** — The version-sync script is written and tested locally. Wiring it
   into GitHub Actions CI is a future phase concern.

4. **Cross-repository propagation** — Only skills within this repository (`sdd-workflow`) are
   in scope. Skills installed in `~/.bob/skills/` from other repositories are not touched.

## Primary User Flows

### Flow 1: Skill metadata audit and patch

1. An agent reads each SKILL.md in the repository.
2. It compares the frontmatter against the required metadata schema (from `persona-creator`).
3. For each missing or malformed field it computes the correct value and applies a targeted diff.
4. The patched SKILL.md files are committed.

### Flow 2: Tag-triggered version update

1. A maintainer creates a new git tag (e.g. `v1.1.0`) via `release-publish` or `release-run`.
2. The version-sync script reads the VERSION file (or the new tag) to determine the new version.
3. The script updates `metadata.version` in every SKILL.md to the new version string.
4. The updated files are staged and committed as part of the release commit.

### Flow 3: Skill creation and modification in managed directories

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

### Flow 4: Agent persona creation for subagent-enhanced skills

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
- **Dry-run mode**: The script must support a `--dry-run` flag that prints changes without
  writing them.

## Success Criteria

1. **Metadata completeness**: Running a metadata audit against all SKILL.md files in the
   repository produces zero missing-field findings.
2. **Version sync correctness**: After the version-sync script runs for tag `v1.1.0`, every
   SKILL.md has `metadata.version: "1.1.0"` (or `"1.1.0"` unquoted) in its frontmatter.
3. **YAML validity**: All modified SKILL.md files parse as valid YAML frontmatter (verified by
   `python3 -c "import yaml; yaml.safe_load(open(f).read().split('---')[1])"`).
4. **No content corruption**: The body of every SKILL.md is byte-for-byte identical after a
   version-only sync (only the `version:` value line differs).
5. **Idempotency**: Running the script twice in a row produces no second commit (no git diff).

## Open Questions

- [ ] Should `metadata.version` use the semver form `"1.1.0"` or the short form `"1.1"`? Current
  skills use short form (`"1.0"`). Version file uses `1.0.0`. **Decision pending — see DEC-001.**
- [ ] Should the version-sync script be triggered as a git pre-tag hook, a post-tag hook, or
  manually by the release skills? **Decision pending — see DEC-002.**
- [ ] Are there any skills that should opt out of repository-wide version sync (e.g., skills
  with their own independent release cadence)? **Assumed no for Phase 1.**

## Version History

- **Phase 1 baseline** (initial): Requirements drafted for skill metadata audit and version sync.
- **Phase 1 amendment**: Added Flow 3 (skill creation and modification in managed directories)
  and the Skill Modification Constraint mandating `skill-creator` consultation per
  `constitution.md` §7.5.
- **Phase 1 amendment**: Added Flow 4 (agent persona creation for subagent-enhanced skills)
  and the Agent Persona Constraint mandating `persona-creator` consultation per
  `constitution.md` §7.6 and `decisions.md` DEC-008.
