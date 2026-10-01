# T26-09 — Version Reference Inventory

**Generated:** Phase 26  
**Current version:** `1.19.0` (in `VERSION`)  
**Target release:** `1.20.0`

This inventory lists all active codebase files that contain version strings requiring alignment
to `1.20.0` before or at release. Files under `specs/phases/` (phase snapshots) and
`external-references/` are excluded — they are historical records and must not be modified.

---

## Category 1 — Single Source of Truth

| File | Current value | Update owner |
|------|--------------|-------------|
| `VERSION` | `1.19.0` | T26-29 (release step) |

---

## Category 2 — Skill SKILL.md `metadata.version` fields

All of the following contain `metadata.version: "1.19.0"` in YAML frontmatter.
These are updated in bulk by `scripts/sync-skill-versions.sh` at T26-29.

| File |
|------|
| `skills/task-commit/SKILL.md` |
| `skills/task-implement/SKILL.md` |
| `skills/task-verify/SKILL.md` |
| `skills/task-merge/SKILL.md` |
| `skills/sdd-docs/SKILL.md` |
| `skills/sdd-populate-tasks/SKILL.md` |
| `skills/sdd-validate/SKILL.md` |
| `skills/sdd-status/SKILL.md` |
| `skills/sdd-rotate-phase/SKILL.md` |
| `skills/sdd-plan-next-phase/SKILL.md` |
| `skills/release-prepare/SKILL.md` |
| `skills/release-publish/SKILL.md` |
| `skills/git-workflows/SKILL.md` |
| `skills/quick-commit/SKILL.md` |
| `skills/go-qa/SKILL.md` |
| `skills/python-qa/SKILL.md` |
| `skills/rust-qa/SKILL.md` |

---

## Category 3 — README.md

`README.md` contains **no hard-coded version strings** currently. It references the repo version
via badges and a capabilities matrix. T26-10 must update any badge URLs or table rows that
reference `1.19.0` or should reflect `1.20.0` at release.

**Status:** No `1.19.0` literal found — verify badge URLs still need updating per T26-10.

---

## Category 4 — Changelog & Release Notes

| File | Contains | Required action |
|------|----------|----------------|
| `CHANGELOG.md` | `v1.19.0` (current entry), `v1.18.x` history | Add `## [1.20.0]` draft section (T26-11) |
| `release-notes/RELEASE_NOTES.md` | `v1.19.0` block | Replace with `v1.20.0` draft block (T26-11) |

---

## Category 5 — Installation Scripts

| File | Contains | Required action |
|------|----------|----------------|
| `install.sh` | `v1.2.0` in comment only (generic example) | No update needed — version sourced from `VERSION` at runtime |
| `install.ps1` | `v1.2.0` in comment only (generic example) | No update needed — version sourced from `VERSION` at runtime |
| `docs/INSTALL.md` | No version literals found | Verify examples are version-agnostic; update if they hardcode `1.19.0` |

---

## Category 6 — Architecture & Specification Docs

| File | Contains | Required action |
|------|----------|----------------|
| `docs/ARCHITECTURE.md` | `1.19.0` (version reference) | Update when `1.20.0` releases (T26-13 / T26-29) |
| `specs/plan.md` | `v1.19.0` (current phase row) | Update phase table at release (T26-29) |
| `specs/tasks.md` | `v1.19.0 → v1.20.0` (header) | No change needed — already reflects target |
| `specs/validation.md` | `v1.20.0` (target) | Already correct |
| `specs/spec-index.md` | `v1.19.0` (phase-25 entries) | Historical; do not modify |

---

## Category 7 — Template Files (Informational / Illustrative)

These files contain version strings as illustrative content inside templates. They are not
release-critical and do not need updates unless the template itself is being revised.

| File | Note |
|------|------|
| `skills/sdd-rotate-phase/templates/plan-snapshot.md` | Example phase history table |
| `skills/sdd-rotate-phase/templates/rotation-commit-message.md` | Example commit message |
| `skills/sdd-rotate-phase/templates/phase-snapshot-manifest.md` | Example manifest |
| `skills/sdd-status/templates/status-report.md` | Example status block |
| `skills/sdd-status/templates/status-commit-message.md` | Example commit message |
| `skills/sdd-plan-next-phase/templates/phase-section.md` | Example phase section |

---

## Update Schedule by Task

| Task | Files | Action |
|------|-------|--------|
| **T26-10** | `README.md` | Update badge URLs/version matrix to show `1.19.0` in-progress → `1.20.0` target |
| **T26-11** | `docs/INSTALL.md`, `release-notes/RELEASE_NOTES.md`, `CHANGELOG.md` | Sync install examples; draft release notes; add CHANGELOG `[1.20.0]` section |
| **T26-29** | `VERSION`, all `skills/*/SKILL.md` (`sync-skill-versions.sh`), `docs/ARCHITECTURE.md`, `specs/plan.md`, git tag | Final version bump and release |

---

## Summary

- **Files requiring immediate update (T26-10, T26-11):** 4 files (`README.md`, `docs/INSTALL.md`, `release-notes/RELEASE_NOTES.md`, `CHANGELOG.md`)
- **Files updated at release (T26-29):** 19 files (1 `VERSION` + 17 `SKILL.md` files + `docs/ARCHITECTURE.md` + `specs/plan.md`)
- **Files requiring no update:** `install.sh`, `install.ps1` (version-agnostic at runtime)
- **Files excluded (historical snapshots):** All files under `specs/phases/` and `external-references/`
