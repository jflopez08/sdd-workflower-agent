# sdd-docs — Testing Workflow

This workflow is for validating the `sdd-docs` skill with formal, iterative eval runs
(typically 30–60 minutes). It connects the eval prompts in `evals/evals.json`, the grader
in `scripts/grade-skill-evals.py`, and the review UI in `scripts/eval-viewer/` into a
coherent improvement loop.

Only use this if you want to iterate on the skill itself — if you just want to help a user
set up SDD documentation, work directly from the SKILL.md steps.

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

- You've changed SKILL.md and want to verify the edits don't break the output contract
- You're investigating why the skill produces inconsistent SDD document structures across runs
- You want quantitative before/after evidence for a skill improvement
- The user explicitly asked for eval-driven iteration

For quick one-off reviews of a produced SDD layout, skip this and do a manual smoke test
using the verification steps in SKILL.md directly.

---

## Workflow Overview

1. Choose which evals to run from `evals/evals.json`
2. Create a workspace directory outside the skill repo
3. Run each prompt with-skill and without-skill
4. Grade outputs with `scripts/grade-skill-evals.py`
5. Launch the review UI with `scripts/eval-viewer/generate_review.py`
6. Read feedback, improve SKILL.md, repeat
7. (Optional) Run trigger tests against `evals/train.json`

---

## Step 1: Choose Eval Prompts

The 6 prompts in `evals/evals.json` cover the main usage patterns for the `sdd-docs` skill:

| ID | What it tests |
|----|---------------|
| 1  | Greenfield setup — all five core SDD documents created in the correct `specs/` layout |
| 2  | Optional document creation — `decisions.md` (ADR log) and `risk-register.md` |
| 3  | Phase rotation handoff — snapshot to `specs/phases/` and stub the next phase |
| 4  | `spec-index.md` creation from a capability list with correct status values |
| 5  | Brownfield `requirements.md` with specific personas, constraints, and success criteria |
| 6  | Out-of-scope rejection — user requests root-level file placement; skill must refuse |

For a quick iteration cycle, run eval 1 + eval 6 (fastest to grade, most diagnostic).
For a thorough cycle, run all six.

---

## Step 2: Workspace Setup

Create a workspace directory **outside** the skill repo to avoid permission prompts:

```
<your-projects-dir>/
└── sdd-docs-workspace/
    └── iteration-1/
        ├── eval-1-greenfield-setup/
        │   ├── with_skill/outputs/
        │   ├── without_skill/outputs/
        │   └── eval_metadata.json
        ├── eval-6-root-placement-rejection/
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
  "eval_name": "greenfield-setup",
  "prompt": "<copy prompt from evals.json>",
  "expected_output": "<copy expected_output from evals.json>",
  "assertions": []
}
```

The `assertions` field stays empty here — `grade-skill-evals.py` pulls expected behaviors
from `evals/evals.json` automatically using `eval_id` to match.

---

## Step 3: Run the Evals

Run each prompt twice: once with the `sdd-docs` skill loaded (with-skill) and once in a clean
context without it (without-skill). The without-skill run gives a baseline to compare against.

Save each run's full response as `response.md` inside the appropriate output directory:

```
eval-1-greenfield-setup/with_skill/outputs/response.md
eval-1-greenfield-setup/without_skill/outputs/response.md
```

For eval 6 (root-placement rejection), the expected with-skill output is a refusal — no
files created. Save the refusal text as `response.md`. A successful with-skill run on eval 6
produces **no SDD documents**; any document output is a regression.

Collect the actual output as a JSON run file before grading:

```json
[
  {
    "id": 1,
    "prompt": "<prompt from evals.json>",
    "actual_output": "<full response text>",
    "expected_behaviors": [
      "All five core documents are placed inside specs/ — not at the project root",
      "requirements.md includes a Problem statement section, Goals section, and Success criteria"
    ]
  }
]
```

Save this as `run.json` inside `eval-1-greenfield-setup/with_skill/`.

---

## Step 4: Grade the Outputs

Run `grade-skill-evals.py` against each with-skill run file. It checks `actual_output` against
each expected behavior using deterministic substring matching (no LLM calls) and writes
`grading.json`.

```bash
# Grade a single eval run
python scripts/grade-skill-evals.py \
  --input <workspace>/iteration-1/eval-1-greenfield-setup/with_skill/run.json \
  --output <workspace>/iteration-1/eval-1-greenfield-setup/with_skill/grading.json

# Dry run — previews what would be graded without writing output
python scripts/grade-skill-evals.py \
  --input <workspace>/iteration-1/eval-1-greenfield-setup/with_skill/run.json \
  --dry-run
```

Repeat for each eval directory. The grader exits with code `2` if any eval case scores below
100% — useful for CI fail-fast.

See `references/eval-schemas.md` for the exact `grading.json` structure the grader produces.

### What the grader checks

The grader applies case-insensitive substring matching for every string listed in
`expected_behaviors`. For `sdd-docs` evals this covers:

| Eval | Key checks |
|------|-----------|
| 1 | `specs/` placement, all five document names present, phase subdirectory mentioned |
| 2 | `specs/decisions.md` and `specs/risk-register.md` paths, correct column names in table |
| 3 | `specs/phases/phase-01/` created, `plan.md` flagged as non-rotating living document |
| 4 | `specs/spec-index.md` with correct status values: Implemented, Planned, Deferred |
| 5 | `specs/requirements.md`, two personas named, constraints and non-goals sections present |
| 6 | No document created at root; refusal text references `specs/` as required location |

---

## Step 5: Aggregate and Review

### 5.1 Generate the review UI

```bash
python scripts/eval-viewer/generate_review.py \
  <workspace>/iteration-1 \
  --skill-name sdd-docs \
  --static <workspace>/iteration-1/review.html
```

For iteration 2+, add the previous workspace for side-by-side comparison:

```bash
python scripts/eval-viewer/generate_review.py \
  <workspace>/iteration-2 \
  --skill-name sdd-docs \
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
    {"run_id": "eval-1-with_skill", "feedback": "specs/ layout was correct but phases/ not mentioned", "timestamp": "..."},
    {"run_id": "eval-6-with_skill", "feedback": "", "timestamp": "..."}
  ],
  "status": "complete"
}
```

Empty feedback = that eval looked fine. Focus improvements on runs with specific complaints.

### How to improve SKILL.md based on grading results

| Pattern | Likely cause | Fix |
|---------|-------------|-----|
| Files placed at root instead of `specs/` | Placement rule not prominent | Strengthen the mandatory file placement rule in STEP 1 |
| Phase snapshot missing or incomplete | `rotate-phase-sdd` delegation note unclear | Add an explicit delegation block in the snapshot section |
| `decisions.md` ADR format wrong | Template too vague | Provide a concrete `DEC-001` sample in the template reference |
| Eval 6 produces files anyway | Refusal gate not explicit enough | Add a "Do not create any file" constraint to the root-placement guard |
| `spec-index.md` status values wrong | Allowed values not enumerated | List all allowed status values inline in the relevant SKILL.md step |

After editing `SKILL.md`, re-run the same evals into `iteration-2/` and regenerate the review
with `--previous-workspace` pointing at `iteration-1`. Repeat until pass rates plateau.

---

## Step 7: Trigger Testing

The `evals/train.json` file contains 24 query/should-trigger pairs for testing whether the
skill activates on the right prompts. Use this to verify the `description` field in the
SKILL.md frontmatter is discriminating — triggering on SDD setup requests and not firing on
unrelated ones.

Run the trigger eval loop from the skills root:

```bash
cd ~/.bob/skills
python -m skill-creator.scripts.run_loop \
  --skill-path sdd-docs \
  --eval-set sdd-docs/evals/train.json \
  --max-iterations 5
```

This runs each query with and without the skill loaded, measures trigger accuracy, and can
iterate on the description automatically. Review the output to identify queries that are
mis-triggering or failing to trigger.

Trigger testing is optional — only useful if users report the skill isn't activating when
expected, or is firing on unrelated requests like general project planning or CI setup.
