# Script Reference — `release-run` skill

Orchestration model, Phase 0 detection commands, subagent context templates,
and a script quick-reference for the end-to-end release pipeline.

---

## Table of contents

1. [Orchestration model](#orchestration-model)
2. [Phase 0 detection checks](#phase-0-detection-checks)
3. [Project type detection rules](#project-type-detection-rules)
4. [Subagent context template — Phase 1 (prepare)](#subagent-context-template--phase-1-prepare)
5. [Subagent context template — Phase 2 (publish)](#subagent-context-template--phase-2-publish)
6. [Script quick-reference](#script-quick-reference)

---

## Orchestration model

`release-run` delegates all heavy lifting to two short-lived subagents and enforces an
explicit review pause between them. The main thread handles only detection, context
assembly, pause gating, and error reporting.

```
release-run (main thread)
  │
  ├─ Phase 0 — Detection (inline, no subagent)
  │     Runs detection commands; records PROJECT_TYPE and script/file presence.
  │
  ├─ Phase 1 — Preparation (subagent: release-prepare skill)
  │     Receives structured context block from Phase 0.
  │     Outputs: final version, release-notes/RELEASE_NOTES.md written.
  │
  ├─ ⏸  Review pause (main thread waits for explicit user confirmation)
  │     User reviews RELEASE_NOTES.md and types "proceed" to continue.
  │
  └─ Phase 2 — Publish (subagent: release-publish skill)
        Receives structured context block from Phase 0 + version from Phase 1.
        Outputs: tag pushed, GitHub release created, cleanup.sh run.
```

### Key design decisions

- **Subagents, not inline execution.** Each phase runs in a dedicated subagent so the
  prepare and publish skills operate with clean context. The main thread does not re-read
  the repository files that each subagent needs — it passes structured context instead.

- **Context is assembled once in Phase 0.** Detection commands run exactly once. Both
  subagent messages receive the same `PROJECT_TYPE` and script-presence block, guaranteeing
  consistency without re-detection.

- **The pause is mandatory.** `release-run` never auto-advances from Phase 1 to Phase 2.
  The user must review and confirm.

---

## Phase 0 detection checks

Run all of the following commands before spawning either subagent. Record every result.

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

---

## Project type detection rules

Apply rules in priority order. Use the **first** match.

| Priority | Signal detected | `PROJECT_TYPE` value |
|----------|-----------------|----------------------|
| 1 | One or more `*/SKILL.md` files exist at depth 1 | `skill-repo` |
| 2 | `go.mod` present at repo root | `go-binary` |
| 3 | `package.json` present at repo root | `nodejs` |
| 4 | `pyproject.toml` present at repo root | `python` |
| 5 | None of the above, but markdown / docs content is present | `docs-only` |
| 6 | None of the above match | `unknown` — ask user |

### Notes

- **`skill-repo`** takes priority because a skill repository can also have a `package.json`
  (e.g. for tooling) without being a Node.js project. SKILL.md presence is the definitive
  signal.
- **`unknown`** triggers a fallback: use `ask_followup_question` to present the five known
  types and let the user choose. Record the answer and carry it forward as `PROJECT_TYPE`.
- Detection is **read-only** — no files are created or modified during Phase 0.

---

## Subagent context template — Phase 1 (prepare)

Copy this block verbatim into the Phase 1 subagent message, filling in each `<…>` placeholder
with the value recorded during Phase 0.

```
Run the release-prepare workflow in full.

## Project context (from Phase 0 detection)

PROJECT_TYPE: <skill-repo | go-binary | nodejs | python | docs-only | unknown>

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

---

## Subagent context template — Phase 2 (publish)

Copy this block verbatim into the Phase 2 subagent message, filling in each `<…>` placeholder.
`<VERSION>` comes from the Phase 1 subagent result.

```
Run the release-publish workflow for version <VERSION>.

## Project context (from Phase 0 detection)

PROJECT_TYPE: <skill-repo | go-binary | nodejs | python | docs-only | unknown>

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

---

## Script quick-reference

The table below shows which scripts are invoked in the `release-run` pipeline, which phase
calls them, and which subagent is responsible.

| Script | Role in release-run | Subagent | Notes |
|--------|---------------------|----------|-------|
| `scripts/release.sh` | Full publish pipeline (preflight → version sync → validate → commit → tag → push → GH release) | Phase 2 (publish) | Preferred over manual steps when present. |
| `scripts/build-release.sh` | Single-command pipeline wrapper — preferred over `release.sh` when present | Phase 2 (publish) | If absent, Phase 2 falls back to `release.sh` or manual steps. |
| `scripts/build.sh` | Project build step (compiled artifacts) | Phase 2 (publish) | Relevant for `go-binary`, `nodejs`, `python`; not used for `skill-repo`. |
| `scripts/cleanup.sh` | Prepends `RELEASE_NOTES.md` into `CHANGELOG.md` after publish | Phase 2 (publish) | Run manually as a post-release step if `build-release.sh` does not call it automatically. |
| `scripts/ci-test.sh` | Pre-release CI checks (validate + syntax) | Phase 1 (prepare) | `release-prepare` runs this as part of its pre-release checklist. |
| `scripts/sync-skill-versions.sh` | Patches `metadata.version` in all SKILL.md files | Phase 2 (publish) | Called automatically by `release.sh`; skip for non–skill-repo project types. |
| `scripts/ci-validate.sh` | Validates SKILL.md frontmatter completeness and YAML validity | Phase 2 (publish) | Called automatically by `release.sh`. |
| `install.sh` | End-user installer (bash) | Neither — detection only | Detected in Phase 0; absence is flagged to user in Phase 2 post-release guidance. |
| `install.ps1` | End-user installer (PowerShell) | Neither — detection only | Detected in Phase 0; absence is flagged to user in Phase 2 post-release guidance. |

---

*Part of the `release-run` skill — see [`SKILL.md`](../SKILL.md) for the full orchestration workflow.*
