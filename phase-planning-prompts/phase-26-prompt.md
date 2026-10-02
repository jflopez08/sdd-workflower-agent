### Objective

Plan **Phase 26**, targeting Git tag **1.20.0**, by updating only:

- `@specs/plan.md`
- `@specs/constitution.md`
- Any other files within `@specs/` that must be updated to remain consistent with the plan

This request is for **planning only**. Do not implement any of the changes described below.

### Phase Context

#### Current State

Inspect and document the current repository state relevant to this phase, including:

- The current contents and organization of `README.md`
- The current specifications under `@specs/`
- The current documentation under `@docs/`
- The skills that are actually present under `@skills/`
- The current structure and contents of `@modes/sdd-workflower.yaml`
- The complete contents and relevant conventions of `@external-references/custom_modes.yaml`
- Existing agent personas and any references to subagents
- Existing repository metadata that identifies the current project name, status, or version
- Work completed in earlier phases on which Phase 26 depends

Verify rather than assume:

- The current repository version
- Whether the version is represented consistently across specifications, documentation, configuration, and release metadata
- Which skills currently exist under `@skills/`
- Which skills referenced by `@docs/ARCHITECTURE.md` are no longer present
- Whether a root-level `rules/` directory already exists
- Whether `@modes/sdd-workflower.yaml` currently references external rule files
- Whether the target mode schema supports rule-file references and a tool-groups list
- Whether the current mode incorrectly limits Bob to the `sdd-workflower-agent` project or another specific technology stack
- The exact tool-group syntax used by `@external-references/custom_modes.yaml`

Record all assumptions, uncertainties, and repository-state discrepancies in the plan. Do not silently convert assumptions into implementation requirements.

### Phase Goals

#### 1. Align the Repository Identity and Documentation

Plan the updates required for the repository to be consistently described as the **sdd-workflower agent for Bob**.

The repository should be presented as comprising:

- An agent mode
- A set of skills
- Agent personas intended for use by subagents

The plan must account for future updates to:

- `README.md`
- Applicable files under `@specs/`
- Applicable files under `@docs/`
- Repository descriptions, terminology, architecture explanations, examples, and internal cross-references that conflict with or omit the intended identity

Identify:

- Current names and descriptions that require replacement or clarification
- Direct and indirect references to the repository’s purpose
- Terminology that must be standardized
- Expected implementation files or file groups
- Documentation and configuration changes
- Validation criteria
- Compatibility or migration concerns created by terminology changes

The plan must ensure that references to the repository do not incorrectly present it as only a mode, only a skill collection, or an unrelated workflow system.

#### 2. Generalize the SDD Workflower Agent Scope

Plan an update to the identity statement in `@modes/sdd-workflower.yaml`.

The current statement:

> You are Bob, an expert spec-driven development (SDD) orchestrator for the sdd-workflower-agent project.

incorrectly limits the agent to work performed on the `sdd-workflower-agent` repository.

Plan to replace it with this project-neutral statement:

> You are Bob, an expert spec-driven development (SDD) orchestrator for software development projects.

The updated statement and the rest of the mode definition must make clear that:

- Bob can be used with any coding or software development project.
- Bob is not limited to the `sdd-workflower-agent` project or repository.
- Bob must derive project-specific context from the active repository, its specifications, its documentation, and the instructions provided for the current task.
- Bob must not assume a particular programming language, framework, architecture, platform, repository layout, deployment model, build system, test system, package manager, or software-development domain.
- Bob must preserve the spec-driven development role and orchestration responsibilities defined by the mode.
- References to the sdd-workflower agent may remain where they describe the mode package itself, its distribution, its implementation, or its documentation.
- References that incorrectly constrain Bob's operating scope to the `sdd-workflower-agent` repository must be generalized.
- Project-neutral wording must not weaken existing workflow requirements, specification gates, validation requirements, or orchestration responsibilities.

Inspect the complete contents of `@modes/sdd-workflower.yaml` for other statements that explicitly or implicitly restrict Bob to:

- The `sdd-workflower-agent` repository
- A particular repository structure
- A particular programming language or framework
- A particular architecture or platform
- A particular build, test, packaging, or deployment system
- A particular software-development domain
- Repository-specific paths presented as universal requirements
- Project-specific terminology that should instead be derived from the active project

Classify each discovered reference as one of the following:

- **Mode-package-specific:** It describes the sdd-workflower mode package itself and may remain project-specific.
- **Target-project-specific:** It describes the software project on which Bob is operating and must be generalized or dynamically derived.
- **Example-specific:** It is clearly identified as an example and may remain if it does not imply a universal constraint.
- **Ambiguous:** Its intended scope cannot be established without additional repository evidence and must be recorded as a planning question.

Do not replace valid references to the mode package merely because they contain `sdd-workflower`. The goal is to generalize the projects on which Bob can operate, not to remove the identity or name of the sdd-workflower mode.

#### 3. Update Repository Status and Version Information

Plan the future update of `README.md` so that it accurately reflects:

- The repository’s current implementation status
- The capabilities currently available
- The current release version
- The Phase 26 release target and Git tag `1.20.0`, where appropriate after implementation and release preparation
- Any limitations, incomplete areas, or maturity indicators that are supported by the repository state

Before defining version-related changes, plan discovery of all locations that contain:

- Version numbers
- Release status
- Phase status
- Badges
- Installation references
- Package or release metadata
- Changelog or release references
- Examples that pin or mention a version

The plan must distinguish between:

- The version currently present in the repository
- The version expected during Phase 26 implementation
- The version that should be shown only after the `1.20.0` release is ready
- Files that require updates
- Files that may require updates pending discovery
- Generated files or external references that should not be edited directly

Do not create the Git tag or perform release operations during this planning phase.

#### 4. Reconcile Architecture Documentation with Existing Skills

Plan a complete comparison between:

- Skill references in `@docs/ARCHITECTURE.md`
- Skills actually present under `@skills/`

The future implementation must remove from `@docs/ARCHITECTURE.md` mentions of skills that are no longer present in `@skills/`.

The plan must also identify:

- Stale descriptions that depend on removed skills
- Architecture diagrams, workflow descriptions, examples, or cross-references affected by those removals
- References to missing skills elsewhere in `@docs/`, `@specs/`, `README.md`, modes, personas, tests, templates, scripts, or configuration
- Cases where a referenced skill may have been renamed, moved, consolidated, or replaced rather than simply removed
- Whether removal of a stale skill reference requires surrounding prose to be rewritten for coherence
- Whether any remaining mode or persona behavior incorrectly depends on an absent skill

The plan must require evidence before classifying a skill as obsolete. A missing path alone must not trigger removal if repository history, redirects, aliases, generated content, or replacement components indicate a migration.

References to implementation locations outside `@specs/` describe future implementation work only.

As part of this work, inspect `@specs/constitution.md` for an explicit maintenance rule requiring `@docs/ARCHITECTURE.md` to remain synchronized with the skills and architecture actually present in the repository.

- If an equivalent maintenance rule already exists, verify that it is specific, actionable, and sufficient to prevent stale architecture references.
- If the rule exists but is vague, incomplete, or not objectively verifiable, plan its clarification in `@specs/constitution.md`.
- If no equivalent rule exists, plan the addition of a specific and actionable maintenance rule to `@specs/constitution.md`.
- Do not create a duplicate rule when an equivalent requirement is already present.
- Treat `@specs/constitution.md` as the authoritative location for this repository-level maintenance requirement unless repository evidence establishes a different source of authority.
- Ensure the planned rule requires `@docs/ARCHITECTURE.md` to be reviewed and updated whenever skills are added, removed, renamed, moved, consolidated, or replaced, or when their architectural responsibilities change.
- Ensure the planned rule requires references to absent skills to be removed or updated only after verifying whether those skills were renamed, moved, consolidated, generated, aliased, or replaced.

#### 5. Analyze the External Mode Reference and Enhance the SDD Workflower Mode

Plan a detailed, whole-file comparison of:

- `@modes/sdd-workflower.yaml`
- `@external-references/custom_modes.yaml`

The analysis must:

- Read and analyze the complete contents of both files
- Identify useful structures, conventions, and descriptive patterns present in `@external-references/custom_modes.yaml` but absent from `@modes/sdd-workflower.yaml`
- Ignore content whose purpose, terminology, assumptions, or operational guidance has an SRE tone
- Avoid importing SRE-specific responsibilities, incident-response behavior, production-operations assumptions, reliability ownership, observability duties, on-call processes, or infrastructure-management language
- Focus especially on the level of detail, structure, clarity, sequencing, and completeness used to describe workflow sections
- Preserve the identity and responsibilities of the sdd-workflower agent
- Preserve Bob's general applicability to any coding or software development project
- Avoid copying external-reference content mechanically when it is not applicable
- Treat `@external-references/custom_modes.yaml` as a reference for patterns and insights, not as an implementation source of truth
- Identify schema constraints and compatibility concerns before planning structural changes

Based on the comparison, plan future enhancements to `@modes/sdd-workflower.yaml`, including:

- Clearer workflow definitions
- Explicit workflow stages
- Entry conditions and prerequisites
- Inputs and expected outputs
- Responsibilities and boundaries
- Handoff points
- Decision points
- Validation gates
- Failure, retry, recovery, or escalation behavior where applicable
- Interactions with skills, personas, subagents, and tools
- Completion criteria
- Rules that remain directly mode-specific
- References to rules that should be extracted into separate files

The plan must specify how the future implementation will preserve valid existing behavior while incorporating applicable improvements.

#### 6. Extract, Categorize, and Format Specific and Actionable Rules

Plan the future creation or update of a root-level directory:

- Expected path: `@rules/`

If the repository’s path conventions indicate that `rules/` belongs elsewhere, record that discrepancy and plan an explicit decision before implementation. Do not silently choose a different location.

Plan an inventory of rules that are:

- Explicitly present in `@modes/sdd-workflower.yaml`
- Implied by repeated workflow instructions
- Cross-cutting rather than specific to a single workflow step
- Suitable for reuse across the mode, skills, personas, or subagents
- Specific, actionable, enforceable, and testable
- Duplicated or inconsistently expressed

##### Rule Quality Requirements

Every extracted rule must be **specific and actionable**.

A rule is specific and actionable only when it:

- States exactly what an agent, subagent, skill, or workflow must or must not do
- Identifies the condition or context in which the instruction applies when the rule is not universal
- Uses direct and unambiguous language
- Describes an observable action, constraint, or expected outcome
- Can be followed without requiring the reader to infer the intended behavior
- Can be objectively reviewed or validated
- Avoids vague guidance such as “use best practices,” “write good code,” “be careful,” or “ensure quality” unless it also defines the required behavior
- Avoids combining multiple unrelated requirements into one rule
- Uses mandatory language such as “must,” “must not,” “always,” or “never” only when the requirement is genuinely mandatory
- Uses conditional language when a rule applies only under specified circumstances
- Retains enough context to remain understandable after being extracted from `@modes/sdd-workflower.yaml`

When an existing or implied instruction is too vague to become an actionable rule, the plan must require one of the following:

1. Rewrite it as a concrete and verifiable instruction.
2. Split it into multiple independently actionable rules.
3. Keep it in the mode file if extracting it would remove essential workflow context.
4. Record it as an unresolved planning question if the intended behavior cannot be determined from repository evidence.

The plan must not allow speculative rules to be invented from weak implications. An implied rule may be extracted only when its intended behavior is supported by repeated instructions, workflow constraints, acceptance criteria, tests, repository conventions, or other concrete repository evidence.

##### Topic-Based Organization

Rules must be organized by topic. Each rule file must address one clearly defined concern and must not become a miscellaneous collection of unrelated instructions.

Categorize extracted rules by purpose and enforcement level. Expected categories should include, where applicable:

- `@rules/critical.md` for mandatory rules that must always be followed
- `@rules/code-style.md` for implementation and code-quality conventions
- `@rules/testing.md` for testing expectations, validation, and regression requirements
- `@rules/documentation.md` for documentation standards and synchronization requirements

Additional focused rule files may be planned when supported by the extracted rule inventory, such as:

- `@rules/workflows.md`
- `@rules/specifications.md`
- `@rules/subagents.md`
- `@rules/tools.md`
- `@rules/security.md`

Additional rule files must not be created merely to match this example list. Each proposed file must have a distinct topic, contain at least one supported rule, and avoid unnecessary overlap with other files.

Use repository-compatible, portable filenames. File names must:

- Use lowercase letters
- Use hyphens between words
- End in `.md`
- Clearly identify the topic of the rules
- Avoid spaces and ambiguous abbreviations

For example, use `code-style.md` rather than `code style.md`.

##### Required Rule File Format

Every rule file must use exactly this structural format:

```markdown
# <Name of the file>
- Rule #1
- Rule #2
- Rule #3
```

Apply the format as follows:

- The file must begin with exactly one level-one Markdown heading.
- The heading must contain the human-readable name of the file's topic.
- The heading must correspond to the filename.
- Every rule must appear as an unordered Markdown list item beginning with `- `.
- Each list item must contain one specific and actionable rule.
- Do not add introductory paragraphs before the heading.
- Do not add descriptive paragraphs between rules.
- Do not use tables.
- Do not use multiple heading levels to create subsections within a rule file.
- Do not use nested lists unless the active Bob rules format explicitly supports them and they are necessary to make a rule actionable.
- Do not add general commentary, rationale, examples, or implementation notes unless they are part of a concrete rule and are necessary to make that rule unambiguous.
- Do not include placeholder text such as `Rule #1` in implemented files. Replace every placeholder with an actual rule.
- Keep each rule focused on one behavior or constraint.

For example, the planned content structure for `@rules/testing.md` should be:

```markdown
# Testing
- Run the tests affected by a code change before marking the implementation task complete.
- Add or update regression tests when a change corrects a reproducible defect.
- Do not mark a validation task complete when its required test command fails.
```

The example illustrates the required structure only. The implementation must derive the actual rules from repository evidence rather than automatically copying these example rules.

##### Rule Categorization and Conflict Handling

The plan must define:

- The responsibility and scope of each proposed rule file
- The repository evidence supporting every extracted or implied rule
- Criteria for assigning a rule to a topic
- Criteria for deciding whether a rule belongs in `critical.md`
- How rules relevant to multiple topics will be assigned to one primary file
- How unnecessary duplication across rule files will be avoided
- How conflicts between rules will be identified and resolved
- Rule precedence, especially for critical rules
- How `@modes/sdd-workflower.yaml` will reference or load the rule files
- Which instructions must remain inline because they are mode-specific
- How to avoid weakening mandatory behavior during extraction
- How to remove duplication without losing essential context
- How rule references will be validated
- How skills, personas, and subagents may consume the rules, if supported
- Compatibility behavior if external rule loading is not supported by the mode schema

When the same requirement appears in multiple locations, the plan must identify a single authoritative rule and update future references to avoid maintaining conflicting copies.

A rule must be placed in `critical.md` only when violating it would:

- Break a mandatory workflow invariant
- Violate a non-negotiable repository constraint
- Permit an explicitly prohibited action
- Bypass a required safety, validation, or completion gate
- Cause the mode to operate outside its defined responsibilities

Do not place ordinary preferences or topic-specific practices in `critical.md` merely to emphasize them.

##### Rule Validation

The plan must require future validation proving that:

- Every file under `@rules/` has exactly one level-one heading.
- Every rule is represented as a top-level unordered Markdown list item.
- The heading corresponds to the file's topic and filename.
- Every rule is specific and actionable.
- Each rule describes an observable action, prohibition, condition, or result.
- No rule depends on vague or undefined language.
- No rule combines unrelated requirements.
- Rules are organized by topic.
- No rule file serves as an uncategorized miscellaneous collection.
- Rules are not unnecessarily duplicated across files.
- Mandatory instructions retain their original strength after extraction.
- Implied rules are supported by concrete repository evidence.
- Mode-specific workflow instructions remain inline when extraction would remove required context.
- `@modes/sdd-workflower.yaml` references every applicable rule file using valid paths and supported syntax.
- No rule file is orphaned, empty, or referenced through a stale path.
- Markdown linting and any Bob-specific rule validation succeed.

Do not create the `rules/` directory or any rule files during this planning phase.

#### 7. Add the Required Tool-Groups List

Plan an update to the end of `@modes/sdd-workflower.yaml` that provides a tool-groups list using the same applicable structure demonstrated by `@external-references/custom_modes.yaml`.

The planned tool-groups list must include:

- `read`
- `edit`
- `browser`
- `execute`
- `mcp`
- `skill`
- `todo`
- `subtask`
- `subagent`
- `mode`

The plan must require verification of:

- The exact schema and indentation expected by the mode format
- Whether the tool-group names are valid in the repository’s current Bob environment
- Whether each tool group must be listed as a scalar, object, capability declaration, or other structure
- Whether ordering has semantic meaning
- Whether duplicate or conflicting tool declarations already exist
- Whether permissions or boundaries must be documented
- Whether the section is required to be physically last or only logically final
- Whether comments, document terminators, or schema requirements affect placement

The plan must use the external file as a structural reference while avoiding unrelated SRE-specific content.

#### 8. Preserve Specification, Documentation, and Configuration Consistency

Plan a repository-wide consistency pass covering:

- `README.md`
- `@specs/`
- `@docs/`
- `@skills/`
- Agent personas
- `@modes/`
- The planned `@rules/` directory
- Tests and validation tooling
- Scripts
- Installation or setup scripts
- CI/CD and automation configuration
- Examples and templates
- Package and release metadata
- User-facing and internal cross-references

The consistency plan must verify:

- Repository naming
- The description of the sdd-workflower agent and its components
- The distinction between the sdd-workflower mode package and Bob's target software project
- Bob's project-neutral operating scope
- Current status and version
- Skill inventory
- Mode-to-skill relationships
- Mode-to-persona and subagent relationships
- Rule paths and references
- Tool-group declarations
- Workflow terminology
- Stale paths
- Missing targets
- Release references for `1.20.0`

References to these locations describe future implementation work only. Do not modify them during this planning phase.

### Cross-Reference and Impact Analysis

Before defining the final task sequence, plan repository-wide searches for:

- `sdd-workflower`
- `sdd-workflower-agent`
- The exact phrase `for the sdd-workflower-agent project`
- Statements that define Bob's operating scope
- Hard-coded language, framework, architecture, build, test, packaging, or deployment assumptions
- Historical or alternative repository names discovered during inspection
- Existing repository-purpose descriptions
- Current and obsolete version strings
- Current phase or release-status statements
- Every skill named in `@docs/ARCHITECTURE.md`
- Every directory entry under `@skills/`
- Rule-like directives in `@modes/sdd-workflower.yaml`
- Existing references to `rules/` or rule files
- Existing tool-group declarations
- `read`
- `edit`
- `browser`
- `execute`
- `mcp`
- `skill`
- `todo`
- `subtask`
- `subagent`
- `mode`
- SRE-specific terminology that must not be transferred from the external reference

The analysis should cover, where applicable:

- `@specs/`
- `@docs/`
- `@scripts/`
- `@skills/`
- Agent personas
- `@modes/`
- Tests
- Installation scripts
- CI/CD workflows
- Configuration files
- Templates and examples
- Package or release metadata
- User-facing documentation
- Internal cross-references

The plan must classify findings as:

- Files that will require implementation changes
- Files that may require changes pending analysis
- Files inspected but determined not to require changes
- Generated files that should be updated through their source or generator
- External reference files that must not be modified
- Historical files or examples that should remain unchanged but may need annotations

`@external-references/custom_modes.yaml` must be treated as a read-only external reference unless repository policy explicitly states otherwise.

### Dependency and Task Ordering

Order the planned work according to actual dependencies rather than the order in which goals are listed.

The sequence should generally follow this dependency model:

1. Inspect repository conventions, existing Phase 26 planning state, and prior-phase dependencies.
2. Inventory relevant files, current version references, skills, personas, modes, rules, and documentation.
3. Establish the authoritative repository identity, terminology, current status, and intended `1.20.0` release wording.
4. Distinguish the sdd-workflower mode package from the target project and identify project-specific assumptions in the mode.
5. Compare the skill inventory with `@docs/ARCHITECTURE.md` and classify stale references.
6. Analyze the complete `@modes/sdd-workflower.yaml` and `@external-references/custom_modes.yaml` files.
7. Separate applicable workflow-description insights from excluded SRE-specific content.
8. Define the intended enhanced mode structure.
9. Inventory and classify explicit and implied rules.
10. Define the `@rules/` structure, file responsibilities, precedence, and mode integration.
11. Define the required tool-groups list and validate its expected schema.
12. Plan mode and rule changes before dependent documentation updates.
13. Plan updates to `README.md`, `@docs/`, and applicable specifications after the intended architecture is established.
14. Plan repository-wide validation, stale-reference checks, schema checks, and workflow regression tests.
15. Plan version and release-readiness updates for Git tag `1.20.0`.
16. Place cleanup of obsolete wording, duplicated inline rules, and stale references last.
17. Require validation before any destructive removal or release operation.

For every task, identify:

- Prerequisites
- Tasks it blocks
- Tasks that block it
- Whether it can run in parallel with other tasks
- Expected output
- Completion criteria

### Required Plan Structure

For each Phase 26 goal, update the plan with the following sections.

#### Scope

Define:

- What is included
- What is excluded
- The boundaries of the planned work
- Which external references are read-only
- Which changes belong to future implementation rather than this planning phase

#### Dependencies

Identify:

- Technical prerequisites
- Dependencies on earlier tasks or phases
- External references
- Required skills, tools, personas, or workflows
- Schema and validation tooling
- Decisions that must be resolved before implementation
- Dependencies among mode, rule, documentation, and release updates

#### Ordered Tasks

Provide implementation-ready planning tasks that:

- Are specific and independently verifiable
- Begin with discovery and the fewest dependencies
- Progress toward tasks with the most dependencies
- Identify affected components or file groups
- Separate discovery, analysis, modification, validation, migration, and cleanup
- Distinguish parallelizable work from strictly sequential work
- Preserve the planning-only boundary

#### Expected Deliverables

List the artifacts that a future implementation should create or update, including as applicable:

- Updated `README.md`
- Updated `@specs/` files
- Updated `@docs/` files
- Corrected `@docs/ARCHITECTURE.md`
- Enhanced `@modes/sdd-workflower.yaml`
- Project-neutral identity and operating-scope wording for Bob
- Updated `@specs/constitution.md` if its architecture maintenance rule is absent or insufficient
- New categorized files under `@rules/`
- Validation fixtures or tests
- Updated release or version metadata
- Release notes or changelog updates
- Git tag `1.20.0`, created only after implementation and validation

#### Acceptance Criteria

Use objective, testable criteria. At minimum, plan criteria proving that:

- The repository is consistently described as the sdd-workflower agent for Bob.
- The mode identifies Bob as an expert spec-driven development orchestrator for software development projects.
- The mode does not state or imply that Bob can operate only on the `sdd-workflower-agent` project.
- Bob derives project-specific context from the active repository and task rather than assuming a language, framework, architecture, platform, repository layout, or toolchain.
- Valid references to the sdd-workflower mode package remain intact.
- The agent is accurately described as comprising an agent mode, skills, and personas for subagents.
- `README.md` reflects the verified status and appropriate version.
- Version references are consistent with the `1.20.0` release plan.
- `@docs/ARCHITECTURE.md` does not present absent skills as current components.
- Renamed or replaced skills are handled accurately rather than incorrectly deleted from the narrative.
- Applicable workflow-description insights from the external reference are incorporated into the mode plan.
- No SRE-oriented behaviors or responsibilities are introduced.
- Reusable rules are categorized without weakening mandatory instructions.
- The mode references rule files using a supported and valid mechanism.
- The tool-groups list contains all ten required groups.
- The resulting YAML is syntactically and structurally valid.
- Documentation, specifications, mode behavior, rules, skills, and personas remain consistent.
- No implementation changes occur during the planning phase.

#### Validation Steps

Include, where relevant:

- Repository-wide reference searches
- Stale-name, stale-path, stale-version, and missing-target searches
- Skill inventory comparison
- YAML parsing
- Mode schema validation
- Rule-reference resolution checks
- Markdown linting and link checks
- Documentation consistency checks
- Tests for workflows affected by mode restructuring
- Tests for persona, subagent, and skill integration
- Tool-group schema and capability validation
- Regression checks ensuring existing valid mode behavior is preserved
- Checks that excluded SRE terminology or responsibilities were not introduced
- Release-readiness checks for `1.20.0`
- Confirmation that external reference files were not modified
- Final confirmation that obsolete references were removed only after their status was verified
- Search the entire mode for `sdd-workflower-agent` and classify each occurrence as mode-package-specific, target-project-specific, example-specific, or ambiguous
- Review the resulting mode from the perspective of unrelated projects using different languages, frameworks, layouts, test systems, and deployment models
- Validate that each rule file has one level-one heading followed only by top-level unordered list rules
- Review every rule for specificity, actionability, objective verifiability, duplication, conflict, and repository evidence

#### Documentation Updates

Identify all documentation that may require future modification and state what each update should explain.

At minimum, evaluate:

- `README.md`
- `@docs/ARCHITECTURE.md`
- Other relevant files under `@docs/`
- Relevant files under `@specs/`
- Documentation associated with skills
- Documentation associated with personas or subagents
- Mode usage and configuration documentation
- Rule-authoring or rule-loading documentation
- Installation and setup documentation
- Release notes or changelog files
- Examples and templates

#### Risks and Migration Considerations

Address:

- Breaking changes to mode configuration
- Unsupported YAML fields or tool-group syntax
- Differences between the external reference schema and the repository’s active schema
- Accidental introduction of SRE responsibilities
- Loss of behavior when rules are extracted
- Conflicting or duplicated rules
- Ambiguous rule precedence
- Broken references to new rule files
- Skills incorrectly classified as removed
- Documentation becoming inconsistent with implementation
- Partial migration states in which mode changes and rule files are not deployed together
- Compatibility with existing Bob installations
- Compatibility with personas, subagents, and skills
- User-facing impact
- Automation and installation impact
- Stale version or release references
- Premature presentation of `1.20.0` as released
- Rollback or recovery if the enhanced mode fails validation
- Risk of creating Git tag `1.20.0` before all acceptance gates pass
- Over-generalizing the mode and weakening useful SDD responsibilities or workflow constraints
- Retaining repository-specific wording that causes Bob to treat unrelated projects as the `sdd-workflower-agent` repository
- Removing valid references to the sdd-workflower mode package while generalizing target-project language
- Leaving hard-coded path, technology, or toolchain assumptions elsewhere in the mode

#### Expected Affected Files or File Groups

List exact paths when known and discovery targets when paths require verification.

Expected future implementation targets include:

- `README.md`
- `@specs/plan.md`
- Other applicable files under `@specs/`
- `@docs/ARCHITECTURE.md`
- Other applicable files under `@docs/`
- `@modes/sdd-workflower.yaml`
- New or updated files under `@rules/`
- Relevant metadata, changelog, release, test, schema, installation, CI/CD, example, and template files discovered during analysis

Read-only or inventory targets include:

- `@external-references/custom_modes.yaml`
- `@skills/`
- Agent persona directories and files
- Existing schemas or validators
- Prior-phase specifications and release records

For each path or file group, classify the expected action as:

- Inspect
- Create
- Update
- Move or rename
- Deprecate
- Remove
- Validate only
- Do not modify

Do not modify these files during this planning phase unless they are within `@specs/` and are explicitly required to keep the specifications consistent.

### Phase-Level Deliverables

The updated specification must provide:

- A complete plan for Phase 26
- Git tag release target `1.20.0`
- A dependency-ordered task sequence
- Traceability from every goal to tasks, deliverables, validation steps, and acceptance criteria
- A repository identity and terminology alignment strategy
- A project-neutral identity and operating-scope strategy for Bob
- A constitution-check strategy that codifies a specific and actionable `@docs/ARCHITECTURE.md` maintenance rule when absent or insufficient
- A version and release-status synchronization strategy
- A verified skill-to-architecture reconciliation strategy
- A whole-file mode comparison and enhancement strategy
- Explicit criteria for excluding SRE-oriented content
- A rule extraction, evidence, topic-based categorization, formatting, precedence, integration, and validation strategy
- A plan for the complete tool-groups list
- A list of expected implementation artifacts
- A repository-wide cross-reference and impact-analysis strategy
- Validation gates for mode, documentation, rules, and release changes
- Migration and backward-compatibility considerations
- Clear implementation boundaries
- No implementation changes outside `@specs/`

### Phase-Level Acceptance Criteria

The planning work is complete when:

- Every Phase 26 goal is represented in `@specs/plan.md`.
- Every goal includes scope, dependencies, ordered tasks, deliverables, acceptance criteria, validation steps, documentation impacts, risks, and expected affected files.
- Tasks are ordered from the fewest dependencies to the most dependencies.
- Cross-goal dependencies are explicit.
- The plan distinguishes the current version from release target `1.20.0`.
- The plan prevents `1.20.0` from being presented as released before validation and release completion.
- The repository identity is consistently defined as the sdd-workflower agent for Bob.
- The mode, skills, and personas-for-subagents composition is explicitly covered.
- The planned mode describes Bob as an SDD orchestrator for software development projects and does not limit Bob to the `sdd-workflower-agent` repository.
- The plan distinguishes valid mode-package references from target-project assumptions.
- The plan checks `@specs/constitution.md` and avoids duplicating an equivalent architecture maintenance rule.
- Skill references in `@docs/ARCHITECTURE.md` are planned for evidence-based reconciliation.
- The comparison of both YAML files is explicitly whole-file and not sample-based.
- Applicable workflow-description patterns are separated from excluded SRE content.
- Rule extraction preserves meaning, priority, context, and enforceability.
- Every planned rule is specific, actionable, supported by repository evidence, and organized by topic.
- Every rule file uses exactly one level-one heading followed by top-level unordered list items, with one independently actionable rule per item.
- The expected `rules/` categories and integration mechanism are defined.
- The tool-groups plan includes `read`, `edit`, `browser`, `execute`, `mcp`, `skill`, `todo`, `subtask`, `subagent`, and `mode`.
- Schema, syntax, reference, documentation, and regression validation are planned.
- Files outside `@specs/` are identified only as future implementation targets.
- The plan is internally consistent with other relevant files under `@specs/`.
- No requested implementation has been performed.

### Critical Constraints

- **DO NOT IMPLEMENT THESE CHANGES.**
- **ONLY UPDATE `@specs/plan.md` AND OTHER FILES WITHIN `@specs/` THAT REQUIRE CORRESPONDING UPDATES.**
- Do not create, rename, move, edit, deprecate, or remove implementation files.
- Do not modify `README.md` during this planning phase.
- Do not modify `@docs/`, `@scripts/`, tests, installation scripts, skills, agent personas, modes, workflows, rules, or configuration.
- Do not create the `rules/` directory during this planning phase.
- Do not modify `@modes/sdd-workflower.yaml` during this planning phase.
- Do not modify `@external-references/custom_modes.yaml`.
- Treat `@external-references/custom_modes.yaml` as a read-only source of structural insights.
- Do not copy SRE-oriented content into the planned mode enhancements.
- Do not describe Bob as operating exclusively on the `sdd-workflower-agent` project.
- Keep Bob's target-project scope general and applicable to any coding or software development project.
- Do not remove valid references that describe the sdd-workflower mode package itself.
- Do not weaken SDD workflows, specification gates, validation requirements, or orchestration responsibilities while generalizing the mode.
- Check `@specs/constitution.md` before planning a new `@docs/ARCHITECTURE.md` maintenance rule, and do not duplicate an equivalent rule.
- Do not plan vague, subjective, non-verifiable, unsupported, or duplicative rules.
- Organize rules by topic and require exactly one level-one heading followed by top-level unordered list items in every rule file.
- Do not perform repository or remote operations.
- Do not create Git tag `1.20.0`.
- Do not execute the planned migration.
- Do not create release artifacts.
- Do not remove stale architecture references during this planning phase.
- Do not remove or deprecate skills.
- References to files outside `@specs/` must describe future implementation work only.
- If the existing repository state conflicts with this request, document the discrepancy in the plan instead of resolving it through implementation.
- If the mode schema does not support an intended external-rule or tool-group structure, document the incompatibility and plan a compatible resolution rather than inventing unsupported syntax.
- If additional implementation work is discovered, add it to the plan with appropriate dependencies, impacts, acceptance criteria, and validation steps.