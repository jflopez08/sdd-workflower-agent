## [v1.3.0] - 2026-08-26

### Added
- **`scripts/cleanup.sh`** — post-release cleanup script to prepend release notes to `CHANGELOG.md` (T3-01).
- **`scripts/ci-validate.sh`** — metadata linter for all skill and persona directories (T3-02).
- **`scripts/release.sh`** — composable release runner extracted from `ci-release.sh` (T3-03).
- **`scripts/ci-test.sh`** — CI test runner script for the test suite (T3-04).
- **`sdd-docs/` core and supplemental templates** — core templates (plan.md, requirements.md, tasks.md, validation.md, decisions.md) and reference guides (T3-08, T3-09, T3-10).
- **`rotate-phase-sdd/` and `status-sdd/` templates and references** — template stubs, references, and `notes.md.template` for phase transitions and updates (T3-11, T3-12, T3-13).
- **`agents/sdd-snapshot-agent.yaml`** — subagent persona for automating phase snapshots (T3-14).
- **`agents/sdd-status-analyzer.yaml`** — subagent persona for automating status analysis (T3-15).

### Changed
- **`sdd-docs/SKILL.md`** — rewritten with companion skill links, explicit validation gates, and subagent guidelines (T3-05).
- **`rotate-phase-sdd/SKILL.md`** — rewritten with companion skill links, explicit validation gates, and subagent guidelines (T3-06).
- **`status-sdd/SKILL.md`** — rewritten with companion skill links, explicit validation gates, and subagent guidelines (T3-07).
- **`specs/` SDD documentation** — updated specification files, created `specs/phases/phase-02/` snapshot, and updated decisions/index (T3-16, T3-17, T3-18).
- **Installer configurations** — removed `release-notes` from the managed installer list in `install.sh` and `install.ps1`.
