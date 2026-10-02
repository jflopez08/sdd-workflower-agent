# T27-09 — Canonical `## Companion Skills and Agent Personas` Section Template

**Task ID:** T27-09
**Workstream:** E (Standardized Companion Skills and Agent Personas Sections)
**Generated:** Phase 27
**Source:** `skills/sdd-docs/SKILL.md` lines 256–285 (read-only reference; file unchanged)

This document records the canonical three-subsection structure extracted from `sdd-docs/SKILL.md`
and serves as the normalization template for T27-10.

---

## Canonical Section (verbatim from `sdd-docs/SKILL.md`)

```markdown
## Companion Skills and Agent Personas

Use these skills and agent personas alongside `<skill-name>` throughout the SDD lifecycle. For comprehensive details, see [`references/companion-skills.md`](references/companion-skills.md) and [`references/cross-skill-map.md`](references/cross-skill-map.md).

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| [`<skill-name>`](../<skill-name>/SKILL.md) | <when to use> |

### Delegatable Agent Personas

<One-paragraph prose: names the agent personas that can be spawned via `spawn_subagent`, states the DEC reference (DEC-033), and routes readers to the subagent-guide.md for details.>

For detailed call patterns, output schemas, variable tables, and failure modes, see [`references/subagent-guide.md`](references/subagent-guide.md).

### Subagent Usage Patterns

For invocation examples and delegation instructions covering <topic>, see [`references/subagent-guide.md`](references/subagent-guide.md) and [`references/companion-skills.md`](references/companion-skills.md).
```

---

## Structural Rules

### Parent heading

- **Heading level:** `##` (H2)
- **Exact title:** `Companion Skills and Agent Personas` — no variation permitted
- **Intro sentence:** One sentence naming the skill and routing to `references/companion-skills.md` (and optionally `references/cross-skill-map.md`). Adapt to the skill's actual reference files — omit cross-skill-map if it does not exist for that skill.

### Subsection 1 — `### Companion Skills`

- **Heading level:** `###` (H3)
- **Exact title:** `Companion Skills`
- **Content:** A markdown table with columns `Skill` and `When to invoke`.
  - `Skill` column: linked skill name using relative path `../<skill-name>/SKILL.md`
  - `When to invoke` column: one-sentence description of the specific trigger or hand-off moment
- **If no companion skills exist:** write `None` instead of an empty table.

### Subsection 2 — `### Delegatable Agent Personas`

- **Heading level:** `###` (H3)
- **Exact title:** `Delegatable Agent Personas`
- **Content:** One or two sentences in prose (not a table):
  - Name the agent personas that can be spawned
  - Reference `spawn_subagent`
  - Cite DEC-033 (the architectural decision authorizing persona delegation)
  - Route to `references/subagent-guide.md` for full details
- **Closing line (required):** `For detailed call patterns, output schemas, variable tables, and failure modes, see [\`references/subagent-guide.md\`](references/subagent-guide.md).`
- **If no delegatable personas exist for this skill:** use the text:
  > `No dedicated agent persona is used by this skill. All work runs in the main agent context.`
  Followed by: `For subagent patterns available to companion skills, see [\`references/companion-skills.md\`](references/companion-skills.md).`

### Subsection 3 — `### Subagent Usage Patterns`

- **Heading level:** `###` (H3)
- **Exact title:** `Subagent Usage Patterns`
- **Content:** One sentence routing to `references/subagent-guide.md` and/or `references/companion-skills.md`. Reference the relevant delegation topics (e.g. "phase snapshots, large task-list analysis, local git automation, and remote CI operations") adapted to the skill's actual use cases.
- **If no subagent usage exists:** use the text:
  > `This skill does not spawn subagents. All verification steps run sequentially in the main agent context.`

---

## Placement Rule

The `## Companion Skills and Agent Personas` section must be the **last top-level section** in every `SKILL.md` file (i.e., the final `##` block before the end of file).

---

## Minimal Template for Skills with No Personas

For skills with no delegatable persona (`task-implement`, `task-commit`, `task-merge`, `git-workflows`):

```markdown
## Companion Skills and Agent Personas

Use these skills alongside `<skill-name>`. For full relationship details, see [`references/companion-skills.md`](references/companion-skills.md).

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| [`<skill-name>`](../<skill-name>/SKILL.md) | <when to use> |

### Delegatable Agent Personas

No dedicated agent persona is used by this skill. All work runs in the main agent context.

For subagent patterns available to companion skills, see [`references/companion-skills.md`](references/companion-skills.md).

### Subagent Usage Patterns

This skill does not spawn subagents. All verification steps run sequentially in the main agent context.
```

---

## Source Confirmation

- `skills/sdd-docs/SKILL.md` total lines at time of extraction: **286**
- Section extracted: lines **256–285**
- File hash check: task requires file to be confirmed **unchanged** — no edits were made.
- All persona relationships and section text above are derived exclusively from repository content.
