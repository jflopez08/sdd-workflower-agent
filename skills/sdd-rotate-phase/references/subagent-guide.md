# Subagent Guide — `sdd-rotate-phase`

This document contains the full `sdd-snapshot-agent` call pattern, variable table, output schema, verification script, and failure-mode guidance for use during Step 3 of the phase rotation workflow.

---

## When to Spawn

Spawn `sdd-snapshot-agent` during **Step 3 — Create Phase Snapshot** when all four snapshot files need to be written at once. This keeps the main context free for CHANGELOG updates, root file clearing, and git operations.

---

## Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the sdd-snapshot-agent agent persona.**

    Write exactly four snapshot files for Phase ${PHASE_NUM} into
    specs/phases/phase-${PHASE_NUM}/. Do not write any other files and do not modify any file
    outside that directory.

    Source content to snapshot:

    PLAN_EXCERPT (Phase ${PHASE_NUM} section from specs/plan.md):
    ${planExcerpt}

    TASKS (full content of specs/tasks.md):
    ${tasksContent}

    VALIDATION (full content of specs/validation.md):
    ${validationContent}

    Files to create:
    1. specs/phases/phase-${PHASE_NUM}/plan.md      — the Phase ${PHASE_NUM} section above
    2. specs/phases/phase-${PHASE_NUM}/tasks.md     — tasks content above, verbatim
    3. specs/phases/phase-${PHASE_NUM}/validation.md — validation content above, verbatim
    4. specs/phases/phase-${PHASE_NUM}/notes.md     — synthesize from:
         Summary: ${summary}
         Deviations: ${deviations}
         Lessons learned: ${lessonsLearned}
         Risks discovered: ${risksDiscovered}
         Carryover items: ${carryoverItems}

    Constraints:
    - Write ONLY inside specs/phases/phase-${PHASE_NUM}/ — no other paths.
    - Do NOT modify specs/tasks.md, specs/validation.md, specs/plan.md, or any root file.
    - Do NOT run git commands.

    Return a JSON object exactly matching this schema (no extra keys):
    {
      "files_written": ["specs/phases/phase-${PHASE_NUM}/plan.md",
                        "specs/phases/phase-${PHASE_NUM}/tasks.md",
                        "specs/phases/phase-${PHASE_NUM}/validation.md",
                        "specs/phases/phase-${PHASE_NUM}/notes.md"],
      "notes_summary": "<one-sentence summary used in specs/phases/README.md>",
      "warnings": []
    }
  `
})
```

---

## Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `PHASE_NUM` | Zero-padded current phase number (e.g. `"04"`) |
| `planExcerpt` | The Phase XX section read from `specs/plan.md` |
| `tasksContent` | Full content of `specs/tasks.md` |
| `validationContent` | Full content of `specs/validation.md` |
| `summary` | One-paragraph summary of what was delivered |
| `deviations` | Any tasks that deviated from the plan, or `"None"` |
| `lessonsLearned` | Observations worth noting, or `"None"` |
| `risksDiscovered` | New risks surfaced during the phase, or `"None"` |
| `carryoverItems` | Incomplete tasks carried to next phase, or `"None"` |

---

## Verification After Return

```bash
for f in specs/phases/phase-${PHASE_NUM}/plan.md \
          specs/phases/phase-${PHASE_NUM}/tasks.md \
          specs/phases/phase-${PHASE_NUM}/validation.md \
          specs/phases/phase-${PHASE_NUM}/notes.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

---

## Failure Modes

If any file is missing or empty: check `warnings` in the returned JSON, then write the missing file inline — do not re-spawn the subagent for a single missing file.

---

## `git-workflows-runner`

Executes local Git operations (staging, committing, tagging, pushing) during Step 5 of the
rotation workflow, keeping Git output out of the main rotation context.

### When to Spawn

Spawn when the parent context is already large and the local git sequence (stage → commit →
tag → push) should be delegated to a focused runner.

### Call Pattern

```python
spawn_subagent(
    name="general",
    description="""
**Act as the git-workflows-runner agent persona.**

Execute these Git steps exactly:

1. git add specs/phases/phase-02/ specs/plan.md specs/tasks.md specs/validation.md
2. git commit -m "chore(sdd): rotate to phase 3" -m "<body>"
3. git tag -a phase-02-snapshot -m "Phase 2 snapshot"
4. git push origin feature/rotate-phase-2 --follow-tags

Return the commit SHA and push confirmation. Stop on any error.
"""
)
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `filesToStage` | Space-separated list of paths (phase snapshot dir + plan.md, tasks.md, validation.md) |
| `commitSubject` | Conventional commit subject (e.g. `chore(sdd): rotate to phase 3`) |
| `commitBody` | Multi-line body describing what was snapshotted and cleared |
| `tagCommand` | Tag command if applicable (e.g. `git tag -a phase-02-snapshot -m "Phase 2 snapshot"`), or omit |
| `branch` | Current feature branch name (e.g. `feature/rotate-phase-2`) |

### Expected Return

The subagent returns the commit SHA and push confirmation. Verify with `git log --oneline -1` if needed.

---

## `gh-workflows-runner`

Executes remote GitHub operations (PR creation, CI polling) after `git-workflows-runner`
confirms a successful push, so the parent context stays free.

### When to Spawn

Spawn immediately after a successful push when a PR needs to be opened and/or CI status
needs to be polled.

### Call Pattern

```python
spawn_subagent(
    name="general",
    description="""
**Act as the gh-workflows-runner agent persona.**

Perform these GitHub steps:

1. gh pr create \
     --base main \
     --head feature/rotate-phase-2 \
     --title "chore(sdd): rotate to phase 3" \
     --body "<rotation PR body>"
2. gh run watch --exit-status   # wait for CI to finish; fail if any check fails
3. Return the PR URL and CI outcome (pass / fail).

Stop on any error and report it clearly.
"""
)
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `branch` | Current feature branch name |
| `prTitle` | PR title — typically the rotation commit subject line |
| `prBody` | PR body — snapshot paths, phase number, verification checklist |

### Expected Return

The subagent returns the PR URL and CI outcome. If CI fails, it reports failing check names and error summaries.
