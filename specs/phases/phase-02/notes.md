# Phase 2 Notes — CI/CD Integration, Install Scripts & Skill Distribution

**Phase:** 2
**Status:** ✅ Complete
**Version:** v1.1.0 → v1.2.0
**Snapshot date:** 2025-08-14

---

## Summary

Phase 2 delivered all five workstreams (A–E):

- **Workstream A:** `scripts/ci-lint.sh` and `scripts/ci-release.sh` written, both following
  the reference style from `external-references/scripts/`. The lint script validates all
  SKILL.md frontmatter fields and YAML parse-ability using a temporary pyyaml venv.
  The release script orchestrates the full release pipeline with a `DRY_RUN` guard.
- **Workstream B:** `.github/workflows/skill-lint.yml` and `.github/workflows/release.yml`
  added. Both are valid YAML and reference the correct scripts and triggers.
- **Workstream C:** `install.sh` (macOS / Linux) and `install.ps1` (Windows / PowerShell 5.1+)
  written. Both install all 17 skills to `~/.bob/skills/` (or `$HOME\.bob\skills\`) and any
  agents to the corresponding agents directory. Both are idempotent and support env-var overrides.
- **Workstream D:** `docs/INSTALL.md` written covering quick start, prerequisites, version
  pinning, Windows, what gets installed, upgrade, uninstall, and troubleshooting.
- **Workstream E:** SDD documents updated for Phase 2 (`specs/plan.md`, `specs/tasks.md`,
  `specs/requirements.md`, `specs/validation.md`). Phase 2 snapshot committed to
  `specs/phases/phase-02/`.

---

## Deviations from Plan

- **`gh-workflows` skill removed:** The `git-workflows` skill was originally listed in the
  install scripts under the name `gh-workflows`. During Phase 2 implementation, it was
  discovered the actual directory is `git-workflows`. A decision record was added
  (`specs/decisions.md`) to lock this name. All scripts were updated accordingly.
- **PAT / GH_TOKEN documentation added to INSTALL.md post-hoc:** The initial draft of
  `docs/INSTALL.md` did not cover GitHub authentication options for private repos. An
  additional patch commit (`fix(install): correct GH_HOST default and add GH_TOKEN auth support`
  and `docs(install): add PAT permissions table…`) filled this gap.
- **install.ps1 robustness hardened after initial commit:** The first Windows installer draft
  had edge cases with environment-variable handling. A follow-up commit
  (`fix(install.ps1): harden Windows installer env-var handling`) addressed these before Phase 2 close.
- **V2-01 through V2-08 gates defined in `validation.md` but not formally signed off:** The
  validation gates (V2-01 through V2-08) are written with `⬜ PENDING` result cells. T2-10
  snapshots the document in this state because the phase snapshot is a prerequisite for T2-11
  (the release). Formal sign-off of each gate is expected as part of T2-11 execution.

---

## Lessons Learned

- **Auth complexity in install scripts:** Supporting both public and private GitHub repositories
  in `install.sh` and `install.ps1` required more branching logic than originally estimated.
  The pattern of detecting `GH_TOKEN` and passing it to `git clone` via a URL credential
  should be documented early in the interface spec in future phases.
- **pyyaml venv pattern is well-established:** The venv pattern from DEC-005 (Phase 1) worked
  cleanly in `ci-lint.sh`. No variation was needed. Future scripts should reference this
  pattern directly.
- **Keeping script style aligned with `external-references/`:** Referencing the external
  scripts early (Phase 0) helped set consistent error-handling and logging patterns across
  `ci-lint.sh` and `ci-release.sh`.
- **SDD doc updates (T2-08, T2-09) were straightforward:** With the Phase 1 template in place,
  updating `specs/plan.md`, `specs/tasks.md`, and `specs/validation.md` for Phase 2 was
  largely an expansion task, not a rewrite.

---

## Risks Discovered

- **R-02 (Windows PowerShell 5.1 compatibility):** `install.ps1` uses `[System.Net.Http.HttpClient]`
  and `Expand-Archive` which are present in PS 5.1 but have slightly different behavior in
  PS 7+. The install script was written conservatively for PS 5.1; the risk of breakage on PS 7
  is low but unvalidated (no Windows environment available locally).
- **R-03 (GitHub Actions not run end-to-end):** Both workflow files are present and YAML-valid,
  but they have not been triggered in a real GitHub Actions run. They will exercise for the
  first time during the T2-11 release. If the release workflow fails, the fallback is to
  create the release manually via `gh release create`.

---

## Open Questions for Phase 3

- Should the eval harness (deferred from Phase 2) be the primary objective of Phase 3, or
  is there higher-priority infrastructure work first?
- Should the `validation.md` gate sign-off (V2-01 through V2-08) be done immediately after
  T2-11, or incorporated into the T2-11 commit itself?
- Is there a need to add `install.sh` / `install.ps1` integration tests via a CI matrix
  (macOS, ubuntu, windows-latest) in Phase 3?
