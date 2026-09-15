# SDD Validation Fix Checklist

<!-- Use this checklist after a validation run to track remediation progress. -->
<!-- Add one row per ❌ FAIL or ⚠️ WARN finding from the validation report.  -->
<!-- Remove rows for ✅ PASS findings — only open findings belong here.       -->

**Project root:** `<path>`  
**Validation report date:** `<timestamp or "YYYY-MM-DD">`  
**Checklist owner:** `<name or team>`

## Open Findings

<!-- Finding ID:  assign a sequential number per run, e.g. F-01, F-02.       -->
<!-- Document:    relative path to the affected spec file.                    -->
<!-- Rule:        rule ID from references/validation-rules.md (e.g. VR-REQ-01). -->
<!-- Fix applied: brief description of the change made to resolve the finding. -->
<!-- Verification: how you confirmed the fix resolved the finding (re-run,    -->
<!--              manual review, etc.) and the final status ✅ PASS / still ❌. -->

| Finding ID | Document | Rule | Fix applied | Verification |
|------------|----------|------|-------------|--------------|
| `F-01` | `specs/<document>.md` | `VR-<DOC>-<NN>` | `<describe the edit or action taken>` | `<re-ran validation — now ✅ PASS>` |
| `F-02` | `specs/<document>.md` | `VR-<DOC>-A<NN>` | `<describe the advisory improvement applied>` | `<manual review confirmed — now ✅ PASS>` |

<!-- Add more rows as needed. Delete placeholder rows before sharing.        -->

## Progress Summary

<!-- Update these counts as you work through findings.                        -->
<!-- Overall status is RESOLVED when every open finding reaches ✅ PASS.      -->

| Metric | Count |
|--------|-------|
| Total open findings | `<total>` |
| ✅ Resolved | `<resolved-count>` |
| 🔄 In progress | `<in-progress-count>` |
| ❌ Still failing | `<still-failing-count>` |
| **Overall status** | `<RESOLVED / IN PROGRESS>` |

## Resolution Notes

<!-- Optional: capture context, blockers, or decisions made during remediation. -->
<!-- One entry per finding that needs extra explanation.                         -->

- **F-01:** `<any context worth recording — leave blank if self-explanatory>`
- **F-02:** `<any context worth recording — leave blank if self-explanatory>`

## Sign-off

<!-- When all findings reach ✅ PASS, the checklist owner signs off here.     -->
<!-- Re-run the full validation one final time and paste the verdict below.   -->

**Final validation verdict:** `<✅ PASS — all findings resolved | still ❌ FAIL — see above>`  
**Signed off by:** `<name>`  
**Date:** `<YYYY-MM-DD>`
