# release-prepare — Testing Workflow

This workflow is for validating the `release-prepare` skill with formal, iterative eval runs
(typically 30–60 minutes). It connects the eval prompts in `evals/evals.json`, the grader
in `scripts/grade-skill-evals.py`, and the review UI in `scripts/eval-viewer/` into a
coherent improvement loop.

Only use this if you want to iterate on the skill itself — if you just want to prepare a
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

- You've changed `SKILL.md` and want to verify the edits don't break the release preparation contract
- You're investigating why the skill proposes incorrect semver bumps (e.g. PATCH instead of MINOR)
- You're verifying project type detection logic (Go, Node.js, Python, Rust, Skill repo, Generic)
- You want quantitative before/after evidence for a skill improvement
- The user explicitly asked for eval-driven iteration

For quick one-off reviews of a prepared release, skip this and do a manual smoke test
using the verification steps in SKILL.md directly.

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

The 6 prompts in `evals/evals.json` cover the main usage patterns and edge cases for `release-prepare`:

| ID | What it tests |
|----|---------------|
| 1  | Greenfield release repo — `PROJECT_TYPE=skill-repo`, no prior tags, initial `v1.0.0`, drafts `release-notes/RELEASE_NOTES.md`, writes `VERSION`, hands off to `release-publish` |
| 2  | Go project release — `PROJECT_TYPE=go`, commits since `v2.3.1`, proposes `v2.4.0` (MINOR bump for CLI subcommand and goroutine fix), drafts Added/Fixed sections, hands off with Go build notes |
| 3  | Node.js project release — `PROJECT_TYPE=node`, commits since `v0.8.0`, proposes `v0.8.1` (PATCH bump for security fix + docs), drafts Security section, updates `package.json` + `VERSION` |
| 4  | Python project release — `PROJECT_TYPE=python`, commits since `v3.1.0`, proposes `v3.2.0` (MINOR bump for type stubs + deprecation), updates `pyproject.toml` + `VERSION` |
| 5  | Malformed `VERSION` file — non-semver text (`latest`); skill detects invalid state, stops/asks user, refuses to write release notes before resolution |
| 6  | Ambiguous project type — root contains both `go.mod` and `package.json`; skill asks user to clarify project type rather than guessing silently |

For a quick iteration cycle, run eval 2 + eval 5 (covers standard release prep and invalid version guard).
For a thorough cycle, run all six.

---

## Step 2: Workspace Setup

Create a workspace directory **outside** the skill repo to avoid permission prompts:

```
<your-projects-dir>/
└── release-prepare-workspace/
    └── iteration-1/
        ├── eval-2-go-release/
        │   ├── with_skill/outputs/
        │   ├── without_skill/outputs/
        │   └── eval_metadata.json
        ├── eval-5-malformed-version/
        │   ├── with_skill/outputs/
        │   ├── without_skill/outputs/
        │   └── eval_metadata.json
        └── benchmark.json        ← produced by grade-skill-evals.py
```

Create directories as you go; don't stub them all upfront.

For each eval, write an `eval_metadata.json` before running:

```json
{
  "eval_id": 2,
  "eval_name": "go-release",
  "prompt": "<copy prompt from evals.json>",
  "expected_output": "<copy expected_output from evals.json>",
  "assertions": []
}
```

The `assertions` field stays empty here — `grade-skill-evals.py` pulls expected behaviors
from `evals/evals.json` automatically using `eval_id` to match.

---

## Step 3: Run the Evals

Run each prompt twice: once with the `release-prepare` skill loaded (with-skill) and once in a clean
context without it (without-skill). The without-skill run gives a baseline to compare against.

Save each run's full response as `response.md` inside the appropriate output directory:

```
eval-2-go-release/with_skill/outputs/response.md
eval-2-go-release/without_skill/outputs/response.md
```

For eval 5 (malformed `VERSION`) and eval 6 (conflicting project type), the expected with-skill output
is a question or early clarification stop — no release notes or version files should be updated.
Save the response text as `response.md`.

Collect the actual output as a JSON run file before grading:

```json
[
  {
    "id": 2,
    "prompt": "<prompt from evals.json>",
    "actual_output": "<full response text>",
    "expected_behaviors": [
      "Detects PROJECT_TYPE=go by finding go.mod",
      "Proposes v2.4.0 (MINOR bump) and explains new capability justification",
      "RELEASE_NOTES.md includes ### Added section mentioning the export subcommand"
    ]
  }
]
```

Save this as `run.json` inside `eval-2-go-release/with_skill/`.

---

## Step 4: Grade the Outputs

Run `grade-skill-evals.py` against each with-skill run file. It checks `actual_output` against
each expected behavior using deterministic substring matching (no LLM calls) and writes
`grading.json`.

```bash
# Grade a single eval run
python scripts/grade-skill-evals.py \
  --input <workspace>/iteration-1/eval-2-go-release/with_skill/run.json \
  --output <workspace>/iteration-1/eval-2-go-release/with_skill/grading.json

# Dry run — previews what would be graded without writing output
python scripts/grade-skill-evals.py \
  --input <workspace>/iteration-1/eval-2-go-release/with_skill/run.json \
  --dry-run
```

Repeat for each eval directory. The grader exits with code `2` if any eval case scores below
100% — useful for CI fail-fast.

See `references/eval-schemas.md` for the exact `grading.json` structure the grader produces.

### What the grader checks

The grader applies case-insensitive substring matching for every string listed in
`expected_behaviors` (or `expectations`). For `release-prepare` evals this covers:

| Eval | Key checks |
|------|-----------|
| 1 | `PROJECT_TYPE=skill-repo` detected, handles initial release without prior tags, proposes `v1.0.0`, `RELEASE_NOTES.md` conforming heading + sections, `VERSION` file plain string, hands off to `release-publish` |
| 2 | `PROJECT_TYPE=go` detected, commits analyzed since `v2.3.1`, proposes `v2.4.0` (MINOR bump), `### Added` for subcommand, `### Fixed` for goroutine leak, `VERSION` 2.4.0, Go build handoff note, `---` separator |
| 3 | `PROJECT_TYPE=node` detected, proposes `v0.8.1` (PATCH bump), `### Security` section present, `package.json` + `VERSION` updated, no empty Added/Changed sections, Node build handoff note |
| 4 | `PROJECT_TYPE=python` detected, proposes `v3.2.0` (MINOR bump), `### Added` and `### Deprecated` sections, `pyproject.toml` + `VERSION` updated, Python build handoff note |
| 5 | Malformed `VERSION` string ('latest') detected as invalid semver, does not silently proceed, reports error/asks user, does not write release notes before resolution |
| 6 | Ambiguous `go.mod` + `package.json` detected, does not guess silently, asks user via followup question to clarify project type before writing files |

---

## Step 5: Aggregate and Review

### 5.1 Generate the review UI

```bash
python scripts/eval-viewer/generate_review.py \
  <workspace>/iteration-1 \
  --skill-name release-prepare \
  --static <workspace>/iteration-1/review.html
```

For iteration 2+, add the previous workspace for side-by-side comparison:

```bash
python scripts/eval-viewer/generate_review.py \
  <workspace>/iteration-2 \
  --skill-name release-prepare \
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
    {"run_id": "eval-2-with_skill", "feedback": "Version bump rationale was clear but handoff note missed goreleaser mention", "timestamp": "..."},
    {"run_id": "eval-5-with_skill", "feedback": "", "timestamp": "..."}
  ],
  "status": "complete"
}
```

Empty feedback = that eval looked fine. Focus improvements on runs with specific complaints.

### How to improve SKILL.md based on grading results

| Pattern | Likely cause | Fix |
|---------|-------------|-----|
| Incorrect semver bump (e.g. PATCH for new feature) | Bumping rules ambiguous in Phase 2 | Clarify Conventional Commits / change classification mapping in SKILL.md |
| Project manifest (package.json / pyproject.toml) not updated | Manifest synchronization step unclear | Make Step 3.2 explicit about updating both `VERSION` and language manifest files |
| Empty sections included in `RELEASE_NOTES.md` | Keep a Changelog guidance incomplete | Add rule: omit sections that have no entries |
| Missing `---` separator in release notes entry | Formatting template missing divider | Add explicit entry terminator rule in release notes template |
| Silent fallback on ambiguous project types | Detection priority masking ambiguity | Add explicit multi-match detection guard requiring user confirmation |
| Malformed `VERSION` file overwritten without warning | Semver validation step skipped | Add explicit regex validation step for existing `VERSION` content before calculation |

After editing `SKILL.md`, re-run the same evals into `iteration-2/` and regenerate the review
with `--previous-workspace` pointing at `iteration-1`. Repeat until pass rates plateau.

---

## Step 7: Trigger Testing

The `evals/train.json` file contains query/should-trigger pairs for testing whether the
skill activates on the right prompts. Use this to verify the `description` field in the
SKILL.md frontmatter is discriminating — triggering on release preparation requests and not
firing on unrelated ones (such as publishing releases, general commit requests, or changelog reviews).

Run the trigger eval loop from the skills root:

```bash
cd ~/.bob/skills
python -m skill-creator.scripts.run_loop \
  --skill-path release-prepare \
  --eval-set release-prepare/evals/train.json \
  --max-iterations 5
```

This runs each query with and without the skill loaded, measures trigger accuracy, and can
iterate on the description automatically. Review the output to identify queries that are
mis-triggering or failing to trigger.

Trigger testing is optional — only useful if users report the skill isn't activating when
expected (e.g., on "prepare next release" requests), or is firing on unrelated requests like
running tags or publishing binaries.
