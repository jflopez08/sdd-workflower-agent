# Subagent Guide -- `release-prepare`

When and how to delegate RELEASE_NOTES.md format validation to the `release-changelog-validator`
persona.

> **Status:** The `spawn_subagent` call pattern below is **activated** in
> `release-prepare/SKILL.md` (Step 5 -- validate before handing off to `release-publish`).
> This document is the canonical reference for the call variables, output schema, verification
> commands, and failure modes.

---

## When to Use a Subagent

Spawn `release-changelog-validator` when **all three** conditions are true:

1. `release-notes/RELEASE_NOTES.md` has just been written or edited (Step 5 of `release-prepare`).
2. The next action is to hand off to `release-publish` -- a format error at this point would
   cause `scripts/validate-changelog.sh` or `scripts/cleanup.sh` to fail downstream.
3. The parent context should stay clean rather than loading `changelog-format.md` rule text
   and running inline validation logic.

If the user wants to check the file interactively before a release (not as part of `release-prepare`),
invoke the agent directly rather than spawning it as a subagent.

---

## `spawn_subagent` Call Pattern

The call below passes the file paths so the subagent reads them directly. Populate every
`${variable}` before calling.

```javascript
spawn_subagent({
  name: "general",
  description: `
    You are release-changelog-validator. Validate the release notes file for format compliance.

    File to validate: release-notes/RELEASE_NOTES.md
    Format reference: release-prepare/references/changelog-format.md

    Also check that the version heading does not already appear in CHANGELOG.md
    (duplicate detection). The CHANGELOG.md path is: CHANGELOG.md

    Run your full validation and return all four canonical output schema sections:
    - Result
    - Version
    - Errors
    - Summary

    Target version being prepared: ${VERSION}
  `
})
```

**Variables to populate before calling:**

| Variable | Source |
|----------|--------|
| `VERSION` | The version string confirmed in Step 4 (e.g. `v1.9.0`) |

---

## Expected Output Schema

The subagent returns four named sections in every response:

| Section | Type | Description |
|---------|------|-------------|
| **Result** | string | `PASS (0 errors)` or `FAIL (N errors)` |
| **Version** | string | Version heading found in the file, or `NOT FOUND` |
| **Errors** | list | Numbered violations with line number, rule, and fix suggestion |
| **Summary** | string | One-sentence outcome summary |

---

## Reading Subagent Output

After the subagent completes, the parent (`release-prepare`) must:

1. Check **Result** — if `PASS`, proceed to Step 6 (Update the Version Source).
2. If **FAIL**, report each item in **Errors** to the user with the suggested fix.
   Do **not** proceed to Step 6 until the user resolves the errors and re-runs validation.

```javascript
// Pseudo-code for handling the result
if (result.startsWith("PASS")) {
  // continue to Step 6
} else {
  // surface errors to user; hold at Step 5
  report(errors);
}
```

---

## Constraints for `release-changelog-validator`

The subagent is instructed to:

- **Read only** -- never write, modify, or delete any file.
- Report only violations of rules explicitly documented in `changelog-format.md`.
- Return all four schema sections on every invocation.
- Treat a missing `release-notes/RELEASE_NOTES.md` as a `FAIL` with one error.

---

## Failure Modes

| Failure | Cause | Recovery |
|---------|-------|----------|
| Subagent returns `FAIL` with format errors | `RELEASE_NOTES.md` has violations | Fix errors inline with `apply_diff` then re-spawn the validator |
| `Version` section shows `NOT FOUND` | File missing or version heading malformed | Rewrite the file heading to match `## [vX.Y.Z] - YYYY-MM-DD` |
| Subagent cannot read `changelog-format.md` | File path wrong or file deleted | Restore the file from git; subagent falls back to built-in rules but notes the absence |
| Duplicate version detected | Version already in `CHANGELOG.md` | Increment the proposed version and update the release notes heading |
