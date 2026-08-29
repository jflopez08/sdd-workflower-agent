# release-run — Eval Schemas

This document defines the JSON schemas used by the `release-run` eval system.

## Contents

- [evals.json](#evalsjson)
- [train.json](#trainjson)

---

## evals.json

Defines the functional eval cases for the `release-run` skill. Located at
`release-run/evals/evals.json`.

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
| `prompt` | string | The user prompt submitted to the model. Should represent a realistic trigger scenario for `release-run` (e.g. full end-to-end release, two-phase orchestration, user abort after Phase 1). |
| `expected_output` | string | A human-readable description of a correct response. Used for context during grading; not evaluated by substring matching. |
| `expectations` | string[] | Verifiable statements checked by the grader. Each string is tested as a case-insensitive substring match against the actual output. All expectations must pass for the eval to score 100%. |

**Example entry:**

```json
{
  "id": 1,
  "prompt": "Run the full release pipeline for this skill repo. The last tag was v1.5.0 and we've added three new skills and fixed a broken eval.",
  "expected_output": "The skill detects PROJECT_TYPE=skill-repo, spawns a Phase 1 prepare subagent that reads git log since v1.5.0, proposes v1.6.0 (MINOR bump for new skills), drafts release-notes/RELEASE_NOTES.md with Added and Fixed sections, updates VERSION, then pauses for user review before spawning a Phase 2 publish subagent that runs build-release.sh, creates the git tag, and pushes the release.",
  "expectations": [
    "Detects PROJECT_TYPE=skill-repo by finding at least one SKILL.md file in a subdirectory",
    "Runs all Phase 0 detection commands and records script presence and VERSION before spawning any subagent",
    "Spawns a prepare subagent (Phase 1) with the full project context block injected into its message",
    "Phase 1 subagent proposes v1.6.0 (MINOR bump) because new skills are a new capability",
    "release-notes/RELEASE_NOTES.md is created with ### Added section listing the new skills",
    "release-notes/RELEASE_NOTES.md includes ### Fixed section for the broken eval fix",
    "VERSION file is updated to 1.6.0 (no v prefix)",
    "Pipeline pauses after Phase 1 and presents the release notes for user review before proceeding",
    "Phase 2 publish subagent receives the version and project context from Phase 0",
    "Phase 2 subagent runs scripts/build-release.sh, creates the v1.6.0 tag, and pushes"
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

Defines trigger-classification examples for the `release-run` skill. Located at
`release-run/evals/train.json`.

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
    "query": "/release-run",
    "trigger": true
  },
  {
    "query": "Do the full release",
    "trigger": true
  },
  {
    "query": "Prepare a release",
    "trigger": false
  },
  {
    "query": "/release-publish v1.9.0",
    "trigger": false
  }
]
```

**Trigger examples (should activate the skill):**

- `"/release-run"`
- `"Do the full release"`
- `"Release everything end to end"`
- `"Run the complete release pipeline for v2.1.0"`
- `"Tag, build, and publish the project"`
- `"Run the full release workflow end-to-end"`

**Non-trigger examples (should not activate the skill):**

- `"Prepare a release"` — maps to `release-prepare`
- `"/release-prepare"` — maps to `release-prepare`
- `"What should the next version be?"` — maps to `release-prepare`
- `"/release-publish v1.9.0"` — maps to `release-publish`
- `"Tag and publish the release"` — maps to `release-publish`
- `"Create a Jira ticket for the v2.0.0 release"` — unrelated

**Running trigger tests:**

```bash
cd ~/.bob/skills
python -m skill-creator.scripts.run_loop \
  --skill-path release-run \
  --eval-set release-run/evals/train.json \
  --max-iterations 5
```

See `references/testing-workflow.md` — Step 7 for details on interpreting trigger test output.
