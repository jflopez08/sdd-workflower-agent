/sdd-docs

## Objective

Plan **phase 25**, targeting tag version **1.19.0**, by updating only:

- @specs/plan.md
- Any other files within @specs/ that must be updated to remain consistent with the plan

This request is for planning only. Do not implement any of the changes described below.

## Phase 25 Goals

### 1. Rename the Repository

Plan the repository rename from `sdd-workflow` to `sdd-workflower-agent`.

The plan must account for:

- Renaming the local repository
- Renaming the origin repository
- Updating the configured Git remote as needed
- Identifying and updating all files that reference the previous repository name

### 2. Rename the Agent Personas Directory

Plan the following directory rename:

- From `agents`
- To `agent_personas`

Identify all files and references that must be updated because of this rename.

### 3. Consolidate Skills Under a Root Skills Directory

Plan the creation of a `skills` directory at the repository root.

The following skill directories must be moved into that directory:

- `git-workflows`
- `release-prepare`
- `sdd-docs`
- `task-run`
- `sdd-rotate-phase`
- `quick-commit`
- `sdd-validate`
- `python-qa`
- `go-qa`
- `release-run`
- `release-publish`
- `task-merge`
- `sdd-plan-next-phase`
- `rust-qa`
- `task-verify`
- `sdd-populate-tasks`
- `task-implement`
- `sdd-status`
- `task-commit`

The plan must identify any path references that require updates, including references in:

- @specs
- @docs
- @scripts
- Installation scripts
- Any other affected repository files

### 4. Document the Repository Architecture

Plan an analysis of the complete workflow involving:

- Skills in @skills
- Agent personas in @agents_personas

Based on that analysis, plan the creation of:

- @docs/ARCHITECTURE.md

The architecture document must describe the complete workflow and interactions among the skills and agent personas.

### 5. Create the `sdd-workflower` Mode

Using the architecture defined in @docs/ARCHITECTURE.md, plan the creation of a YAML mode named `sdd-workflower`.

The mode must be based on:

- @docs/ARCHITECTURE.md
- @external-references/custom_modes.yaml
- @external-references/spec-driven-dev-spec-kit.yaml

Implementation of the mode must use the `create-mode` skill.

The resulting YAML file must be placed in a `modes` directory at the repository root.

The plan must specify:

- The proposed YAML filename
- The expected root-level path
- The responsibilities of the mode
- How the mode coordinates the skills and agent personas
- How the mode incorporates the workflows currently handled by `task-run` and `release-run`

### 6. Deprecate and Remove Superseded Skills

After the `sdd-workflower` mode has been created and validated, plan the deprecation and removal of:

- `task-run`
- `release-run`

Their removal must occur only after the new mode can fully handle both existing workflows.

The plan must include:

- Validation criteria proving functional coverage
- Migration of references and dependencies
- Removal of obsolete files and configuration
- Updates to documentation, scripts, and installation logic
- Any necessary backward-compatibility or migration considerations

## Planning Requirements

For each goal, update the phase 25 plan with:

- Scope
- Dependencies
- Ordered tasks
- Expected deliverables
- Acceptance criteria
- Validation steps
- Documentation updates
- Risks and migration considerations
- Files or file groups expected to be affected during implementation

Order the planned tasks according to their dependencies, beginning with the tasks that have the fewest dependencies and progressing toward those with the most dependencies.

## Critical Constraints

- **DO NOT IMPLEMENT THESE CHANGES.**
- **ONLY UPDATE @specs/plan.md and any other files within @specs/ that require corresponding updates.**
- Do not rename the rep[118;1:3uository.
- Do not rename or move directories.
- Do not modify @docs, @scripts, installation scripts, skills, agent personas, modes, or implementation files.
- Do not create @docs/ARCHITECTURE.md during this planning phase.
- Do not create the `sdd-workflower` YAML mode during this planning phase.
- Do not deprecate or remove `task-run` or `release-run` during this planning phase.
- References to files outside @specs/ must describe future implementation work only.
