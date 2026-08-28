## [v1.6.0] - 2026-08-28

### Added
- **`release-prepare/references/script-reference.md`** — authoritative catalog of all scripts called during prepare phase (`release-prepare/references/`, T6-01).
- **`release-prepare/references/project-detection.md`** — project-type detection algorithm (Go binary vs file/skill installer) consumed by `release-prepare/SKILL.md` Step 0 (`release-prepare/references/`, T6-02).
- **`release-publish/references/script-reference.md`** — publish-phase execution decision tree covering script presence checks and fallback paths (`release-publish/references/`, T6-04).
- **`release-publish/references/install-script-guide.md`** — installer pattern guide covering binary and file/skill installer patterns for adaptive Path B logic (`release-publish/references/`, T6-05).
- **`release-run/references/script-reference.md`** — orchestration model and subagent context template that carries `PROJECT_TYPE` and install script presence flags to both subagents (`release-run/references/`, T6-07).

### Changed
- **`release-prepare/SKILL.md`** — Step 0 now detects `PROJECT_TYPE` (Go binary vs file/skill installer) via `project-detection.md` algorithm and surfaces it to downstream steps; added `## References` section (`release-prepare/`, T6-03).
- **`release-publish/SKILL.md`** — adaptive Path B now branches on `PROJECT_TYPE`, corrects `cleanup.sh` documentation, adds install script presence checks, and references `install-script-guide.md`; added `## References` section (`release-publish/`, T6-06).
- **`release-run/SKILL.md`** — orchestration logic updated to carry structured subagent context including `PROJECT_TYPE` and install script flags; added `## References` section (`release-run/`, T6-08).
- **`specs/spec-index.md`** — promoted SPEC-035 (`release-prepare/references/`), SPEC-036 (`release-publish/references/`), and SPEC-037 (`release-run/references/`) to Implemented status (`specs/`, T6-09).
