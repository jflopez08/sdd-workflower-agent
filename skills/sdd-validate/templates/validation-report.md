# SDD Validation Report

<!-- Replace every <placeholder> with the result from the current validation run. -->
<!-- Keep one finding per row so every rule ID has an explicit status and fix. -->

**Project root:** `<path>`  
**Checked at:** `<timestamp or "now">`

## Summary

<!-- Count every row in Findings exactly once. PASS rows count toward Passed checks. -->
<!-- Overall verdict is FAIL if any ❌ exists, WARN if warnings exist without failures, -->
<!-- and PASS only when every reported check passes. -->

| Metric | Result |
|--------|--------|
| Total findings | `<total>` |
| ✅ Passed checks | `<pass-count>` |
| ⚠️ Warnings | `<warning-count>` |
| ❌ Failures | `<failure-count>` |
| Overall verdict | `<✅ PASS / ⚠️ WARN / ❌ FAIL>` |

**Result:** `<overall verdict — concise count-based summary>`

<!-- Examples: -->
<!-- ✅ PASS — 42 checks passed with no warnings or failures. -->
<!-- ⚠️ WARN — 41 checks passed with 1 warning and no failures. -->
<!-- ❌ FAIL — 40 checks passed with 1 warning and 1 failure. -->

## Findings

<!-- Use rule IDs from references/validation-rules.md, such as VR-REQ-01. -->
<!-- Status must be exactly ✅ PASS, ⚠️ WARN, or ❌ FAIL. -->
<!-- For passing checks, use "None required" in Recommended fix. -->

| Document | Rule ID | Status (✅ / ⚠️ / ❌) | Finding description | Recommended fix |
|----------|---------|------------------------|---------------------|-----------------|
| `specs/<document>.md` | `VR-<DOC>-<NN>` | ✅ PASS | `<required condition is satisfied>` | None required |
| `specs/<document>.md` | `VR-<DOC>-A<NN>` | ⚠️ WARN | `<advisory condition is not satisfied>` | `<recommended non-blocking action>` |
| `specs/<document>.md` | `VR-<DOC>-<NN>` | ❌ FAIL | `<required condition is not satisfied>` | `<specific action that resolves the failure>` |

## Remediation Steps

<!-- Include one numbered step for each ⚠️ WARN and ❌ FAIL finding. -->
<!-- Order failures before warnings and identify the document and rule ID. -->
<!-- If all checks pass, replace the list with "None — no remediation required." -->

1. **`specs/<document>.md` — `VR-<DOC>-<NN>`:** `<specific remediation action>`
2. **`specs/<document>.md` — `VR-<DOC>-A<NN>`:** `<specific advisory improvement>`

## Conclusion

<!-- Use exactly one conclusion matching the summary verdict. -->

`<✅ All checks passed — specs/ folder is compliant. | ⚠️ Validation passed with warnings — N warning(s). See remediation steps above. | ❌ Validation failed — N error(s) found. See remediation steps above.>`
