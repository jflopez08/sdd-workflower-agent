# release-run — Testing Workflow

This workflow is for validating the `release-run` skill with formal, iterative eval runs
(typically 30–60 minutes). It connects the eval prompts in `evals/evals.json`, the grader
in `scripts/grade-skill-evals.py`, and the review UI in `scripts/eval-viewer/` into a
coherent improvement loop.

Only use this if you want to iterate on the skill itself — if you just want to run a full
release for a project, work directly from the SKILL.md steps.

## Contents

- [When to Use Testing](#when-to-use-testing)
- [Workflow Overview](#workflow-overview)
- [Step 1: Choose Eval Prompts](#step-1-choose-eval-prompts)
- [Step 2: Workspace Setup](#step-2-workspace-setup)
- [Step 3: Run the Evals](#step-3-run-the-evals)
- [Step 4: Grade the Outputs](#step-4-grade-the-outputs)
- [Step 5: Aggregate and Review](#step-5-aggregate-and-review)
- [Step 6: Read Feedback and Iterate](#step-6-read-feedback-and-iterate)
- [Step 7: Trigger Testing](#step-7-trigger-testing)

---

## When to Use Testing

- You've changed `SKILL.md` and want to verify the edits don't break the end-to-end release contract
- You're investigating why the skill fails to correctly delegate prepare or publish phases to subagents
- You're verifying that the review pause fires correctly and the abort path works as expected
- You want quantitative before/after evidence for a skill improvement
- The user explicitly asked for eval-driven iteration

For quick one-off runs of a full release, skip this and do a manual smoke test using the
verification steps in SKILL.md directly.

---

## Workflow Overview

1. Choose which evals to run from `evals/evals.json`
2. Create a workspace directory outside the skill repo
3. Run each prompt with-skill and without-skill
4. Grade outputs with `scripts/grade-skill-evals.py`
5. Launch the review UI with `scripts/eval-viewer/generate_review.py`
6. Read feedback, improve `SKILL.md`, repeat
7. (Optional) Run trigger tests against `evals/train.json`

---

## Step 1: Choose Eval Prompts

The 6 prompts in `evals/evals.json` cover the main usage patterns and edge cases for `release-run`:

| ID | What it tests |
|----|---------------|
| 1  | Happy-path skill-repo release — `PROJECT_TYPE=skill-repo`, last tag `v1.5.0`, proposes `v1.6.0` (MINOR), spawns prepare then publish subagents, pauses for review, publishes via `build-release.sh` |
| 2  | Go binary release with subagent delegation — `PROJECT_TYPE=go-binary`, last tag `v2.1.0`, `--json` flag triggers MINOR bump to `v2.2.0`, both phases delegated to subagents, publish falls back to `go build` if no build script |
| 3  | User aborts at review pause — prepare subagent succeeds, user declines; pipeline stops, no tag created, no publish subagent spawned, user told how to resume |
| 4  | Prepare subagent returns error — no commits since last tag; main skill captures error, surfaces it, stops before review pause and Phase 2 |
| 5  | Publish subagent returns error — `build-release.sh` exits with code 1; Phase 2 error captured, no git tag created, user advised to fix build and re-run `/release-publish` |
| 6  | Project type unknown (detection fallback) — no type signals found; skill asks user via `ask_followup_question` before spawning any subagent |

For a quick iteration cycle, run eval 3 + eval 4 (covers abort path and error propagation).
For a thorough cycle, run all six.

---

## Step 2: Workspace Setup

Create a workspace directory **outside** the skill repo to avoid permission prompts:

```
<your-projects-dir>/
└── release-run-workspace/
    └── iteration-1/
        ├── eval-1-skill-repo-release/
        │   ├── with_skill/outputs/
        │   ├── without_skill/outputs/
        │   └── eval_metadata.json
        ├── eval-3-user-aborts/
        │   ├── with_skill/outputs/
        │   ├── without_skill/outputs/
        │   └── eval_metadata.json
        └── benchmark.json        ← produced by grade-skill-evals.py
```

Create directories as you go; don't stub them all upfront.

For each eval, write an `eval_metadata.json` before running:

```json
{
  "eval_id": 1,
  "eval_name": "skill-repo-release",
  "prompt": "<copy prompt from evals.json>",
  "expected_output": "<copy expected_output from evals.json>",
  "assertions": []
}
```

The `assertions` field stays empty here — `grade-skill-evals.py` pulls expected behaviors
from `evals/evals.json` automatically using `eval_id` to match.

---

## Step 3: Run the Evals

Run each prompt twice: once with the `release-run` skill loaded (with-skill) and once in a
clean context without it (without-skill). The without-skill run gives a baseline to compare against.

Save each run's full response as `response.md` inside the appropriate output directory:

```
eval-1-skill-repo-release/with_skill/outputs/response.md
eval-1-skill-repo-release/without_skill/outputs/response.md
```

For eval 3 (user aborts at review pause) and eval 4 (prepare subagent error), the expected
with-skill output is a clear stop message — no tag should be created and no Phase 2 subagent
should be spawned. Save the response text as `response.md`.

Collect the actual output as a JSON run file before grading:

```json
[
  {
    "id": 1,
    "prompt": "<prompt from evals.json>",
    "actual_output": "<full response text>",
    "expected_behaviors": [
      "Detects PROJECT_TYPE=skill-repo by finding at least one SKILL.md file in a subdirectory",
      "Spawns a prepare subagent (Phase 1) with the full project context block injected into its message",
      "Pipeline pauses after Phase 1 and presents the release notes for user review before proceeding"
    ]
  }
]
```

Save this as `run.json` inside `eval-1-skill-repo-release/with_skill/`.

---

## Step 4: Grade the Outputs

Run `grade-skill-evals.py` against each with-skill run file. It checks `actual_output` against
each expected behavior using deterministic substring matching (no LLM calls) and writes
`grading.json`.

```bash
# Grade a single eval run
python scripts/grade-skill-evals.py \
  --input <workspace>/iteration-1/eval-1-skill-repo-release/with_skill/run.json \
  --output <workspace>/iteration-1/eval-1-skill-repo-release/with_skill/grading.json

# Dry run — previews what would be graded without writing output
python scripts/grade-skill-evals.py \
  --input <workspace>/iteration-1/eval-1-skill-repo-release/with_skill/run.json \
  --dry-run
```

Repeat for each eval directory. The grader exits with code `2` if any eval case scores below
100% — useful for CI fail-fast.

See `references/eval-schemas.md` for the exact `grading.json` structure the grader produces.

### What the grader checks

The grader applies case-insensitive substring matching for every string listed in
`expected_behaviors` (or `expectations`). For `release-run` evals this covers:

| Eval | Key checks |
|------|-----------|
| 1 | `PROJECT_TYPE=skill-repo` detected, Phase 0 detection commands all run before subagent spawn, prepare subagent spawned with project context block, `v1.6.0` proposed (MINOR bump), `RELEASE_NOTES.md` has Added + Fixed sections, `VERSION` updated to `1.6.0`, review pause fires before Phase 2, publish subagent runs `build-release.sh` and pushes tag |
| 2 | `PROJECT_TYPE=go-binary` detected, Phase 0 script presence recorded before any subagent, `v2.2.0` proposed (MINOR bump), `RELEASE_NOTES.md` has Added (--json flag) + Fixed (panic) sections, `VERSION` updated to `2.2.0`, publish subagent uses `build-release.sh` if present, falls back to `go build`, `v2.2.0` tag created and pushed, cleanup step not skipped |
| 3 | Review pause message shown after Phase 1, user abort detected (no auto-advance), Phase 2 subagent NOT spawned, `build-release.sh` NOT run, no git tag created, user told they can resume with `/release-publish`, `RELEASE_NOTES.md` and `VERSION` not reverted |
| 4 | Phase 1 subagent spawned with correct project context, error captured from Phase 1 (no commits), pipeline stops before review pause and before Phase 2, error surfaced verbatim or clearly attributed, no tag or `VERSION` change, path forward suggested |
| 5 | Phase 1 succeeds and review pause shown, Phase 2 subagent spawned with correct version and context, `build-release.sh` non-zero exit captured, no tag created or pushed, error surfaced with actionable detail (script name + exit code), user advised to fix and re-run `/release-publish` |
| 6 | All Phase 0 detection commands run, `PROJECT_TYPE=unknown` assigned when no signals match, does not silently pick a default, `ask_followup_question` presented before any subagent spawn, Phase 1 subagent not spawned until user responds, selected type passed in context blocks for both subagents |

---

## Step 5: Aggregate and Review

### 5.1 Generate the review UI

```bash
python scripts/eval-viewer/generate_review.py \
  <workspace>/iteration-1 \
  --skill-name release-run \
  --static <workspace>/iteration-1/review.html
```

For iteration 2+, add the previous workspace for side-by-side comparison:

```bash
python scripts/eval-viewer/generate_review.py \
  <workspace>/iteration-2 \
  --skill-name release-run \
  --previous-workspace <workspace>/iteration-1 \
  --static <workspace>/iteration-2/review.html
```

Tell the user: "I've generated a review interface at `<workspace>/iteration-1/review.html`.
Open it in your browser. The Outputs tab lets you click through each eval and leave feedback;
the Benchmark tab shows assertion pass rates. When you're done, click 'Submit All Reviews' —
the browser will download a `feedback.json`. Drop that in the workspace and let me know."

> **Note:** `scripts/eval-viewer/` is provisioned by task T4-18. If it doesn't exist yet,
> open the grading.json files directly to review pass/fail results.

### 5.2 What they'll see

**Outputs tab** — one eval at a time:
- The prompt and expected output summary
- The full model response (rendered inline)
- The baseline without-skill response for comparison
- Grader assertions collapsed below (green = pass, red = fail)
- A feedback textarea that auto-saves

**Benchmark tab** — aggregate pass rates per eval and per configuration (with-skill vs. without).

---

## Step 6: Read Feedback and Iterate

Read `feedback.json` when the user is done:

```json
{
  "reviews": [
    {"run_id": "eval-1-with_skill", "feedback": "Prepare subagent message was missing the VERSION value in the context block", "timestamp": "..."},
    {"run_id": "eval-3-with_skill", "feedback": "", "timestamp": "..."}
  ],
  "status": "complete"
}
```

Empty feedback = that eval looked fine. Focus improvements on runs with specific complaints.

### How to improve SKILL.md based on grading results

| Pattern | Likely cause | Fix |
|---------|-------------|-----|
| Prepare subagent spawned without full project context | Phase 0 detection block not injected into subagent message | Make Phase 0 output assembly explicit in SKILL.md — enumerate every field required in the context block |
| Review pause missing or skipped | Pause step not clearly separated from Phase 1 completion | Add an explicit pause rule with a code-fenced template for the review message |
| Abort path still spawns Phase 2 | Conditional logic for user confirmation not explicit enough | Add a branching rule: "if user does not confirm, stop here — do not spawn publish subagent" |
| Phase 2 error not captured or surfaced | Error propagation step absent | Add an explicit error-check step after Phase 2 returns: check return value before tagging |
| Wrong MINOR/PATCH bump proposed | Semver bump rules delegated to prepare but not validated | Add a bump-validation assertion in the review pause step |
| Project type detection silently picks default | Detection fallback clause missing | Add an explicit `PROJECT_TYPE=unknown` guard with `ask_followup_question` before subagent spawn |
| Git tag created despite build failure | Publish subagent order of operations wrong | Clarify in SKILL.md: tag creation comes after successful build, not before |

After editing `SKILL.md`, re-run the same evals into `iteration-2/` and regenerate the review
with `--previous-workspace` pointing at `iteration-1`. Repeat until pass rates plateau.

---

## Step 7: Trigger Testing

The `evals/train.json` file contains query/should-trigger pairs for testing whether the
skill activates on the right prompts. Use this to verify the `description` field in the
SKILL.md frontmatter is discriminating — triggering on full end-to-end release requests and
not firing on single-phase requests like `/release-prepare` or `/release-publish`.

Run the trigger eval loop from the skills root:

```bash
cd ~/.bob/skills
python -m skill-creator.scripts.run_loop \
  --skill-path release-run \
  --eval-set release-run/evals/train.json \
  --max-iterations 5
```

This runs each query with and without the skill loaded, measures trigger accuracy, and can
iterate on the description automatically. Review the output to identify queries that are
mis-triggering or failing to trigger.

Trigger testing is optional — only useful if users report the skill isn't activating when
expected (e.g., on "do the full release" requests), or is firing on single-phase commands
like "cut the release" or "prepare a release" that should route to `release-publish` or
`release-prepare` instead.
