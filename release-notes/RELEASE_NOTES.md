# SDD Workflow Skills — Release Notes

## [v1.1.0] - 2025-08-13

### Overview

Phase 1 of the SDD Workflow project delivered three major outcomes: a full metadata
completeness audit across all 16 skills, an automated version-sync script that keeps
`metadata.version` in every SKILL.md in sync with the root `VERSION` file, and a
complete SDD specification suite committed to `specs/`.

---

### Workstream A — Metadata Audit & Patch (T1-01 → T1-13)

Audited every `SKILL.md` file in the repository for required frontmatter fields:
`name`, `description`, `metadata.author`, `metadata.version`, `metadata.display_name`,
`metadata.short_description`, `metadata.iconName`, and `metadata.example_prompts`
(minimum 3 items).

**Findings:** All 16 skill files passed the audit — no missing or malformed fields were
detected across:
`gh-workflows`, `git-workflows`, `go-qa`, `python-qa`, `rust-qa`, `release-prepare`,
`release-publish`, `release-run`, `rotate-phase-sdd`, `sdd-docs`, `status-sdd`,
`task-commit`, `task-implement`, `task-merge`, `task-run`, `task-verify`, `quick-commit`.

All SKILL.md files were validated with a YAML parser (`pyyaml`) in a temporary virtual
environment. Every file exited 0.

---

### Workstream B — Version Sync Script (T1-14 → T1-17)

**Added:** `scripts/sync-skill-versions.sh`

A portable shell script that reads the root `VERSION` file and patches `metadata.version`
in every `SKILL.md` in the repository. Key behaviours:

- `--dry-run` flag — lists what would be changed without writing any files.
- Per-file output: `Updated: <path>` or `Skipped (already <ver>): <path>`.
- Idempotent — running it twice on an already-synced tree produces no diff.
- Exits `1` if the `VERSION` file is missing; exits `2` if any post-patch YAML is invalid.
- Post-run YAML validation performed with `pyyaml` to confirm frontmatter integrity.

All 16 SKILL.md files were confirmed to carry `metadata.version: "1.1.0"` after the live
run. A second run produced no `git diff` (idempotency verified).

---

### Workstream C — Release Integration (T1-18 → T1-20)

- **`release-publish/SKILL.md`** — added a `sync-skill-versions.sh` invocation step
  immediately after the VERSION file is written and before the git tag push. This ensures
  every release automatically stamps all skills with the correct version.
- **`release-run/SKILL.md`** — updated the Phase 2 pipeline description to document the
  new sync step so operators know it runs as part of every `release-run` invocation.

---

### Workstream D — SDD Documentation Suite (T1-21)

Initialised the full SDD specification suite in `specs/`:

| Document | Purpose |
|---|---|
| `specs/requirements.md` | Normative requirements (REQ-1, REQ-2, …) |
| `specs/plan.md` | Phase roadmap and workstream breakdown |
| `specs/tasks.md` | Task tracking with completion gates |
| `specs/validation.md` | Validation criteria linked to each requirement |
| `specs/constitution.md` | Governing conventions for skill metadata, layout, versioning |
| `specs/decisions.md` | Architecture decision log (DEC-*) |
| `specs/risk-register.md` | Risk register (R-*) |
| `specs/spec-index.md` | Cross-reference index of all spec documents |
| `specs/phases/README.md` | Phase lifecycle and snapshot instructions |

Phase 1 snapshot committed to `specs/phases/phase-01/` (verbatim copy of all spec
documents at Phase 1 close).

---

### Workstream E — Tag Release (T1-22)

- `VERSION` bumped from `1.0.0` → `1.1.0`.
- `scripts/sync-skill-versions.sh` run to stamp all 16 SKILL.md files to `"1.1.0"`.
- `CHANGELOG.md` updated with Phase 1 entry.
- Git tag `v1.1.0` created and pushed.
- GitHub release `v1.1.0` published.

---

### Phase 1 Completion Gate

All 22 tasks verified complete before release:

| Task | Status | Summary |
|---|---|---|
| T1-01 | ✅ | Metadata audit findings table produced |
| T1-02 – T1-12 | ✅ | All 16 SKILL.md files pass metadata completeness check |
| T1-13 | ✅ | Workstream A commit created |
| T1-14 | ✅ | `scripts/sync-skill-versions.sh` written and executable |
| T1-15 | ✅ | Dry-run confirmed — no files written |
| T1-16 | ✅ | Live run updated all versions; YAML valid; idempotent |
| T1-17 | ✅ | Workstream B commit created |
| T1-18 | ✅ | `release-publish/SKILL.md` includes sync script step |
| T1-19 | ✅ | `release-run/SKILL.md` mentions sync step |
| T1-20 | ✅ | Workstream C commit created |
| T1-21 | ✅ | All `specs/` documents committed |
| Phase snapshot | ✅ | `specs/phases/phase-01/` committed |
| T1-22 | ✅ | `v1.1.0` tagged, pushed, and GitHub release published |

---

## [v1.0.0] - 2026-08-13

### Added
- Initial release of the SDD Workflow skill set (16 skills)
- `sdd-docs` — Bootstrap and maintain the `specs/` folder with 5 core SDD documents plus optional governance docs (decisions.md, risk-register.md, spec-index.md)
- `rotate-phase-sdd` — Complete a phase, snapshot artifacts into `specs/phases/phase-XX/`, and prepare for the next phase
- `status-sdd` — Sync `specs/tasks.md`, update `CHANGELOG.md`, and commit progress
- `task-implement` — Execute tasks from `specs/tasks.md` step-by-step with todo tracking
- `task-verify` — Run task verification blocks and the full test suite to catch regressions
- `task-commit` — Stage, write conventional commit, push, and open a PR on a feature branch
- `task-merge` — Review PR across 5 quality dimensions and rebase-merge into main
- `task-run` — Orchestrate the full implement → verify → confirm → commit + PR pipeline
- `release-prepare` — Analyze git history, propose version bump, draft `release-notes/RELEASE_NOTES.md`
- `release-publish` — Full release pipeline using `scripts/build-release.sh` when available
- `release-run` — End-to-end release orchestration with a review pause between prepare and publish
- `git-workflows` — Git operations with safe defaults
- `gh-workflows` — GitHub CLI operations for PRs, issues, releases
- `go-qa`, `python-qa`, `rust-qa` — Language-specific QA skills
- `specs/` folder with normative conventions for skill metadata, project layout, root files, and release scripts

---
