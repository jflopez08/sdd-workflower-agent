# Phase 6 — Release Skill Enhancement & Script Templates
# (Extracted from specs/plan.md — frozen at phase close)

## Phase 6 — Release Skill Enhancement & Script Templates

**Target Release:** `v1.6.0`

### Objectives

1. **Enhance the three release skills** (`release-prepare`, `release-publish`, `release-run`)
   with `references/` companion documents that catalog the actual scripts in `scripts/`
   and provide authoritative, language-agnostic guidance for adapting the release workflow
   to different project types (skill repos, Go binaries, Node.js, Python, docs-only).
2. **Make the skills dynamically adaptive** — each skill's SKILL.md is updated to consult
   its `references/` files at runtime so the workflow adjusts based on detected project
   signals rather than assuming a single pipeline.
3. **Add generic install script template references** — produce `references/install-script-guide.md`
   for `release-publish` documenting `install.sh` and `install.ps1` as parameterizable templates
   that work across binary projects, skill repos, and markdown-document codebases.

### Deliverables Completed

- `release-prepare/references/script-reference.md` (T6-01) ✅
- `release-prepare/references/project-detection.md` (T6-02) ✅
- `release-prepare/SKILL.md` updated (T6-03) ✅
- `release-publish/references/script-reference.md` (T6-04) ✅
- `release-publish/references/install-script-guide.md` (T6-05) ✅
- `release-publish/SKILL.md` updated (T6-06) ✅
- `release-run/references/script-reference.md` (T6-07) ✅
- `release-run/SKILL.md` updated (T6-08) ✅
- `specs/spec-index.md` SPEC-035–037 registered (T6-09) ✅
- `v1.6.0` release tag + GitHub release (T6-10) ✅

### Exit Criteria — All Met

- [x] `release-prepare/references/script-reference.md` exists and accurately documents all scripts in `scripts/`.
- [x] `release-prepare/references/project-detection.md` exists with detection algorithm and per-type adaptation table.
- [x] `release-prepare/SKILL.md` Step 0 references `references/project-detection.md` and adapts the workflow per detected type.
- [x] `release-publish/references/script-reference.md` exists with corrected cleanup.sh description (no `dist/` removal for this repo).
- [x] `release-publish/references/install-script-guide.md` exists and documents both `install.sh` and `install.ps1`.
- [x] `release-publish/SKILL.md` detects `install.sh`/`install.ps1` at root and provides post-release guidance.
- [x] `release-publish/SKILL.md` Path B updated to be language-agnostic (not Go-only).
- [x] `release-run/references/script-reference.md` includes `install.sh`/`install.ps1` presence in Phase 0 detection.
- [x] `release-run/SKILL.md` Phase 0 captures project type and passes it to both subagents.
- [x] All three updated SKILL.md files remain ≤ 500 lines and pass `scripts/ci-validate.sh`.
- [x] Git tag `v1.6.0` created and pushed; GitHub release published.
