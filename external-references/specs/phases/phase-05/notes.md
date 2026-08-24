# Phase 5 Notes — Support Engineer Experience

## Snapshot Date
2026-07-28 (pre-execution freeze) → 2026-07-29 (phase-close snapshot)

## Snapshot Type
**Phase-close snapshot** — All 11 Phase 5 implementation tasks (T5A-01 through T5C-03) are
complete. This file captures the planning context, execution record, and lessons learned.

---

## Planning Context

Phase 5 was designed following a tool-gap analysis on 2026-07-27 that identified a class of
users (Support Engineers) whose primary Jira workflow — searching by error message, exception
class, and stack-trace fragment — is actively harmed by the current full-text engine design:

- `jira_text_search` tokenises input, destroying fully-qualified exception class names
  (e.g., `java.lang.NullPointerException` becomes `java`, `lang`, `NullPointerException`
  as separate tokens instead of a single quoted phrase).
- Default search fields exclude `comments`, where stack traces most commonly appear.
- ADF-format descriptions (the default on Jira Cloud) silently score `0` because the
  `.(string)` type assertion in `extractFieldText()` fails on `map[string]any` ADF trees.
- No built-in templates exist for support triage — all 8 existing templates are
  agile/developer-oriented (sprint boards, velocity, backlog management, etc.).
- No tool surfaces duplicate or similar issues during triage.
- No frequency or recurrence report exists for a specific error pattern.

---

## Known Carry-Forwards from Phase 4

The following items were explicitly flagged in `docs/phases/phase-04/notes.md` and are
addressed as Phase 5 scope:

| Item | Phase 4 Finding | Phase 5 Task |
|------|-----------------|--------------|
| ADF description extraction | `scoreIssue` silently returns `""` for ADF | T5A-04 |
| Default search fields | Comments excluded from default scoring | T5A-02 |
| `internal/tools` coverage (9.9%) | Well below 80% gate; deferred | Post-T5 follow-up |
| `internal/metrics` coverage (75.5%) | Just below 80%; deferred | Post-T5 follow-up |
| Version string in startup log | `"0.9.0"` — update to `"v1.13.0"` after tagging | Release tagging step |

---

## Workstream Structure

Phase 5 is partitioned into three workstreams with intra-phase dependencies:

```
Workstream A (v1.14.0)    Workstream B (v1.15.0)    Workstream C (v1.16.0)
─────────────────────     ──────────────────────     ──────────────────────
T5A-01  jira_search_by_error ──────────────────────► T5B-01  jira_find_similar_issues
T5A-02  Default fields (comments)                    T5B-02  component/label group-by
T5A-03  Verbatim mode (depends T5A-02)               T5C-01  6 support templates
T5A-04  ADF extraction fix ──────────────────────► T5B-01 (scoring accuracy)
T5A-05  Exception-class detection                    T5C-02  jira_error_pattern_report
T5A-06  Stop-word audit (depends T5A-02)             T5C-03  Tool descriptions
                                              └────► (depends T5A-01, T5A-03)
```

---

## Deviations from Plan

- **T5C-01 template count note**: The pre-execution `validation.md` gate originally read
  `"Count = 14 (8 existing + 6 new)"` reflecting an earlier incorrect count of existing
  built-in templates. The actual baseline was 10 (not 8). The gate was corrected to
  `"Count = 16 (10 existing + 6 new)"` during T5C-01 execution. This is documented as a
  task-planning artifact, not a code defect.

- **gofmt discipline**: Five files had minor gofmt/staticcheck issues identified at T5-08
  validation time — alignment in struct literals and a nil-pointer check pattern. All fixed
  in the T5-08 PR. These arose from multiple contributors editing test files independently.

---

## Lessons Learned

1. **Validate column alignment at PR review time.** Struct literal field alignment drifts
   silently — gofmt enforces canonical alignment but only when run explicitly. The golangci-lint
   `gofmt` linter catches this at CI time; running `golangci-lint run` locally before commit
   would have caught all five issues before the T5-08 validation run.

2. **`t.Fatal` is opaque to staticcheck.** The SA5011 nil-pointer-dereference warning on
   `fulltext_test.go` arose because staticcheck cannot prove `t.Fatal` terminates. Future
   tests should use `t.Errorf(...); return` or a helper function to make the termination
   explicit and avoid suppression workarounds.

3. **Template baseline count should be asserted early.** The `Count = 14` stale value in
   `validation.md` persisted from planning because the actual code count (10) was not verified
   until T5C-01 implementation. Future phases should include a *"count the current baseline"*
   step when writing acceptance criteria involving counts.

4. **Phase 5 feature delivery was clean.** All 11 implementation tasks completed without
   rollback or re-scoping. Three new MCP tools (`jira_search_by_error`, `jira_find_similar_issues`,
   `jira_error_pattern_report`), six support templates, and four engine fixes (ADF extraction,
   default fields, verbatim mode, stop-word audit) shipped as planned.

5. **`internal/tools` coverage remains low (~16.6%).** The tool registration functions are
   mostly untested at the integration level — they require a real MCP server context. Unit
   test coverage for tool handlers (which operate on mock HTTP responses) brought the number
   up slightly from ~9.9% but not to the ≥ 80% gate. This is a known deferred item.

---

## Deferred Items (for Phase 6+)

- Bring `internal/tools` coverage to ≥ 80% (currently ~16.6%)
- Bring `internal/metrics` coverage to ≥ 80% (currently 75.5%)
- Version string audit: ensure startup log, `mcp.Implementation`, and `AGENTS.md` all
  reflect the post-Phase-5 release version
- `ReopenedCount` changelog-based detection in `jira_error_pattern_report` (currently
  approximated via `resolutiondate` being set; changelog-based detection is more accurate
  but expensive at scale — deferred)
- TF-IDF weighting for `jira_find_similar_issues` similarity scoring if Jaccard proves
  insufficient for very short error messages in production

---

## Risks & Considerations at Planning Time

- **`FuzzyMatcher` suitability for similarity scoring.** T5B-01 re-uses `FuzzyMatcher` for
  pairwise similarity. Its token-set Jaccard is a reasonable proxy but may produce noisy
  groupings for very short error messages. If precision is poor in practice, consider a TF-IDF
  weighting pass. Document the decision in `decisions.md`.

- **Reopened-issue detection in T5C-02.** Detecting reopened issues from changelog requires a
  changelog fetch per issue, which is expensive at scale. The plan specifies a fallback:
  approximate via `resolutiondate` being reset. This approximation may under-count; document
  the tradeoff at implementation time.

- **`internal/tools` coverage remains at ~9.9%.** Phase 5 adds three new tool files
  (`jira_support.go` for T5A-01, T5B-01, T5C-02). New tools must include unit tests.
  However, bringing the entire `internal/tools` package to ≥ 80% coverage is out of scope
  for Phase 5 and should be planned for a future phase.

- **Template parameter syntax.** The 6 new built-in templates use `{{param}}` placeholder
  syntax. Ensure parameter names match what `ExpandTemplate()` in `internal/search/templates.go`
  expects. Validate at implementation time.

---

## Follow-ups for Next Phase

_To be populated during Phase 5 execution. Placeholder items at planning time:_

- [ ] Bring `internal/tools` coverage to ≥ 80% (currently ~9.9%)
- [ ] Bring `internal/metrics` coverage to ≥ 80% (currently 75.5%)
- [ ] Version string audit: ensure startup log, `mcp.Implementation`, and `AGENTS.md` all
      reflect the post-Phase-5 release version
- [ ] If similarity scoring in T5B-01 is imprecise, revisit with TF-IDF weighting (Phase 6)
- [ ] Consider adding changelog-based reopened detection (T5C-02) if the `resolutiondate`
      approximation is found insufficient in production
