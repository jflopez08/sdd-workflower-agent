#### Objective

Plan **Phase 28**, targeting Git tag **1.22.0**, by updating only:
- `@specs/plan.md`
- Any other files within `@specs/` that must be updated to remain consistent with the plan

This request is for **planning only**. Do not implement any of the changes described below.

## Roadmap Planning Rules

Organize the Phase 28 plan by coherent workstreams. Within each workstream, define prefixed goals such as **A1**, **A2**, **B1**, and **B2**. Do not organize the plan as a flat list of the goals supplied in this prompt.

The plan must be dependency ordered, independently verifiable, and explicit about future implementation targets, validation evidence, migration concerns, rollback considerations, and release readiness. References to files outside `@specs/` describe future implementation work only.

## Phase Context

### Current State

Before defining the Phase 28 implementation plan, inspect and document the repository state relevant to this phase, including:
- The current Git tag, version, release, and phase references
- `README.md`
- All applicable files under `@specs/`
- All applicable files under `@docs/`
- Every file under `@rules/`, including the current load order and all references to rule filenames
- Every skill directory and `SKILL.md` under `@skills/`
- Every existing skill `README.md`, plus each skill directory that is missing one
- `@skills/sdd-docs/README.md` as the reference implementation for new skill quick-reference files
- Every file under `@agent_personas/`
- `@modes/sdd-workflower.yaml`, including `roleDefinition` and the `STRUCTURED SDD WORKFLOWS` portion of `customInstructions`
- `@external-references/custom_modes.yaml`, read completely and treated as a read-only structural reference
- `install.sh` and `install.ps1`, including existing flags, help output, version selection, download behavior, destination handling, update behavior, color handling, error handling, and YAML-editing behavior
- Tests, fixtures, schemas, scripts, CI workflows, examples, templates, release metadata, and documentation that cover or refer to installation, upgrades, downgrades, modes, rules, skills, or agent personas
- Prior phases on which Phase 28 depends, especially changes introduced for the rules directory, mode structure, personas, skills, documentation, and release `1.21.x`

Verify rather than assume:
- The complete ordered inventory of rule files
- The actual rule-loading mechanism and whether ordering is lexical, explicit, or schema-controlled
- Whether rule filenames are referenced by exact path anywhere in the repository
- Whether examples, tests, or documentation assume unnumbered rule filenames
- The exact list of skills and which lack `README.md`
- The exact `Companion Skills` subsection structure in each `SKILL.md`, including variations in heading level, table columns, plain text, links, aliases, malformed links, and absent sections
- Whether any companion-skill links appear outside the intended subsection and should remain unchanged
- The exact inventory, names, filenames, roles, and expected invocation names of agent personas
- The current structure used for `SDD LIFECYCLE SKILLS` in the mode file and the analogous structure appropriate for `SDD LIFECYCLE AGENT PERSONAS`
- Every instruction related to spawning subagents and whether the required opener is already present or conflicts with another convention
- The precise top-level structure of `@modes/sdd-workflower.yaml` and each mode entry in `@external-references/custom_modes.yaml`
- Whether `custom_modes.yaml` can contain multiple modes and how mode identity is determined, especially by slug
- Whether the target environments reliably provide a YAML-aware runtime or parser
- Current installation destinations and whether the scripts preserve, overwrite, merge, append, or delete existing user content
- The repository and release URL conventions required to install the latest version or a particular Git tag
- The behavior expected when a requested tag does not exist, assets are missing, installation is interrupted, or an installed version is newer or older
- The current status of the codebase and where that status is documented

Record assumptions, uncertainties, conflicts, and repository-state discrepancies in the plan. Do not convert assumptions into implementation requirements without evidence or an explicit decision task.

## Planned Phase

### Phase 28 — Ordered Packaging, Persona-Aware Workflows, and Versioned Installation

#### Release Target

- Git tag: `1.22.0`
- The plan must distinguish the repository's verified current version from the future `1.22.0` release state.
- Do not create the tag or present `1.22.0` as released during planning.

#### Objectives

Plan a cohesive release that:
- Makes rule load order explicit through numbered filenames
- Documents the rule naming and ordering convention in specifications and user documentation
- Normalizes companion-skill references to plain skill names in every applicable `SKILL.md`
- Gives every skill a concise, consistent `README.md`
- Documents lifecycle agent personas and a mandatory subagent opener in the SDD Workflower mode
- Installs skills, agent personas, rules, and the SDD Workflower mode into Bob's supported user paths on Linux, macOS, and Windows
- Supports latest, upgrade, downgrade, and explicit Git-tag installation flows
- Safely merges or replaces the SDD Workflower mode entry in `custom_modes.yaml` without corrupting YAML or duplicating the mode slug
- Provides polished, detailed, colorized script output with non-color fallbacks
- Updates repository status documentation and prepares release `1.22.0` without performing release operations during planning

#### Deliverables

The Phase 28 plan must cover these future implementation deliverables:
- Number-prefixed rule filenames and updated references
- Rule-order convention documented in `@specs/` and `@docs/`
- Plain-name companion-skill references in applicable `SKILL.md` files
- A `README.md` in every skill directory that currently lacks one
- A new `SDD LIFECYCLE AGENT PERSONAS` section in `roleDefinition`
- Updated structured workflow instructions requiring the exact subagent opener
- Cross-platform installers for all four artifact types
- Safe YAML-aware installation or replacement of the `sdd-workflower` mode
- Latest and explicit-tag install, upgrade, and downgrade procedures
- Help menus, validation, error reporting, colorized UX, and noninteractive behavior where appropriate
- Installation tests and release validation evidence
- Updated `README.md`, `@docs/`, applicable `@specs/`, and release metadata
- Git tag `1.22.0`, created only after implementation, validation, and release readiness are complete

### Workstream A — Repository Discovery and Release Baseline

#### Purpose

Establish the authoritative repository state and decisions needed by all other workstreams before filenames, content, installers, or release references change.

#### Goals

- **A1 — Inventory Phase 28 surfaces and references.** Identify exact files, schemas, conventions, generated content, and cross-references that may be affected.
- **A2 — Establish authoritative artifact identities and version semantics.** Define how rules, skills, personas, and the mode are identified across source, packaged release, and installed state.
- **A3 — Define release-state wording.** Separate current status, Phase 28 in-progress status, release-candidate status, and released `1.22.0` wording.

For each goal, identify purpose, dependencies, expected implementation scope, affected files, validation requirements, risks, and unresolved decisions.

#### Scope

Include repository inspection, reference searches, schema discovery, current-version discovery, prior-phase dependency review, and classification of future changes. Exclude implementation, file renames, installer execution against user homes, remote operations, and tag creation.

#### Dependencies

This workstream has no Phase 28 implementation dependency and must precede workstreams that rely on exact inventories or schemas.

#### Ordered Tasks

Plan tasks to:
1. Inspect the complete repository tree and relevant file contents.
2. Search for rule filenames, skill names, persona names, mode slugs, install destinations, versions, and release status.
3. Classify authoritative sources, generated artifacts, external references, and historical examples.
4. Record decisions required before renaming, installation merging, or release updates.
5. Produce a traceability matrix from each user goal to future implementation and validation targets.

For every task, identify prerequisites, blockers, parallel opportunities, outputs, and completion criteria.

#### Expected Deliverables

- Repository-state inventory
- Reference and impact matrix
- Version/status baseline
- Decision register
- Phase 28 traceability map

#### Acceptance Criteria

- Every impacted artifact type has an authoritative inventory.
- Exact current versions and release-status locations are documented.
- Generated and read-only files are distinguished from editable sources.
- No implementation change is performed.

#### Validation Steps

Include repository-wide searches, path existence checks, duplicate-name checks, schema discovery, current-version comparison, and a second-pass consistency review.

#### Documentation Updates

Plan future updates only where discovery shows that repository structure, status, version semantics, or installation behavior must be explained.

#### Risks and Migration Considerations

Address incomplete inventories, hidden references, generated files, stale historical examples, ambiguous version sources, and implementation based on assumptions.

#### Expected Affected Files or File Groups

- Inspect: entire repository, with focused review of `README.md`, `@specs/`, `@docs/`, `@rules/`, `@skills/`, `@agent_personas/`, `@modes/`, `@external-references/`, installers, tests, schemas, scripts, workflows, and release metadata
- Update during planning: `@specs/plan.md` and only other necessary files inside `@specs/`
- Do not modify: implementation files and external references

### Workstream B — Ordered Rule Filenames and Reference Migration

#### Purpose

Make rule-loading order explicit and maintainable without losing rule content, breaking references, or changing behavior unintentionally.

#### Goals

- **B1 — Determine authoritative rule order.** Derive the current intended load order from mode configuration, prior specifications, documentation, tests, or other concrete evidence.
- **B2 — Define the numbered naming map.** Plan names in the form `<number>-<name-of-rule-file>.md`, using zero-padding sufficient for stable lexical ordering, for example `01-critical.md`.
- **B3 — Plan atomic rename and reference migration.** Update every exact-path reference, loader, test, example, specification, and document that depends on old names.
- **B4 — Document and validate the convention.** Add actionable maintenance guidance to appropriate `@specs/` and `@docs/` files.

The plan must not invent an order from alphabetical filenames when repository evidence indicates another order. If no authoritative order exists, require an explicit decision before implementation.

#### Scope

Include all files directly under `@rules/`, loaders, paths, links, tests, docs, specs, examples, installers, package manifests, and mode references. Exclude semantic rewrites of rule content unless required solely to repair a renamed self-reference.

#### Dependencies

Depends on A1 and A2. The naming map must be finalized before installer packaging and documentation cleanup.

#### Ordered Tasks

Plan discovery, order decision, rename map, collision checks, atomic future renames, reference updates, validation, and cleanup. Require old-name searches after migration and a rollback map from new names to old names.

#### Expected Deliverables

- Ordered rule inventory
- Old-to-new rename map
- Updated rule references
- Documented filename and load-order convention
- Rename validation and rollback evidence

#### Acceptance Criteria

- Every rule filename starts with its unique sequence number and a hyphen.
- Sequence numbers preserve the intended load order.
- No two files share a sequence number.
- All active references resolve to the new names.
- Rule content and effective order remain unchanged except where the phase explicitly intends otherwise.
- Appropriate specs and docs explain how numbering controls order and how to add a future rule.

#### Validation Steps

Include lexical-order checks, duplicate-prefix checks, loader tests, missing-target searches, old-name searches, Markdown link checks, mode parsing, installation tests, and behavior/regression comparisons.

#### Documentation Updates

Evaluate `@specs/constitution.md`, `@specs/plan.md`, architecture and rule documentation under `@docs/`, contributor guidance, installer documentation, and examples. Avoid duplicate normative requirements when an authoritative rule already exists.

#### Risks and Migration Considerations

Address broken links, incorrect inferred order, non-zero-padded names, scripts that hard-code filenames, concurrent old/new names, case sensitivity, installed stale rule files, rollback, and downstream consumers pinned to old paths.

#### Expected Affected Files or File Groups

- Rename: files under `@rules/`
- Update: references across mode, installers, specs, docs, tests, examples, scripts, templates, and release metadata
- Validate only: generated or historical artifacts unless their source requires an update

### Workstream C — Skill Companion Reference Normalization

#### Purpose

Make each `Companion Skills` table easy to scan and resilient to directory changes by using plain skill names rather than links to companion `SKILL.md` files.

#### Goals

- **C1 — Inventory every Companion Skills subsection.** Capture heading and table variations, links, plain names, aliases, and malformed entries.
- **C2 — Normalize only the intended table cells.** Convert ``[`<skill_name>`](../<skill_name>/SKILL.md)`` and equivalent valid companion links to `<skill_name>` while preserving the surrounding table structure and meaning.
- **C3 — Validate skill identities and references.** Ensure every retained companion name maps to an actual skill or is dispositioned as an existing defect.

#### Scope

Include the `Companion Skills` subsection of every `@skills/*/SKILL.md`. Exclude unrelated links elsewhere in a skill, source citations, examples, and links whose removal would change their purpose.

#### Dependencies

Depends on A1 and the verified skill inventory. Can proceed in parallel with Workstream B after discovery.

#### Ordered Tasks

Plan exact subsection detection, table parsing or conservative edits, link-to-name conversion, diff review, missing-skill checks, Markdown validation, and regression checks.

#### Expected Deliverables

- Companion Skills inventory
- Normalized tables using plain skill names
- Validation report for names, links removed, and exceptions

#### Acceptance Criteria

- Every applicable companion-skill table uses plain names only.
- No companion cell links to `../<skill_name>/SKILL.md`.
- No unrelated links are removed.
- Table formatting remains valid.
- Companion names match the authoritative skill inventory or have an explicit disposition.

#### Validation Steps

Use scoped searches for `Companion Skills`, link-pattern searches, Markdown table validation, skill-directory comparison, and before/after semantic review.

#### Documentation Updates

Evaluate skill-authoring guidance and applicable specification rules so future companion tables use plain names consistently.

#### Risks and Migration Considerations

Address inconsistent headings, aliases, nonstandard relative links, false-positive edits outside the subsection, missing skills, and formatting regressions.

#### Expected Affected Files or File Groups

- Update: applicable `@skills/*/SKILL.md`
- Possibly update: skill-authoring docs/specs when an authoritative convention is absent or incomplete

### Workstream D — Skill README Coverage and Quick Reference Standard

#### Purpose

Ensure every skill supplies a concise quick-reference entry point consistent with the established `@skills/sdd-docs/README.md` pattern.

#### Goals

- **D1 — Audit README coverage.** Identify every skill directory missing `README.md` and any present README that is generated, intentionally absent, or governed by another convention.
- **D2 — Extract the reference structure.** Analyze `@skills/sdd-docs/README.md` for required and optional sections without blindly cloning skill-specific content.
- **D3 — Plan skill-specific README creation.** Derive each README from its own `SKILL.md` and supporting resources, without inventing unsupported capabilities.
- **D4 — Validate complete coverage and consistency.** Ensure every skill has an accurate, useful quick reference.

#### Scope

Create future `README.md` files only for skill directories proven to lack them. Do not rewrite existing READMEs unless required for repository-wide consistency and explicitly justified in the plan.

#### Dependencies

Depends on A1 and the skill inventory. Can run in parallel with Workstream C after the reference structure is established.

#### Ordered Tasks

Plan coverage audit, reference-template analysis, per-skill source review, README drafting, cross-link validation, accuracy checks against `SKILL.md`, coverage verification, and linting.

#### Expected Deliverables

- README coverage report
- Documented quick-reference pattern
- New `README.md` files for missing skills
- Accuracy and consistency evidence

#### Acceptance Criteria

- Every directory directly under `@skills/` that represents a skill contains `README.md`.
- New READMEs follow the useful structural pattern of `@skills/sdd-docs/README.md` while remaining skill-specific.
- No README claims capabilities, tools, inputs, or outputs unsupported by that skill's authoritative resources.
- Links and examples resolve.

#### Validation Steps

Include directory-to-README comparison, content comparison against each `SKILL.md`, link checks, Markdown linting, duplicate boilerplate review, and quick-reference usability checks.

#### Documentation Updates

Evaluate contributor and skill-authoring documentation for an explicit README requirement and reference pattern.

#### Risks and Migration Considerations

Address stale duplicated content, unsupported claims, excessive boilerplate, divergence between README and `SKILL.md`, and future maintenance ownership.

#### Expected Affected Files or File Groups

- Inspect: `@skills/sdd-docs/README.md`, every `@skills/*/SKILL.md`, and existing skill READMEs
- Create: `@skills/<skill-name>/README.md` only where missing
- Possibly update: applicable authoring specs/docs

### Workstream E — Lifecycle Agent Personas in the SDD Workflower Mode

#### Purpose

Make available agent personas discoverable and actionable in the mode's `roleDefinition`, using the existing `SDD LIFECYCLE SKILLS` section as the structural analogue.

#### Goals

- **E1 — Inventory agent personas.** Determine canonical persona names, filenames, responsibilities, invocation names, and any lifecycle grouping.
- **E2 — Design `SDD LIFECYCLE AGENT PERSONAS`.** Plan placement, hierarchy, formatting, descriptions, and references similar to `SDD LIFECYCLE SKILLS` while respecting YAML schema and mode semantics.
- **E3 — Preserve source-of-truth boundaries.** Keep persona details accurate to `@agent_personas/` and avoid duplicating excessive content that will drift.

#### Scope

Update the `roleDefinition` in `@modes/sdd-workflower.yaml` during future implementation. Do not redesign persona files unless an inconsistency is discovered and explicitly planned.

#### Dependencies

Depends on A1, A2, the persona inventory, and full inspection of the existing lifecycle-skills section.

#### Ordered Tasks

Plan persona inventory, naming normalization decision, lifecycle mapping, section design, YAML-safe insertion, reference validation, behavior review, and documentation synchronization.

#### Expected Deliverables

- Authoritative persona inventory
- New `SDD LIFECYCLE AGENT PERSONAS` section
- Persona-to-lifecycle and persona-to-skill traceability
- Mode validation evidence

#### Acceptance Criteria

- Every active persona intended for subagent use is represented exactly once or has an explicit exclusion rationale.
- Names match canonical persona names.
- The section is structurally comparable to `SDD LIFECYCLE SKILLS` without copying irrelevant content.
- YAML remains valid and existing `roleDefinition` behavior remains coherent.

#### Validation Steps

Include persona-file comparison, duplicate/missing persona checks, YAML parsing, schema validation, mode loading, and documentation consistency checks.

#### Documentation Updates

Evaluate mode/architecture/persona documentation, examples, and specs that explain persona discovery and lifecycle usage.

#### Risks and Migration Considerations

Address name mismatches, duplicated persona descriptions, unsupported schema changes, mode-size growth, stale persona inventories, and divergence from persona source files.

#### Expected Affected Files or File Groups

- Update: `@modes/sdd-workflower.yaml`
- Inspect: `@agent_personas/`, relevant `@skills/`, `@specs/`, `@docs/`, tests, and examples

### Workstream F — Mandatory Subagent Opener

#### Purpose

Standardize persona activation when structured workflows spawn subagents, so each delegation explicitly establishes the intended persona.

#### Goals

- **F1 — Inventory subagent-spawning instructions and examples.** Identify all mode, rule, skill, persona, spec, doc, test, and template references.
- **F2 — Define the exact mandatory instruction.** Require spawned subagent prompts to begin with the opener `Act as the <agent_persona_name> agent persona`.
- **F3 — Integrate the rule into `STRUCTURED SDD WORKFLOWS`.** Place or update the instruction in `customInstructions` without conflicting duplication.
- **F4 — Plan validation and migration of examples.** Ensure examples and tests demonstrate the exact opener and a valid canonical persona name.

The plan must clarify punctuation, casing, placeholder replacement, whether any prefix may precede the opener, and how non-persona subtasks are handled. The requested wording must be preserved exactly unless repository evidence requires a documented compatibility decision.

#### Scope

Include spawning of persona-based subagents in the `STRUCTURED SDD WORKFLOWS` subsection and dependent examples/tests. Exclude generic prose that discusses subagents without spawning them.

#### Dependencies

Depends on E1 and the canonical persona vocabulary. The new persona section and opener rule should be designed together.

#### Ordered Tasks

Plan reference inventory, exact-contract definition, instruction placement, conflict resolution, example updates, test creation/update, and regression validation.

#### Expected Deliverables

- Exact subagent opener contract
- Updated structured workflow instructions
- Updated examples/tests
- Validation showing canonical persona-name substitution

#### Acceptance Criteria

- Persona-based subagent prompts begin with exactly `Act as the <agent_persona_name> agent persona`, with the placeholder replaced by a valid canonical name.
- The mandatory instruction appears in the intended `STRUCTURED SDD WORKFLOWS` portion of `customInstructions`.
- Conflicting or weaker instructions are reconciled.
- Tests or deterministic checks catch missing, malformed, or unknown persona openers.

#### Validation Steps

Include exact-string searches, negative searches for conflicting examples, persona-name validation, YAML parsing, mode loading, and workflow regression tests.

#### Documentation Updates

Evaluate subagent, persona, workflow, mode, and skill documentation and examples.

#### Risks and Migration Considerations

Address ambiguity over punctuation and prompt prefixes, invalid persona names, legacy examples, duplicated mandates, conflict with runtime-generated prompts, and non-persona subagents.

#### Expected Affected Files or File Groups

- Update: `@modes/sdd-workflower.yaml`
- Possibly update: rules, specs, docs, skills, personas, templates, examples, and tests containing spawning instructions

### Workstream G — Cross-Platform Artifact Installation

#### Purpose

Install the repository's skills, agent personas, and rules into deterministic Bob user directories on Linux, macOS, and Windows while preserving user safety and supporting repeatable runs.

#### Goals

- **G1 — Install skills.** Copy the directories inside `@skills/` to `~/.bob/skills` on Linux/macOS and `$HOME\.bob\skills` on Windows.
- **G2 — Install agent personas.** Copy files inside `@agent_personas/` to `~/.bob/agents` or `$HOME\.bob\agents`.
- **G3 — Install ordered rules.** Copy files inside `@rules/` to `~/.bob/rules-sdd-workflower` or `$HOME\.bob\rules-sdd-workflower`.
- **G4 — Define safe destination semantics.** Plan directory creation, overwrite/replace behavior, stale managed-file cleanup, preservation of unrelated user artifacts, idempotency, permissions, and partial-failure recovery.
- **G5 — Maintain Bash/PowerShell parity.** Ensure `install.sh` and `install.ps1` implement equivalent behavior and option semantics.

#### Scope

Include source acquisition, staging, path resolution, artifact validation, destination creation, managed replacement, failure handling, and cross-platform parity. Exclude global/system installation and modification of unrelated Bob assets.

#### Dependencies

Depends on B2 for final rule filenames, C/D for final skill tree, and A2 for managed artifact identities. Mode installation is handled separately in Workstream H.

#### Ordered Tasks

Plan destination policy, managed-file manifest or equivalent ownership strategy, staging, preflight validation, directory creation, atomic copy/replace, stale managed-artifact handling, rollback, idempotent reruns, and platform-specific tests.

#### Expected Deliverables

- Updated `install.sh`
- Updated `install.ps1`
- Consistent installation layout for skills, personas, and rules
- Managed-artifact and rollback strategy
- Cross-platform test evidence

#### Acceptance Criteria

- All source skill directories appear under the correct Bob skills path.
- All source persona files appear under the correct Bob agents path.
- All numbered rule files appear under the correct dedicated rules path.
- Unrelated user files are not deleted or overwritten.
- Re-running the same version is idempotent.
- Partial failures do not leave a falsely successful installation.
- Bash and PowerShell outcomes are equivalent.

#### Validation Steps

Include clean-home tests, prepopulated-home tests, path-with-spaces tests, idempotency tests, stale-managed-file tests, permission/error tests, interrupted-install simulation where practical, checksums or file comparisons, and Linux/macOS/Windows path assertions.

#### Documentation Updates

Evaluate installation, upgrade, downgrade, uninstall/cleanup, troubleshooting, artifact-layout, and permission documentation.

#### Risks and Migration Considerations

Address destructive directory replacement, stale files from older releases, shell quoting, PowerShell path semantics, permissions, symlinks, archive layout differences, partial copies, and divergence between scripts.

#### Expected Affected Files or File Groups

- Update: `install.sh`, `install.ps1`
- Inspect/update as needed: installer tests, fixtures, CI workflows, README, docs, specs, examples, release assets, and packaging metadata

### Workstream H — Safe Custom Mode Installation and YAML Merge

#### Purpose

Install the SDD Workflower mode into Bob's shared `custom_modes.yaml` without malformed YAML, duplicate slugs, lost user modes, or unsafe text concatenation.

#### Goals

- **H1 — Analyze both YAML structures completely.** Read `@modes/sdd-workflower.yaml` and `@external-references/custom_modes.yaml` as whole files and determine the exact mode-entry boundary and slug representation.
- **H2 — Define create, append, and replace behavior.** Handle an absent settings directory, absent file, empty file, existing unrelated modes, and an existing `sdd-workflower` slug.
- **H3 — Select a YAML-safe implementation.** Prefer an available YAML-aware mechanism; if runtimes differ by platform, plan a bundled parser/helper or another deterministic structural method rather than fragile raw append logic.
- **H4 — Preserve formatting and user content as far as safely possible.** Define backups, comments/anchors/line-ending considerations, document markers, encoding, and deterministic serialization behavior.
- **H5 — Validate before commit and restore on failure.** Write through a temporary file, parse the result, verify slug uniqueness, then atomically replace the destination.

#### Scope

Install the mode from `@modes/sdd-workflower.yaml` into `~/.bob/settings/custom_modes.yaml` or `$HOME\.bob\settings\custom_modes.yaml`. Preserve unrelated mode entries. Treat `@external-references/custom_modes.yaml` as read-only.

#### Dependencies

Depends on A1/A2, E/F for final mode content, and verified YAML schema. Must complete before full end-to-end installer validation.

#### Ordered Tasks

Plan schema analysis, mode extraction, slug-key decision, parser/runtime decision, backup policy, create/merge/replace algorithm, temp-file validation, atomic replacement, rollback, and parity tests.

#### Expected Deliverables

- Documented mode merge algorithm
- Bash and PowerShell implementation or shared helper
- Backup and rollback behavior
- Fixtures covering valid and invalid YAML states
- Mode syntax, structure, and uniqueness validation

#### Acceptance Criteria

- A missing `custom_modes.yaml` is created as valid YAML with the mode in the correct top-level structure.
- An existing valid file retains unrelated modes.
- An existing `sdd-workflower` entry is replaced or updated rather than duplicated.
- The resulting file has exactly one SDD Workflower mode slug.
- Invalid destination YAML causes a clear failure without destructive replacement.
- The source mode file and external reference remain unmodified by installation.
- Linux/macOS and Windows produce semantically equivalent YAML.

#### Validation Steps

Include parser round trips, schema validation, create/append/replace fixtures, duplicate-slug tests, invalid-YAML tests, comment/anchor behavior tests where supported, encoding and line-ending checks, atomic-failure tests, and Bob mode-loading tests.

#### Documentation Updates

Explain shared-file behavior, backups, conflict handling, prerequisites, troubleshooting, and manual recovery.

#### Risks and Migration Considerations

Address malformed indentation, incompatible top-level structures, destructive reserialization, lost comments or anchors, unavailable parsers, duplicate slugs, concurrent edits, PowerShell/Bash encoding differences, and failed atomic replacement.

#### Expected Affected Files or File Groups

- Update: `install.sh`, `install.ps1`, and any justified shared installer helper
- Inspect: `@modes/sdd-workflower.yaml`, read-only `@external-references/custom_modes.yaml`, schemas, tests, CI, docs, and examples

### Workstream I — Version Selection, Upgrade, and Downgrade

#### Purpose

Allow installation of the latest release by default or a specifically requested Git tag, with explicit and safe upgrade/downgrade behavior for every managed artifact.

#### Goals

- **I1 — Define latest-version resolution.** Determine an authoritative, verifiable latest release source and behavior when network or API access fails.
- **I2 — Add explicit tag selection.** Plan matching flags for both scripts, such as `--version <tag>` or a repository-compatible equivalent, without assuming the final flag name before auditing existing conventions.
- **I3 — Define upgrade and downgrade semantics.** Apply the selected release consistently to skills, personas, rules, and mode content.
- **I4 — Track installed version.** Plan a safe manifest or state record that supports comparisons, diagnostics, rollback, and stale managed-artifact cleanup.
- **I5 — Validate release provenance and compatibility.** Reject nonexistent tags, malformed archives, mixed-version artifacts, and unsupported layouts.

The default installation must resolve to the latest appropriate Git tag release, not an arbitrary development branch, unless repository policy explicitly establishes a different definition of latest.

#### Scope

Include version parsing, tag normalization, source retrieval, archive validation, installed-state comparison, upgrade, downgrade, reinstall, rollback, and offline/error behavior. Exclude creating or publishing releases during planning.

#### Dependencies

Depends on A2, G/H, and repository release conventions. Must precede final UX and documentation.

#### Ordered Tasks

Plan existing flag audit, version semantics, latest resolution, explicit-tag validation, staged download/extraction, artifact layout checks, installed-state comparison, managed replacement, rollback, and upgrade/downgrade matrix testing.

#### Expected Deliverables

- Matching version-selection flags
- Default latest-release behavior
- Installed-version state or manifest
- Upgrade and downgrade procedures for all artifacts
- Compatibility and rollback checks

#### Acceptance Criteria

- With no version flag, both scripts install the same latest release.
- With an explicit valid tag, both scripts install only artifacts from that tag.
- Upgrade and downgrade update all managed artifacts as one coherent version.
- A nonexistent or invalid tag fails before modifying the active installation.
- Mixed-version partial installation is detected or prevented.
- Installed version can be reported to the user.
- Failed upgrades/downgrades can restore the prior managed state.

#### Validation Steps

Include latest-resolution tests, explicit-tag tests, semantic-version ordering tests if applicable, nonexistent-tag tests, reinstall, upgrade, downgrade, rollback, interrupted-download, corrupt-archive, mixed-layout, and manifest-consistency tests.

#### Documentation Updates

Document flags, examples, default behavior, version formats, upgrade/downgrade workflows, rollback, network requirements, checksums/provenance if used, and installed-state location.

#### Risks and Migration Considerations

Address rate limits, prerelease tags, `v` prefix normalization, mutable development branches, archive structure drift, removed artifacts across versions, downgrade incompatibility, state-file corruption, and release-source trust.

#### Expected Affected Files or File Groups

- Update: installers, installer helpers, manifests/state definitions, tests, CI, README, docs, specs, release metadata, and examples

### Workstream J — Installer CLI, Help, Output UX, and Diagnostics

#### Purpose

Provide a professional, detailed, accessible command-line experience that makes actions, selected versions, destinations, progress, warnings, and failures clear.

#### Goals

- **J1 — Audit and standardize CLI flags.** Preserve compatible existing flags and add only necessary options.
- **J2 — Provide help menus.** Ensure `-h`/`--help` or platform-appropriate equivalents explain usage, versions, destinations, upgrade/downgrade behavior, color controls, and examples.
- **J3 — Design colorized status output.** Use consistent semantic colors and symbols for information, progress, success, warning, and error while supporting `NO_COLOR`, non-TTY output, and terminals without color.
- **J4 — Provide detailed summaries and actionable errors.** Show selected release, source, destinations, artifact counts discovered at runtime, backups, actions taken, skipped items, and final installed version without exposing secrets.
- **J5 — Preserve automation friendliness.** Define stable exit codes, quiet/noninteractive behavior if justified, and stdout/stderr separation.

#### Scope

Include CLI parsing, help, output formatting, diagnostics, accessibility, redaction, exit codes, and parity. Exclude decorative output that obscures errors or depends on fixed artifact counts.

#### Dependencies

Depends on G, H, and I so help and summaries describe actual behavior.

#### Ordered Tasks

Plan CLI compatibility audit, option model, output vocabulary, color abstraction, no-color behavior, progress stages, error taxonomy, final summary, and snapshot/parity tests.

#### Expected Deliverables

- Help menus in both scripts
- Consistent flags and examples
- Colorized and no-color output modes
- Detailed success/failure summaries
- Stable exit behavior and diagnostics

#### Acceptance Criteria

- Help exits successfully and performs no installation.
- Both scripts document equivalent capabilities.
- Color is used consistently but is not required to understand output.
- `NO_COLOR` or equivalent suppresses ANSI styling.
- Noninteractive logs do not contain unreadable control sequences when color is disabled or unsupported.
- Errors identify the failed stage and recovery action.
- Output never prints credentials or sensitive tokens.
- Success is reported only after all selected artifacts validate.

#### Validation Steps

Include help snapshots, unknown/missing option tests, no-color tests, redirected-output tests, terminal-capability tests, success/failure summary tests, exit-code tests, secret-redaction tests, and cross-platform wording comparison.

#### Documentation Updates

Update installation examples, CLI reference, troubleshooting, automation usage, and screenshots or transcripts if maintained.

#### Risks and Migration Considerations

Address ANSI incompatibility, localization/encoding, misleading progress, excessive verbosity, divergent script flags, unstable output consumed by automation, and secret leakage.

#### Expected Affected Files or File Groups

- Update: `install.sh`, `install.ps1`, helpers, tests, README, docs, and examples

### Workstream K — Codebase Status, Documentation, and Release 1.22.0

#### Purpose

Synchronize user-facing and internal documentation with the implemented Phase 28 state and prepare a verifiable release without prematurely claiming completion.

#### Goals

- **K1 — Update codebase status.** Reflect verified capabilities, limitations, supported platforms, artifact layout, installation behavior, and maturity.
- **K2 — Update installation and architecture documentation.** Cover ordered rules, plain companion references, skill READMEs, lifecycle personas, subagent opener, destinations, mode merging, version flags, upgrades, downgrades, rollback, and troubleshooting.
- **K3 — Synchronize specifications and cross-references.** Keep normative requirements and implementation documentation consistent without duplicate or conflicting rules.
- **K4 — Prepare release metadata and notes.** Identify version strings, changelog/release notes, compatibility notes, migration guidance, checksums/assets, and release gates.
- **K5 — Gate Git tag `1.22.0`.** Plan tag creation only after all workstream acceptance criteria and release validations pass.

#### Scope

Include `README.md`, applicable `@docs/`, applicable `@specs/`, release notes, changelog, metadata, examples, and migration guidance. Exclude claims not supported by completed implementation and validation.

#### Dependencies

Depends on B through J. Documentation planning can begin earlier, but final content and release state must follow validated implementation behavior.

#### Ordered Tasks

Plan document inventory, authoritative-source mapping, draft updates, post-implementation truth pass, cross-reference checks, migration notes, release validation, release notes, and final tag gate.

#### Expected Deliverables

- Updated root `README.md`
- Updated applicable `@docs/`
- Updated applicable `@specs/`
- Migration and troubleshooting guidance
- Release notes/changelog and metadata for `1.22.0`
- Release-readiness checklist and evidence
- Git tag `1.22.0` only after approval and validation

#### Acceptance Criteria

- Documentation accurately describes the verified codebase state.
- All installation destinations and version-selection behaviors are correct for each platform.
- Rule naming and ordering are documented.
- Persona and subagent conventions are documented.
- Every active link/path/version reference resolves or is explicitly historical.
- `1.22.0` is not described as released until release operations complete.
- Release notes identify migration and compatibility impacts.
- All required release gates pass before tag creation.

#### Validation Steps

Include Markdown linting, link/path checks, stale-name searches, stale-version searches, example command tests, docs-versus-help comparison, release metadata consistency, clean install, upgrade, downgrade, rollback, YAML merge, mode loading, and complete regression testing.

#### Documentation Updates

This is the primary documentation workstream. Classify each target as normative spec, user guide, architecture reference, quick reference, historical artifact, generated document, or release record.

#### Risks and Migration Considerations

Address premature release claims, contradictions between specs/docs/scripts, stale screenshots, inaccurate platform wording, broken links after rule renames, undocumented destructive behavior, and missing downgrade caveats.

#### Expected Affected Files or File Groups

- Update: `README.md`, applicable files under `@docs/` and `@specs/`, changelog/release notes, version/release metadata, examples, and package assets
- Validate only or regenerate from source: generated documentation
- Do not modify: external references unless repository policy explicitly requires a separate, justified change

## Non-Goals

The Phase 28 plan must explicitly keep the following out of scope unless repository evidence demonstrates that one is required to satisfy a stated goal:
- Changing the semantic content of rules beyond rename-related reference repairs
- Adding, removing, or redesigning skills
- Changing skill behavior while adding READMEs or normalizing companion references
- Creating new agent personas or changing persona responsibilities
- Introducing unrelated mode capabilities
- Copying unrelated content from `@external-references/custom_modes.yaml`
- Installing to system-wide directories
- Deleting unrelated user-created Bob skills, agents, rules, settings, or modes
- Replacing a user's complete `custom_modes.yaml` with the repository example
- Supporting arbitrary branches or unverified commits as release versions by default
- Performing implementation, release publication, or tag creation during this planning request

For each non-goal, explain why it is excluded, whether it may be planned later, and any relevant constraints.

## Phase Dependencies

Document explicit ordering at minimum as follows:
- Workstream A precedes all implementation-specific workstreams.
- Workstream B must finalize the rule naming map before rules are packaged, installed, documented, or release-tested.
- Workstreams C and D depend on the authoritative skill inventory and may run in parallel.
- Workstreams E and F must share the canonical persona inventory; F depends on E1.
- Workstream G depends on final artifact layouts from B, C, and D.
- Workstream H depends on final mode content from E and F and on verified YAML schema.
- Workstream I depends on the installation semantics of G and H.
- Workstream J depends on finalized behaviors and flags from G, H, and I.
- Workstream K may draft in parallel but cannot finalize until B through J pass validation.
- Git tag `1.22.0` is blocked by all Phase 28 exit criteria.

Identify additional dependencies, decisions, required tools, schemas, external services, and parallel execution opportunities supported by repository evidence.

## Cross-Reference and Impact Analysis

Before finalizing the plan, require repository-wide searches for:
- Every current rule filename and every proposed numbered filename
- References to `@rules/`, rule load order, and loader configuration
- `Companion Skills`
- Relative links matching `../<skill_name>/SKILL.md`
- Every skill directory name
- Missing and existing skill `README.md` files
- `sdd-docs/README.md`
- Every agent persona filename and canonical name
- `SDD LIFECYCLE SKILLS`
- `SDD LIFECYCLE AGENT PERSONAS`
- `STRUCTURED SDD WORKFLOWS`
- `Act as the`
- `subagent`, `subagents`, `subtask`, and spawning/delegation instructions
- `.bob/skills`, `.bob/agents`, `.bob/rules-sdd-workflower`, and `custom_modes.yaml`
- `sdd-workflower` and its mode slug
- Existing installer flags, help text, color functions, download URLs, version parsing, and backup logic
- Existing version strings, phase status, codebase status, changelog, release notes, badges, examples, and release metadata

The analysis must cover:
- `README.md`
- `@specs/`
- `@docs/`
- `@rules/`
- `@skills/`
- `@agent_personas/`
- `@modes/`
- `@external-references/`
- `install.sh` and `install.ps1`
- Scripts and installer helpers
- Tests and fixtures
- Schemas and validators
- CI/CD workflows
- Templates and examples
- Package and release metadata
- Generated files and their sources

Classify findings as:
- Files requiring future changes
- Files that may require changes pending analysis or decision
- Files inspected and determined unaffected
- Generated artifacts to update through their source
- Read-only external references
- Historical artifacts that should remain unchanged or receive an annotation
- Files to create, update, rename, validate only, deprecate, or remove

## Phase Dependency Matrix

Provide a matrix mapping every workstream to:
- Prerequisite workstreams and goals
- Decisions required
- Artifacts consumed
- Artifacts produced
- Parallelizable work
- Blocking relationships
- Validation gates
- Rollback dependencies

## Release and Migration Strategy

The Phase 28 plan must include a future implementation strategy covering:
1. Pre-change inventory and backup.
2. Rule rename map and reference update in one coherent change.
3. Skill metadata/documentation normalization.
4. Persona and subagent mode updates.
5. Installer staging and preflight validation.
6. YAML-safe mode merge implementation.
7. Version-aware artifact installation with managed-state tracking.
8. Clean-install, reinstall, upgrade, downgrade, rollback, and failure-path validation.
9. Documentation truth pass after behavior is verified.
10. Release-candidate validation.
11. Git tag `1.22.0` only after all gates pass.

The strategy must prevent partial mixed-version installations and define how to recover if any artifact group fails after another has been staged.

## Phase-Level Exit Criteria

Phase 28 is complete only when objective evidence shows that:
- Every active rule file uses a unique ordered `<number>-<name>.md` filename.
- Effective rule order is preserved and all active references resolve.
- The rule naming convention is documented in appropriate specs and docs.
- Every applicable `Companion Skills` table contains plain skill names, not links to companion `SKILL.md` files.
- Every skill directory has an accurate `README.md`, with new files modeled on the useful structure of `@skills/sdd-docs/README.md`.
- `roleDefinition` contains an accurate `SDD LIFECYCLE AGENT PERSONAS` section.
- Structured workflow instructions require persona-spawn prompts to begin with `Act as the <agent_persona_name> agent persona`.
- `install.sh` and `install.ps1` install skills, personas, and rules to the required platform-specific paths.
- The installers create, merge, or replace the SDD Workflower mode entry in `custom_modes.yaml` without malformed YAML, duplicate slugs, or loss of unrelated modes.
- Default installation selects the latest appropriate release.
- A user can select a valid Git tag and perform coherent upgrade and downgrade flows.
- Invalid versions or YAML fail safely before active installation is corrupted.
- Installer help, colorized output, no-color behavior, detailed summaries, diagnostics, and exit codes are validated.
- Bash and PowerShell exhibit equivalent behavior.
- `README.md`, docs, specs, examples, and release metadata accurately reflect the codebase state.
- Clean install, reinstall, upgrade, downgrade, rollback, YAML merge, mode load, and regression suites pass.
- Release notes and migration guidance are complete.
- Git tag `1.22.0` is created only after all acceptance gates pass.

Map every exit criterion to one or more workstream goals and named validation evidence.

## Roadmap-Level Deliverables

The resulting specification must provide:
- A complete Phase 28 roadmap
- Git tag release target `1.22.0`
- Workstream-based, dependency-ordered execution
- Traceability from each requested outcome to tasks, artifacts, acceptance criteria, and validation
- Repository-wide cross-reference and impact analysis
- An explicit rule rename and migration strategy
- Skill companion-reference and README coverage strategies
- Persona and subagent instruction strategies
- Cross-platform artifact installation and YAML merge strategies
- Latest/tagged install, upgrade, downgrade, and rollback strategies
- Installer UX and diagnostics strategy
- Documentation and release-readiness strategy
- Objective exit criteria and release gates
- Clear planning-versus-implementation boundaries

## Roadmap-Level Acceptance Criteria

Planning is complete when:
- Phase 28 includes objectives, deliverables, workstreams, non-goals, dependencies, migration strategy, and exit criteria.
- Every workstream contains goals, scope, dependencies, ordered tasks, expected deliverables, acceptance criteria, validation steps, documentation updates, risks, and expected affected files.
- Tasks are ordered by actual dependencies and parallel opportunities are identified.
- Every user-provided goal is represented without being flattened into a goal-number list.
- Current state is verified rather than assumed.
- Files outside `@specs/` are identified only as future implementation targets.
- Validation precedes cleanup, migration completion, and release operations.
- Upgrade and downgrade apply to all managed artifact types coherently.
- The YAML merge plan is structural and safe, not raw unvalidated concatenation.
- User-owned unrelated Bob content is preserved.
- The plan is internally consistent and does not claim `1.22.0` is already released.
- No implementation work has been performed.

## Critical Constraints

- **DO NOT IMPLEMENT ANY PLANNED WORK.**
- **ONLY UPDATE `@specs/plan.md` AND OTHER FILES WITHIN `@specs/` THAT MUST CHANGE TO KEEP THE SPECIFICATIONS CONSISTENT.**
- Do not rename rule files during planning.
- Do not edit `SKILL.md` or create skill `README.md` files during planning.
- Do not modify agent personas during planning.
- Do not modify `@modes/sdd-workflower.yaml` during planning.
- Do not modify `install.sh` or `install.ps1` during planning.
- Do not modify `README.md`, `@docs/`, scripts, tests, CI/CD, examples, templates, release metadata, or configuration during planning.
- Do not modify `@external-references/custom_modes.yaml`; treat it as read-only.
- Do not write to `~/.bob` or `$HOME\.bob`.
- Do not perform repository or remote operations.
- Do not download, install, upgrade, or downgrade artifacts.
- Do not create release artifacts or Git tag `1.22.0`.
- Do not present `1.22.0` as released before implementation and release completion.
- Do not invent a rule order, YAML schema, persona name, skill capability, installer dependency, or release URL without repository evidence.
- Do not use raw unvalidated YAML concatenation as the planned mode-install strategy.
- Do not plan deletion of unrelated user content.
- If repository state conflicts with this request, document the discrepancy and add a decision task rather than silently resolving it.
- If additional implementation work is discovered, add it to the appropriate workstream with dependencies, impacts, acceptance criteria, validation, migration, and rollback requirements.
