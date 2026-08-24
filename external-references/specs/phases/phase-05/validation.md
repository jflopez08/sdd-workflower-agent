# Validation — Phase 5: Support Engineer Experience

**Phase:** 5 — Support Engineer Experience
**Status:** 📋 Active — Phase 4 complete, Phase 5 execution ready to begin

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
| Inner quote in errorMessage | `errorMessage: 'error "fatal" crash'` | JQL clause: `` text ~ "error \"fatal\" crash" `` — one backslash per inner quote, no double-escape | _TBD_ |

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
| `fuzzyMatch: false` emits quoted clause | `query: "java.lang.NullPointerException", fuzzyMatch: false` | Single `text ~ "java.lang.NullPointerException"` JQL clause; JQL must start with `text ~` (assert it does **not** start with `summary ~` or `description ~`) | _TBD_ |
| Inner double-quotes escaped | `query: 'error "fatal"', fuzzyMatch: false` | Inner quotes escaped in JQL string | _TBD_ |
| `fuzzyMatch: true` still tokenises | `query: "null pointer", fuzzyMatch: true` | Multiple token clauses as before | _TBD_ |
| Empty query verbatim | `query: "", fuzzyMatch: false` | Validation error; error message is **identical** to the non-verbatim empty-query error (same guard fires, not a new branch error) | _TBD_ |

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
| ADF description via `FieldAll` path | Issue with ADF description + no comments; search uses `FieldAll` | Non-zero relevance score — both `FieldDescription` and `FieldAll` code paths verified independently | _TBD_ |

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
| Duplicate exception class in input | `"NullPointerException caused NullPointerException"` | `ExceptionClasses` contains exactly one entry; `ToJQL()` emits exactly one `text ~` clause | _TBD_ |

```bash
go test -v -run TestParseQueryExceptionDetection ./internal/ai/...
go test -race ./internal/ai/...
```
**Gate:** exception-class tokens produce `text ~` clauses; plain tokens unaffected.

---

## T5A-06 Acceptance Criteria — Stop-Word Audit

| Test Case | Input | Expected Output | Result |
|-----------|-------|-----------------|--------|
| `"at"` preserved — stop-word check | tokenise `"error at com.example.Foo"` (no `io`/`db`) | Token `at` present in result | _TBD_ |
| Dot-split tokenisation | tokenise `"io.db.connect"` | Tokens include both `io` and `db` | _TBD_ |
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
| Jaccard boundary — high band | Two issues whose token sets share exactly 4 of 5 tokens (Jaccard = 0.80) | Issue placed in `"high"` band | _TBD_ |
| Jaccard boundary — medium band | Two issues whose token sets share exactly 4 of 6 tokens (Jaccard ≈ 0.667) | Issue placed in `"medium"` band | _TBD_ |
| `issueKey` not found | `issueKey` returns 0 issues from SearchJQL | Handler returns a clear `"issue not found"` error, not a JQL validation error | _TBD_ |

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
| Invalid `groupBy` to handler | Invalid value (e.g. `groupBy: "freeform"`) passed to `jira_generate_report` handler | Validation error returned (full round-trip through handler, not just the unit validator) | _TBD_ |
| Multi-value label bucketing | Issue with two labels (e.g. `["payments", "auth"]`) grouped by `label` | Issue appears only under first label (`"payments"`); absent from `"auth"` group | _TBD_ |

```bash
go test -v -run TestGroupBy ./internal/tools/...
go test -v -run TestGroupBy ./internal/validation/...
go test -race ./internal/tools/... ./internal/validation/...
```
**Gate:** `component` and `label` produce correct group maps; unset field falls back gracefully; validator accepts new values.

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
| Pre-existing template names present | `GetBuiltInTemplates()` | Slice contains `"Recently Updated Issues"` and at least the original 10 template names (verifies no accidental deletion despite correct total count) | _TBD_ |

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
| Affected versions populated | Issues with `versions` set | Version list returned | _TBD_ |
| No issues match JQL | Valid JQL, 0 results | Zero counts; no panic | _TBD_ |
| Invalid granularity | `granularity: "hourly"` | Validation error | _TBD_ |
| `endDate` before `startDate` | `startDate: "2026-08-01", endDate: "2026-07-01"` | `validation.ValidationError` returned before any JQL call is made | _TBD_ |
| Null `resolutiondate` | Issue with `"resolutiondate": null` (unresolved Jira Cloud issue) | Counted as open; no panic (comma-ok pattern used) | _TBD_ |
| `fixVersions` excluded from `AffectedVersions` | Issue has both `versions: [{name:"1.0"}]` and `fixVersions: [{name:"2.0"}]` | `AffectedVersions` contains `"1.0"` only; `"2.0"` not present | _TBD_ |
| `AffectedVersions` sort order | Issues whose version names arrive in non-alphabetical order (e.g. `["v2.0","v1.0","v1.5"]`) | `AffectedVersions` returned as `["v1.0","v1.5","v2.0"]` (ascending); sort must hold independently of deduplication | _TBD_ |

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
| 6 support templates in `GetBuiltInTemplates()` | Count = 16 (10 existing + 6 new) | _TBD_ |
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
