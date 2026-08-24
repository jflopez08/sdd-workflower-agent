# Validation — Phase 4: Technical Debt & Platform Hardening

**Current Phase:** Phase 4 — Technical Debt & Platform Hardening
**Created:** 2026-07-27
**Status:** 📋 Acceptance criteria defined — awaiting execution

> **Note:** Actual results (pass/fail, coverage numbers) will be recorded here at phase close.
> All criteria below are **pre-defined acceptance gates**, not post-hoc observations.
>
> Previous phase snapshots: Phase 3 Workstream E ([validation](phases/phase-03/validation-workstream-e.md))

---

## Carry-Forward Baseline (from Phase 3, all workstreams)

The following production health gates must remain green throughout Phase 4 execution.
Any regression is a blocking defect.

| Category | Gate | Baseline |
|----------|------|----------|
| Full test suite | `go test -race ./...` — all pass | ✅ Pass (2026-07-27) |
| Core coverage — `internal/webhook` | ≥ 80% | 87.1% |
| Core coverage — `internal/eventbus` | ≥ 80% | 89.2% |
| Core coverage — `internal/sse` | ≥ 80% | 83.0% |
| Core coverage — `internal/search` | Remediation target | 21.2% (below gate) |
| Core coverage — `internal/jira` | Remediation target | 47.3% (below gate) |
| Core coverage — `internal/reports` | ≥ 80% | 88.1% |
| Core coverage — `internal/ai` | ≥ 80% | 84.3% |
| Core coverage — `internal/multiinstance` | ≥ 80% | 95.1% |
| Core coverage — `internal/config` | Remediation target | 52.6% (below gate) |
| Core coverage — `internal/secrets` | Remediation target | 21.7% (below gate) |
| Core coverage — `internal/export` | Remediation target | 59.2% (below gate) |
| golangci-lint | 0 issues | ✅ Pass (2026-07-27) |
| go vet | 0 warnings | ✅ Pass (2026-07-27) |
| Binary build | `go build ./cmd/jira-mcp/...` — success | ✅ Pass (2026-07-27) |
| Health endpoint | `/health/ready` 200 OK | ✅ Pass (2026-07-27) |

---

## T4-01 Acceptance Criteria — Housekeeping

### Version String

| Test Case | Input | Expected Output | Result |
|-----------|-------|-----------------|--------|
| `serverVersion` constant consistent | `grep serverVersion main.go` | Single definition used in both startup log and `mcp.Implementation` | _TBD_ |
| No stale `"0.6.0"` string | `grep '"0\.6\.0"' cmd/jira-mcp/main.go` | 0 matches | _TBD_ |
| Binary startup log | Run binary; parse stderr JSON | `version` field equals `"0.9.0"` | _TBD_ |

### Lint CI Gate

| Test Case | Input | Expected Output | Result |
|-----------|-------|-----------------|--------|
| `make lint` exits 0 | `make lint` | 0 issues, exit code 0 | _TBD_ |
| CI workflow triggers lint | Push to any branch | Lint job executes in pipeline | _TBD_ |

### decisions.md Backfill

| Test Case | Input | Expected Output | Result |
|-----------|-------|-----------------|--------|
| DEC-013 present | `grep "DEC-013" docs/decisions.md` | Entry found with Status=Accepted | _TBD_ |
| DEC-014 present | `grep "DEC-014" docs/decisions.md` | Entry found with Status=Accepted | _TBD_ |

```bash
grep -c "DEC-013\|DEC-014" docs/decisions.md
make lint
go build ./cmd/jira-mcp/...
```

---

## T4-02 Acceptance Criteria — `internal/jira` Coverage

| Test Case | Scenario | Expected Outcome | Result |
|-----------|----------|------------------|--------|
| HTTP 200 response | `doWithoutRetry` success path | Typed response returned, no error | _TBD_ |
| HTTP 401 response | Unauthorized | `IsAuthenticationError(err) == true` | _TBD_ |
| HTTP 403 response | Forbidden | `IsAuthenticationError(err) == true` | _TBD_ |
| HTTP 404 response | Not found | `IsNotFoundError(err) == true` | _TBD_ |
| HTTP 429 response | Rate limited | `IsRateLimited(err) == true` | _TBD_ |
| HTTP 500 response | Server error | `IsRetryable(err) == true` | _TBD_ |
| Response body > 10 MB | Oversized response | Error returned, body not fully buffered | _TBD_ |
| Retry: non-retryable error | Auth error on first attempt | No retry; error returned immediately | _TBD_ |
| Retry: retryable, max attempts | 500 error × max retries | Error returned after exhaustion | _TBD_ |
| Retry: transient then success | 500 then 200 | Success returned; retry count recorded | _TBD_ |
| Pagination: `nextPageToken` advance | First page has token | Second call uses token | _TBD_ |
| Pagination: empty last page | Last page returns 0 items | Iterator stops; `HasNext() == false` | _TBD_ |
| Pagination: context cancel | Cancel after first page | Iterator returns `context.Canceled` | _TBD_ |
| All 7 typed error predicates | Each error type | Correct predicate returns `true`; others `false` | _TBD_ |

```bash
go test -v ./internal/jira/...
go test -race ./internal/jira/...
go test -coverprofile=coverage.out ./internal/jira/...
go tool cover -func=coverage.out | grep "internal/jira"
```
**Gate:** `internal/jira` total coverage ≥ 80%.

---

## T4-03 Acceptance Criteria — `internal/search` Coverage

| Test Case | Scenario | Expected Outcome | Result |
|-----------|----------|------------------|--------|
| Full-text: empty corpus | `Search("")` on empty index | Returns 0 results, no panic | _TBD_ |
| Full-text: relevance order | 3 docs; one is exact match | Exact match ranked first | _TBD_ |
| Full-text: Unicode tokenise | CJK characters in query | Tokenised without panic | _TBD_ |
| Fuzzy: identical strings | `CalculateSimilarity("abc","abc")` | Returns 1.0 | _TBD_ |
| Fuzzy: completely different | `CalculateSimilarity("abc","xyz")` | Returns < 0.5 | _TBD_ |
| Fuzzy: `sync.Pool` under race | 100 concurrent calls | No data race | _TBD_ |
| Template: param substituted | `{project}` → "MYPROJ" | Expanded string returned | _TBD_ |
| Template: missing param | `{missing}` not provided | Error returned | _TBD_ |
| Subscriptions: add + list | Add 3 subscriptions | `List()` returns 3, sorted | _TBD_ |
| Subscriptions: remove idempotent | `Remove("nonexistent")` | No error | _TBD_ |
| Smart filter: AND composition | Two criteria both true | Filter matches | _TBD_ |
| Smart filter: NOT composition | Single criterion negated | Inverted match | _TBD_ |
| Smart filter: type mismatch | String vs int comparison | Returns false, no panic | _TBD_ |

```bash
go test -v ./internal/search/...
go test -race ./internal/search/...
go test -coverprofile=coverage.out ./internal/search/...
go tool cover -func=coverage.out | grep "internal/search"
```
**Gate:** `internal/search` total coverage ≥ 80%.

---

## T4-04 Acceptance Criteria — `internal/config` Coverage

| Test Case | Scenario | Expected Outcome | Result |
|-----------|----------|------------------|--------|
| YAML load: all fields | Full config YAML | All fields populated in struct | _TBD_ |
| YAML load: unknown field | Extra key in YAML | Loads without panic | _TBD_ |
| Env override: `JIRA_BASE_URL` | Env var set | Overrides YAML value | _TBD_ |
| Env override: `JIRA_API_TOKEN` | Env var set | Overrides YAML value | _TBD_ |
| `JIRA_SECRETS_ENABLED=true` | Secrets enabled | Config-file credentials ignored; secrets loader called | _TBD_ |
| Validation: missing `BaseURL` | Empty `BaseURL` | Returns validation error | _TBD_ |
| Validation: missing credentials | No username/token, secrets disabled | Returns validation error | _TBD_ |
| `Instances` YAML list | Two `InstanceConfig` entries | Loaded into `Config.Instances` slice | _TBD_ |
| `HTTPConfig.Validate` via `Config` | Out-of-range transport values | Propagated validation error returned | _TBD_ |
| Env test isolation | `t.Cleanup(os.Unsetenv)` | No env state leakage between tests | _TBD_ |

```bash
go test -v ./internal/config/...
go test -race ./internal/config/...
go test -coverprofile=coverage.out ./internal/config/...
go tool cover -func=coverage.out | grep "internal/config"
```
**Gate:** `internal/config` total coverage ≥ 80%.

---

## T4-05 Acceptance Criteria — `internal/secrets` Coverage

| Test Case | Scenario | Expected Outcome | Result |
|-----------|----------|------------------|--------|
| AWS: `GetSecret` success | Mock returns secret JSON | Decoded value returned | _TBD_ |
| AWS: `GetSecret` not-found | Mock returns ResourceNotFoundException | Typed not-found error | _TBD_ |
| AWS: `GetSecret` access-denied | Mock returns AccessDeniedException | Error returned | _TBD_ |
| Vault: KV v2 path | `secret/data/<path>` pattern | Value extracted from `data.data` | _TBD_ |
| Vault: KV v1 path | `secret/<path>` pattern | Value extracted directly | _TBD_ |
| Vault: empty secret | 200 OK but empty payload | Error returned | _TBD_ |
| Azure: `GetSecret` success | Mock returns secret bundle | Value returned | _TBD_ |
| Azure: 404 | Secret not found | Typed not-found error | _TBD_ |
| Provider dispatch | `JIRA_SECRETS_PROVIDER=aws` | AWS provider selected | _TBD_ |
| Provider dispatch | Unknown provider name | Error returned at construction | _TBD_ |
| Cache: second fetch | Same key fetched twice | Provider called only once | _TBD_ |
| No real cloud calls | Unit test suite run | `t.Skip` if live credentials absent | _TBD_ |

```bash
go test -v ./internal/secrets/...
go test -race ./internal/secrets/...
go test -coverprofile=coverage.out ./internal/secrets/...
go tool cover -func=coverage.out | grep "internal/secrets"
```
**Gate:** `internal/secrets` total coverage ≥ 80%.

---

## T4-06 Acceptance Criteria — `internal/export` Coverage

| Test Case | Scenario | Expected Outcome | Result |
|-----------|----------|------------------|--------|
| CSV: empty result set | Zero issues | Valid CSV with header row only | _TBD_ |
| CSV: comma in field value | Field contains `,` | Field quoted in output | _TBD_ |
| CSV: newline in field | Field contains `\n` | Field quoted, newline escaped | _TBD_ |
| JSON: zero-length slice | Empty issues list | Output is `[]` not `null` | _TBD_ |
| JSON: field order stability | Same payload exported twice | Byte-identical output | _TBD_ |
| Excel: sheet name collision | Two sheets same name | Second sheet renamed or error | _TBD_ |
| Excel: long cell value | 33 000-char string | Truncated to 32 767; no panic | _TBD_ |
| CSV stream: context cancel | Cancel mid-iterator-page | Error returned; writer coherent | _TBD_ |
| CSV stream: error on page N | Iterator returns error on page 2 | Error propagated; no hang | _TBD_ |
| JSON stream: partial write | Writer error mid-stream | Error returned | _TBD_ |

```bash
go test -v ./internal/export/...
go test -race ./internal/export/...
go test -coverprofile=coverage.out ./internal/export/...
go tool cover -func=coverage.out | grep "internal/export"
```
**Gate:** `internal/export` total coverage ≥ 80%.

---

## T4-07 Acceptance Criteria — `Manager` Graceful Drain

| Test Case | Setup | Expected Outcome | Result |
|-----------|-------|------------------|--------|
| Normal drain | 1 in-flight FanOut (50 ms); `Close(5s ctx)` | `Close` returns after ~50 ms | _TBD_ |
| Drain timeout | 1 in-flight FanOut (500 ms); `Close(100ms ctx)` | `Close` returns `context.DeadlineExceeded` after ~100 ms | _TBD_ |
| No in-flight work | `Close(1s ctx)` immediately | Returns nil instantly | _TBD_ |
| Double close | `Close` called twice | Second call returns nil; no panic | _TBD_ |
| New acquire after close begins | `Acquire()` after drain starts | Acquire returns error; no new work started | _TBD_ |
| Race detector | 10 goroutines call `Acquire/Release` + 1 calls `Close` | No data race | _TBD_ |

```bash
go test -v -run TestManagerClose ./internal/multiinstance/...
go test -race -run TestManagerClose ./internal/multiinstance/...
go build ./cmd/jira-mcp/...
go vet ./internal/multiinstance/...
```

---

## New Package Coverage Gates (Phase 4 Exit)

| Package | Baseline (start of P4) | Required | Measured at Close |
|---------|------------------------|----------|-------------------|
| `internal/jira` | 47.3% | ≥ 80% | _TBD_ |
| `internal/search` | 21.2% | ≥ 80% | _TBD_ |
| `internal/config` | 52.6% | ≥ 80% | _TBD_ |
| `internal/secrets` | 21.7% | ≥ 80% | _TBD_ |
| `internal/export` | 59.2% | ≥ 80% | _TBD_ |

---

## Non-Functional Gates

### Security

| Check | Expected Result |
|-------|----------------|
| No new external dependencies | `go mod tidy` — no new entries |
| No secrets or PII in test output | Confirmed by grep over test logs |
| `t.Cleanup(os.Unsetenv)` pattern used in config tests | Confirmed in code review |

### Reliability

| Check | Expected Result |
|-------|----------------|
| All carry-forward baselines still green | `go test -race ./...` passes |
| `Manager.Close(ctx)` does not deadlock | Unit tests confirm ≤ drain timeout |
| No goroutine leaks in export streaming tests | Race detector + goroutine count assertion |
| All 7 multiinstance error sentinels still compile | `go build ./...` success |

### Backwards Compatibility

| Check | Expected Result |
|-------|----------------|
| Existing 70+ Jira tools unaffected | `go test ./internal/tools/...` passes |
| `Manager.Close()` signature change | Only `main.go` caller updated; no other callers exist |
| `Config.Instances` zero value | Single-instance mode (no Instances key) loads as before |
| All existing MCP tool JSON schemas unchanged | No field renames in existing tools |

---

## Merge Readiness Checklist

Complete before closing Phase 4:

- [ ] `go test -race ./...` — all pass
- [ ] `golangci-lint run ./...` — 0 issues
- [ ] `go vet ./...` — 0 warnings
- [ ] `go build ./cmd/jira-mcp/...` — success
- [ ] `internal/jira` ≥ 80% coverage
- [ ] `internal/search` ≥ 80% coverage
- [ ] `internal/config` ≥ 80% coverage
- [ ] `internal/secrets` ≥ 80% coverage
- [ ] `internal/export` ≥ 80% coverage
- [ ] All carry-forward baselines still green
- [ ] `serverVersion` constant consistent in `main.go`
- [ ] DEC-013 and DEC-014 added to `docs/decisions.md`
- [ ] `docs/phases/phase-04/` snapshot created
- [ ] `docs/validation.md` results columns filled in
- [ ] `docs/plan.md` Phase 4 status updated to ✅ Complete
- [ ] `docs/tasks.md` all T4 tasks marked complete
- [ ] `docs/phases/README.md` Phase Status table updated

---

# Validation — Phase 5: Support Engineer Experience

**Phase:** 5 — Support Engineer Experience
**Status:** 📋 Acceptance criteria pre-defined — awaiting Phase 4 completion

> Actual results will be recorded here at phase close.
> Pre-requisite: Phase 4 all gates green before Phase 5 execution begins.

---

## Carry-Forward Baseline (from Phase 4)

All Phase 4 coverage gates must remain ≥ 80% throughout Phase 5 execution.

| Package | Required |
|---------|----------|
| `internal/jira` | ≥ 80% |
| `internal/search` | ≥ 80% |
| `internal/config` | ≥ 80% |
| `internal/secrets` | ≥ 80% |
| `internal/export` | ≥ 80% |

---

## T5A-01 Acceptance Criteria — `jira_search_by_error`

| Test Case | Input | Expected Output | Result |
|-----------|-------|-----------------|--------|
| Error message search | `errorMessage: "connection refused"` | JQL: `text ~ "connection refused"` issued; results returned | _TBD_ |
| Exception class search | `exceptionClass: "NullPointerException"` | JQL: `text ~ "NullPointerException"` issued | _TBD_ |
| Stack trace fragment | `stackTraceFragment: "at com.example.Service"` | JQL: `text ~ "at com.example.Service"` issued | _TBD_ |
| Multi-input OR combination | Both `errorMessage` and `exceptionClass` set | Two `text ~` clauses OR-combined in JQL | _TBD_ |
| Project filter | `errorMessage` + `project: "SUP"` | `project = "SUP"` AND-appended to JQL | _TBD_ |
| Component filter | `errorMessage` + `component: "auth"` | `component = "auth"` AND-appended to JQL | _TBD_ |
| No inputs provided | All inputs empty | Validation error returned | _TBD_ |
| Malicious input blocked | `errorMessage: "'; DROP TABLE issues;--"` | `SanitizeUserInput` blocks or escapes | _TBD_ |
| Default maxResults | `maxResults` omitted | Defaults to 50 | _TBD_ |

```bash
go test -v -run TestSearchByError ./internal/tools/...
go test -race ./internal/tools/...
go build ./cmd/jira-mcp/...
```
**Gate:** all cases pass; tool registered in binary.

---

## T5A-02 Acceptance Criteria — Default Search Fields

| Test Case | Input | Expected Output | Result |
|-----------|-------|-----------------|--------|
| No fields provided | `jira_text_search` with no `fields` param | `SearchedIn` response includes `"comments"` | _TBD_ |
| Explicit fields override default | `fields: ["summary"]` | Only summary searched; comments excluded | _TBD_ |
| Stack trace in comment matches | Issue has stack trace in comment; no description | Issue appears in results with comments as matched field | _TBD_ |

```bash
go test -v -run TestDefaultSearchFields ./internal/search/...
go test -race ./internal/search/...
```
**Gate:** `SearchedIn` includes `"comments"` when no fields specified.

---

## T5A-03 Acceptance Criteria — Verbatim/Phrase-Match Mode

| Test Case | Input | Expected Output | Result |
|-----------|-------|-----------------|--------|
| `fuzzyMatch: false` emits quoted clause | `query: "java.lang.NullPointerException", fuzzyMatch: false` | Single `text ~ "java.lang.NullPointerException"` JQL clause | _TBD_ |
| Inner double-quotes escaped | `query: 'error "fatal"', fuzzyMatch: false` | Inner quotes escaped in JQL string | _TBD_ |
| `fuzzyMatch: true` still tokenises | `query: "null pointer", fuzzyMatch: true` | Multiple token clauses as before | _TBD_ |
| Empty query verbatim | `query: "", fuzzyMatch: false` | Validation error | _TBD_ |

```bash
go test -v -run TestVerbatimMode ./internal/search/...
go test -race ./internal/search/...
```
**Gate:** verbatim mode emits single quoted-phrase JQL; tokenised mode unchanged.

---

## T5A-04 Acceptance Criteria — ADF Description Extraction

| Test Case | Input | Expected Output | Result |
|-----------|-------|-----------------|--------|
| ADF description with known token | Issue has ADF description containing `"NullPointerException"` | Non-zero relevance score for matching query | _TBD_ |
| Plain-text description unchanged | Issue has plain string description | Existing behaviour preserved | _TBD_ |
| Nested ADF content | Multi-level ADF content tree | All text nodes concatenated and scored | _TBD_ |
| Empty ADF doc | ADF with empty content array | Returns `""` without panic | _TBD_ |

```bash
go test -v -run TestADFExtraction ./internal/search/...
go test -race ./internal/search/...
```
**Gate:** ADF description containing search token returns non-zero score.

---

## T5A-05 Acceptance Criteria — Exception-Class Pattern Detection

| Test Case | Input | Expected Output | Result |
|-----------|-------|-----------------|--------|
| Single exception class | `"find NullPointerException in SUPPORT"` | JQL includes `text ~ "NullPointerException"` | _TBD_ |
| Multiple exception classes | `"OutOfMemoryError or StackOverflowError"` | Two `text ~` clauses OR-combined | _TBD_ |
| Plain keyword — no detection | `"connection refused"` | No `text ~` clause emitted; normal parse | _TBD_ |
| Mixed: class + keyword | `"NullPointerException in project SUPPORT"` | `text ~` clause + project clause | _TBD_ |

```bash
go test -v -run TestParseQueryExceptionDetection ./internal/ai/...
go test -race ./internal/ai/...
```
**Gate:** exception-class tokens produce `text ~` clauses; plain tokens unaffected.

---

## T5A-06 Acceptance Criteria — Stop-Word Audit

| Test Case | Input | Expected Output | Result |
|-----------|-------|-----------------|--------|
| `"at"` preserved | tokenise `"error at io.db.connect"` | Token `at` present in result | _TBD_ |
| `"io"` preserved | tokenise `"java.io.IOException"` | Tokens include `io` | _TBD_ |
| `"in"` preserved | tokenise `"error in module"` | Token `in` present | _TBD_ |
| Non-informative words still removed | tokenise `"the issue is a bug"` | `the`, `is`, `a` removed | _TBD_ |

```bash
go test -v -run TestTokenize ./internal/search/...
```
**Gate:** error-context tokens survive tokenisation; common stop-words still removed.

---

## T5B-01 Acceptance Criteria — `jira_find_similar_issues`

| Test Case | Input | Expected Output | Result |
|-----------|-------|-----------------|--------|
| By issue key — high similarity | Two issues with identical exception in description | Second issue in `"high"` band | _TBD_ |
| By issue key — no match | Seed issue has unique content | Empty result (no bands) | _TBD_ |
| By error snippet | `errorSnippet: "NullPointerException"` | Candidate issues returned in bands | _TBD_ |
| Seed issue excluded | `issueKey: "PROJ-1"` | PROJ-1 not in results | _TBD_ |
| No input provided | Both `issueKey` and `errorSnippet` empty | Validation error | _TBD_ |
| `suggestedLink` for high similarity | Score ≥ 0.8 | `"duplicateOf"` suggested | _TBD_ |
| `suggestedLink` for medium similarity | 0.5 ≤ score < 0.8 | `"relatesTo"` suggested | _TBD_ |

```bash
go test -v -run TestFindSimilarIssues ./internal/tools/...
go test -race ./internal/tools/...
go vet ./internal/tools/...
```
**Gate:** groups correctly partitioned; seed excluded; race detector clean.

---

## T5B-02 Acceptance Criteria — Component and Label Group-By

| Test Case | Input | Expected Output | Result |
|-----------|-------|-----------------|--------|
| `groupBy: "component"` | Issues with mixed components | Map keyed by component name | _TBD_ |
| `groupBy: "component"` — no component | Issue has no component | Grouped under `"none"` | _TBD_ |
| `groupBy: "label"` | Issues with mixed labels | Map keyed by label | _TBD_ |
| `groupBy: "label"` — no label | Issue has no labels | Grouped under `"unlabelled"` | _TBD_ |
| Validation: new values accepted | `groupBy: "component"` passed to validator | No error | _TBD_ |

```bash
go test -v -run TestGroupBy ./internal/tools/...
go test -race ./internal/tools/...
```
**Gate:** `component` and `label` produce correct group maps; unset field falls back gracefully.

---

## T5C-01 Acceptance Criteria — Support Built-In Templates

| Test Case | Scenario | Expected Outcome | Result |
|-----------|----------|------------------|--------|
| All 6 templates present | `GetBuiltInTemplates()` | Slice contains all 6 support entries | _TBD_ |
| All have `category: "support"` | Inspect returned structs | Every support template has `Category == "support"` | _TBD_ |
| All have `shared: true` | Inspect returned structs | Every support template has `Shared == true` | _TBD_ |
| `Issues by Error Message` template expands | Params: `errorMessage: "connection refused"` | JQL: `text ~ "connection refused" ORDER BY created DESC` | _TBD_ |
| `Issues by Exception Class` template expands | Params: `exceptionClass: "NullPointerException"` | Correct JQL with description and comment clauses | _TBD_ |
| `Issues by Affected Version` template expands | Params: `version: "2.5.0"` | JQL: `affectedVersion = "2.5.0" AND status != Done ORDER BY priority DESC` | _TBD_ |

```bash
go test -v -run TestBuiltInTemplates ./internal/search/...
go vet ./internal/search/...
```
**Gate:** 6 new templates present; all have `category == "support"`.

---

## T5C-02 Acceptance Criteria — `jira_error_pattern_report`

| Test Case | Input | Expected Output | Result |
|-----------|-------|-----------------|--------|
| Daily histogram | 5 issues over 3 days | 3 non-empty buckets | _TBD_ |
| Weekly histogram | Issues over 2 weeks | 2 non-empty buckets | _TBD_ |
| `firstSeen` and `lastSeen` accurate | Known create dates | Match earliest and latest issue | _TBD_ |
| `openCount` and `resolvedCount` accurate | 3 open, 2 resolved | Counts match | _TBD_ |
| Affected versions populated | Issues with `fixVersions` set | Version list returned | _TBD_ |
| No issues match JQL | Valid JQL, 0 results | Zero counts; no panic | _TBD_ |
| Invalid granularity | `granularity: "hourly"` | Validation error | _TBD_ |

```bash
go test -v -run TestErrorPatternReport ./internal/reports/...
go test -v -run TestErrorPatternReport ./internal/tools/...
go test -race ./internal/reports/... ./internal/tools/...
```
**Gate:** histogram correct; counts accurate; invalid inputs rejected.

---

## T5C-03 Acceptance Criteria — Tool Description Improvements

| Check | Expected Result | Result |
|-------|-----------------|--------|
| `jira_text_search` description mentions error-message search | `grep -i "error" description` | Mentioned | _TBD_ |
| `jira_text_search` description mentions `fuzzyMatch: false` for exact phrase | `grep -i "exact\|verbatim\|phrase"` | Mentioned | _TBD_ |
| `jira_advanced_search` description includes `~` operator example | `grep "~"` | Present | _TBD_ |
| Binary builds cleanly | `go build ./cmd/jira-mcp/...` | Exit 0 | _TBD_ |

```bash
go build ./cmd/jira-mcp/...
go vet ./internal/tools/...
```
**Gate:** binary builds; descriptions contain support-relevant examples.

---

## Phase 5 Exit Gates

```bash
go test -race ./...
go test -coverprofile=coverage.out ./internal/...
go tool cover -func=coverage.out | grep -E "internal/(jira|search|config|secrets|export)"
golangci-lint run ./...
go vet ./...
go build ./cmd/jira-mcp/...
```

| Gate | Required | Measured |
|------|----------|---------|
| `go test -race ./...` | All pass | _TBD_ |
| All Phase 4 coverage gates | Still ≥ 80% | _TBD_ |
| `golangci-lint run ./...` | 0 issues | _TBD_ |
| `go vet ./...` | 0 warnings | _TBD_ |
| `go build ./cmd/jira-mcp/...` | Success | _TBD_ |
| `jira_search_by_error` registered | Tool present in binary | _TBD_ |
| `jira_find_similar_issues` registered | Tool present in binary | _TBD_ |
| `jira_error_pattern_report` registered | Tool present in binary | _TBD_ |
| 6 support templates in `GetBuiltInTemplates()` | Count = 14 (8 existing + 6 new) | _TBD_ |
| ADF extraction fix | ADF description scores > 0 | _TBD_ |
| Verbatim mode active | `fuzzyMatch: false` emits quoted clause | _TBD_ |
| Default fields include comments | `SearchedIn` contains `"comments"` | _TBD_ |
| Phase 5 snapshot committed | `docs/phases/phase-05/` exists | _TBD_ |

---

## Phase 5 Merge Readiness Checklist

- [ ] `go test -race ./...` — all pass
- [ ] `golangci-lint run ./...` — 0 issues
- [ ] `go vet ./...` — 0 warnings
- [ ] `go build ./cmd/jira-mcp/...` — success
- [ ] All Phase 4 carry-forward coverage gates still ≥ 80%
- [ ] T5A-01: `jira_search_by_error` implemented, tested, registered
- [ ] T5A-02: Default search fields include `comments`
- [ ] T5A-03: Verbatim mode implemented and tested
- [ ] T5A-04: ADF description extraction fixed and tested
- [ ] T5A-05: Exception-class detection in `parse_jira_query` added
- [ ] T5A-06: Stop-word list audited; error-context tokens preserved
- [ ] T5B-01: `jira_find_similar_issues` implemented, tested, registered
- [ ] T5B-02: `component` and `label` group-by added to report tool
- [ ] T5C-01: 6 support templates in `GetBuiltInTemplates()`
- [ ] T5C-02: `jira_error_pattern_report` implemented, tested, registered
- [ ] T5C-03: Tool descriptions updated
- [ ] `docs/phases/phase-05/` snapshot created
- [ ] `docs/validation.md` Phase 5 results columns filled in
- [ ] `docs/plan.md` Phase 5 status updated to ✅ Complete
- [ ] `docs/tasks.md` all T5 tasks marked complete
- [ ] `docs/phases/README.md` Phase Status table updated
