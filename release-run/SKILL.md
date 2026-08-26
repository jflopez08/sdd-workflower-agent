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
  version: "1.3.0"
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

Before doing anything else, check which scripts and files exist so both phases can reference them:

```bash
ls scripts/build.sh scripts/release.sh scripts/build-release.sh scripts/cleanup.sh scripts/ci-test.sh 2>/dev/null
cat VERSION 2>/dev/null || echo "VERSION file absent"
```

Record the results and carry them through both phases. In particular:
- Note whether `scripts/build-release.sh` is present — this is the **preferred** pipeline.
- Note the current `VERSION` value (the base for the version bump proposal).

---

## Phase 1 — Preparation (via subagent)

Delegate the preparation phase to a subagent for clean context separation.

Spawn a subagent with the following task:

```
Run the release-prepare workflow in full:
- Read git log since the last tag
- Read VERSION file if present
- Analyze specs/tasks.md and specs/plan.md (fall back to docs/ or git log if absent)
- Propose a version bump based on semantic versioning
- Draft and write release-notes/RELEASE_NOTES.md in Keep a Changelog format
- Update VERSION file with the new version (no v prefix)
- Update README.md version row if a VERSION file exists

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

Spawn a second subagent to execute the full release-publish workflow:

> **Note:** The `release-publish` pipeline includes a **skill version sync step** that runs
> `scripts/sync-skill-versions.sh` to stamp all `SKILL.md` `metadata.version` fields with the
> new version number before tagging and publishing. This sync runs automatically as part of the
> publish sequence; no manual action is needed here.

```
Run the release-publish workflow for version <VERSION>.

Script presence from Phase 0:
- scripts/build-release.sh: <present/absent>
- scripts/build.sh: <present/absent>
- scripts/release.sh: <present/absent>
- scripts/cleanup.sh: <present/absent>
- scripts/ci-test.sh: <present/absent>
- VERSION file: <present/absent>

Preferred path: If scripts/build-release.sh is present, use it as the single pipeline command.
Otherwise execute the manual steps (preflight → tag → build → package → gh release → cleanup).

Execute all steps in sequence:
1. Confirmation gate — show release summary and ask user to confirm
2. Skill version sync — run ./scripts/sync-skill-versions.sh <VERSION> to stamp all SKILL.md files
3. Run ./scripts/build-release.sh <VERSION_WITHOUT_V>  (or manual steps if absent)
4. Run ./scripts/cleanup.sh after the GitHub release is confirmed  (or manual cleanup)
5. Completion summary

Set fork_context=true to inherit current repository context.
```

**Await subagent completion.** When it returns, capture success/failure and the summary.

If the subagent reports errors, report them clearly to the user. Provide guidance on how to
resume (e.g. "Run `/release-publish <VERSION>` directly after fixing the issue").

---

## Error Handling

If either Phase 1 or Phase 2 subagent fails:

1. Report the error message clearly.
2. Do not proceed to the next phase.
3. Provide guidance to resume:
   - Phase 1 failure → "Run `/release-prepare` to try again"
   - Phase 2 failure → "Run `/release-publish <VERSION>` after fixing the issue"
