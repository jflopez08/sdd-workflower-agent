## [v1.22.2] - 2026-10-12

### Fixed
- **`modes/sdd-workflower.yaml`** — corrected rule file paths in operating rule 11 to the installed numbered filenames (`01-critical.md`, `02-code-style.md`, `03-testing.md`, `04-documentation.md`); the mode previously referenced unprefixed names that do not exist in `~/.bob/rules-sdd-workflower/` (`fix(modes)`, 2067a98).

### Changed
- **`VERSION`, `skills/*/SKILL.md`, `README.md`, `AGENT.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `install.sh`** — version references updated to 1.22.2 (`chore(release)`).
- **`specs/`** — `plan.md`, `requirements.md`, `validation.md`, `spec-index.md` (SPEC-150), `constitution.md` (v1.10), and `tasks.md` updated for the v1.22.2 patch release; `rules/AGENT.md` now notes that new rule files must be registered in the mode YAML.
