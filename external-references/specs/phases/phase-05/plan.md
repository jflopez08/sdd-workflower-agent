# Phase 5 Plan Snapshot — Support Engineer Experience

> **Snapshot type:** Pre-execution freeze  
> **Snapshotted from:** `docs/plan.md` (Phase 5 section) on 2026-07-28  
> **Status at snapshot:** 🔲 Planned — execution not yet started  
> **Full living roadmap:** [`docs/plan.md`](../../plan.md)

---

## Phase 5: Support Engineer Experience

**Status:** 🔲 Planned  
**Version:** v1.14.0 – v1.16.0 (target)  
**Depends on:** Phase 4 complete (v1.13.0)

### Motivation

The MCP server is used by Support Engineers whose primary workflow is finding existing Jira
issues based on error messages, exception class names, and stack-trace fragments. A gap
analysis (2026-07-27) identified that none of the current tools were designed for this
pattern:

- `jira_text_search` tokenises input, destroying fully-qualified exception class names
- Default search fields exclude comments, where stack traces most commonly appear
- Built-in templates are all agile/developer-oriented with no support-triage templates
- No tool surfaces duplicate or similar issues for a given error
- No error-pattern frequency or recurrence report exists

Phase 5 addresses these gaps in three workstreams.

### Objectives

1. Make error-message and stack-trace search accurate and frictionless
2. Surface duplicate/similar issues automatically during triage
3. Provide support-oriented built-in templates, reports, and query improvements
4. Fix existing defects in the full-text engine that affect support workflows

### Deliverables

#### Workstream A — Error-String Search & Engine Fixes (v1.14.0)

- [ ] **New tool: `jira_search_by_error`** — dedicated error/exception search tool
  - Inputs: `errorMessage` (string), `exceptionClass` (string), `stackTraceFragment` (string), `project` (string, optional), `component` (string, optional), `maxResults` (int, optional)
  - Executes quoted-phrase JQL (`text ~ "exact phrase"`) against description and comment fields — no tokenisation
  - Returns issues ranked by match density and recency
  - Security: inputs sanitised with `security.SanitizeUserInput` before JQL insertion; quoted phrases prevent JQL injection
- [ ] **Fix `jira_text_search` default search fields** — change default from `[summary, description]` to `[summary, description, comments]` in `getSearchableFields()` (`internal/search/fulltext.go`)
- [ ] **Add verbatim/phrase-match mode to `jira_text_search`** — when `fuzzyMatch: false`, bypass tokeniser and use a quoted JQL phrase instead of individual token clauses
- [ ] **Fix ADF description extraction** — `scoreIssue` in `internal/search/fulltext.go` silently returns `""` for ADF-format descriptions (the `.(string)` assertion fails on a `map[string]any` ADF tree); add an ADF-to-plain-text converter or fall back to Jira's full-text index for description matching
- [ ] **Enrich `parse_jira_query` with exception-class pattern detection** — add a pre-processing pass to `internal/ai/query_parser.go` that detects exception/error class patterns (`[A-Z][a-zA-Z]+Exception`, `[A-Z][a-zA-Z]+Error`) and routes them to a `text ~` JQL clause
- [ ] **Stop-word list audit** — tokens `io`, `db`, `no`, `at`, `in` appear in common error strings; audit `buildStopWords()` in `internal/search/fulltext.go` and remove tokens that are meaningful in technical error context

#### Workstream B — Duplicate Detection & Similarity (v1.15.0)

- [ ] **New tool: `jira_find_similar_issues`** — duplicate and similarity detection
  - Inputs: `issueKey` (string, optional — reference issue) or `errorSnippet` (string, optional — free-text), `project` (string, optional), `maxResults` (int, optional)
  - At least one of `issueKey` or `errorSnippet` must be provided
  - Computes similarity across: shared exception class tokens, shared component/label, overlapping description token set
  - Returns issues grouped by similarity band (high / medium / low) with a `similarityScore` and suggested link type (`duplicateOf` / `relatesTo`)
  - Implementation: fetch candidate issues via `jira_search_by_error`, score pairwise similarity using existing `FuzzyMatcher`
- [ ] **Add `component` and `label` group-by to `jira_generate_report`** — add `component` and `label` to the `groupBy` switch in `internal/tools/jira_export.go` and `internal/reports/`; these are the natural support triage axes

#### Workstream C — Support Templates, Reports & UX (v1.16.0)

- [ ] **Add support-oriented built-in templates** — add to `GetBuiltInTemplates()` in `internal/search/templates.go`:
  - *Issues by Error Message* — `text ~ "{{errorMessage}}" ORDER BY created DESC`
  - *Issues by Exception Class* — `(description ~ "{{exceptionClass}}" OR comment ~ "{{exceptionClass}}") ORDER BY updated DESC`
  - *Open Issues by Component and Priority* — `component = "{{component}}" AND priority IN (High, Highest) AND status != Done ORDER BY priority DESC`
  - *Issues by Affected Version* — `affectedVersion = "{{version}}" AND status != Done ORDER BY priority DESC`
  - *Customer-Reported Issues (Last N Days)* — `reporter = "{{reporter}}" AND created >= -{{days}}d ORDER BY created DESC`
  - *Unresolved Critical Issues by Label* — `labels = "{{label}}" AND priority = Critical AND resolution = Unresolved ORDER BY created ASC`
- [ ] **New tool: `jira_error_pattern_report`** — error-pattern frequency and recurrence analysis
  - Inputs: `jql` (string, base query scoping the error set), `granularity` (daily/weekly/monthly), `startDate` (optional), `endDate` (optional)
  - Output: frequency histogram (new vs reopened per period), first-seen date, last-seen date, total count, affected versions (if field present), open vs resolved split
  - Implementation: extends `reports.ComputeTrend` with reopened-issue tracking and version aggregation
- [ ] **Improve tool descriptions for support discoverability** — update `jira_advanced_search` and `jira_text_search` descriptions to include error-message search examples and guidance on the `~` (contains) operator

### Non-Goals for Phase 5

- No changes to the Jira Service Management (JSM) tools
- No new authentication mechanisms
- No UI dashboard — all output is structured JSON for MCP consumption
- No real-time error alerting (already covered by Phase 3 Workstream C event bus)

### Dependencies

- Phase 4 complete (v1.13.0) — coverage gates must be green before new feature work
- `internal/search/fulltext.go` ADF fix (Workstream A) must land before `jira_find_similar_issues` can rely on description scoring
- `jira_search_by_error` (Workstream A) is a prerequisite for `jira_find_similar_issues` (Workstream B)

### Exit Criteria

- `jira_search_by_error` registered in `cmd/jira-mcp/main.go` and exercised by unit tests
- `jira_find_similar_issues` registered and tested; similarity grouping verified by table-driven test
- `jira_error_pattern_report` registered and tested; histogram output verified
- All 6 new built-in templates present in `GetBuiltInTemplates()` and covered by tests
- ADF extraction fix verified: issue with ADF description containing a known token returns non-zero relevance score
- Verbatim mode in `jira_text_search` verified: `fuzzyMatch: false` uses quoted JQL clause
- Default fields include `comments`: confirmed by unit test
- `go test -race ./...` — all pass
- `golangci-lint run ./...` — 0 issues
- `go build ./cmd/jira-mcp/...` — success
- All carry-forward baselines from Phase 4 still green
- Phase 5 snapshot committed to `docs/phases/phase-05/`
