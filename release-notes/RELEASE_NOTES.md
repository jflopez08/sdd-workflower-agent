## [v1.2.0] - 2025-08-14

### Added

- **`scripts/ci-lint.sh`** — standalone skill metadata linter for local and CI environments. Validates required frontmatter fields and YAML syntax across all skills using a temporary pyyaml virtual environment. (T2-01)
- **`scripts/ci-release.sh`** — release pipeline orchestrator supporting dry runs, preflight checks, metadata linting, version synchronization, tag creation, push, and GitHub release generation. (T2-02)
- **`.github/workflows/skill-lint.yml`** — GitHub Actions workflow running `scripts/ci-lint.sh` on pull requests to `main`. (T2-03)
- **`.github/workflows/release.yml`** — GitHub Actions workflow triggering on `v*` tags to automate GitHub release publication. (T2-04)
- **`install.sh`** — one-command installer for macOS and Linux supporting automatic version resolution, directory overrides, PAT/GH_TOKEN authentication, and clean idempotent installation of all 17 skills. (T2-05)
- **`install.ps1`** — PowerShell installer for Windows (PowerShell 5.1+) mirroring `install.sh` functionality and directory structures. (T2-06)
- **`docs/INSTALL.md`** — comprehensive user installation guide covering prerequisites, quick start, version pinning, authentication, upgrade, uninstall, and troubleshooting. (T2-07)
- **`specs/phases/phase-02/`** — phase snapshot containing `plan.md`, `tasks.md`, `validation.md`, and `notes.md` documenting Phase 2 completion and lessons learned. (T2-10)

### Changed

- **`VERSION`** — updated from `1.1.0` to `1.2.0`. (T2-11)
- **All `SKILL.md` files** — synchronized `metadata.version` to `1.2.0` across all 17 managed skills via `scripts/sync-skill-versions.sh`. (T2-11)
- **`specs/plan.md`**, **`specs/requirements.md`**, **`specs/tasks.md`**, **`specs/validation.md`** — updated for Phase 2 scope, deliverables, and validation criteria. (T2-08, T2-09)
- **`install.ps1`** — hardened Windows environment-variable handling; corrected `GH_HOST` default and added `GH_TOKEN` auth support.
- **`docs/INSTALL.md`** — expanded PAT permissions table, dual token options (fine-grained vs classic), and operational tips.

---
