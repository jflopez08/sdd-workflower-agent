#### Objective

Plan Phase 27 with Git tag release target `1.21.0` by updating only:

- `@specs/plan.md`
- Any other files within `@specs/` that must be updated to keep the specifications internally consistent with the Phase 27 plan

This request is for **planning only**.

Do not implement any Phase 27 changes. References to files outside `@specs/` describe future implementation work only.

## Phase Identification

- **Phase:** Phase 27
- **Git tag release target:** `1.21.0`
- **Phase type:** Repository-wide validation normalization, agent-persona format migration, skill documentation restructuring, and release preparation

## Planning Outcome

Create a complete, implementation-ready Phase 27 plan that:

- Organizes all work into coherent workstreams.
- Uses prefixed goals such as `A1`, `A2`, `B1`, and `B2`.
- Identifies exact known files where possible.
- Identifies file groups and search targets when exact files cannot be known without repository inspection.
- Orders tasks according to their dependencies.
- Defines objective acceptance criteria and validation evidence.
- Covers migration risks, compatibility considerations, stale references, and release readiness.
- Keeps every proposed implementation change outside `@specs/` as planned future work only.
- Does not perform any repository modifications other than the permitted planning updates under `@specs/`.

## Required Repository Inspection for Planning

Before finalizing the Phase 27 plan, inspect the repository sufficiently to document the current state and determine the complete impact surface.

At minimum, inspect:

- `@specs/plan.md`
- `@specs/phases/**/validation.md`
- `@specs/**`, excluding `@specs/phases/**` when auditing active references to agent-persona file extensions
- `@docs/**`
- `@README.md`
- `@agent_personas/**`
- `@skills/*/SKILL.md`
- Existing `companion-skills.md` files under `@skills/**`
- Existing `subagent-guide.md` files under `@skills/**`
- `@skills/sdd-docs/SKILL.md`
- `@skills/sdd-docs/references/subagent-guide.md`
- Any repository configuration, scripts, tests, examples, templates, workflows, or release metadata that validate or depend on:
  - Agent-persona filenames
  - Agent-persona extensions
  - Skill documentation structure
  - Companion-skill references
  - Subagent guidance
  - Markdown links to renamed persona files
  - Git tag or release-version metadata

Document:

- Current repository structure relevant to Phase 27.
- The discovered agent-persona files.
- The discovered skills and their documentation structures.
- Which skills currently use subagents.
- Which skills already have `companion-skills.md`.
- Which skills already have `subagent-guide.md`.
- Which `SKILL.md` files contain explicit agent-persona usage instructions.
- Which files reference agent personas using the `.yaml` extension.
- The current validation-gate states in archived phase `validation.md` files.
- Any assumptions required because a file, convention, or dependency cannot be verified during planning.

Do not turn an unverified assumption into an implementation requirement. Clearly label assumptions, unresolved questions, and planning decisions.

## Planned Phase

# Phase 27 — Agent Persona Markdown Migration and Skill Subagent Guidance Standardization

## Objectives

Define Phase 27 so that its intended outcomes include:

1. Normalize validation gates in archived phase validation records under `@specs/phases`.
2. Migrate agent-persona filenames from the `.yaml` extension to `.md`.
3. Replace active documentation and specification references that instruct users or automation to create, update, or enhance `.yaml` agent-persona files.
4. Remove explicit agent-persona usage instructions from `SKILL.md` files.
5. Standardize the `Companion Skills and Agent Personas` section across applicable skills.
6. Move detailed subagent usage instructions into per-skill `subagent-guide.md` reference files.
7. Ensure `companion-skills.md` files discuss skills only and contain no subagent or agent-persona guidance.
8. Standardize the required subagent-spawning opener.
9. Ensure every `SKILL.md` remains at or below 500 lines.
10. Prepare all planned changes for Git tag release target `1.21.0`.

The plan must address repository consistency, reference integrity, documentation usability, migration sequencing, validation, and release readiness.

## Deliverables

Plan deliverables that are traceable to the Phase 27 workstreams, including:

- Updated archived validation-gate records.
- Renamed agent-persona Markdown files.
- Updated references to agent-persona extensions.
- Audited and revised `SKILL.md` files.
- Standardized `Companion Skills and Agent Personas` sections.
- Skill-specific `subagent-guide.md` files where subagents are used.
- Skill-specific `companion-skills.md` files that discuss only companion skills.
- Updated internal links and cross-references.
- Validation evidence for filename migration and documentation consistency.
- Release-readiness evidence for Git tag target `1.21.0`.
- Updated Phase 27 planning and status records under `@specs/`.

## Required Workstreams

Use the following workstreams unless repository inspection demonstrates that an additional workstream is necessary. Additional workstreams must have a clear purpose and must not duplicate work assigned below.

### Workstream A — Archived Validation Gate Normalization

#### Purpose

Plan the normalization of all validation gates in `validation.md` files under `@specs/phases`, treating those phase directories as archived and their validation gates as completed.

#### Required Goals

- **A1 — Inventory archived phase validation files and gate formats**
- **A2 — Normalize all archived validation gates to completed status**
- **A3 — Verify archived validation consistency and completeness**

#### Required Planning Coverage

The plan must specify how implementation will:

- Discover every `validation.md` file under `@specs/phases`.
- Inventory all validation-gate formats currently in use.
- Determine the repository’s canonical representation for a completed validation gate.
- Mark every archived validation gate as completed without altering unrelated historical content.
- Preserve archived phase context, evidence, notes, and traceability.
- Detect malformed, ambiguous, duplicated, or nonstandard validation gates.
- Verify that no incomplete validation gates remain in archived phase validation files.

Do not assume that all validation files use identical syntax. Plan inspection before normalization.

### Workstream B — Agent Persona File Extension Migration

#### Purpose

Plan the migration of agent-persona files under `@agent_personas` from `.yaml` filenames to `.md` filenames.

#### Required Goals

- **B1 — Inventory persona files and persona references**
- **B2 — Define the `.yaml` to `.md` rename map**
- **B3 — Plan persona-file renames and reference updates**
- **B4 — Validate migration completeness and link integrity**

#### Required Planning Coverage

The plan must specify how implementation will:

- Inventory all files under `@agent_personas`.
- Identify every agent-persona file whose filename ends in `.yaml`.
- Define an explicit old-path-to-new-path rename map.
- Rename the affected files so their extension is `.md`.
- Preserve each persona’s basename unless a separate verified naming conflict requires a documented exception.
- Preserve file content unless a content change is required for format accuracy, reference integrity, or repository validation.
- Search for direct paths, relative paths, Markdown links, code-formatted filenames, examples, templates, scripts, tests, and configuration references to the old filenames.
- Update references to renamed files.
- Detect filename collisions before implementation.
- Confirm that no required consumer still depends on `.yaml` parsing semantics.
- Distinguish between a filename-extension migration and a file-content-format migration.
- Document compatibility and rollback considerations.

Do not assume that changing a filename extension alone is safe. The plan must include consumer and reference analysis.

### Workstream C — Active Specification and Documentation Reference Audit

#### Purpose

Plan an audit of active specifications and documentation for instructions or references that create, update, or enhance agent-persona files using the `.yaml` extension.

#### Required Goals

- **C1 — Audit active specification and documentation targets**
- **C2 — Classify `.yaml` references by meaning**
- **C3 — Update applicable references to `.md`**
- **C4 — Validate that historical and unrelated YAML references remain intact**

#### Required Audit Scope

Audit:

- `@specs/**`, excluding `@specs/phases/**`
- `@docs/**`
- `@README.md`

The plan must distinguish among:

- References that explicitly instruct creation of an agent-persona `.yaml` file.
- References that instruct updating or enhancing an agent-persona `.yaml` file.
- Links or paths to persona files renamed by Workstream B.
- Examples that demonstrate obsolete persona filenames.
- Historical statements that should remain unchanged.
- YAML references unrelated to agent personas.
- Generated or external content that should not be modified directly.

Only references associated with agent-persona files should be planned for migration from `.yaml` to `.md`. The plan must prevent indiscriminate replacement of unrelated `.yaml` references.

### Workstream D — `SKILL.md` Agent Persona Guidance Audit

#### Purpose

Plan the removal of explicit instructions from `@skills/*/SKILL.md` files that explain how to use agent personas, while preserving concise routing information and moving detailed subagent instructions into the appropriate reference files.

#### Required Goals

- **D1 — Inventory all `SKILL.md` files**
- **D2 — Identify explicit agent-persona usage instructions**
- **D3 — Remove or relocate detailed persona and subagent guidance**
- **D4 — Verify `SKILL.md` scope and line-count compliance**

#### Required Planning Coverage

For every `SKILL.md` under `@skills`, determine whether it contains:

- Instructions for adopting an agent persona.
- Instructions for spawning or delegating to a subagent.
- Persona prompt templates.
- Persona-specific procedural guidance.
- References to agent-persona `.yaml` files.
- Guidance that belongs in `subagent-guide.md`.
- Companion-skill information that belongs in `companion-skills.md`.

Plan the removal or relocation of detailed persona/subagent instructions without removing concise references needed to discover the applicable supporting documents.

Every affected `SKILL.md` must remain valid, coherent, actionable, and no longer than 500 lines after implementation. If a file would exceed 500 lines, plan a rewrite or consolidation that preserves required behavior while moving detailed reference material into appropriate supporting files.

### Workstream E — Standardized Companion Skills and Agent Personas Sections

#### Purpose

Plan the addition or normalization of a standard section in each applicable `SKILL.md`, using `@skills/sdd-docs/SKILL.md` as the structural reference.

#### Required Goals

- **E1 — Derive the canonical section pattern**
- **E2 — Determine applicability for each skill**
- **E3 — Add or normalize the required section and subsections**
- **E4 — Validate consistency, usefulness, and line-count limits**

#### Required Section Structure

For each skill that needs this information, plan a Markdown section with this hierarchy:

```markdown
## Companion Skills and Agent Personas

### Companion Skills

### Delegatable Agent Personas

### Subagent Usage Patterns
```

Do not reproduce HTML formatting artifacts from source text. Use normal Markdown headings.

The plan must define the intended responsibility of each subsection:

- `Companion Skills` identifies related skills and points to skill-only supporting documentation where applicable.
- `Delegatable Agent Personas` identifies personas that the skill may delegate work to, without embedding detailed usage procedures.
- `Subagent Usage Patterns` provides a concise summary and directs readers to the skill’s `subagent-guide.md` when detailed subagent instructions are required.

For each skill, the plan must identify whether the section:

- Already exists and is compliant.
- Exists but requires normalization.
- Must be created.
- Is not applicable, with a documented reason.

The plan must not require empty, misleading, or invented persona relationships.

### Workstream F — Per-Skill Subagent Guides

#### Purpose

Plan the creation or revision of `subagent-guide.md` files for every skill that uses subagents, using `@skills/sdd-docs/references/subagent-guide.md` as the reference implementation.

#### Required Goals

- **F1 — Identify skills that use subagents**
- **F2 — Define the canonical subagent-guide structure**
- **F3 — Create or update skill-specific subagent guides**
- **F4 — Standardize subagent invocation language**
- **F5 — Validate cross-references from `SKILL.md`**

#### Required Planning Coverage

For every skill that uses subagents, plan creation or revision of an appropriate `subagent-guide.md`, normally under that skill’s reference-document directory according to repository conventions.

Each guide must contain the detailed information needed to use subagents, including as applicable:

- When delegation is appropriate.
- Which agent personas may be delegated to.
- Required context to provide.
- Expected outputs.
- Boundaries and non-goals.
- Validation and review responsibilities.
- Failure handling.
- Handoff expectations.
- Examples or reusable invocation patterns.

All planned subagent-spawning examples and instructions must begin with the exact opener:

`**Act as the &lt;agent_persona&gt; agent persona ... **`

In this opener:

- `&lt;agent_persona&gt;` is a placeholder for the agent-persona name.
- Implementations replace the placeholder with the applicable persona name, such as `sdd-snapshot-agent`.
- The plan must ensure that equivalent but inconsistent openers are normalized.
- The plan must account for spacing and Markdown emphasis so the canonical form is applied consistently.
- Detailed subagent usage content must live in `subagent-guide.md`, not in `SKILL.md` or `companion-skills.md`.

Do not create a `subagent-guide.md` for a skill that does not use subagents unless repository conventions require a documented “not applicable” reference. Any such exception must be justified in the plan.

### Workstream G — Companion Skill Documentation Separation

#### Purpose

Plan the creation or revision of `companion-skills.md` files so they are strictly about skills and contain no subagent or agent-persona usage instructions.

#### Required Goals

- **G1 — Inventory existing companion-skill documents**
- **G2 — Separate skill relationships from subagent guidance**
- **G3 — Create missing companion-skill documents where needed**
- **G4 — Validate scope purity and cross-reference integrity**

#### Required Planning Coverage

For each skill, determine whether `companion-skills.md`:

- Exists and is compliant.
- Exists but mixes companion-skill content with subagent or agent-persona instructions.
- Needs to be created.
- Is unnecessary because the skill has no meaningful companion-skill relationships.

Every planned `companion-skills.md` must be strictly limited to skill relationships, including as applicable:

- Related skill names.
- When to use each companion skill.
- Sequencing or collaboration between skills.
- Inputs and outputs exchanged between skills.
- Boundaries between skill responsibilities.

The file must not contain:

- Instructions for spawning subagents.
- Agent-persona prompt openers.
- Detailed delegation procedures.
- Persona-specific execution guidance.

Any removed subagent content that remains useful must be planned for relocation to the applicable `subagent-guide.md`.

### Workstream H — Repository-Wide Validation and Release Preparation

#### Purpose

Plan integrated validation for the Phase 27 migration and prepare the repository for Git tag release target `1.21.0`.

#### Required Goals

- **H1 — Define repository-wide static validation**
- **H2 — Validate documentation structure and links**
- **H3 — Validate skill line-count compliance**
- **H4 — Validate migration completeness**
- **H5 — Prepare release target `1.21.0` evidence**

#### Required Validation Coverage

Plan validation that verifies at minimum:

- Every validation gate in every `@specs/phases/**/validation.md` file is marked completed.
- No agent-persona file under `@agent_personas` retains the `.yaml` extension unless an explicitly documented exception is approved.
- Every renamed persona file has a valid `.md` target.
- No active in-scope file instructs users to create, update, or enhance agent-persona files with a `.yaml` extension.
- No stale link or path points to a renamed persona `.yaml` file.
- Unrelated YAML references remain unchanged.
- Every `SKILL.md` has been audited.
- No `SKILL.md` contains detailed instructions for using or spawning agent personas that belong in a subagent guide.
- Every applicable `SKILL.md` contains the required section and three subsections.
- Every `SKILL.md` is no longer than 500 lines.
- Every skill that uses subagents has a compliant `subagent-guide.md`.
- Every subagent spawning pattern uses the required opener.
- Every applicable skill has a compliant `companion-skills.md`.
- No `companion-skills.md` contains subagent or agent-persona usage instructions.
- Links among `SKILL.md`, `companion-skills.md`, `subagent-guide.md`, and agent-persona files resolve correctly.
- Markdown syntax and repository-specific documentation checks pass.
- Tests, scripts, templates, examples, configuration files, and workflows that depend on persona paths remain consistent.
- Phase 27 release metadata and planning references consistently identify Git tag target `1.21.0`.

Include exact planned commands or validation mechanisms only when they can be verified from repository tooling. Otherwise, specify the required validation outcome without inventing commands.

## Dependency Ordering

The Phase 27 plan must define and justify at least the following dependency order:

1. **A1** inventories archived phase validation files before **A2** normalizes their gates.
2. **B1** inventories persona files and consumers before **B2** defines the rename map.
3. **B2** must complete before implementation of persona renames in **B3**.
4. **B2** and **B3** provide the authoritative target paths required by Workstream C.
5. **D1** and **D2** identify content that must be relocated before Workstreams E, F, and G are finalized.
6. **E1** and **F2** derive canonical structures from the `sdd-docs` reference files before repository-wide normalization.
7. Workstream F must define the destination for detailed subagent guidance before Workstream D removes that guidance from `SKILL.md`.
8. Workstream G must define the destination or removal treatment for mixed companion-skill content before affected documentation is rewritten.
9. Workstreams A through G must complete before Workstream H performs final integrated validation.
10. All Phase 27 acceptance criteria and validation evidence must be satisfied before creating Git tag `1.21.0`.

Identify tasks that can run in parallel, including:

- Archived validation inventory and persona inventory.
- Active documentation reference auditing and skill documentation inventory.
- Per-skill applicability analysis after canonical structures are known.
- Independent skill-document updates after shared conventions and rename mappings are finalized.

## Required Task Detail

For every ordered task in every workstream, document:

- Prerequisites.
- Blocking relationships.
- Parallel execution opportunities.
- Expected outputs.
- Completion criteria.
- Expected affected files or file groups.
- Validation evidence.
- Risks or migration concerns.

Tasks must be independently verifiable and ordered from the fewest dependencies to the most dependencies.

## Cross-Reference and Impact Analysis

Before finalizing the plan, classify discovered files into:

1. **Files requiring changes**
2. **Files that may require changes pending inspection**
3. **Files inspected and determined unaffected**
4. **Files to be created**
5. **Files to be renamed**
6. **Generated or external artifacts that must not be modified directly**

The impact analysis must cover:

- `@specs`
- `@docs`
- `@README.md`
- `@agent_personas`
- `@skills`
- Scripts
- Tests
- Templates
- Examples
- Installation or bootstrap tooling
- CI/CD workflows
- Configuration files
- Release metadata
- Internal Markdown links
- Any automation that discovers files by extension
- Any schema or parser assumptions associated with `.yaml`
- Any documentation linting or line-count enforcement

For every affected file group, state whether it is:

- A direct Phase 27 implementation target.
- A validation-only target.
- A planning-only target.
- A potentially affected consumer.
- Explicitly excluded.

## Migration and Compatibility Planning

The plan must address:

- Whether `.yaml` persona filenames are consumed programmatically.
- Whether any loader, discovery mechanism, glob, schema, test, or workflow assumes `.yaml`.
- Risks caused by renaming without updating all consumers.
- Case sensitivity and filename collision risks.
- Broken relative links.
- Duplicate `.yaml` and `.md` persona files.
- Content-format ambiguity after changing extensions.
- Stale examples and templates.
- Existing skill-specific variations.
- Information loss while reducing `SKILL.md` files to 500 lines or fewer.
- Circular references between skill documents.
- Rollback strategy if persona-file consumers fail.
- Release-blocking versus non-blocking findings.
- Whether temporary compatibility references are needed, without implementing them during planning.

## Non-Goals

Explicitly include the following Phase 27 non-goals unless repository inspection establishes a required dependency:

- Redesigning the substantive behavior or responsibilities of agent personas.
- Renaming agent-persona basenames beyond changing `.yaml` to `.md`.
- Adding invented companion-skill relationships.
- Adding invented delegatable personas.
- Creating subagent guides for skills that do not use subagents without a documented repository requirement.
- Changing unrelated YAML files or YAML references.
- Rewriting archived phase history beyond normalizing validation-gate completion.
- Changing runtime behavior unrelated to persona-file discovery or documentation consistency.
- Introducing unrelated skills, personas, workflows, tests, or architectural changes.
- Creating the `1.21.0` Git tag during the planning request.
- Producing release artifacts during the planning request.
- Implementing any Phase 27 deliverable during the planning request.

For each non-goal, explain why it is excluded and whether it may require a future phase.

## Phase-Level Dependencies

Document:

- Dependencies on earlier phases or decisions found in `@specs/plan.md`.
- Dependencies between the eight Phase 27 workstreams.
- Dependencies on current repository conventions.
- Dependencies on the `sdd-docs` reference implementation.
- Dependencies on validation or documentation tooling.
- Dependencies on release-version metadata.
- Any unresolved decision that must be recorded before implementation.

Do not invent a dependency on an earlier phase. If no explicit earlier-phase dependency exists, state that no such dependency was verified.

## Phase 27 Exit Criteria

Define objective and testable exit criteria mapped to workstreams and goals. At minimum, require evidence that:

1. All archived phase validation gates are completed and verified.
2. All applicable agent-persona files are renamed from `.yaml` to `.md`.
3. All required references to renamed persona files are updated.
4. Active specifications and documentation no longer instruct users to create, update, or enhance `.yaml` agent-persona files.
5. Unrelated YAML references are preserved.
6. Every `SKILL.md` has been audited.
7. Detailed subagent and persona usage instructions have been removed from `SKILL.md` and relocated where applicable.
8. Every applicable `SKILL.md` contains the standardized `Companion Skills and Agent Personas` section.
9. Every applicable section contains:
   - `Companion Skills`
   - `Delegatable Agent Personas`
   - `Subagent Usage Patterns`
10. Every `SKILL.md` contains 500 lines or fewer.
11. Every skill using subagents has a compliant `subagent-guide.md`.
12. Every planned subagent-spawning pattern uses:
    `**Act as the &lt;agent_persona&gt; agent persona ... **`
13. Every applicable skill has a `companion-skills.md` focused strictly on skills.
14. No `companion-skills.md` contains subagent or persona usage procedures.
15. All relevant links, paths, references, tests, and repository validations pass.
16. No stale in-scope `.yaml` agent-persona reference remains.
17. Phase 27 planning and release metadata consistently identify Git tag target `1.21.0`.
18. The repository is ready for the separately controlled creation of Git tag `1.21.0`.

Every exit criterion must identify:

- The responsible workstream.
- The responsible goal or goals.
- The required validation evidence.
- Whether failure blocks the `1.21.0` release.

## Required Phase 27 Output Structure

Update the planning specifications using this structure:

```text
Roadmap
└─ Phase 27 — Agent Persona Markdown Migration and Skill Subagent Guidance Standardization
   ├─ Objectives
   ├─ Deliverables
   ├─ Current State and Assumptions
   ├─ Workstream A — Archived Validation Gate Normalization
   ├─ Workstream B — Agent Persona File Extension Migration
   ├─ Workstream C — Active Specification and Documentation Reference Audit
   ├─ Workstream D — SKILL.md Agent Persona Guidance Audit
   ├─ Workstream E — Standardized Companion Skills and Agent Personas Sections
   ├─ Workstream F — Per-Skill Subagent Guides
   ├─ Workstream G — Companion Skill Documentation Separation
   ├─ Workstream H — Repository-Wide Validation and Release Preparation
   ├─ Cross-Reference and Impact Analysis
   ├─ Non-Goals
   ├─ Dependencies
   ├─ Risks and Migration Considerations
   └─ Exit Criteria
```

For each workstream include:

- Purpose
- Goals
- Scope
- Dependencies
- Ordered Tasks
- Expected Deliverables
- Acceptance Criteria
- Validation Steps
- Documentation Updates
- Risks and Migration Considerations
- Expected Affected Files or File Groups

## Planning Quality Requirements

The completed Phase 27 plan must:

- Be implementation-ready.
- Use specific and actionable tasks.
- Avoid vague requirements such as “update documentation as needed.”
- Identify search targets and expected replacement conditions.
- Separate inventory, migration, validation, and release-readiness activities.
- Preserve a clear distinction between skills, agent personas, and subagents.
- Prevent detailed subagent usage instructions from remaining in `SKILL.md`.
- Prevent subagent guidance from remaining in `companion-skills.md`.
- Avoid inventing skill relationships or persona delegation patterns.
- Include line-count validation for every `SKILL.md`.
- Include negative searches for stale `.yaml` persona references.
- Include link and path validation after renames.
- Include explicit rollback and compatibility considerations.
- Map deliverables and exit criteria to workstreams and goals.
- State verified facts separately from assumptions.
- Remain internally consistent with the existing roadmap.

## Critical Constraints

- **DO NOT IMPLEMENT ANY PLANNED WORK.**
- **ONLY UPDATE FILES UNDER `@specs/`.**
- Do not modify `@specs/phases/**/validation.md` during this planning request unless a planning specification under that path is explicitly part of the repository’s established planning process.
- Do not rename files under `@agent_personas`.
- Do not modify files under `@skills`.
- Do not modify files under `@docs`.
- Do not modify `@README.md`.
- Do not modify scripts.
- Do not modify tests.
- Do not modify templates.
- Do not modify configuration files.
- Do not modify workflows or CI/CD.
- Do not execute migrations.
- Do not create or update release artifacts.
- Do not create Git tag `1.21.0`.
- Do not perform remote operations.
- Do not remove or deprecate files.
- References to files outside `@specs/` must describe future Phase 27 implementation work only.
- Repository inspection outside `@specs/` is permitted only to gather planning evidence.
- If implementation conflicts are discovered, document them in the Phase 27 plan.
- If additional required implementation work is discovered, place it in the appropriate Phase 27 workstream with dependencies, tasks, validation requirements, risks, and acceptance criteria.
- If discovered work is unrelated to the Phase 27 objectives, record it as a non-goal or future-phase candidate rather than expanding Phase 27 without justification.

## Final Planning Validation

Before completing the planning request, verify that:

- Phase 27 appears in `@specs/plan.md`.
- The release target is consistently recorded as `1.21.0`.
- Every required workstream is present.
- Every workstream has prefixed goals.
- Every workstream has ordered, implementation-ready tasks.
- Every workstream has objective acceptance criteria.
- Every workstream has validation steps.
- Dependencies are explicit and correctly ordered.
- Exact files are named where verified.
- File groups and search targets are used where exact files are not yet verified.
- The impact analysis distinguishes required, conditional, unaffected, created, renamed, and non-editable artifacts.
- Every exit criterion maps to workstreams, goals, and validation evidence.
- No implementation work has been performed.
- No files outside `@specs/` have been modified.
