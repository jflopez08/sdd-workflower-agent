# Planning Prompt: Phase 28 for Git Tag `1.22.0`

You are working in the SDD Workflower repository. Plan **Phase 28**, targeting git tag release **`1.22.0`**.

## Mission

Create a complete, implementation-ready Phase 28 planning package under `@specs/phases/phase-28` that covers every workstream below, reflects the repository's actual current state, preserves established project conventions, and defines verifiable completion gates for release `1.22.0`.

This is a **planning task**, not an implementation task. Inspect the repository before proposing changes. Do not invent files, schemas, skills, personas, CI jobs, validation behavior, installer behavior, or conventions that are not present. Where the requested behavior requires a design decision, record the decision, alternatives, risks, dependencies, rollback implications, and acceptance criteria in the phase plan.

## Required preparation

1. Read the repository-level contributor and agent guidance, including any existing `AGENT.md` files.
2. Use the **`/init` skill** to create any required `AGENT.md` files before finalizing the phase plan. Do not hand-author substitutes when `/init` is applicable.
3. Inspect at minimum:
   - `@rules`
   - `@specs`, especially existing phase structure and Phase 27
   - `@docs`
   - `@skills`, including all `SKILL.md`, `README.md`, and `subagent-guide.md` files
   - `@skills/sdd-docs/README.md`
   - `@agent_personas`
   - `@modes/sdd-workflower.yaml`
   - `@scripts/validate-skill.sh`
   - CI workflow/configuration files
   - `@install.sh` and `@install.ps1`
   - `@external-references/custom_modes.yaml`
   - `@CHANGELOG.md`
   - `@release-notes/RELEASE_NOTES.md`
   - `@VERSION`
   - `@README.md`
   - `@specs/phases/phase-27/notes.md`
4. Identify existing validation commands, release rotation procedures, installer conventions, supported shell/PowerShell environments, and documentation patterns.
5. Build an inventory before planning:
   - Current ordered/unordered rule files
   - Skills and their companion-skill table formats
   - Skills that spawn subagents
   - Skills missing `README.md`
   - All `subagent-guide.md` files and their openers
   - All agent personas
   - Current CI checks
   - Current installer flags, behaviors, and output conventions
   - Existing mode slugs and the structure of `custom_modes.yaml`

## Required Phase 28 workstreams

### 1. Ordered rule-file naming

Plan the rename of every rule file in `@rules` so each filename starts with a zero-padded numeric load-order prefix:

- `01-...`
- `02-...`
- `03-...`
- and so on

For example, `critical.md` may become `01-critical.md` when it is the first rule loaded.

The plan must:

- Determine the intended canonical load order from repository evidence.
- Provide an explicit old-to-new rename map.
- Identify and update every reference to renamed rule files.
- Preserve stable ordering and avoid collisions.
- Define validation for gaps, duplicates, malformed prefixes, and stale references.
- Consider backward compatibility and upgrade/downgrade behavior for previously installed rule names.

### 2. Document the rule naming convention

Plan updates to the appropriate files in `@specs` and `@docs` to document:

- The zero-padded numeric prefix convention.
- How order is determined.
- How new rule files are inserted or appended.
- Whether renumbering is allowed and what compatibility impact it has.
- How validation enforces the convention.

### 3. Normalize Companion Skills references

For every `@skills/**/SKILL.md`, plan updates to the **Companion Skills** subsection so each companion skill is referenced using only its plain skill name, with no link to another `SKILL.md`.

The table cell must contain the plain name, for example:

```text
skill_name
```

It must not contain a Markdown link, repository path, or inline-code formatting unless the repository's actual schema proves that another interpretation is required. Inventory all affected files and define a check that prevents regression.

### 4. Add `uses_subagents` metadata

Plan a frontmatter metadata flag named `uses_subagents` for every `SKILL.md` so skills that spawn subagents can be identified programmatically.

The plan must define:

- The exact type and allowed values, preferably a YAML boolean unless existing frontmatter conventions require otherwise.
- Whether the field is mandatory for every skill.
- How true/false is determined from repository evidence.
- The complete inventory of skills expected to use `true` and `false`.
- Updates to `@scripts/validate-skill.sh` if required.
- Validation for missing, duplicate, malformed, quoted, or inconsistent values.
- A consistency check between `uses_subagents: true`, subagent documentation, and actual skill instructions.

### 5. Enforce the canonical subagent opener in CI

Plan a CI check for every `subagent-guide.md` that enforces an opener matching the canonical form:

```text
Act as the <agent_persona_name> agent persona
```

The plan must specify:

- The exact regex or parser behavior.
- Whether leading headings, whitespace, punctuation, or Markdown formatting are allowed.
- Case-sensitivity.
- How the persona name is validated against `@agent_personas`.
- Actionable failure output including the failing path and expected opener.
- Local validation parity with CI.
- Positive and negative test fixtures or equivalent tests.

Do not leave the requirement as only a broad regex such as `Act as the.*agent persona`; define behavior precisely enough to avoid false positives.

### 6. Add missing skill READMEs

Audit all directories directly under `@skills` and identify those missing `README.md`. Plan creation of one quick-reference README for each missing file, using `@skills/sdd-docs/README.md` as the structural and quality example.

For each README, require at minimum:

- Skill purpose.
- When to use it.
- Inputs or prerequisites.
- Typical workflow.
- Outputs/artifacts.
- Companion skills, where applicable.
- Subagent usage, consistent with `uses_subagents`.
- A concise example.
- Links to relevant local documentation without duplicating `SKILL.md` unnecessarily.

Include a complete affected-skill inventory and a validation method for README coverage.

### 7. Add SDD lifecycle agent personas to the mode definition

Within `roleDefinition` in `@modes/sdd-workflower.yaml`, plan a new **SDD LIFECYCLE AGENT PERSONAS** section that documents the personas in `@agent_personas`, modeled on the existing **SDD LIFECYCLE SKILLS** section.

The plan must:

- Inventory all personas.
- Define how each persona is named and summarized.
- Preserve valid YAML scalar structure and indentation.
- Prevent drift between the persona directory and mode documentation.
- Define tests or validation for completeness and uniqueness.

### 8. Document the required subagent-spawn opener

Within **STRUCTURED SDD WORKFLOWS** in `customInstructions` of `@modes/sdd-workflower.yaml`, plan explicit documentation that all subagents must be spawned with:

```text
Act as the <agent_persona_name> agent persona
```

Ensure this wording aligns exactly with the CI rule in Workstream 5 and with every `subagent-guide.md`.

### 9. Redesign installation and version selection

Plan coordinated updates to `@install.sh` and `@install.ps1`.

#### Installation destinations

The scripts must install:

- Every directory inside `@skills` to:
  - Linux/macOS: `~/.bob/skills`
  - Windows: `$HOME\.bob\skills`
- Every file inside `@agent_personas` to:
  - Linux/macOS: `~/.bob/agents`
  - Windows: `$HOME\.bob\agents`
- Every file inside `@rules` to:
  - Linux/macOS: `~/.bob/rules-sdd-workflower`
  - Windows: `$HOME\.bob\rules-sdd-workflower`

The implementation must be agnostic to the number and names of skills, persona files, and rule files present.

#### Mode installation

All modes live in:

- Linux/macOS: `~/.bob/settings/custom_modes.yaml`
- Windows: `$HOME\.bob\settings\custom_modes.yaml`

Inspect `@external-references/custom_modes.yaml` and the actual structure of `@modes/sdd-workflower.yaml`. Plan a safe, idempotent YAML-aware procedure that adds or updates the mode by slug without:

- Producing invalid YAML.
- Duplicating the mode.
- Overwriting unrelated modes.
- Losing comments or user content where preservation is feasible.
- Leaving a partially written file after failure.

Require backup, temporary-file, atomic-write, parse-validation, duplicate-slug detection, and rollback behavior. Do not plan fragile text concatenation unless repository evidence and validation prove it safe.

#### Version install, upgrade, and downgrade

For skills, personas, rules, and modes, design a consistent procedure that supports installation of a specific git tag release. Requirements:

- Default to the latest release.
- Support explicit tag `1.22.0` and other valid release tags.
- Add documented flags and a help menu if absent.
- Define tag discovery, download/source selection, validation, and failure behavior.
- Avoid executing untrusted remote content directly.
- Verify that all artifacts come from the same selected tag.
- Define upgrade and downgrade semantics.
- Address stale artifacts that existed in one version but not another.
- Back up replaced content and define restoration behavior.
- Preserve unrelated user-created content.
- Define offline/local-clone behavior if supported by current scripts; otherwise document its absence.
- Keep Bash and PowerShell behavior equivalent.

#### Installer UX

Plan detailed, well-colorized, accessible output for both scripts:

- Consistent status levels such as info, success, warning, and error.
- Color only when the terminal supports it, with a no-color path.
- Selected version and resolved destinations.
- Per-artifact summaries.
- Clear dry-run or preview behavior if introduced.
- Useful error messages and nonzero exit codes.
- Final summary and next steps.

#### Installer tests

Include tests or validation scenarios for:

- Fresh install.
- Reinstall of the same version.
- Upgrade.
- Downgrade.
- Latest-version resolution.
- Invalid/nonexistent tag.
- Paths containing spaces.
- Missing destination directories.
- Existing unrelated custom modes.
- Existing same-slug mode.
- Malformed `custom_modes.yaml`.
- Interrupted or failed installation.
- No-color/noninteractive environment.
- Dynamic addition/removal of skills, personas, and rules.
- Linux/macOS and Windows parity.

### 10. Complete release rotation and phase closure

At the end of the plan, include release rotation for `1.22.0` and require appropriate updates to:

- `@CHANGELOG.md`
- `@release-notes/RELEASE_NOTES.md`
- `@VERSION`

Also require:

- All gates in `plan.md`, `tasks.md`, and `validation.md` to be marked only after evidence exists.
- Status in each phase file to be set to `Completed` only when all required gates pass.
- Creation of `@specs/phases/phase-28/notes.md`, modeled on `@specs/phases/phase-27/notes.md`, with reflections, decisions, deviations, lessons learned, residual risks, and follow-up items.
- Verification that the tag, version files, changelog, release notes, and installer default/latest behavior agree.

### 11. Refresh codebase-status documentation

Plan updates to relevant files in `@docs` and to `@README.md` so they accurately reflect the post-Phase-28 codebase, including:

- Ordered rules.
- Skill README coverage.
- Companion-skill reference convention.
- `uses_subagents` metadata.
- Canonical subagent opener and CI enforcement.
- Agent persona documentation.
- Installer destinations and version-selection behavior.
- Release version `1.22.0`.

Identify exact candidate files after repository inspection rather than using a blanket “update docs” task.

### 12. Generate AGENT.md files via `/init`

Use the `/init` skill to create the required `AGENT.md` files. The plan must identify:

- Which repository scopes need an `AGENT.md`.
- Why each scope needs one.
- How generated guidance interacts with parent guidance.
- How the generated files will be validated and kept current.

Do not duplicate or overwrite existing instructions without comparison and an explicit migration decision.

## Required planning artifacts

Create or update the Phase 28 package using the repository's established phase template. At minimum, produce:

```text
@specs/phases/phase-28/
  plan.md
  tasks.md
  validation.md
  notes.md
```

If the repository template includes additional files, include them as required.

### `plan.md`

Include:

- Phase metadata: Phase 28, target `1.22.0`, initial status, owners/placeholders according to repository convention.
- Current-state findings and inventory.
- Scope and non-goals.
- Workstream-by-workstream design.
- Dependencies and sequencing.
- File impact map.
- Compatibility and migration strategy.
- Installer architecture for Bash and PowerShell.
- YAML mode update strategy.
- CI and validation design.
- Risks, mitigations, rollback strategy, and open questions.
- Entry and exit gates.
- Release rotation and phase closure steps.

### `tasks.md`

Create atomic, ordered, implementation-ready tasks with stable IDs. For each task include:

- Workstream mapping.
- Exact files or discovery glob.
- Prerequisites/dependencies.
- Implementation action.
- Acceptance criteria.
- Validation command or evidence.
- Documentation impact.
- Rollback notes where relevant.

Tasks must cover discovery, implementation, tests, docs, release rotation, `/init`, and closure. Do not combine unrelated changes into a single catch-all task.

### `validation.md`

Build a traceability matrix from all 12 workstreams to:

- Task IDs.
- Files/artifacts.
- Automated checks.
- Manual checks only where automation is impractical.
- Expected results.
- Gate status.

Include concrete validation for shell syntax, PowerShell parsing, YAML parsing, duplicate slugs, idempotency, tag selection, artifact parity, rule ordering, stale references, frontmatter, companion-skill formatting, canonical openers, README coverage, docs, release metadata, and phase completion.

### `notes.md`

Seed the file using the structure of Phase 27's notes, but leave implementation-specific outcomes as explicit placeholders until work is executed. Include headings for:

- Summary.
- Decisions.
- Deviations from plan.
- Validation evidence.
- Release rotation evidence.
- Lessons learned.
- Residual risks.
- Follow-up work.

## Sequencing expectations

Use repository evidence to refine the order, but the plan should generally account for these dependencies:

1. Repository inspection and inventory.
2. `/init` and scoped guidance review.
3. Schema/convention decisions for rule ordering, frontmatter, persona names, and opener syntax.
4. Rule renames and reference updates.
5. Skill metadata, Companion Skills normalization, and README coverage.
6. Mode/persona documentation changes.
7. Local validators and CI enforcement.
8. Installer/versioning redesign and parity tests.
9. Documentation refresh.
10. Full validation and regression checks.
11. Release rotation for `1.22.0`.
12. Phase notes, final gates, and `Completed` statuses.

## Quality and safety constraints

- Preserve cross-platform behavior and quote paths safely.
- Never delete or overwrite unrelated user content.
- Use atomic updates for settings files.
- Do not report gates as passed without recorded evidence.
- Do not set Phase 28 to `Completed` during planning.
- Do not update release files during planning unless the repository's planning template explicitly requires planned placeholders.
- Ensure every workstream has testable acceptance criteria.
- Ensure every requested artifact is represented in the task and validation traceability.
- Prefer automated audits over hard-coded inventories where the request requires future agnosticism.
- Keep scripts behaviorally equivalent across Bash and PowerShell.
- Treat malformed existing user YAML as a safe failure with a clear remediation message, not an opportunity to overwrite it.

## Final response

After creating the Phase 28 planning package:

1. Summarize the proposed architecture and sequencing.
2. List all created or modified planning files.
3. Report unresolved questions or repository ambiguities with recommended defaults.
4. Provide the workstream-to-task-to-validation traceability summary.
5. Confirm that the plan targets git tag release `1.22.0` and that implementation/release completion has **not** been falsely claimed.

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