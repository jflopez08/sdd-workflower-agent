# Subagent Guide — `release-prepare`

Full call pattern, output schema, and failure modes for the `release-changelog-validator` persona used in Step 5 of the `release-prepare` workflow.

---

## When to Spawn

Spawn `release-changelog-validator` after writing `release-notes/RELEASE_NOTES.md` to validate format compliance before handing off to `release-publish`.

---

## Call Pattern

```javascript
// Spawn the validator after writing release-notes/RELEASE_NOTES.md
spawn_subagent({
  name: "general",
  description: `
    **Act as the release-changelog-validator agent persona.**

    Validate the release notes file for format compliance.

    File to validate: release-notes/RELEASE_NOTES.md
    Format reference: release-prepare/references/changelog-format.md
    Also check that the version heading does not already appear in CHANGELOG.md.

    Target version being prepared: ${VERSION}

    Return one of:
    - PASS — if the file is valid and the version heading is not a duplicate.
    - FAIL: <list of specific issues> — if any rule is violated.
  `
})
```

---

## Expected Outputs

| Result | Meaning | Action |
|--------|---------|--------|
| `PASS` | File conforms to all format rules; version heading not a duplicate | Continue to Step 6 |
| `FAIL: ...` | One or more format violations found | Fix each reported error; re-spawn to confirm before proceeding |

---

## Failure Modes

Do not advance to Step 6 with unresolved format errors. If the subagent is unavailable, run the validation script directly:

```bash
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md
```

This script exits non-zero if the heading is malformed or the version already exists in `CHANGELOG.md`.
