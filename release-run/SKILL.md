---
name: release-run
description: >-
  Use when the user wants to run the full release workflow end-to-end. Trigger for phrases like
  "release everything", "do the full release", "run the full release pipeline", "release the
  project", "tag, build, and publish", "/release-run", or any request to orchestrate both
  release preparation and publishing in sequence with a review pause between them.
metadata:
  argument-hint: "[version, e.g. v1.9.0 — optional, release-prepare will propose one]"
  author: Product Excellence Office
  version: "1.17.0"
  display_name: Release Run
  short_description: Runs the full end-to-end release workflow — prepare, review, then publish via build-release.sh — with an explicit pause between phases.
  iconName: rocket
  example_prompts:
    - "/release-run"
    - "Release everything end to end"
    - "Do the full release"
    - "Run the complete release pipeline for v2.1.0"
    - "Tag, build, and publish the project"
---

# Release Run

Orchestrate the full release pipeline by invoking `release-prepare` and then `release-publish`
in sequence, with an explicit review pause between the two phases.

## Phase 0 — Detect Release Scripts and Version Infrastructure

Before doing anything else, run all detection commands and record every result. This information
is assembled once here and passed as structured context to both subagents.

### Script presence checks

```bash
ls scripts/build-release.sh scripts/build.sh scripts/release.sh \
   scripts/cleanup.sh scripts/ci-test.sh 2>/dev/null
```

For each script, record `present` or `absent`.

### Install script presence check

```bash
ls install.sh install.ps1 2>/dev/null
```

Record `INSTALL_SH_PRESENT` and `INSTALL_PS1_PRESENT` as `true` or `false` based on output.

### Project type signals

```bash
# Skill repository signal
ls */SKILL.md 2>/dev/null | head -1

# Go binary signal
cat go.mod 2>/dev/null | head -1

# Node.js signal
cat package.json 2>/dev/null | head -1

# Python signal
cat pyproject.toml 2>/dev/null | head -1
```

Also read the VERSION file:

```bash
cat VERSION 2>/dev/null || echo "VERSION file absent"
```

### Determine PROJECT_TYPE

Apply rules in priority order — use the **first** match:

| Priority | Signal | `PROJECT_TYPE` |
|----------|--------|----------------|
| 1 | One or more `*/SKILL.md` files at depth 1 | `skill-repo` |
| 2 | `go.mod` at repo root | `go-binary` |
| 3 | `package.json` at repo root | `nodejs` |
| 4 | `pyproject.toml` at repo root | `python` |
| 5 | None of the above, but markdown / docs present | `docs-only` |
| 6 | None match | `unknown` — use `ask_followup_question` to confirm |

### Record for subagents

After all detection commands complete, record the following values. Both subagent messages
receive this exact block to guarantee consistency:

```
PROJECT_TYPE: <value>

Script presence:
- scripts/build-release.sh: <present | absent>
- scripts/build.sh:         <present | absent>
- scripts/release.sh:       <present | absent>
- scripts/cleanup.sh:       <present | absent>
- scripts/ci-test.sh:       <present | absent>

Install script presence:
- install.sh (repo root):   INSTALL_SH_PRESENT=<true | false>
- install.ps1 (repo root):  INSTALL_PS1_PRESENT=<true | false>

VERSION file: <current version string, e.g. 1.5.0 | absent>
```

---

## Phase 1 — Preparation (via subagent)

Delegate the preparation phase to a subagent for clean context separation.

Spawn a subagent using the template from
[`references/script-reference.md §Subagent context template — Phase 1`](references/script-reference.md),
filling in each placeholder with the values recorded in Phase 0:

```
Run the release-prepare workflow in full.

## Project context (from Phase 0 detection)

PROJECT_TYPE: <value>

Script presence:
- scripts/build-release.sh: <present | absent>
- scripts/build.sh:         <present | absent>
- scripts/release.sh:       <present | absent>
- scripts/cleanup.sh:       <present | absent>
- scripts/ci-test.sh:       <present | absent>

Install script presence:
- install.sh (repo root):   INSTALL_SH_PRESENT=<true | false>
- install.ps1 (repo root):  INSTALL_PS1_PRESENT=<true | false>

VERSION file: <current version string, e.g. 1.5.0 | absent>

## Instructions

- Read git log since the last tag.
- Analyze specs/tasks.md and specs/plan.md (fall back to docs/ or git log if absent).
- Propose a version bump based on semantic versioning.
- Draft and write release-notes/RELEASE_NOTES.md in Keep a Changelog format.
- Update VERSION file with the new version (no v prefix).
- Update README.md version row if a VERSION table row exists.

If the user provided a version argument (e.g. /release-run v1.9.0), use it to
pre-select the version in the confirmation step rather than proposing one.

Set fork_context=true to inherit current repository context.
```

**Await subagent completion.** Capture:
- The final version number (e.g. `v1.9.0`)
- Confirmation that `release-notes/RELEASE_NOTES.md` exists

If the subagent reports errors, report them and stop.

---

## Pause — Release Notes Review

After Phase 1 subagent completes, stop and present:

```
Phase 1 complete. release-notes/RELEASE_NOTES.md has been written.

Please review it now and make any edits before the pipeline continues.
When you are happy with the notes, reply "proceed" (or any affirmative) to publish the release.
```

Wait for explicit confirmation. Do not auto-advance.

---

## Phase 2 — Publish (via subagent)

Spawn a second subagent using the template from
[`references/script-reference.md §Subagent context template — Phase 2`](references/script-reference.md),
filling in each placeholder with the Phase 0 values and the version from Phase 1:

```
Run the release-publish workflow for version <VERSION>.

## Project context (from Phase 0 detection)

PROJECT_TYPE: <value>

Script presence:
- scripts/build-release.sh: <present | absent>
- scripts/build.sh:         <present | absent>
- scripts/release.sh:       <present | absent>
- scripts/cleanup.sh:       <present | absent>
- scripts/ci-test.sh:       <present | absent>

Install script presence:
- install.sh (repo root):   INSTALL_SH_PRESENT=<true | false>
- install.ps1 (repo root):  INSTALL_PS1_PRESENT=<true | false>

VERSION file: <version string, e.g. 1.6.0 | absent>

## Instructions

Preferred path: if scripts/build-release.sh is present, use it as the single
pipeline command. Otherwise execute the manual steps in sequence.

Execute all steps:
1. Confirmation gate — show release summary, ask user to confirm before proceeding.
2. Skill version sync — run ./scripts/sync-skill-versions.sh (skill-repo only; skip
   for other project types where SKILL.md files are not present).
3. Run ./scripts/build-release.sh <VERSION_WITHOUT_V>  (or manual steps if absent).
4. Run ./scripts/cleanup.sh after the GitHub release is confirmed.
5. If INSTALL_SH_PRESENT=false and INSTALL_PS1_PRESENT=false, note the absence and
   offer guidance from release-publish/references/install-script-guide.md.
6. Completion summary.

Set fork_context=true to inherit current repository context.
```

**Await subagent completion.** When it returns, capture success/failure and the summary.

If the subagent reports errors, report them clearly to the user. Provide guidance on how to
resume (e.g. "Run `/release-publish <VERSION>` directly after fixing the issue").

---

## Phase 3 — Post-Publish QA (via subagent)

After Phase 2 completes successfully, spawn `release-qa-reviewer` to verify that the tag,
GitHub release, CHANGELOG.md, and install scripts are all consistent with the new version.
See [`references/subagent-guide.md`](references/subagent-guide.md) for the full call pattern,
output schema, and failure modes.

```javascript
spawn_subagent({
  name: "general",
  description: `
    You are release-qa-reviewer. Run post-publish QA checks for the release just completed.

    ## Project context (from Phase 0 detection)

    VERSION: ${VERSION}
    PROJECT_TYPE: ${PROJECT_TYPE}

    Install script presence:
    - install.sh: INSTALL_SH_PRESENT=${INSTALL_SH_PRESENT}
    - install.ps1: INSTALL_PS1_PRESENT=${INSTALL_PS1_PRESENT}

    Run all four QA checks and return all three canonical output schema sections:
    - Check Results
    - Summary
    - Failures
  `
})
```

**Await subagent completion.** Then:

- If **Summary** shows all checks passed: present the final success message to the user.
- If **Failures** is non-empty: surface each failure with its remediation. Do not mark the
  release as complete until the user confirms the failures are resolved or explicitly accepts them.

---

## Error Handling

If either Phase 1 or Phase 2 subagent fails:

1. Report the error message clearly.
2. Do not proceed to the next phase.
3. Provide guidance to resume:
   - Phase 1 failure → "Run `/release-prepare` to try again"
   - Phase 2 failure → "Run `/release-publish <VERSION>` after fixing the issue"

---

## References

- [`references/script-reference.md`](references/script-reference.md) — Full Phase 0 detection
  commands, project type detection rules, and subagent context templates for Phase 1 and Phase 2.
- [`references/subagent-guide.md`](references/subagent-guide.md) — When and how to spawn
  `release-qa-reviewer`; output schema and failure modes for Phase 3 QA checks.
