# Phase 28 Notes — Rule File Ordering, Skill Metadata & Companion Skills Normalization, CI Enforcement, Installer Redesign, and AGENT.md Scaffolding

> Snapshot created at phase close: 2026-10-06.

## Summary

Phase 28 established structured numeric rule file ordering, normalized skill metadata with `uses_subagents`, implemented CI enforcement for subagent openers, added README files for all skills, enhanced the SDD Workflower mode with persona documentation, redesigned the installers with dynamic discovery and new flags, refreshed repository documentation, and generated scoped AGENT.md files across repository scopes. The phase comprised 17 tasks across 12 workstreams (A through L).

Key deliverables:

- **Goal 1 (Workstream A — Ordered Rule-File Naming):** Executed `git mv` renames for all four rule files to carry two-digit numeric prefixes (`01-critical.md`, `02-code-style.md`, `03-testing.md`, `04-documentation.md`); updated all path references across `modes/sdd-workflower.yaml`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `README.md`, and `specs/constitution.md`.
- **Goal 2 (Workstream B — Rule Naming Convention Documentation):** Documented the zero-padded two-digit rule naming convention, determinism rules, and insertion mechanics in `specs/constitution.md` (§2.5), `docs/ARCHITECTURE.md`, and `README.md`.
- **Goal 3 (Workstream C — Normalize Companion Skills References):** Normalized all Companion Skills table cells across all 17 `SKILL.md` files to plain skill names only, removing Markdown links and backticks.
- **Goal 4 (Workstream D — `uses_subagents` Frontmatter Metadata):** Inserted native YAML boolean `uses_subagents: true|false` into the `metadata` block of all 17 `SKILL.md` files; updated `scripts/validate-skill.sh` to enforce field presence, type validity, and consistency with `references/subagent-guide.md`.
- **Goal 5 (Workstream E — Enforce Canonical Subagent Opener in CI):** Resolved missing `release-preflight-*` personas by creating three new persona files in `agent_personas/` (DEC-P28-01); repaired non-compliant openers in `skills/quick-commit/references/subagent-guide.md` and `skills/sdd-plan-next-phase/references/subagent-guide.md`; authored `scripts/ci-validate-openers.sh` with test fixtures and `--self-test` option; integrated check into `ci-validate.sh` and GitHub Actions.
- **Goal 6 (Workstream F — Add Missing Skill READMEs):** Authored structural benchmark `README.md` files for all 12 skills previously missing them, matching `sdd-docs/README.md` conventions and maintaining consistency with `uses_subagents`.
- **Goal 7 (Workstream G & H — SDD Workflower Mode Enhancements):** Added **SDD LIFECYCLE AGENT PERSONAS** table documenting all 10 persona roles in `modes/sdd-workflower.yaml` `roleDefinition`; explicitly documented mandatory canonical subagent openers, persona location paths (`~/.bob/agents` and `$HOME\.bob\agents`), and `uses_subagents` inspection in `customInstructions`.
- **Goal 8 (Workstream I — Installer Redesign & Validation):** Redesigned `install.sh` and `install.ps1` to dynamically discover skills and agents, merge custom modes safely into `~/.bob/settings/custom_modes.yaml`, and support `--version`, `--help`, `--dry-run`, and `--clean` flags; validated all 14 installation scenarios.
- **Goal 9 (Workstream K — Refresh Codebase-Status Documentation):** Updated `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `specs/constitution.md`, and `specs/spec-index.md` (SPEC-142 through SPEC-149 registered).
- **Goal 10 (Workstream L — Scoped AGENT.md Generation):** Generated 6 scoped `AGENT.md` files at repository root and throughout subdirectories (`specs/`, `rules/`, `agent_personas/`, `skills/`, `scripts/`).
- **Phase governance (Workstream J):** Validated repository consistency with `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, and `scripts/ci-validate-openers.sh`; created `specs/phases/phase-28/` snapshot; updated `VERSION` to `1.22.0`, synchronized skill versions, and finalized `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`.

## Deviations

- The discrepancy regarding `release-preflight-*` persona names in `skills/release-publish/references/subagent-guide.md` was resolved by creating the 3 missing persona definitions (`release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, `release-preflight-test-suite.md`) rather than modifying the guide, formally recorded as DEC-P28-01.
- No tasks were dropped or deferred; all 17 planned tasks (T28-01 through T28-17) completed successfully.

## Lessons Learned

### What Went Well

- Adding `uses_subagents` as a native YAML boolean to `SKILL.md` frontmatter eliminated the manual inspection overhead identified in Phase 27, allowing CI linting scripts (`ci-lint.sh`, `validate-skill.sh`) to automatically enforce subagent guide consistency.
- Authorship of `ci-validate-openers.sh` with dedicated test fixtures and a `--self-test` suite enabled robust validation of both positive and negative opener syntax cases without polluting project skill references.
- Dynamic artifact discovery in `install.sh` and `install.ps1` decoupled installer maintenance from additions or renames in `skills/` and `agent_personas/`.

### What Could Improve

- The installer YAML-merge step for `custom_modes.yaml` relies on `python3` being present on the host; while standard on modern dev machines, fallback strategies or pure bash/PowerShell YAML manipulation could be explored for minimal environments.
- Initial validation checklists used numeric workstream labels before normalizing to alphabetical workstream identifiers (A–L); synchronizing naming patterns earlier in planning prevents cosmetic alignment fixes at phase close.

### Technical Insights

- Enforcing zero-padded numeric prefixes (`01-`, `02-`, etc.) on rule files ensures deterministic lexical loading by agents and tools, avoiding ambiguity across platforms or filesystem sort implementations.
- Establishing `~/.bob/agents` (Unix) and `$HOME\.bob\agents` (Windows) as canonical persona installation directories clarifies discovery paths for orchestrator modes when delegating via `spawn_subagent`.

## Metrics

- Tasks completed: 17 (T28-01 through T28-17)
- Workstreams: 12 (A, B, C, D, E, F, G, H, I, J, K, L)
- Skills: 17 (all synchronized to v1.22.0 with `uses_subagents` metadata)
- Agent personas: 13 (10 migrated from Phase 27 + 3 preflight personas added in DEC-P28-01)
- New files: 12 skill `README.md` files, 3 `agent_personas/release-preflight-*.md` files, `scripts/ci-validate-openers.sh`, 6 test fixtures in `scripts/tests/fixtures/`, 6 scoped `AGENT.md` files, `specs/phases/phase-28/` (4 snapshot files)
- Modified files: 4 `rules/*.md` files renamed with numeric prefixes, `modes/sdd-workflower.yaml`, `install.sh`, `install.ps1`, `scripts/validate-skill.sh`, `scripts/ci-validate.sh`, `specs/constitution.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `README.md`, `specs/spec-index.md`, `specs/decisions.md`, 17 `skills/*/SKILL.md` files, 2 `subagent-guide.md` files
- Decisions recorded: DEC-P28-01

## Follow-ups for Phase 29

- Consider formalizing a registry or index document for custom modes similar to `specs/spec-index.md` for skills and agent personas.
- Evaluate automated checks for scoped `AGENT.md` freshness and drift in CI.
