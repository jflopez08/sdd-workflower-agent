# Phase 27 Notes — Agent Persona Markdown Migration and Skill Subagent Guidance Standardization

> Snapshot created at phase close: 2025-07-14.

## Summary

Phase 27 normalized the `agent_personas/` directory and standardized subagent documentation across all 17 skills. The phase comprised 18 tasks across 8 workstreams (A, B, C, D, E, F, G, H).

Key deliverables:

- **Goal 1 (Archived Validation Gate Normalization):** Inventoried all 26 archived `specs/phases/phase-*/validation.md` files; confirmed every gate was already marked `[x]` with no remediation required. No file changes were necessary.
- **Goal 2 (Agent Persona File Extension Migration):** Executed all 10 `git mv` renames from `.yaml` to `.md` in `agent_personas/`; updated `scripts/validate_agent.py` to require `.md` as the only valid persona extension; confirmed `python3 scripts/validate_agent.py` exits 0 for every renamed file. DEC-045 recorded.
- **Goal 3 (Active Specification and Documentation Reference Audit):** Scanned all active (non-frozen) files for stale `agent_personas/*.yaml` references; classified each occurrence as forward-instruction (update) or historical record (preserve); updated all 10 persona links in `README.md`, the 5 rows in `specs/spec-index.md`, the governance tip in `specs/tasks.md`, and any `.yaml` path references in `docs/ARCHITECTURE.md`. DEC-046 recorded.
- **Goal 4 (`SKILL.md` Agent Persona Guidance Audit):** Audited all 17 `SKILL.md` files; found 8 containing detailed persona/subagent instructions — 7 flagged for relocation to `subagent-guide.md`; removed detailed spawning blocks from affected files, retaining only concise routing pointers; confirmed all 17 files are ≤ 500 lines.
- **Goal 5 (Standardized Companion Skills and Agent Personas Sections):** Derived the canonical three-subsection structure (`### Companion Skills`, `### Delegatable Agent Personas`, `### Subagent Usage Patterns`) from `skills/sdd-docs/SKILL.md`; applied it to all 17 applicable `SKILL.md` files; verified no empty, invented, or misleading persona relationships are present.
- **Goal 6 (Per-Skill Subagent Guides):** Derived the canonical `subagent-guide.md` template (required opener: `**Act as the <agent_persona> agent persona ... **`) from the `sdd-docs` reference implementation; updated 5 existing guides and created 7 new `subagent-guide.md` files (for `sdd-populate-tasks`, `release-publish`, `go-qa`, `rust-qa`, `python-qa`, `task-verify`, `sdd-validate`); confirmed `git-workflows` does not spawn subagents.
- **Goal 7 (Companion Skill Documentation Separation):** Inventoried all 10 existing `companion-skills.md` files for mixed subagent content; removed all spawning instructions and persona openers from affected files (relocating content to applicable `subagent-guide.md`); created 7 new `companion-skills.md` files for skills that were missing one, documenting only verified skill relationships.
- **Phase governance:** Repository-wide consistency validated; `scripts/ci-lint.sh` and `scripts/ci-validate.sh` passed; `specs/phases/phase-27/` snapshot created; `v1.21.0` tagged and published as GitHub release.

## Deviations

- T27-01 and T27-02 (archived validation gate inventory) confirmed all 26 archived gates were already `[x]`; no remediation tasks were added and no file changes were required.
- The `git-workflows` skill was confirmed to not spawn subagents; a `subagent-guide.md` was not created for it, and the N/A determination was documented in its `companion-skills.md`.
- No tasks were added mid-phase beyond the original 18.

## Lessons Learned

### What Went Well

- The clear workstream ordering (A → B → C → D, B → E, D+E → F, F → G, D+E+F+G → H) allowed parallel execution across B, C, and G, reducing critical-path length.
- Using `skills/sdd-docs/SKILL.md` and `skills/sdd-docs/references/subagent-guide.md` as canonical reference implementations (T27-09, T27-11) before applying changes to all other skills kept normalization consistent and reduced per-file decision overhead.
- Pre-flight classification of `.yaml` references as forward-instruction vs. historical record (T27-05) prevented accidental modification of decision-record evidence in `specs/decisions.md`.

### What Could Improve

- The SKILL.md audit (T27-07) required reading all 17 files individually because there was no machine-readable index of which skills contain subagent content. A future phase could add a metadata flag (e.g., `uses_subagents: true`) to `SKILL.md` frontmatter to make this lookup automatic.
- The 500-line cap on `SKILL.md` files created minor friction when adding the canonical `## Companion Skills and Agent Personas` section to skills that were already near the limit. A future phase should evaluate raising or removing the hard cap in favour of a content-density heuristic.

### Technical Insights

- Separating subagent spawning documentation (`subagent-guide.md`) from companion-skill relationship documentation (`companion-skills.md`) into distinct files reduces cognitive load when consulting either reference in isolation: `subagent-guide.md` is a runtime how-to; `companion-skills.md` is a structural map.
- Requiring the canonical opener `**Act as the <agent_persona> agent persona ... **` in every `subagent-guide.md` creates a machine-checkable invariant that can be enforced by a single `grep` in `ci-validate.sh`, making documentation drift detectable automatically.
- Migrating persona files to `.md` aligns them with Bob's `persona-creator` skill expectations and enables consistent frontmatter parsing; restricting `validate_agent.py` to `.md` only (rather than accepting both extensions) eliminates an ambiguity class that could silently allow stale `.yaml` files to accumulate.

## Metrics

- Tasks completed: 18 (T27-01 through T27-18)
- Workstreams: 8 (A, B, C, D, E, F, G, H)
- Skills: 17 (unchanged from Phase 26)
- Agent personas: 10 (extension migrated from `.yaml` to `.md`)
- New files: 7 `subagent-guide.md` files (`sdd-populate-tasks`, `release-publish`, `go-qa`, `rust-qa`, `python-qa`, `task-verify`, `sdd-validate`), 7 `companion-skills.md` files, `specs/t27-07-skill-inventory.md`, `specs/phases/phase-27/` (4 snapshot files)
- Modified files: 10 `agent_personas/*.yaml` → `*.md` renames, `scripts/validate_agent.py`, `README.md`, `specs/spec-index.md`, `specs/tasks.md`, `docs/ARCHITECTURE.md`, 17 `skills/*/SKILL.md` files, 5 existing `subagent-guide.md` files, 10 existing `companion-skills.md` files
- Decisions recorded: DEC-045, DEC-046

## Follow-ups for Phase 28

- Add a `uses_subagents` metadata flag to `SKILL.md` frontmatter to allow programmatic identification of skills that spawn subagents, eliminating the manual audit step currently needed (as in T27-07).
- Evaluate relaxing or replacing the 500-line hard cap on `SKILL.md` files with a content-density heuristic to reduce friction when adding required canonical sections.
- Add a CI check that enforces the canonical opener (`Act as the.*agent persona`) in every `subagent-guide.md` to catch documentation drift automatically.
- Consider archiving the `external-references/` directory now that no active tasks reference it (carry-over from Phase 26 follow-ups).
