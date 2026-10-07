## [v1.22.1] - 2026-10-07

### Fixed
- **`skills/sdd-populate-tasks/SKILL.md`** — removed incorrect 500-line limit constraint on `tasks.md`; the line cap applies only to `SKILL.md` files, not to generated task lists (`fix(sdd-populate-tasks)`, 0ce2675).
- **`install.sh`** — use literal block style for multi-line strings in YAML merge step to prevent truncation or encoding errors during mode installation (`fix(installer)`, 1e0abf2).
- **`install.sh`** — support stdin pipe execution (`curl … | bash`) and auto-resolve latest GitHub release when no explicit version is passed (`fix(installer)`, 837a7d4).
- **`install.sh`** — use a temporary virtual environment for `pyyaml` import in the mode install step; cleans up the venv automatically after use (`fix(install)`, 837a7d4 / 903ce9d).

### Changed
- **`docs/INSTALL.md`** — updated all macOS/Linux installation examples to use `export GH_TOKEN=…` syntax for consistency with shell best practices (`docs(install)`, b9c592b).

### Removed
- **`specs/new-skill-candidates.md`** — candidate skills backlog document removed; content is no longer maintained as an active spec artifact.
- **`external-references/`** — external reference directory and all contents removed; no longer part of the repository layout.

---