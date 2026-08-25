# SDD Workflow Skills — Risk Register

**Version:** 1.0 (Phase 1 baseline)
**Scope:** Phase 1 — Skill Metadata Audit & Version Automation
**Review cycle:** At each phase boundary, or after any release incident.

> Cross-reference: [`plan.md` — Risks & Tradeoffs](plan.md#risks--tradeoffs) contains
> the technical risk inventory. This register adds tracking state, task linkage, and
> validation gates.

---

## Status Legend

| Status | Meaning |
|--------|---------|
| 🟢 Mitigated | Control is in place and verified |
| 🟡 Monitored | Control exists but requires ongoing observation |
| 🔵 Accepted | Risk acknowledged; no active mitigation planned |
| 🔴 Open | No mitigation in place; action required |
| ⏸ Deferred | Mitigation planned for future work |

---

## Severity & Probability Scale

| Rating | Severity | Probability |
|--------|----------|-------------|
| H | High — skill broken or version drift visible to users | High — likely within 90 days |
| M | Medium — degraded experience, recoverable | Medium — possible within 90 days |
| L | Low — minor friction, no user impact | Low — unlikely within 90 days |

---

## Risk Index

| ID | Title | Severity | Probability | Status | Mitigating Task(s) | Validation Gate |
|----|-------|----------|-------------|--------|--------------------|-----------------|
| [R-01](#r-01-sed-portability) | `sed` behavior differs macOS vs Linux | M | M | 🟢 Mitigated | T1-14 (use python3) | [V-R01](#validation-gate-v-r01) |
| [R-02](#r-02-skill-body-truncation) | SKILL.md body accidentally truncated | H | L | 🟢 Mitigated | T1-14 (frontmatter-only patch), T1-16 | [V-R02](#validation-gate-v-r02) |
| [R-03](#r-03-new-skills-miss-audit) | New skills added after audit miss metadata fields | M | M | 🟡 Monitored | DEC-007 (`skill-creator` consultation), Phase 2 CI lint gate | [V-R03](#validation-gate-v-r03) |
| [R-04](#r-04-version-line-in-body) | `version:` appears in skill body (not frontmatter) | L | L | 🟢 Mitigated | T1-14 (boundary-aware parser) | [V-R04](#validation-gate-v-r04) |
| [R-05](#r-05-release-engineer-skips-sync) | Release engineer forgets to run sync script | M | M | 🟡 Monitored | T1-18 (sync in release-publish) | [V-R05](#validation-gate-v-r05) |
| [R-06](#r-06-version-file-divergence) | VERSION file diverges from latest git tag | M | L | 🟡 Monitored | Release-publish skill writes VERSION first | [V-R06](#validation-gate-v-r06) |
| [R-07](#r-07-poorly-authored-agent-persona) | Agent persona added to `agents/` without `persona-creator` | M | L | 🟡 Monitored | DEC-008 (`persona-creator` consultation) | [V-R07](#validation-gate-v-r07) |

---

## Risk Details

### R-01: `sed` portability (macOS vs Linux)

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** `sed -i ''` (macOS) and `sed -i` (Linux) have incompatible flag syntax.
  A script using one will fail on the other platform.
- **Mitigation:** DEC-003 — use `python3` for in-place YAML patching; avoids `sed` entirely.
  See T1-14.
- **Residual risk:** None for the sync script. If future scripts use `sed`, they must follow
  the pattern in constitution.md §1.2.

#### Validation Gate V-R01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `sync-skill-versions.sh` runs successfully on macOS | Exit 0 | ⬜ PENDING | |
| No `sed -i` calls in `sync-skill-versions.sh` | `grep 'sed -i'` finds nothing | ⬜ PENDING | |

---

### R-02: SKILL.md body accidentally truncated

- **Severity:** H | **Probability:** L | **Status:** 🟢 Mitigated
- **Description:** An in-place patch script that naively replaces `version:` could accidentally
  truncate the file if the write fails partway through, or corrupt content if it writes outside
  the frontmatter block.
- **Mitigation:** The python3 patch function (plan.md §Implementation Notes) splits on `---`
  delimiters, only modifies `parts[1]` (frontmatter), and reassembles all three parts before
  writing. Post-patch YAML validity check (Gate V-03) catches any corruption.
- **Residual risk:** Low. A file is written atomically only if the python script completes
  without exception. The `set -euo pipefail` in the shell wrapper exits on any python error.

#### Validation Gate V-R02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Gate V-05 (no content corruption) passes | All SKILL.md bodies byte-identical after sync | ⬜ PENDING | |
| Gate V-03 (YAML validity) passes | All SKILL.md files parse cleanly | ⬜ PENDING | |

---

### R-03: New skills added after audit miss metadata fields

- **Severity:** M | **Probability:** M | **Status:** 🟡 Monitored
- **Description:** Phase 1 audits existing skills and patches them. A new skill added or
  modified after Phase 1 may not follow the metadata standard if the author is unaware or
  forgets.
- **Mitigation (Phase 1 — procedural):** DEC-007 mandates that contributors activate the
  `skill-creator` skill before editing any file in the managed skill directories
  (see `constitution.md` §7.5). This provides authoring-time guidance so schema
  requirements are applied proactively rather than caught only at review.
- **Mitigation (Phase 2 — automated):** Phase 2 will add `scripts/lint-skill-metadata.sh`
  and wire it into GitHub Actions CI as a required PR gate.
- **Residual risk (Phase 1):** Low-medium. The procedural control (DEC-007) reduces
  probability; the Gate V-01 check and the §6.2 review checklist item catch any misses.

#### Validation Gate V-R03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `skill-creator` consultation rule documented | `constitution.md §7.5` exists | ⬜ PENDING | |
| §6.2 PR review checklist includes `skill-creator` item | Entry present in checklist | ⬜ PENDING | |
| Phase 2 CI lint gate added | `.github/workflows/skill-lint.yml` exists | ⬜ PENDING (Phase 2) | |

---

### R-04: `version:` appears in skill body (not frontmatter)

- **Severity:** L | **Probability:** L | **Status:** 🟢 Mitigated
- **Description:** If a skill body contains the text `version:` (e.g. in a code example), a
  naive regex substitution might modify that line instead of (or in addition to) the frontmatter
  `version:` line.
- **Mitigation:** The python3 patch function only operates on `parts[1]` (between the first
  and second `---` delimiters), never on the body (`parts[2]`).

#### Validation Gate V-R04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Sync script run against a SKILL.md containing `version:` in its body | Body unchanged; only frontmatter version updated | ⬜ PENDING | |

---

### R-05: Release engineer forgets to run sync script

- **Severity:** M | **Probability:** M | **Status:** 🟡 Monitored
- **Description:** If the release engineer uses `git tag` directly instead of `release-publish`,
  the sync script is not called and `metadata.version` falls out of sync.
- **Mitigation:** T1-18 integrates the sync call into `release-publish/SKILL.md` workflow.
  Phase 2 CI adds enforcement via GitHub Actions.
- **Monitoring:** After each release, the release engineer should run:
  ```bash
  VERSION=$(cat VERSION); grep -r 'version:' */SKILL.md | grep -v "\"$VERSION\""
  ```
  If any output appears, the sync was missed.

#### Validation Gate V-R05

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `release-publish/SKILL.md` references sync script (Gate V-04) | Match found | ⬜ PENDING | |

---

### R-06: VERSION file diverges from latest git tag

- **Severity:** M | **Probability:** L | **Status:** 🟡 Monitored
- **Description:** If a git tag is pushed without updating the VERSION file first, the sync
  script will update skills to the old version.
- **Mitigation:** `release-publish` skill writes the VERSION file before tagging. The
  constitution §8.2 mandates this order.

#### Validation Gate V-R06

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| VERSION file updated before `git tag` in `release-publish` steps | Confirmed in `release-publish/SKILL.md` order | ⬜ PENDING | |

---

### R-07: Poorly authored agent persona added to `agents/`

- **Severity:** M | **Probability:** L | **Status:** 🟡 Monitored
- **Description:** When a skill is enhanced to leverage subagents, a contributor may author a
  persona YAML file in `agents/` without consulting the `persona-creator` skill. The result
  may be a persona with an unclear identity, a poorly scoped system prompt, excessive tool
  assignments, no canonical output schema, or missing behavior constraints — degrading the
  subagent's reliability and usefulness.
- **Mitigation:** DEC-008 mandates that contributors activate the `persona-creator` skill
  before creating or modifying any file in `agents/`. This is codified in `constitution.md`
  §7.6.
- **Residual risk:** Low. `agents/` is currently empty and only populated when skills are
  intentionally enhanced. The `persona-creator` consultation requirement and the general PR
  review process provide two checkpoints.

#### Validation Gate V-R07

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `persona-creator` consultation rule documented | `constitution.md §7.6` exists | ✅ PASS | Added in Phase 1 amendment |
| DEC-008 recorded in `decisions.md` | Entry present | ✅ PASS | Added in Phase 1 amendment |
| SPEC-023 recorded in `spec-index.md` | Entry present | ✅ PASS | Added in Phase 1 amendment |
