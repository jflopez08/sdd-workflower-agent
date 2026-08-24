# Current Tasks - Jira MCP Server

**Current Phase:** Phase 3 / Workstream D: AI Agent Enhancements
**Last Update:** 2026-07-03
**Status:** 🚧 In Progress

> **Note:** Artifacts (final code, test results, benchmark data) will be delivered at workstream close.
> This file tracks task definitions and expected outcomes — not deliverable state.
>
> Previous workstreams: A ([snapshot](phases/phase-03/tasks-workstream-a.md)) · B ([snapshot](phases/phase-03/tasks-workstream-b.md)) · C ([snapshot](phases/phase-03/tasks-workstream-c.md))

---

## Phase 3 / Workstream D: AI Agent Enhancements

### Overview

This workstream enhances the Jira MCP server with AI-assisted capabilities: natural language
query parsing, intelligent issue categorization, auto-tagging and labeling, comment sentiment
analysis, and priority prediction. All AI/ML logic is **rule-based and heuristic** — no external
model dependencies are introduced. Features operate offline on issue data already retrieved from
Jira, keeping the architecture self-contained.

**Target version:** v1.11.0
**Depends on:** Phase 3 Workstreams A, B, and C (complete)

---

### Task Index

| ID | Title | Status | Depends On |
|----|-------|--------|------------|
| T3D-01 | Natural language query parsing | ✅ Complete | — |
| T3D-02 | Intelligent issue categorization | ✅ Complete | T3D-01 |
| T3D-03 | Auto-tagging and labeling | ✅ Complete | T3D-02 |
| T3D-04 | Sentiment analysis on comments | ✅ Complete | — |
| T3D-05 | Priority prediction | ✅ Complete | T3D-02, T3D-04 |
| T3D-06 | MCP tools for AI enhancements | ✅ Complete | T3D-01–T3D-05 |
| T3D-07 | Integration tests & end-to-end validation | ✅ Complete | T3D-01–T3D-06 |

---

### T3D-01 — Natural Language Query Parsing

**Goal:** Parse a free-text English query into a structured `ParsedQuery` that can be rendered as JQL, enabling AI agents to search Jira without knowing JQL syntax.

**Phase:** 3 / Workstream D
**Requirement refs:** Functional Goal 3 (Intelligent Search & Query)
**Dependencies:** None

**Expected changes:**
- `internal/ai/query_parser.go` — `ParsedQuery` struct + `ParseQuery(text string) ParsedQuery`
- `internal/ai/query_parser_test.go`

**Design:**
`ParseQuery` applies a token-based rule engine:
1. **Date extraction** — recognise tokens `today`, `yesterday`, `last week`, `last month`, `last N days`, absolute `YYYY-MM-DD`.
2. **Status extraction** — recognise tokens matching known Jira status names (configurable list): `open`, `closed`, `in progress`, `done`, `to do`, `in review`.
3. **Priority extraction** — `critical`, `high`, `medium`, `low`, `blocker`.
4. **Assignee extraction** — `assigned to <name>`, `assignee:<name>`, `me`.
5. **Project extraction** — `in <PROJECT>`, `project:<KEY>` (capitalised 2–10 char token treated as project key).
6. **Issue type extraction** — `bug`, `story`, `task`, `epic`, `sub-task`.
7. **Label extraction** — `label:<value>`, `tagged <value>`.
8. **Free-text remainder** — all unrecognised tokens joined as `TextQuery` for full-text search fallback.

`ParsedQuery` struct:
```go
type ParsedQuery struct {
    Statuses   []string
    Priorities []string
    Assignee   string
    ProjectKey string
    IssueTypes []string
    Labels     []string
    DateFrom   *time.Time
    DateTo     *time.Time
    TextQuery  string
}

func (p ParsedQuery) ToJQL() string // renders non-empty fields as JQL clauses ANDed together
```

**Steps:**
1. Create `internal/ai/` package.
2. Implement `ParsedQuery` struct and `ToJQL()` renderer.
3. Implement `ParseQuery(text string) ParsedQuery` — tokenise on whitespace/punctuation, apply extraction rules in order, remainder becomes `TextQuery`.
4. Implement `ToJQL()` — build clause slice; join with ` AND `; escape string values using `strings.ReplaceAll(v, `"`, `\\"`)`.
5. Write table-driven unit tests: pure status query, date range query, assignee + project, mixed multi-field, free text passthrough, empty input.

**Verification:**
```bash
go test -v -run TestParseQuery ./internal/ai/...
go vet ./internal/ai/...
```
Expected: all pass, zero vet warnings.

---

### T3D-02 — Intelligent Issue Categorization

**Goal:** Given a slice of `jira.Issue`, assign each issue a `Category` label (e.g. `Bug`, `Feature`, `Chore`, `Incident`, `Improvement`) based on heuristic rules applied to title, description, issue type, and labels.

**Phase:** 3 / Workstream D
**Requirement refs:** Functional Goal 3 (Intelligent Search & Query)
**Dependencies:** T3D-01

**Expected changes:**
- `internal/ai/categorizer.go` — `Category` type, `CategorizeIssue(issue jira.Issue) Category`, `CategorizeIssues(issues []jira.Issue) []CategorizedIssue`
- `internal/ai/categorizer_test.go`

**Design:**
Categories (ordered by specificity — first match wins):

| Category | Match conditions |
|----------|-----------------|
| `Incident` | IssueType is `Incident`; or title/desc contains `outage`, `incident`, `P0`, `sev0`, `severity 0` |
| `Bug` | IssueType is `Bug`; or title/desc contains `bug`, `crash`, `error`, `exception`, `nil pointer`, `panic`, `regression` |
| `Feature` | IssueType is `Story` or `Epic`; or title/desc starts with `[feature]`, `feat:`, `add`, `implement`, `new` |
| `Improvement` | IssueType is `Improvement`; or title/desc contains `improve`, `enhance`, `optimise`, `optimize`, `refactor` |
| `Chore` | IssueType is `Task` or `Sub-task`; or title/desc contains `update`, `upgrade`, `chore`, `dependency`, `docs`, `cleanup` |
| `Unknown` | Fallback when no rule matches |

`CategorizedIssue` struct:
```go
type CategorizedIssue struct {
    IssueKey string
    Category Category
    Reason   string // human-readable explanation of which rule matched
}
```

**Steps:**
1. Define `Category` string type with constants.
2. Implement `CategorizeIssue` — apply match rules in priority order; populate `Reason` with the matched rule name.
3. Implement `CategorizeIssues` — map over input slice.
4. All string comparisons case-insensitive; strip punctuation from title/description before matching.
5. Table-driven tests: one test case per category, fallback to `Unknown`, IssueType override wins over text match, mixed real-world title strings.

**Verification:**
```bash
go test -v -run TestCategorize ./internal/ai/...
go vet ./internal/ai/...
```
Expected: all pass, zero vet warnings.

---

### T3D-03 — Auto-Tagging and Labeling

**Goal:** Suggest a set of labels for a Jira issue based on its category, content analysis, and existing project labels, without writing back to Jira.

**Phase:** 3 / Workstream D
**Requirement refs:** Functional Goal 3 (Intelligent Search & Query)
**Dependencies:** T3D-02

**Expected changes:**
- `internal/ai/tagger.go` — `TagIssue(issue jira.Issue, category Category, existingLabels []string) []string`
- `internal/ai/tagger_test.go`

**Design:**
Tag suggestion rules (additive — all matching rules contribute):

| Rule | Tags added |
|------|-----------|
| Category = `Bug` | `bug`, `needs-triage` |
| Category = `Incident` | `incident`, `high-priority`, `needs-triage` |
| Category = `Feature` | `feature`, `needs-design` |
| Category = `Improvement` | `improvement` |
| Category = `Chore` | `chore` |
| Priority = `Critical` or `Blocker` | `high-priority` |
| Title/desc contains `security`, `CVE`, `vulnerability` | `security` |
| Title/desc contains `performance`, `latency`, `slow`, `timeout` | `performance` |
| Title/desc contains `api`, `endpoint`, `REST`, `gRPC` | `api` |
| Title/desc contains `test`, `coverage`, `flaky` | `testing` |

Final output: dedup against `existingLabels`; return only net-new tags (max 5 per call).

**Steps:**
1. Implement `TagIssue` — collect tags from all matching rules, dedup, subtract `existingLabels`, cap at 5.
2. Tag strings are lowercase, hyphen-separated.
3. Write table-driven tests: bug + critical → `bug,needs-triage,high-priority`; existing label not re-suggested; max-5 cap; empty input returns nil.

**Verification:**
```bash
go test -v -run TestTag ./internal/ai/...
go vet ./internal/ai/...
```
Expected: all pass, zero vet warnings.

---

### T3D-04 — Sentiment Analysis on Comments

**Goal:** Analyse a slice of Jira comment bodies and return a per-comment sentiment score and an aggregate sentiment summary for an issue.

**Phase:** 3 / Workstream D
**Requirement refs:** Functional Goal 2 (Service Desk Triage)
**Dependencies:** None

**Expected changes:**
- `internal/ai/sentiment.go` — `Sentiment` type, `AnalyseComment(body string) CommentSentiment`, `AnalyseComments(comments []jira.Comment) SentimentSummary`
- `internal/ai/sentiment_test.go`

**Design:**
Rule-based lexicon approach (no external model):

`Sentiment` enum: `Positive`, `Neutral`, `Negative`, `Urgent`.

Scoring per comment:
1. Strip HTML tags and Jira markup from `body`.
2. Count positive signal words: `thanks`, `great`, `works`, `resolved`, `perfect`, `appreciate`, `excellent`.
3. Count negative signal words: `broken`, `failing`, `error`, `wrong`, `not working`, `frustrated`, `blocked`, `issue`, `problem`, `bug`.
4. Count urgency signals: `urgent`, `ASAP`, `critical`, `blocker`, `P0`, `emergency`, `immediately`.
5. Assign: if urgency ≥ 1 → `Urgent`; else if negative > positive → `Negative`; else if positive > 0 → `Positive`; else → `Neutral`.

```go
type CommentSentiment struct {
    CommentID string
    Author    string
    Sentiment Sentiment
    Score     int    // net: positive_count - negative_count
    Flags     []string // matched signal words
}

type SentimentSummary struct {
    IssueKey        string
    Comments        []CommentSentiment
    Dominant        Sentiment  // most frequent across comments
    UrgentCount     int
    NegativeCount   int
    PositiveCount   int
    NeutralCount    int
}
```

**Steps:**
1. Implement `stripMarkup(body string) string` — remove `{code}...{code}`, `{quote}...{quote}`, HTML tags with a simple regex; lower-case result.
2. Implement `AnalyseComment` — apply scoring rules; populate `Flags` with matched words.
3. Implement `AnalyseComments` — map over comments, build `SentimentSummary`; `Dominant` is the sentiment with the highest count (tie-break: `Urgent > Negative > Positive > Neutral`).
4. Table-driven tests: urgent signal → `Urgent`, all neutral → `Neutral`, mixed → correct dominant, empty body → `Neutral`, HTML stripped before analysis.

**Verification:**
```bash
go test -v -run TestSentiment ./internal/ai/...
go vet ./internal/ai/...
```
Expected: all pass, zero vet warnings.

---

### T3D-05 — Priority Prediction

**Goal:** Given a `jira.Issue`, predict a recommended priority level (`Critical`, `High`, `Medium`, `Low`) using a multi-signal scoring model combining categorization output, sentiment, content signals, and existing metadata.

**Phase:** 3 / Workstream D
**Requirement refs:** Functional Goal 2 (Service Desk Triage), Functional Goal 3 (Intelligent Search & Query)
**Dependencies:** T3D-02, T3D-04

**Expected changes:**
- `internal/ai/predictor.go` — `PriorityPrediction` struct, `PredictPriority(issue jira.Issue, cat Category, sentiment SentimentSummary) PriorityPrediction`
- `internal/ai/predictor_test.go`

**Design:**
Additive integer scoring model (higher score = higher priority):

| Signal | Score |
|--------|-------|
| Category = `Incident` | +40 |
| Category = `Bug` | +20 |
| Category = `Feature` | +5 |
| Dominant sentiment = `Urgent` | +30 |
| Dominant sentiment = `Negative` | +15 |
| Existing priority = `Critical` or `Blocker` | +25 |
| Existing priority = `High` | +15 |
| Title/desc contains security signals (`CVE`, `vulnerability`, `exploit`, `injection`) | +20 |
| Title/desc contains performance signals (`latency`, `timeout`, `OOM`, `memory leak`) | +10 |
| Comment count ≥ 10 | +10 (high engagement) |
| Comment count ≥ 5 | +5 |
| Urgent comment count ≥ 2 | +15 |
| Age > 30 days without resolution | +10 |

Score → Priority:
- ≥ 70 → `Critical`
- ≥ 45 → `High`
- ≥ 20 → `Medium`
- < 20 → `Low`

```go
type PriorityPrediction struct {
    IssueKey          string
    PredictedPriority string
    Score             int
    Signals           []string // human-readable list of matched signals and their points
    Confidence        string   // "high" (score > 2× threshold), "medium", "low"
}
```

Confidence: high if score ≥ 2× the boundary for the predicted level; medium if ≥ 1.25×; low otherwise.

**Steps:**
1. Implement scoring in `PredictPriority` — collect matched signals with point values into `Signals` slice.
2. Derive `Confidence` after score→priority mapping.
3. Age calculation: `time.Since(issue.Fields.Created)`.
4. Table-driven tests: incident + urgent → `Critical`; low-signal → `Low`; boundary score lands in correct band; confidence tiers; zero signals → `Low` with `low` confidence.

**Verification:**
```bash
go test -v -run TestPredict ./internal/ai/...
go vet ./internal/ai/...
```
Expected: all pass, zero vet warnings.

---

### T3D-06 — MCP Tools for AI Enhancements

**Goal:** Expose Workstream D capabilities through six MCP tools so AI agents can invoke natural language search, categorization, tagging, sentiment analysis, and priority prediction via the MCP protocol.

**Phase:** 3 / Workstream D
**Requirement refs:** Functional Goal 1 (API Coverage), Functional Goal 3 (Intelligent Search & Query)
**Dependencies:** T3D-01–T3D-05

**Expected changes:**
- `internal/tools/jira_ai.go` — `RegisterAITools`
- `internal/tools/jira_ai_test.go`
- `cmd/jira-mcp/main.go` — call `RegisterAITools`

**Tools to register:**

#### `parse_jira_query`
- **Input:** `query` (string, required) — natural language query.
- **Action:** Call `ai.ParseQuery(query)`; if `TextQuery` non-empty, also call `jira.SearchIssues(parsed.ToJQL() + " text ~ \"<TextQuery>\"")`.
- **Output:** `{"jql": "<rendered JQL>", "parsed": { ...ParsedQuery fields }, "issue_count": N}`.

#### `categorize_jira_issues`
- **Input:** `jql` (string, required), `max_results` (int, optional, default 50, max 200).
- **Action:** Fetch issues with `jira.SearchIssues(jql, max_results)`; call `ai.CategorizeIssues(issues)`.
- **Output:** `{"total": N, "categories": {"Bug": N, ...}, "issues": [{"key": "...", "category": "...", "reason": "..."}]}`.

#### `suggest_issue_labels`
- **Input:** `issue_key` (string, required).
- **Action:** Fetch issue with `jira.GetIssue(key)`; categorize; call `ai.TagIssue(issue, category, issue.Fields.Labels)`.
- **Output:** `{"issue_key": "...", "existing_labels": [...], "suggested_labels": [...], "category": "..."}`.

#### `analyse_issue_sentiment`
- **Input:** `issue_key` (string, required).
- **Action:** Fetch issue + comments; call `ai.AnalyseComments(comments)`.
- **Output:** `{"issue_key": "...", "dominant": "...", "urgent_count": N, "negative_count": N, "positive_count": N, "neutral_count": N, "comments": [...CommentSentiment]}`.

#### `predict_issue_priority`
- **Input:** `issue_key` (string, required).
- **Action:** Fetch issue + comments; categorize; analyse sentiment; call `ai.PredictPriority(issue, cat, summary)`.
- **Output:** `{"issue_key": "...", "current_priority": "...", "predicted_priority": "...", "score": N, "confidence": "...", "signals": [...]}`.

#### `bulk_ai_triage`
- **Input:** `jql` (string, required), `max_results` (int, optional, default 25, max 100).
- **Action:** Fetch issues; for each: categorize + predict priority (comments fetched only if `comment_count > 0`). Return sorted by predicted score descending.
- **Output:** `{"total": N, "issues": [{"key": "...", "summary": "...", "category": "...", "predicted_priority": "...", "score": N, "confidence": "..."}]}`.

**Implementation rules (same as `jira_analytics.go` pattern):**
- Typed input struct per tool with `json` + `jsonschema` tags.
- `security.SanitizeUserInput` on all user string inputs before any use.
- `validation.*` helpers for required-field and range checks.
- `logger.WithOperation("tool_name").Info(...)` at entry and exit.
- Record Prometheus metrics via `metrics.RecordAIToolCall(toolName)` (added in this task).

**Steps:**
1. Add `RecordAIToolCall(toolName string)` to `internal/metrics/metrics.go` — new counter `jira_ai_tool_calls_total{tool}`.
2. Implement all 6 tool handlers in `internal/tools/jira_ai.go`.
3. Register with `RegisterAITools(server *mcp.Server, c *jira.Client, logger *logging.Logger)`.
4. Add call to `RegisterAITools` in `cmd/jira-mcp/main.go`.
5. Write table-driven unit tests for each tool handler using `testutil.NewMockServer()`.
6. Test: valid input → correct output shape; empty JQL result → graceful empty response; missing required field → validation error returned; sanitize called on `query`/`jql`/`issue_key`.

**Verification:**
```bash
go test -v -run TestAITool ./internal/tools/...
go vet ./internal/tools/...
go build ./cmd/jira-mcp/...
```
Expected: all pass, binary builds cleanly, zero vet warnings.

---

### T3D-07 — Integration Tests & End-to-End Validation

**Goal:** Verify all Workstream D features end-to-end and confirm all exit criteria are met.

**Phase:** 3 / Workstream D
**Dependencies:** T3D-01–T3D-06

**Expected changes:**
- `test/integration/ai_triage_test.go`
- `docs/phases/phase-03/notes-workstream-d.md` (post-execution)

**Steps:**
1. Write `TestParseQueryToJQL` — parse representative natural language queries and assert the rendered JQL contains the expected clauses.
2. Write `TestCategorizeRoundTrip` — feed mock issues covering each category; assert categories + reasons are correct.
3. Write `TestSentimentPipeline` — construct mock comment payloads covering each sentiment; assert `AnalyseComments` dominant is correct.
4. Write `TestPriorityPredictionScoring` — construct issues that should land in each priority band; assert `PredictPriority` score and tier are correct.
5. Write `TestBulkAITriageTool` — use `testutil.NewMockServer()` to serve a JQL search result; call `bulk_ai_triage` tool handler; assert output is sorted by score descending, all fields present.
6. Run full test suite with race detector.
7. Run `go vet ./...` — confirm zero warnings.
8. Run coverage — confirm `internal/ai` ≥ 80%.
9. Confirm all carry-forward baselines still green (see `docs/validation.md` baseline table).
10. Write `docs/phases/phase-03/notes-workstream-d.md` capturing deviations, lessons learned, follow-ups.

**Verification:**
```bash
go test -race ./...
go test -coverprofile=coverage.out ./internal/...
go tool cover -func=coverage.out
go vet ./...
```
Expected: all pass; `internal/ai` ≥ 80%; all carry-forward packages still at or above their baseline coverage.

---

## Maintenance Tasks (Ongoing)

| ID | Title | Status |
|----|-------|--------|
| M-01 | Monitor Production Performance | 🔄 Ongoing |
| M-02 | Dependency Updates | 🔄 Ongoing |
| M-03 | Documentation Maintenance | 🔄 Ongoing |
