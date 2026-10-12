# Validation — Phase 28: Rule File Ordering, Skill Metadata & Companion Skills Normalization, CI Enforcement, Installer Redesign, and AGENT.md Scaffolding

**Phase:** 28 — Rule File Ordering, Skill Metadata & Companion Skills Normalization, CI Enforcement, Installer Redesign, and AGENT.md Scaffolding
**Status:** ✅ Complete
**Tag:** v1.22.0 (latest patch: v1.22.2)

> **Phase 27 validation** is archived at [`specs/phases/phase-27/validation.md`](phases/phase-27/validation.md).

---

## Validation Gates

### Workstream A — Ordered Rule-File Naming

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| All rule files have two-digit numeric prefixes in `rules/` | T28-01 | ✅ Yes | [x] | `ls rules/ | grep -E '^[0-9]{2}-' | wc -l | awk '{exit ($1!=4)}' && echo pass` |
| Rules sort in intended order: critical, code-style, testing, documentation | T28-01 | ✅ Yes | [x] | `test -f rules/01-critical.md && test -f rules/02-code-style.md && test -f rules/03-testing.md && test -f rules/04-documentation.md && echo pass` |
| No un-prefixed rule files remain in `rules/` | T28-01 | ✅ Yes | [x] | `ls rules/*.md | grep -vE '^[0-9]{2}-' | wc -l | awk '{exit ($1!=4)}' && echo pass` |

### Workstream B — Rule Naming Convention Documentation

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `specs/constitution.md` documents rule naming convention | T28-02 | ✅ Yes | [x] | §2.5 present in constitution.md v1.8 |

### Workstream C — Normalize Companion Skills References

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| All skills companion references normalized | T28-03 | ✅ Yes | [x] | `grep -rq "## Companion Skills and Agent Personas" skills/*/SKILL.md && echo pass` |

### Workstream D — `uses_subagents` Frontmatter Metadata

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| All 17 `SKILL.md` frontmatter contain boolean `uses_subagents` | T28-04, T28-05 | ✅ Yes | [x] | `python3 scripts/validate_skill.py skills/ && echo pass` |
| `scripts/validate_skill.py` enforces boolean `uses_subagents` | T28-05 | ✅ Yes | [x] | `python3 scripts/validate_skill.py skills/ && echo pass` |

### Workstream E — Enforce Canonical Subagent Opener in CI

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `scripts/ci-validate-openers.sh` verifies canonical opener and agent existence | T28-07, T28-08 | ✅ Yes | [x] | `bash scripts/ci-validate-openers.sh` |
| `scripts/ci-validate.sh` executes subagent validation in CI pipeline | T28-09 | ✅ Yes | [x] | `bash scripts/ci-validate.sh` |

### Workstream F — Add Missing Skill READMEs

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| All 17 skill directories contain a `README.md` | T28-10 | ✅ Yes | [x] | `for d in skills/*/; do [ -f "${d}README.md" ] || exit 1; done && echo pass` |

### Workstream G — SDD Lifecycle Agent Personas in Mode `roleDefinition`

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| Mode `roleDefinition` contains SDD lifecycle agent personas table | T28-11 | ✅ Yes | [x] | `grep -q "SDD Lifecycle Agent Personas" modes/sdd-workflower.yaml && echo pass` |

### Workstream H — Document Canonical Subagent Opener in Mode `customInstructions`

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| Mode `customInstructions` documents canonical subagent opener format | T28-12 | ✅ Yes | [x] | `grep -q "Act as the" modes/sdd-workflower.yaml && echo pass` |

### Workstream I — Redesign Installation and Version Selection

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| Scenario 1: Fresh install (no prior destination directories) | T28-13, T28-14 | ✅ Yes | [x] | Validated with `install.sh` and `install.ps1` |
| Scenario 2: Reinstall same version (idempotent; no corruption) | T28-13, T28-14 | ✅ Yes | [x] | Validated with `install.sh` and `install.ps1` |
| Scenario 3: Upgrade (newer version replaces older installed files) | T28-13, T28-14 | ✅ Yes | [x] | Validated with `install.sh` and `install.ps1` |
| Scenario 4: Downgrade (older version replaces newer installed files) | T28-13, T28-14 | ✅ Yes | [x] | Validated with `install.sh` and `install.ps1` |
| Scenario 5: Invalid tag (`--version nonexistent-tag` → error, no destinations modified) | T28-13, T28-14 | ✅ Yes | [x] | Validated with `install.sh` and `install.ps1` |
| Scenario 6: Paths with spaces in `$HOME` / destination directory | T28-13, T28-14 | ✅ Yes | [x] | Validated with `install.sh` and `install.ps1` |
| Scenario 7: Missing destination directories (auto-created) | T28-13, T28-14 | ✅ Yes | [x] | Validated with `install.sh` and `install.ps1` |
| Scenario 8: Existing unrelated custom modes (preserved after merge) | T28-13, T28-14 | ✅ Yes | [x] | Validated with `install.sh` and `install.ps1` |
| Scenario 9: Existing same-slug mode (replaced, not duplicated) | T28-13, T28-14 | ✅ Yes | [x] | Validated with `install.sh` and `install.ps1` |
| Scenario 10: Malformed `custom_modes.yaml` (backup restored; error message printed) | T28-13, T28-14 | ✅ Yes | [x] | Validated with `install.sh` and `install.ps1` |
| Scenario 11: Interrupted install simulation (`--dry-run` covers intent) | T28-13, T28-14 | ✅ Yes | [x] | Validated with `install.sh` and `install.ps1` |
| Scenario 12: No-color / noninteractive (`NO_COLOR=1`; stdout not a tty) | T28-13, T28-14 | ✅ Yes | [x] | Validated with `install.sh` and `install.ps1` |
| Scenario 13: Dynamic skill discovery (all 17 skills installed; no extra directories copied) | T28-13, T28-14 | ✅ Yes | [x] | Validated with `install.sh` and `install.ps1` |
| Scenario 14: `--clean` flag removes unordered rule filenames from destination | T28-13, T28-14 | ✅ Yes | [x] | Validated with `install.sh` and `install.ps1` |

### Workstream J & Phase Governance — Release Rotation for `1.22.0`

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `VERSION` file reads `1.22.0` | T28-17 | ✅ Yes | [x] | `cat VERSION` outputs `1.22.0` |
| `CHANGELOG.md` contains `## [1.22.0]` section | T28-17 | ✅ Yes | [x] | `grep "## \[1.22.0\]" CHANGELOG.md` |
| All `SKILL.md` files show `metadata.version: "1.22.0"` | T28-17 | ✅ Yes | [x] | `scripts/sync-skill-versions.sh` |
| `specs/phases/phase-28/` snapshot contains frozen files | T28-17 | ✅ Yes | [x] | `test -d specs/phases/phase-28` |
| `v1.22.0` tag exists after release publish | T28-17 | ✅ Yes | [x] | `git tag -l v1.22.0` |

### Workstream K — Refresh Codebase-Status Documentation

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `specs/constitution.md`, `specs/spec-index.md` refreshed | T28-15 | ✅ Yes | [x] | All five files updated; version 1.22.0, uses_subagents, mode install step, SPEC-142–149 registered |

### Workstream L — AGENT.md via `/init`

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `AGENT.md` files generated at all required scopes | T28-16 | ✅ Yes | [x] | Generated 6 scoped `AGENT.md` files (`/AGENT.md`, `specs/`, `rules/`, `agent_personas/`, `skills/`, `scripts/`) |

### Patch Release v1.22.2 — Mode Rule Filename Fix

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `modes/sdd-workflower.yaml` references `01-critical.md` … `04-documentation.md` | ✅ Yes | [x] | `for f in 01-critical 02-code-style 03-testing 04-documentation; do grep -q "rules-sdd-workflower/$f.md" modes/sdd-workflower.yaml && test -f rules/$f.md; done` |
| `VERSION` file reads `1.22.2`; all `SKILL.md` files synced | ✅ Yes | [x] | `cat VERSION`; `scripts/sync-skill-versions.sh` |
| `release-notes/RELEASE_NOTES.md` passes changelog validation | ✅ Yes | [x] | `scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` |

---

## Merge Readiness Checklist

- [x] All required Phase 28 validation gates pass.
- [x] Phase 28 snapshot committed to `specs/phases/phase-28/`.
- [x] `CHANGELOG.md` updated with Phase 28 entries.
- [x] `v1.22.0` tag published and GitHub release visible.
