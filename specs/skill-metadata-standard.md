# Skill Metadata Standard

**Applies to:** Every `SKILL.md` in this workspace.

This spec defines the required and optional fields in the YAML frontmatter block of every skill,
the formatting rules for each field, and the version policy that keeps skill metadata in sync
with workspace releases.

---

## Required Frontmatter Structure

Every `SKILL.md` must begin with a YAML frontmatter block that matches this structure:

```yaml
---
name: <skill-name>               # kebab-case, matches the folder name
description: >-
  <one or more sentences describing WHEN to trigger this skill and WHAT it does.
  Include all trigger phrases here. Do NOT use colons (:) — use semicolons (;)
  or dashes (-) instead, as colons cause YAML parsing errors.>
metadata:
  author: <author or team name>
  version: "<MAJOR.MINOR>"       # quoted string, e.g. "1.0"
  display_name: <Human Readable Name>
  short_description: >-
    <One sentence shown in the UI — 120 chars max. Ditto — no colons.>
  iconName: <icon-identifier>    # see Icon Reference below
  example_prompts:
    - "<example prompt 1>"
    - "<example prompt 2>"
    - "<example prompt 3>"
    - "<example prompt 4>"
    - "<example prompt 5>"
---
```

### Optional Fields

| Field | Purpose |
|-------|---------|
| `metadata.argument-hint` | Shown in the UI for skills that accept an argument (e.g. `/release-publish v1.9.0`). Example: `"[version, e.g. v1.9.0]"` |
| `metadata.user-invocable` | `true` if the skill can be triggered with a `/command`. Defaults to `false`. |
| `metadata.disable-model-invocation` | `true` to prevent automatic triggering by the model. Defaults to `false`. |
| `compatibility` | YAML map of tool dependencies or environment requirements. Rarely needed. |

---

## Field Rules

### `name`
- Must be kebab-case (lowercase, hyphens only).
- Must exactly match the folder name containing the `SKILL.md`.
- Examples: `sdd-docs`, `release-prepare`, `task-implement`.

### `description`
- This is the **primary trigger mechanism**. The model reads this field to decide whether to
  activate the skill. Make it specific about WHEN to use it and include concrete trigger phrases.
- Prefer "pushy" language: rather than "a skill for X", write "Use this skill whenever you need
  to X; also trigger on phrases like 'do X', 'run X workflow', 'start X'".
- Do NOT use colons (`:`) — they break YAML parsing. Use semicolons (`;`) or rephrase.

### `metadata.version`
- Always a quoted string: `"1.0"`, `"1.1"`, `"2.0"`.
- **Initial version for all new skills: `"1.0"`**.
- The version is bumped to match the workspace git tag whenever a new release is cut.
  The `release-publish` skill handles this automatically by updating all `SKILL.md` files
  in the workspace before tagging.

### `metadata.display_name`
- Title-case human-readable name. Used in the UI skill picker.
- Example: `"SDD Docs"`, `"Release Prepare"`, `"Task Implement"`.

### `metadata.short_description`
- Single sentence, 120 characters or fewer.
- No colons. Shown beneath the display name in the UI.

### `metadata.iconName`
- One of the predefined icon identifiers. Common values in this workspace:
  `notebook`, `document`, `deploy`, `rocket`, `tools`, `checkmark`, `renew`,
  `status`, `user-avatar`, `wrench`.

### `example_prompts`
- Between 3 and 6 examples.
- Each is a realistic user phrase that would trigger this skill.
- At least one example should be the canonical `/command` form if the skill is user-invocable.

---

## Version Policy — Keeping Skills in Sync with Releases

When a new git tag is created (e.g. `v1.3.0`), the `release-publish` skill must update the
`metadata.version` field in every `SKILL.md` in the workspace to match the new version
(`"1.3"` for tag `v1.3.0`, `"2.0"` for tag `v2.0.0`, etc.).

The pattern for extracting the metadata version from a git tag:
- Strip the leading `v`: `v1.3.0` → `1.3.0`
- Drop the patch segment: `1.3.0` → `"1.3"`

The `release-publish` skill runs this update as part of its pre-tag step using `search_and_replace`
across all `SKILL.md` files before committing and tagging.

---

## Icon Reference

| `iconName` | Use for |
|-----------|---------|
| `notebook` | Documentation, spec, note-taking skills |
| `document` | Report, release notes, writing skills |
| `deploy` | Publishing, deployment, release skills |
| `rocket` | Full pipeline, end-to-end workflow skills |
| `tools` | Implementation, build, coding skills |
| `checkmark` | Verification, validation, testing skills |
| `renew` | Rotation, refresh, phase-transition skills |
| `status` | Status update, sync, progress-tracking skills |
| `user-avatar` | Persona, agent design skills |
| `wrench` | Configuration, scaffolding, setup skills |
