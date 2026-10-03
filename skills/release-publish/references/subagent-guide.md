# Subagent Guide — `release-publish`

Full call patterns, expected outputs, and failure handling for the three preflight-check subagents used in Step B2 of the manual release path.

---

## When to Spawn

Spawn all three subagents simultaneously during **Step B2 — Preflight Checks** when `scripts/build-release.sh` is absent and the manual path is being followed.

---

## Subagent 1 — Working Tree Check

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the release-preflight-clean-tree agent persona.**

    Run: git status --short
    Expected: Empty output (clean working tree).
    Report the exit code and exact output.
    Do not modify any files.
  `
})
```

**Expected output:** Empty string.
**Failure action:** Stop and ask the user to commit or stash uncommitted changes.

---

## Subagent 2 — Tag Existence Check

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the release-preflight-tag-check agent persona.**

    Run: git tag --list "${VERSION}"
    Expected: Empty output (tag does not exist).
    Report the exit code and exact output.
    Do not modify any files.
  `
})
```

**Expected output:** Empty string (no matching tag).
**Failure action:** Stop — the tag already exists; ask the user whether to use a different version or delete the existing tag.

---

## Subagent 3 — Test Suite

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the release-preflight-test-suite agent persona.**

    Run the test suite:
    - If scripts/ci-test.sh exists: Run ./scripts/ci-test.sh all
    - Otherwise: Run go test ./... 2>&1 | tail -20
    Expected: All tests pass (exit code 0).
    Report the exit code and last 20 lines of output.
    Do not modify any files.
  `
})
```

**Expected output:** Exit code 0 with no test failures.
**Failure action:** Stop and report failing tests to the user before proceeding.

---

## Collecting Results

All three subagents are spawned in the same turn and run concurrently. Collect all three results before continuing. If any subagent returns a non-zero exit code or unexpected output, stop and report the reason.
