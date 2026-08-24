# Phase 4 Notes

## Completion Date
2026-07-28

## Deviations from Plan

- **No scope additions or removals.** All 8 tasks (T4-01 through T4-08) executed as specified.
- **gofmt/staticcheck issues discovered at T4-08.** Four test files had minor formatting
  (`gofmt`) issues and one had a `staticcheck` SA5011 nil-pointer-dereference false positive
  in `internal/export/excel_test.go`. Fixed as part of the T4-08 validation run. These were
  pre-existing formatting inconsistencies introduced during coverage remediation (T4-02–T4-06).
- **`serverVersion` already consistent after T4-01.** The `main.go` version mismatch
  (`"0.6.0"` startup log vs `"0.9.0"` in `mcp.Implementation`) was corrected in T4-01 by
  introducing the `serverVersion` constant. Both references now use `"0.9.0"` via the constant.

## Lessons Learned

- **Coverage remediation generates formatting debt.** Writing new test files quickly under
  coverage pressure can leave behind gofmt issues. Running `golangci-lint` as a mid-phase gate
  (not just at close) would catch this earlier.
- **`t.Fatal` + immediate nil dereference fools staticcheck.** `staticcheck` SA5011 does not
  model `t.Fatal` as a guaranteed terminator for data-flow purposes. Pattern of choice going
  forward: guard subsequent accesses in an `else` block rather than relying on `t.Fatal`
  being control-flow opaque.
- **Coverage gate targets were achievable.** All 5 packages cleared ≥ 80% with targeted,
  scenario-based tests rather than exhaustive line coverage. Final numbers:
  `internal/jira` 85.4%, `internal/search` 82.4%, `internal/config` 100.0%,
  `internal/secrets` 82.0%, `internal/export` 91.5%.
- **`Manager.Close(ctx)` drain pattern.** The `sync.WaitGroup` + context cancellation approach
  (T4-07) is straightforward, but documenting the acquire-after-close sentinel error early
  would have simplified the API review.

## Risks Discovered

- **`internal/tools` coverage (9.9%)** remains well below the 80% gate and was explicitly
  out of scope for Phase 4. It is a known gap. Phase 5 work that adds new tools should include
  unit tests, and a dedicated coverage task for `internal/tools` should be planned for a
  future phase.
- **`internal/logging` (0.0%) and `internal/storage` (0.0%)** are excluded from coverage
  gates because they have no test files. These packages are small utilities; if they grow in
  Phase 5, a coverage gate should be added.
- **golangci-lint must be kept in CI.** Now that it is wired, regressions that were hidden
  (gofmt drift) will be caught on every push. Any new contributor who doesn't run `make lint`
  locally will see CI failures.

## Phase 5 Follow-ups

- **`internal/tools` coverage** is at 9.9% — plan a dedicated coverage task (T5-??) to bring
  it to ≥ 80% once Phase 5 tool additions are complete.
- **`internal/metrics` coverage (75.5%)** is just below the 80% gate and was not in scope for
  Phase 4. Add to a future coverage task.
- **ADF description extraction** (`internal/search/fulltext.go` `scoreIssue`) silently returns
  `""` for ADF-format descriptions — identified as T5A-04 and already in the Phase 5 plan.
- **`jira_text_search` default fields** do not include `comments` — identified as T5A-02 and
  already in the Phase 5 plan.
- **Version string in AGENTS.md and startup log** currently says `"0.9.0"` — update to
  `"v1.13.0"` as part of the next release tagging step for Phase 4.
