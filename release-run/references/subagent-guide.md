# Subagent Guide -- `release-run`

When and how to delegate post-publish QA checks to the `release-qa-reviewer` persona.

> **Status:** The `spawn_subagent` call pattern below is **activated** in
> `release-run/SKILL.md` (Phase 2 completion -- post-publish QA step). This document is the
> canonical reference for the call variables, output schema, verification commands, and
> failure modes.

---

## When to Use a Subagent

Spawn `release-qa-reviewer` when **all three** conditions are true:

1. Phase 2 (Publish) of `release-run` has completed -- the build/release script has exited.
2. At least one verifiable post-publish artifact exists (git tag pushed, or GitHub release
   attempted).
3. The parent context should stay clean rather than running multiple shell checks inline
   and interpreting their combined output.

If the user wants to run a one-off QA check outside of `release-run` (e.g., verifying a
manually tagged release), invoke the agent directly.

---

## `spawn_subagent` Call Pattern

The call below passes the full project context block assembled in Phase 0 so the subagent
knows exactly which scripts and install files are present. Populate every `${variable}`
before calling.

```javascript
spawn_subagent({
  name: "general",
  description: `
    You are release-qa-reviewer. Run post-publish QA checks for the release just completed.

    ## Project context (from Phase 0 detection)

    VERSION: ${VERSION}
    PROJECT_TYPE: ${PROJECT_TYPE}

    Install script presence:
    - install.sh: INSTALL_SH_PRESENT=${INSTALL_SH_PRESENT}
    - install.ps1: INSTALL_PS1_PRESENT=${INSTALL_PS1_PRESENT}

    ## Instructions

    Run all four QA checks:
    1. Git tag reachable on origin for ${VERSION}
    2. GitHub release visible via gh CLI for ${VERSION}
    3. CHANGELOG.md head entry matches ${VERSION}
    4. Install scripts (if present) reference ${VERSION}

    Return all three canonical output schema sections:
    - Check Results
    - Summary
    - Failures
  `
})
```

**Variables to populate before calling:**

| Variable | Source |
|----------|--------|
| `VERSION` | The version string from Phase 1 output (e.g. `v1.9.0`) |
| `PROJECT_TYPE` | Detected in Phase 0 (e.g. `skill-repo`, `go-binary`) |
| `INSTALL_SH_PRESENT` | Detected in Phase 0 (`true` or `false`) |
| `INSTALL_PS1_PRESENT` | Detected in Phase 0 (`true` or `false`) |

---

## Expected Output Schema

The subagent returns three named sections in every response:

| Section | Type | Description |
|---------|------|-------------|
| **Check Results** | list | One line per check with `[PASS]`, `[FAIL]`, or `[SKIP]` prefix |
| **Summary** | string | One-sentence outcome: all passed or N failed |
| **Failures** | list | Numbered failures with one-line remediation each; `None.` if empty |

---

## Reading Subagent Output

After the subagent completes, the parent (`release-run`) must:

1. Check **Summary** -- if all checks passed, present the final success message to the user.
2. If **Failures** is non-empty, surface each failure with its remediation to the user.
   Do **not** mark the release as complete until the user confirms the failures are resolved
   or explicitly accepts them as known gaps.

```javascript
// Pseudo-code for handling the result
if (failures === "None.") {
  // present final success summary to user
} else {
  // surface failures and remediations; ask user to confirm or fix
  report(failures);
}
```

---

## Constraints for `release-qa-reviewer`

The subagent is instructed to:

- **Read and execute only** -- never write, modify, or delete any file.
- Run only the specific shell checks listed in its task -- no build scripts, no push commands.
- Return all three schema sections on every invocation.
- Mark absent install scripts as `[SKIP]`, not `[FAIL]`.
- Continue running remaining checks even if one check fails -- always return the full result set.

---

## Failure Modes

| Failure | Cause | Recovery |
|---------|-------|----------|
| Git tag check fails | Tag push did not complete | Re-run `git push origin <VERSION>` and re-spawn the reviewer |
| GitHub release not found | `gh release create` failed silently | Run `gh release create <VERSION> --notes-file release-notes/RELEASE_NOTES.md` manually |
| CHANGELOG.md head entry mismatch | `cleanup.sh` did not run or failed | Run `./scripts/cleanup.sh` manually; verify CHANGELOG.md head entry |
| Install script version mismatch | `sync-skill-versions.sh` or manual update missed the script | Update version references in the affected install script |
| `gh` CLI unavailable | `gh` not installed or not authenticated | Install `gh` and run `gh auth login`, then re-spawn the reviewer |
