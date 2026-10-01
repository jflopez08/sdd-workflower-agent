# T26-18 — Rule Inventory

**Task ID:** T26-18
**Workstream:** F (Rule Extraction and Categorization)
**Generated:** Phase 26
**Sources scanned:**
- `modes/sdd-workflower.yaml` (roleDefinition, customInstructions)
- `specs/constitution.md` (all sections)
- `specs/requirements.md` (Constraints section)
- `specs/validation.md` (validation gates)

This inventory collects every explicit and implied rule found in the scanned sources
and maps each rule to the file and section it originates from. Rules are grouped by
the four destination files that T26-19 will create under `rules/`.

---

## Group 1 — Critical (rules/critical.md)

Rules that override all others on conflict. Derived from mandatory agent constraints,
confirmation gates, and safety-critical prohibitions.

| # | Rule | Source file | Source section |
|---|------|-------------|----------------|
| C-01 | Never commit directly to `main` without a PR unless the user explicitly approves a direct push. | `specs/constitution.md` | §7.2 Forbidden Operations |
| C-02 | Never force-push. If `git push` fails due to non-fast-forward, stop and report to the user. | `modes/sdd-workflower.yaml` | customInstructions rule 8 |
| C-03 | Gate every irreversible or destructive action behind explicit user confirmation (`ask_followup_question`) before proceeding. | `modes/sdd-workflower.yaml` | roleDefinition — CONFIRMATION GATES |
| C-04 | Never invent task IDs, file paths, test results, or commit SHAs. | `modes/sdd-workflower.yaml` | roleDefinition — YOUR ROLE |
| C-05 | Never hard-code or guess a date; always run `date +%Y-%m-%d` first and use its output. | `modes/sdd-workflower.yaml` | roleDefinition — TIMESTAMP RULE |
| C-06 | Never rewrite a SKILL.md body in full without explicit user instruction. | `specs/constitution.md` | §7.2 Forbidden Operations |
| C-07 | Never rename skill directories. | `specs/constitution.md` | §7.2 Forbidden Operations |
| C-08 | Never change the `name` field in a SKILL.md without changing the directory name to match, or vice versa. | `specs/constitution.md` | §7.2 Forbidden Operations |
| C-09 | Never add dependencies not listed in §3.1 of `constitution.md`. | `specs/constitution.md` | §7.2 Forbidden Operations |
| C-10 | Never commit API tokens, passwords, or personal access tokens to any file. | `specs/constitution.md` | §4.1 Secrets |
| C-11 | Never log or print values from environment variables that could contain credentials. | `specs/constitution.md` | §4.1 Secrets |
| C-12 | Mark a task `[x]` in `specs/tasks.md` only after implementation AND verification pass. | `modes/sdd-workflower.yaml` | roleDefinition — OPERATING MODEL |
| C-13 | Do not proceed to a confirmation gate if any verification command fails; diagnose and fix first. | `modes/sdd-workflower.yaml` | customInstructions rule 3 |
| C-14 | If `create_pull_request` is unavailable, output the equivalent `gh` CLI command instead; do not skip PR creation. | `modes/sdd-workflower.yaml` | customInstructions rule 9 |
| C-15 | Before committing: confirm proposed message and staged file list via `ask_followup_question`. | `modes/sdd-workflower.yaml` | roleDefinition — CONFIRMATION GATES gate 1 |
| C-16 | Before opening a PR: present title, target branch, and full body via `ask_followup_question`. | `modes/sdd-workflower.yaml` | roleDefinition — CONFIRMATION GATES gate 2 |
| C-17 | Before merging a PR: present merge strategy and diff summary via `ask_followup_question`. | `modes/sdd-workflower.yaml` | roleDefinition — CONFIRMATION GATES gate 3 |
| C-18 | Before tagging or releasing: present version, release notes summary, and scripts via `ask_followup_question`. | `modes/sdd-workflower.yaml` | roleDefinition — CONFIRMATION GATES gate 4 |
| C-19 | Before pushing to a remote branch: confirm target remote and branch name via `ask_followup_question`. | `modes/sdd-workflower.yaml` | roleDefinition — CONFIRMATION GATES gate 5 |

---

## Group 2 — Code Style (rules/code-style.md)

Coding conventions covering YAML frontmatter, shell scripts, markdown formatting, and
version / naming conventions.

| # | Rule | Source file | Source section |
|---|------|-------------|----------------|
| S-01 | SKILL.md frontmatter must contain all required fields in order: `name`, `description`, `metadata` (with `author`, `version`, `display_name`, `short_description`, `iconName`, `example_prompts`). | `specs/constitution.md` | §1.1 Skill Frontmatter |
| S-02 | `name` field: kebab-case; must match the containing directory name exactly. | `specs/constitution.md` | §1.1 Field Rules |
| S-03 | `metadata.author` must always be `"Product Excellence Office"`. | `specs/constitution.md` | §1.1 Field Rules |
| S-04 | `metadata.version` must be a quoted three-part semver string (e.g. `"1.0.0"`); never unquoted or two-part. | `specs/constitution.md` | §1.1 Field Rules + DEC-001 |
| S-05 | `metadata.display_name`: Title Case; human-readable; no internal code names. | `specs/constitution.md` | §1.1 Field Rules |
| S-06 | `metadata.short_description`: single sentence; ends with a period; no markdown. | `specs/constitution.md` | §1.1 Field Rules |
| S-07 | `metadata.iconName`: non-empty string; use existing platform icon names. | `specs/constitution.md` | §1.1 Field Rules |
| S-08 | `metadata.example_prompts`: list of 3–5 realistic invocations; flat list (no nesting). | `specs/constitution.md` | §1.1 Field Rules |
| S-09 | No custom metadata fields beyond the permitted optional set (`argument-hint`, `user-invocable`, `disable-model-invocation`) without a constitution update. | `specs/constitution.md` | §1.1 Allowed Optional Fields |
| S-10 | Do not use plain (unquoted) strings for `version:` in new skills. | `specs/constitution.md` | §1.1 Forbidden Patterns |
| S-11 | Do not use tabs in YAML frontmatter; indent with two spaces. | `specs/constitution.md` | §1.1 Forbidden Patterns |
| S-12 | Do not place content on the same line as a `---` delimiter. | `specs/constitution.md` | §1.1 Forbidden Patterns |
| S-13 | Do not nest `example_prompts` items; flat list only. | `specs/constitution.md` | §1.1 Forbidden Patterns |
| S-14 | Shell scripts in `scripts/` must use `#!/usr/bin/env bash` shebang. | `specs/constitution.md` | §1.2 Shell Scripts |
| S-15 | Shell scripts must include `set -euo pipefail` at the top. | `specs/constitution.md` | §1.2 Shell Scripts |
| S-16 | Shell scripts must be executable (`chmod +x`). | `specs/constitution.md` | §1.2 Shell Scripts |
| S-17 | Shell scripts must support `--dry-run` flag for all write operations. | `specs/constitution.md` | §1.2 Shell Scripts |
| S-18 | Scripts print errors to stderr (`>&2`) and progress to stdout. | `specs/constitution.md` | §1.2 Shell Scripts |
| S-19 | Scripts exit with documented codes: 0 = success, 1 = config error, 2 = validation error. | `specs/constitution.md` | §1.2 Shell Scripts |
| S-20 | Markdown: use `##` for top-level headings and `###` for sub-sections within skill bodies; avoid deeper nesting. | `specs/constitution.md` | §1.3 Markdown Style |
| S-21 | Code blocks in markdown must include a language identifier (e.g. ` ```bash`, ` ```yaml`). | `specs/constitution.md` | §1.3 Markdown Style |
| S-22 | Skill body lines should be kept under 100 characters where practical. | `specs/constitution.md` | §1.3 Markdown Style |
| S-23 | SKILL.md files must not exceed 500 lines total; move excess prose to `references/` and link from the body. | `specs/constitution.md` | §1.3 Markdown Style (DEC-013) |
| S-24 | No skill body may reference absolute file paths; use relative paths and `~` conventions only. | `specs/constitution.md` | §2.1 Layering |
| S-25 | Branch naming: `feature/<task-id-lowercase>` (e.g. T01-01 → `feature/t01-01`). | `modes/sdd-workflower.yaml` | roleDefinition — OPERATING MODEL |
| S-26 | Commit messages must follow Conventional Commits (`feat`, `fix`, `chore`, `docs`, `refactor`). | `modes/sdd-workflower.yaml` | roleDefinition — OPERATING MODEL |
| S-27 | `VERSION` file: plain semver, no `v` prefix (e.g. `1.1.0`). | `specs/constitution.md` | §8.3 VERSION File Format |
| S-28 | `metadata.version` in SKILL.md must match the `VERSION` file exactly, quoted. | `specs/constitution.md` | §8.3 VERSION File Format |
| S-29 | `sync-skill-versions.sh` must never `import yaml`; use pure-regex frontmatter patching only. | `specs/constitution.md` | §3.3 pyyaml — Virtual Environment Requirement |
| S-30 | Any agent-run inline `python3 -c` that imports `yaml` must use the venv pattern and clean up afterwards. | `specs/constitution.md` | §3.3 pyyaml — Virtual Environment Requirement |
| S-31 | A single Workstream A commit should touch only SKILL.md files (no scripts, no specs). | `specs/constitution.md` | §7.3 Diff Size Limits |
| S-32 | A single Workstream B commit should touch only the sync script and SKILL.md `version:` fields. | `specs/constitution.md` | §7.3 Diff Size Limits |
| S-33 | Do not mix workstream concerns in a single commit. | `specs/constitution.md` | §7.3 Diff Size Limits |

---

## Group 3 — Testing (rules/testing.md)

Rules for script validation, YAML validity, regression prevention, and CI gates.

| # | Rule | Source file | Source section |
|---|------|-------------|----------------|
| T-01 | Every script in `scripts/` must have `--dry-run` mode verified to make no file changes before merging. | `specs/constitution.md` | §5.1 Script Testing |
| T-02 | Every script must be validated for idempotency: running twice produces no second change. | `specs/constitution.md` | §5.1 Script Testing |
| T-03 | Every script must be tested against a SKILL.md with an unquoted `version:` value as an edge case. | `specs/constitution.md` | §5.1 Script Testing |
| T-04 | Every SKILL.md change must pass the YAML validity check in Gate V-03 before committing. | `specs/constitution.md` | §5.2 YAML Validity |
| T-05 | After any Workstream A or B commit, `find . -name 'SKILL.md' ... | xargs grep -L 'iconName'` must produce no output. | `specs/constitution.md` | §5.3 No Regressions |
| T-06 | After any Workstream A or B commit, `find . -name 'SKILL.md' ... | xargs grep -L 'example_prompts'` must produce no output. | `specs/constitution.md` | §5.3 No Regressions |
| T-07 | When verification involves independent test suites, spawn them as parallel subagents (`name: "general"`) in the same turn. | `modes/sdd-workflower.yaml` | customInstructions rule 7 |
| T-08 | Always derive specific test commands from the target project's specs and manifests; never hard-code toolchain commands without first confirming the project uses that toolchain. | `modes/sdd-workflower.yaml` | customInstructions rule 7 |
| T-09 | Collect all parallel verification results before continuing; fail-fast on any non-zero exit code. | `modes/sdd-workflower.yaml` | customInstructions rule 7 |
| T-10 | Run the task's Verification block immediately after implementation; do not advance to the commit gate until it passes. | `modes/sdd-workflower.yaml` | customInstructions rule 3 |
| T-11 | GitHub Actions workflows must declare explicit `permissions:` blocks (least privilege). | `specs/constitution.md` | §1.5 GitHub Actions Workflows |
| T-12 | GitHub Actions workflows must use `actions/checkout@v4` and `actions/setup-python@v5` for Python-based steps. | `specs/constitution.md` | §1.5 GitHub Actions Workflows |
| T-13 | GitHub Actions workflows must use `ubuntu-latest` as the default runner. | `specs/constitution.md` | §1.5 GitHub Actions Workflows |
| T-14 | GitHub Actions workflows must use only `GITHUB_TOKEN` for authentication; no PATs committed or referenced as secrets. | `specs/constitution.md` | §1.5 GitHub Actions Workflows |
| T-15 | GitHub Actions workflow YAML must be valid (parseable by `yaml.safe_load`). | `specs/constitution.md` | §1.5 GitHub Actions Workflows |

---

## Group 4 — Documentation (rules/documentation.md)

Rules governing spec documents, architecture docs, PR bodies, review checklists, agent
operational documentation, and knowledge capture.

| # | Rule | Source file | Source section |
|---|------|-------------|----------------|
| D-01 | `docs/ARCHITECTURE.md` must be kept fully synchronized with the actual skills, personas, modes, and folder layouts present in the active repository. | `specs/constitution.md` | §2.4 Architecture Documentation Maintenance |
| D-02 | Whenever skills are added, removed, renamed, moved, consolidated, or replaced, `docs/ARCHITECTURE.md` must be reviewed and updated. | `specs/constitution.md` | §2.4 Architecture Documentation Maintenance |
| D-03 | Every PR to `main` must reference the task ID (e.g. `T2-01`) in the PR description. | `specs/constitution.md` | §6.1 PR Requirements |
| D-04 | Every PR to `main` must include the output of the relevant validation commands as evidence. | `specs/constitution.md` | §6.1 PR Requirements |
| D-05 | PRs must not introduce new missing metadata fields. | `specs/constitution.md` | §6.1 PR Requirements |
| D-06 | Merge strategy: rebase (no merge commits). | `specs/constitution.md` | §6.3 Merge Requirements |
| D-07 | All validation gates in `specs/validation.md` for the current phase must be `✅ PASS` before the phase is closed. | `specs/constitution.md` | §6.3 Merge Requirements |
| D-08 | When any file in a managed skill directory is created, modified, or enhanced, activate the `skill-creator` skill before applying changes. | `specs/constitution.md` | §7.5 Skill-Creator Consultation |
| D-09 | When any agent persona YAML file in `agent_personas/` is created or modified, activate the `persona-creator` skill before applying changes. | `specs/constitution.md` | §7.6 Persona-Creator Consultation |
| D-10 | Keep `specs/` documents (plan.md, tasks.md, validation.md) accurate and up to date. | `modes/sdd-workflower.yaml` | roleDefinition — YOUR ROLE |
| D-11 | All project work is governed by `specs/tasks.md`; never start work outside the task list without explicit user instruction. | `modes/sdd-workflower.yaml` | roleDefinition — OPERATING MODEL |
| D-12 | Always read `specs/tasks.md` before starting any implementation to confirm the task ID is valid, dependencies are complete, and the task is not already marked `[x]`. | `modes/sdd-workflower.yaml` | customInstructions rule 1 |
| D-13 | Use `update_todo_list` to track progress through multi-step pipelines; mark each step `[x]` when complete and `[-]` only for the step currently in progress. | `modes/sdd-workflower.yaml` | customInstructions rule 4 |
| D-14 | After implementation and verification pass, mark the task `[x]` in `specs/tasks.md` before presenting the confirmation gate. | `modes/sdd-workflower.yaml` | customInstructions rule 5 |
| D-15 | At the end of every completed pipeline, report: task ID and goal; files created/modified with links; verification results; commit SHA; PR URL or `gh` command; next task ID. | `modes/sdd-workflower.yaml` | customInstructions rule 10 |
| D-16 | Do not answer from generic assumptions when project documentation exists; prefer repository content over external references. | `modes/sdd-workflower.yaml` | customInstructions — DOCUMENTATION SEARCH WORKFLOW |
| D-17 | When a new dependency is required, document it in `specs/decisions.md` with rationale and macOS installation instructions. | `specs/constitution.md` | §3.4 New Dependency Approval |
| D-18 | No PII in skill bodies, example prompts, or scripts; example prompts must use fictional names and generic scenarios. | `specs/constitution.md` | §4.3 PII Handling |
| D-19 | Scripts print only: file paths, version strings, and exit codes; no full SKILL.md body to stdout. | `specs/constitution.md` | §4.2 Logging Redaction |
| D-20 | Install scripts must print a summary of installed skills and their paths on completion. | `specs/constitution.md` | §1.4 Install Scripts |
| D-21 | Constitution updates to §7 (Agent Rules) or §8 (Versioning) require explicit maintainer approval via a `docs(specs):` PR. | `specs/constitution.md` | §9.1 Update Process |
| D-22 | Discover target-project context dynamically before every task: read `specs/constitution.md`, `specs/plan.md`, `Makefile`, `package.json`, `pyproject.toml`, `Cargo.toml`, `go.mod` in priority order before writing any code or choosing toolchain commands. | `modes/sdd-workflower.yaml` | customInstructions rule 0 |
| D-23 | Create a feature branch before touching any file: `git checkout -b feature/<task-id-lowercase>`. | `modes/sdd-workflower.yaml` | customInstructions rule 2 |

---

## Summary

| Destination file | Rule count |
|------------------|-----------|
| `rules/critical.md` | 19 |
| `rules/code-style.md` | 33 |
| `rules/testing.md` | 15 |
| `rules/documentation.md` | 23 |
| **Total** | **90** |

> T26-19 creates `rules/` with these four files.
> T26-20 applies strict formatting (single `#` heading, flat unordered list only).
> T26-21 adds mode YAML instructions prompting Bob to read the rules files at session start.
