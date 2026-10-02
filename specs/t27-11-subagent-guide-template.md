# T27-11 — Canonical `subagent-guide.md` Structure Template

**Task ID:** T27-11
**Workstream:** F (Per-Skill Subagent Guides)
**Generated:** Phase 27
**Source:** `skills/sdd-docs/references/subagent-guide.md` (read-only reference; file unchanged)

This document records the canonical structure and rules extracted from the `sdd-docs` reference
implementation and serves as the normalization template for T27-12.

---

## Canonical File Template (verbatim skeleton)

```markdown
# Subagent Guide — `<skill-name>`

<One-sentence description of what this file contains: call patterns, variable tables, output schemas, verification scripts, and failure modes for all agent personas delegatable from `<skill-name>` workflows.>

---

## `<agent-persona-name>`

<One-paragraph description: what this persona does, which parent workflow invokes it, and why delegation saves context.>

### When to Spawn

<Threshold rule — when spawning is worth the overhead vs. handling inline. State the specific condition (e.g., file count, task count, complexity threshold).>

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the <agent_persona> agent persona.**

    <Specific imperative instructions. Each instruction on its own line. Use present-tense
    imperative: "Read", "Write", "Return", "Execute", "Do not modify".>

    Return a JSON object exactly matching this schema (no extra keys):
    {
      "<key>": "<description>",
      "warnings": []
    }
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `<variable>` | <Where to read this value from — file path, prior step output, user input, etc.> |

### Verification After Return

```bash
# Verification commands to confirm the subagent succeeded.
# Run these in the parent context after the subagent returns.
```

### Failure Modes

<What to do if the subagent fails or returns warnings. Typically: check `warnings` in the returned
JSON, then handle the failure inline — do not re-spawn for a single missing item.>

---

## `<second-agent-persona-name>` (if applicable)

<repeat structure above>
```

---

## Structural Rules

### File-level header

- **Heading level:** `#` (H1)
- **Exact title format:** `Subagent Guide — \`<skill-name>\``
- **Preamble sentence:** One sentence listing what the file contains (call patterns, variable tables, output schemas, verification scripts, failure modes) and which personas are covered.

### Per-persona sections

- **Heading level:** `##` (H2)
- **Exact title format:** `` `<agent-persona-name>` `` — the persona name must exactly match the corresponding `.md` filename in `~/.bob/agents/` (without the `.md` extension).
- **Preamble paragraph:** One paragraph describing what the persona does, which parent workflow step invokes it, and why delegation keeps the main context clean.

### Required subsections (in order)

Each persona entry must contain exactly these subsections in this order:

| # | Subsection heading | Heading level | Required? |
|---|--------------------|---------------|-----------|
| 1 | `### When to Spawn` | H3 | Required |
| 2 | `### Call Pattern` | H3 | Required |
| 3 | `### Variables to Populate Before Calling` | H3 | Required (omit only if no variables) |
| 4 | `### Verification After Return` OR `### Expected Return` | H3 | Required |
| 5 | `### Failure Modes` OR `### Merging the Result` | H3 | Required if persona writes files or returns data |

### `### When to Spawn`

- Contains exactly one threshold rule stating the **minimum condition** for delegating (e.g., file count, task count, complexity trigger).
- Must also state the **inline fallback**: what to do when the threshold is not met (e.g., "write inline", "read inline").

### `### Call Pattern`

- Contains exactly one JavaScript code block (` ```javascript `).
- The call must use `spawn_subagent({ name: "general", description: \`...\` })`.
- The `description` string **must** begin with the canonical opener on its own line:
  ```
  **Act as the <agent_persona> agent persona.**
  ```
  where `<agent_persona>` is the exact persona name (matches the `##` heading, without backticks).
- The description body uses present-tense imperative verbs: "Read", "Write", "Return", "Execute", "Stop on error".
- The description **must** include a `Return` clause specifying exact output format (JSON schema or prose).
- The description **must** include one or more `Constraints` stating what the persona must NOT do.

### `### Variables to Populate Before Calling`

- A two-column markdown table: `Variable` | `Source`.
- `Variable` column: backtick-wrapped template variable name (e.g., `` `PHASE_NUM` ``).
- `Source` column: one phrase describing where the parent agent reads the value from.
- **Omit this subsection entirely** only when the call pattern uses no variables.

### `### Verification After Return` / `### Expected Return`

- Use `### Verification After Return` when the persona writes files — include a `bash` code block with shell commands to confirm files exist and are non-empty (e.g., `[ -s "$f" ]`).
- Use `### Expected Return` when the persona returns data but writes no files — prose describing what the parent agent should receive.

### `### Failure Modes` / `### Merging the Result`

- Use `### Failure Modes` when the persona writes files — describe how to recover from missing or empty files without re-spawning.
- Use `### Merging the Result` when the persona returns data the parent must integrate (e.g., a JSON array used to update `specs/tasks.md`).

---

## Canonical Opener — Required Format

Every `spawn_subagent` call in any `subagent-guide.md` file must open the `description` string with this exact format:

```
**Act as the <agent_persona> agent persona.**
```

- `<agent_persona>` is the exact persona ID (lowercase, hyphenated — e.g., `sdd-snapshot-agent`, `git-workflows-runner`).
- The line must be **bold** (double asterisks).
- The line must be **the first non-whitespace content** inside the backtick-quoted description string.
- No other preamble or greeting before this line is permitted.

---

## Placement Rule

The `subagent-guide.md` file always lives at:

```
skills/<skill-name>/references/subagent-guide.md
```

Every `SKILL.md` that has a `subagent-guide.md` must contain a routing pointer in its
`### Delegatable Agent Personas` subsection pointing to `references/subagent-guide.md`.
Detailed invocation content lives only in `subagent-guide.md` — not in `SKILL.md`.

---

## Skills With No Delegatable Personas

For skills where no persona is delegated (e.g., `task-implement`, `task-commit`, `task-merge`),
no `subagent-guide.md` is created. The `### Delegatable Agent Personas` subsection in `SKILL.md`
must instead state:

> `No dedicated agent persona is used by this skill. All work runs in the main agent context.`

Do not create an empty or stub `subagent-guide.md` for these skills.

---

## Source Confirmation

- `skills/sdd-docs/references/subagent-guide.md` total lines at time of extraction: **228**
- Personas documented in source: `sdd-snapshot-agent`, `sdd-status-analyzer`, `git-workflows-runner`, `gh-workflows-runner`
- File confirmed **unchanged** by this task — no edits were made.
- All structural rules above are derived exclusively from repository content.
