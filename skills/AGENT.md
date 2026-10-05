# sdd-workflower — Skills Directory

This file describes the `skills/` directory to agents working on skill development or
maintenance. Read this before creating, modifying, or reviewing any SKILL.md file here.

## Directory Purpose

Each subdirectory in `skills/` contains exactly one `SKILL.md` — the declarative definition
of a Bob skill. Skills are self-contained: no skill imports or depends on another at runtime.

## Current Skill Inventory (17 skills)

| Directory | Skill Name | Category |
|-----------|-----------|----------|
| `git-workflows/` | git-workflows | Version Control |
| `go-qa/` | go-qa | Language QA |
| `python-qa/` | python-qa | Language QA |
| `quick-commit/` | quick-commit | Version Control |
| `release-prepare/` | release-prepare | Release |
| `release-publish/` | release-publish | Release |
| `rust-qa/` | rust-qa | Language QA |
| `sdd-docs/` | sdd-docs | SDD Lifecycle |
| `sdd-plan-next-phase/` | sdd-plan-next-phase | SDD Lifecycle |
| `sdd-populate-tasks/` | sdd-populate-tasks | SDD Lifecycle |
| `sdd-rotate-phase/` | sdd-rotate-phase | SDD Lifecycle |
| `sdd-status/` | sdd-status | SDD Lifecycle |
| `sdd-validate/` | sdd-validate | SDD Lifecycle |
| `task-commit/` | task-commit | Task Execution |
| `task-implement/` | task-implement | Task Execution |
| `task-merge/` | task-merge | Task Execution |
| `task-verify/` | task-verify | Task Execution |

## SKILL.md Schema

Every SKILL.md **must** contain the following frontmatter fields in this exact order:

```yaml
---
name: <kebab-case>          # Must match containing directory name exactly
description: >-             # Multi-line; must include trigger phrases
  ...
metadata:
  author: Product Excellence Office
  version: "<semver>"       # Quoted; must match VERSION file at release time
  display_name: <Title Case>
  short_description: <Single sentence ending in a period.>
  iconName: <icon-identifier>
  example_prompts:
    - "<prompt 1>"
    - "<prompt 2>"
    - "<prompt 3>"
  uses_subagents: <true|false>
---
```

Optional fields (after `uses_subagents`): `argument-hint`, `user-invocable`,
`disable-model-invocation`. No other custom fields are permitted.

## Validation

Run `scripts/validate-skill.sh <path/to/SKILL.md>` to check a skill's frontmatter before
committing. The full CI suite runs `scripts/ci-validate.sh` which validates all skills.

## Managed Skill Directories

The following 15 directories are **managed** — any modification requires activating the
`skill-creator` skill first (see `specs/constitution.md §7.5`):

```
git-workflows/    go-qa/            python-qa/
quick-commit/     release-prepare/  release-publish/
rust-qa/          sdd-docs/         sdd-plan-next-phase/
sdd-populate-tasks/ sdd-rotate-phase/ sdd-status/
sdd-validate/     task-commit/      task-implement/
task-merge/       task-verify/
```

## Key Constraints

- **Line limit:** Each SKILL.md must not exceed **500 lines** (frontmatter + body).
  Excess prose goes in a `references/` subdirectory within the skill directory.
- **Name match:** The `name` field must exactly match the directory name (kebab-case).
- **No directory renames** without an explicit task in `specs/tasks.md` and a companion
  task updating all references.
- **No absolute file paths** inside skill bodies; use relative paths and `~` conventions.
- **No cross-skill imports** at runtime; soft documentation references are allowed.

## AGENT.md Update Policy

When a skill directory is added, removed, or renamed, update this file in the **same PR** as
the structural change.
