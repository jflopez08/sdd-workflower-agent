# sdd-docs — Eval Schemas

This document defines the JSON schemas used by the `sdd-docs` eval system.

## Contents

- [evals.json](#evalsjson)
- [train.json](#trainjson)

---

## evals.json

Defines the functional eval cases for the `sdd-docs` skill. Located at
`sdd-docs/evals/evals.json`.

Each entry represents a single prompt-based test case with expected behaviors that the
grader checks against the actual model output.

```json
[
  {
    "id": 1,
    "prompt": "User's example prompt for the skill",
    "expected_output": "Human-readable description of what a correct response looks like",
    "expectations": [
      "Specific verifiable statement about the output",
      "Another verifiable statement"
    ]
  }
]
```

**Fields:**

| Field | Type | Description |
|-------|------|-------------|
| `id` | integer | Unique identifier for the eval case. Used by `grade-skill-evals.py` to match run output to the correct expectations. |
| `prompt` | string | The user prompt submitted to the model. Should represent a realistic trigger scenario. |
| `expected_output` | string | A human-readable description of a correct response. Used for context during grading; not evaluated by substring matching. |
| `expectations` | string[] | Verifiable statements checked by the grader. Each string is tested as a case-insensitive substring match against the actual output. All expectations must pass for the eval to score 100%. |

**Example entry:**

```json
{
  "id": 1,
  "prompt": "I'm starting a brand new Node.js API project. Set up the full SDD documentation structure for me — I need requirements.md, plan.md, tasks.md, validation.md, and constitution.md in the right folder layout.",
  "expected_output": "All five core SDD documents created inside specs/ with correct structure.",
  "expectations": [
    "All five core documents are placed inside specs/ — not at the project root",
    "requirements.md includes a Problem statement section, Goals section, and Success criteria",
    "plan.md is structured as a multi-phase roadmap with at least one phase heading",
    "tasks.md includes at least one task entry with an ID in format T-XX and a Verification block",
    "validation.md includes at least one gate or acceptance criterion",
    "constitution.md includes Coding standards or Architecture rules section",
    "The response describes or creates a specs/phases/ subdirectory for future snapshots"
  ]
}
```

**Grading behaviour:**

The grader (`scripts/grade-skill-evals.py`) applies case-insensitive substring matching to
each string in `expectations`. A case scores 100% only when every expectation matches. Exit
code `2` is returned if any case scores below 100% — useful for CI fail-fast.

See `references/testing-workflow.md` for how to run eval cases end-to-end.

---

## train.json

Defines trigger-classification examples for the `sdd-docs` skill. Located at
`sdd-docs/evals/train.json`.

Each entry is a query/trigger pair used to test whether the skill activates on the right
prompts and stays silent on unrelated ones. This exercises the `description` field in the
SKILL.md frontmatter.

```json
[
  {
    "query": "Example user query",
    "trigger": true
  }
]
```

**Fields:**

| Field | Type | Description |
|-------|------|-------------|
| `query` | string | A realistic user query. Written as a natural-language request, not a synthetic test case. |
| `trigger` | boolean | `true` if the skill should activate on this query; `false` if it should not. |

**Example entries:**

```json
[
  {
    "query": "Set up SDD docs for my new project",
    "trigger": true
  },
  {
    "query": "Create the plan.md and tasks.md for this project",
    "trigger": true
  },
  {
    "query": "Fix the authentication bug in my login module",
    "trigger": false
  },
  {
    "query": "Write a Python script to parse CSV files",
    "trigger": false
  }
]
```

**Trigger examples (should activate the skill):**

- `"Set up SDD docs for my new project"`
- `"Create the plan.md and tasks.md for this project"`
- `"Initialize a spec-driven development workspace"`
- `"Add a decision register to my specs folder"`
- `"Rotate tasks.md and validation.md at the end of this phase"`

**Non-trigger examples (should not activate the skill):**

- `"Fix the authentication bug in my login module"`
- `"Write a Python script to parse CSV files"`
- `"Summarize this meeting transcript"`
- `"Review my pull request and suggest improvements"`

**Running trigger tests:**

```bash
cd ~/.bob/skills
python -m skill-creator.scripts.run_loop \
  --skill-path sdd-docs \
  --eval-set sdd-docs/evals/train.json \
  --max-iterations 5
```

See `references/testing-workflow.md` — Step 7 for details on interpreting trigger test output.
