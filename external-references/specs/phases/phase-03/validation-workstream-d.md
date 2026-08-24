# Validation — Phase 3 / Workstream D: AI Agent Enhancements

**Current Phase:** Phase 3 / Workstream D: AI Agent Enhancements
**Created:** 2026-07-03
**Status:** 📋 Acceptance criteria defined — awaiting execution

> **Note:** Actual results (pass/fail, coverage numbers, benchmark output) will be recorded here at workstream close.
> All criteria below are **pre-defined acceptance gates**, not post-hoc observations.
>
> Previous workstream validation: A ([snapshot](phases/phase-03/validation-workstream-a.md)) · B ([snapshot](phases/phase-03/validation-workstream-b.md)) · C ([snapshot](phases/phase-03/validation-workstream-c.md))

---

## Carry-Forward Baseline (from Workstreams A + B + C)

The following production health gates must remain green throughout Workstream D execution.
Any regression is a blocking defect.

| Category | Gate | Baseline |
|----------|------|----------|
| Full test suite | `go test -race ./...` — all pass | ✅ Pass (2026-07-03) |
| Core coverage — `internal/webhook` | ≥ 80% | 87.1% |
| Core coverage — `internal/eventbus` | ≥ 80% | 89.2% |
| Core coverage — `internal/sse` | ≥ 80% | 83.0% |
| Core coverage — `internal/search` | ≥ 80% | 82.4% |
| Core coverage — `internal/jira` | ≥ 80% | 82.8% |
| Core coverage — `internal/reports` | ≥ 80% | 88.1% |
| golangci-lint | 0 issues | ✅ Pass (2026-07-03) |
| go vet | 0 warnings | ✅ Pass (2026-07-03) |
| Binary build | `go build ./cmd/jira-mcp/...` — success | ✅ Pass (2026-07-03) |
| Health endpoint | `/health/ready` 200 OK | ✅ Pass (2026-07-03) |
| SSE endpoint | `/events/stream` returns `text/event-stream` | ✅ Pass (2026-07-03) |
| Webhook receiver | `/webhooks/jira` accepts signed POST → 202 | ✅ Pass (2026-07-03) |

---

## Workstream D Acceptance Criteria

### T3D-01 — Natural Language Query Parsing

| Test Case | Input | Expected Output | Result |
|-----------|-------|-----------------|--------|
| Status-only query | `"show me open bugs"` | JQL contains `status = "open"` | _TBD_ |
| Date range query | `"issues from last week"` | JQL contains `created >= "-7d"` | _TBD_ |
| Assignee + project | `"tasks assigned to me in PROJ"` | JQL contains `assignee = currentUser() AND project = "PROJ"` | _TBD_ |
| Mixed multi-field | `"high priority bugs in progress in ABC"` | JQL contains all three clauses | _TBD_ |
| Free text passthrough | `"login page broken after deploy"` | `TextQuery = "login page broken after deploy"`; JQL renders text clause | _TBD_ |
| Empty input | `""` | `ParsedQuery{}` with all zero values; `ToJQL()` returns `""` | _TBD_ |
| Priority keyword | `"critical issues"` | JQL contains `priority = "Critical"` | _TBD_ |
| Label extraction | `"label:security open"` | JQL contains `labels = "security"` | _TBD_ |

```bash
go test -v -run TestParseQuery ./internal/ai/...
go vet ./internal/ai/...
```

---

### T3D-02 — Intelligent Issue Categorization

| Test Case | Issue Setup | Expected Category | Reason Contains | Result |
|-----------|-------------|-------------------|-----------------|--------|
| Incident by type | `IssueType = "Incident"` | `Incident` | `"IssueType:Incident"` | _TBD_ |
| Bug by text | Title: `"NPE in login handler"` | `Bug` | `"text:exception"` or `"text:error"` | _TBD_ |
| Feature by type | `IssueType = "Story"` | `Feature` | `"IssueType:Story"` | _TBD_ |
| Improvement by text | Title: `"Optimize DB queries"` | `Improvement` | `"text:optimize"` | _TBD_ |
| Chore by type | `IssueType = "Task"` | `Chore` | `"IssueType:Task"` | _TBD_ |
| Unknown fallback | Title: `"Quarterly review"` | `Unknown` | any | _TBD_ |
| IssueType wins over text | `IssueType = "Bug"`, title mentions `"new feature"` | `Bug` | `"IssueType:Bug"` | _TBD_ |
| Outage title | Title: `"Production outage P0"` | `Incident` | `"text:outage"` or `"text:P0"` | _TBD_ |

```bash
go test -v -run TestCategorize ./internal/ai/...
go vet ./internal/ai/...
```

---

### T3D-03 — Auto-Tagging and Labeling

| Test Case | Issue Setup | Existing Labels | Expected New Tags | Result |
|-----------|-------------|-----------------|-------------------|--------|
| Bug + critical priority | `Category=Bug, Priority=Critical` | `[]` | `[bug, needs-triage, high-priority]` | _TBD_ |
| Incident | `Category=Incident` | `[]` | `[incident, high-priority, needs-triage]` | _TBD_ |
| Feature | `Category=Feature` | `[]` | `[feature, needs-design]` | _TBD_ |
| Security signal in title | Title: `"CVE-2025-1234"` | `[]` | includes `security` | _TBD_ |
| Dedup against existing | `Category=Bug` | `[bug]` | does NOT include `bug` again | _TBD_ |
| Max 5 cap | Many signals | `[]` | len(result) ≤ 5 | _TBD_ |
| Empty issue, no signals | Title: `""`, `Category=Unknown` | `[]` | `nil` or `[]` | _TBD_ |

```bash
go test -v -run TestTag ./internal/ai/...
go vet ./internal/ai/...
```

---

### T3D-04 — Sentiment Analysis on Comments

| Test Case | Comment Body | Expected Sentiment | Dominant (multi) | Result |
|-----------|-------------|-------------------|------------------|--------|
| Urgency signal | `"This is ASAP, blocker for release"` | `Urgent` | — | _TBD_ |
| Positive | `"Thanks, this works perfectly now"` | `Positive` | — | _TBD_ |
| Negative | `"Still broken, error every time"` | `Negative` | — | _TBD_ |
| Neutral | `"Updated the ticket description"` | `Neutral` | — | _TBD_ |
| Mixed comments | 2 Negative + 1 Positive | — | `Negative` | _TBD_ |
| Empty body | `""` | `Neutral` | — | _TBD_ |
| HTML stripped | `"<b>broken</b> error"` | `Negative` | — | _TBD_ |
| Jira markup stripped | `"{code}error{code} thanks"` | Body without code block yields `Positive` or `Neutral` | — | _TBD_ |
| Urgency tie-break | 1 Urgent + 2 Negative | — | `Urgent` | _TBD_ |

```bash
go test -v -run TestSentiment ./internal/ai/...
go vet ./internal/ai/...
```

---

### T3D-05 — Priority Prediction

| Test Case | Signals Present | Expected Priority | Expected Confidence | Result |
|-----------|-----------------|-------------------|---------------------|--------|
| Incident + urgent sentiment | `+40 +30 = 70` | `Critical` | `high` (140 ≥ 2×70) | _TBD_ |
| Bug + negative | `+20 +15 = 35` | `Medium` (≥20) | `medium` | _TBD_ |
| Feature only | `+5` | `Low` (<20) | `low` | _TBD_ |
| Bug + existing Critical | `+20 +25 = 45` | `High` | any | _TBD_ |
| Security signal | includes `+20` | raises band vs no signal | — | _TBD_ |
| Age > 30 days | `+10` applied | band shifted correctly | — | _TBD_ |
| Engagement ≥ 10 comments | `+10` applied | score increases | — | _TBD_ |
| Zero signals | `0` | `Low` | `low` | _TBD_ |
| Boundary: score = 70 | `= 70` | `Critical` | any | _TBD_ |
| Boundary: score = 19 | `= 19` | `Low` | any | _TBD_ |

```bash
go test -v -run TestPredict ./internal/ai/...
go vet ./internal/ai/...
```

---

### T3D-06 — MCP Tools for AI Enhancements

| Tool | Test Case | Expected Outcome | Result |
|------|-----------|------------------|--------|
| `parse_jira_query` | Valid natural language input | Returns `jql`, `parsed` fields, `issue_count` | _TBD_ |
| `parse_jira_query` | Missing `query` field | Validation error returned | _TBD_ |
| `categorize_jira_issues` | Valid JQL, mock returns 3 issues | `categories` map populated, `total = 3` | _TBD_ |
| `categorize_jira_issues` | JQL returns 0 issues | `{"total": 0, "categories": {}, "issues": []}` | _TBD_ |
| `categorize_jira_issues` | `max_results = 300` (over limit) | Validation error | _TBD_ |
| `suggest_issue_labels` | Valid issue key | Returns `suggested_labels`, `existing_labels`, `category` | _TBD_ |
| `suggest_issue_labels` | Missing `issue_key` | Validation error | _TBD_ |
| `analyse_issue_sentiment` | Issue with 3 comments | Returns correct `dominant` and counts | _TBD_ |
| `analyse_issue_sentiment` | Issue with 0 comments | Returns neutral summary | _TBD_ |
| `predict_issue_priority` | Valid issue key | Returns `predicted_priority`, `score`, `confidence`, `signals` | _TBD_ |
| `bulk_ai_triage` | Valid JQL, 5 mock issues | Results sorted by score descending | _TBD_ |
| `bulk_ai_triage` | `max_results = 150` (over limit) | Validation error | _TBD_ |
| All tools | `security.SanitizeUserInput` called on string inputs | Confirmed in code review | _TBD_ |
| All tools | `logger.WithOperation` called | Confirmed in code review | _TBD_ |
| Prometheus | `jira_ai_tool_calls_total` increments | Counter confirms each tool call | _TBD_ |

```bash
go test -v -run TestAITool ./internal/tools/...
go vet ./internal/tools/...
go build ./cmd/jira-mcp/...
```

---

### T3D-07 — Integration Tests & End-to-End Validation

| Test | What It Validates | Result |
|------|-------------------|--------|
| `TestParseQueryToJQL` | NL queries render correct JQL clauses | _TBD_ |
| `TestCategorizeRoundTrip` | All 5 categories + `Unknown` assigned correctly | _TBD_ |
| `TestSentimentPipeline` | All 4 sentiments classified; dominant correctly computed | _TBD_ |
| `TestPriorityPredictionScoring` | Each priority band reachable; boundary values correct | _TBD_ |
| `TestBulkAITriageTool` | End-to-end tool call returns sorted triage list; all required fields present | _TBD_ |
| `go test -race ./...` | No data races in any package | _TBD_ |
| `go vet ./...` | Zero warnings | _TBD_ |
| Coverage: `internal/ai` | ≥ 80% | _TBD_ |

```bash
go test -race ./...
go test -coverprofile=coverage.out ./internal/...
go tool cover -func=coverage.out
go vet ./...
```

---

## New Package Coverage Gates

| Package | Required | Measured At Close |
|---------|----------|-------------------|
| `internal/ai` | ≥ 80% | _TBD_ |
| `internal/tools` (AI tool handlers) | ≥ 80% | _TBD_ |

---

## Non-Functional Gates

### Security

| Check | Expected Result |
|-------|----------------|
| No secrets or PII logged | Confirmed by `grep` over log output |
| `security.SanitizeUserInput` called on all tool string inputs | Confirmed in code review |
| No external model API calls; all processing offline | Confirmed in code review |

### Reliability

| Check | Expected Result |
|-------|----------------|
| All carry-forward baselines still green | `go test -race ./...` passes |
| `internal/ai` functions handle empty/nil input without panic | Unit tests confirm |

### Backwards Compatibility

| Check | Expected Result |
|-------|----------------|
| Existing 70+ Jira tools unaffected | `go test ./internal/tools/...` passes |
| Existing real-time tools unaffected | `go test -run TestRealtimeTool ./internal/tools/...` passes |
| `/metrics` existing families still present | `grep jira_webhook_events_total\|jira_sse_connections_active` in `/metrics` returns results |
| New `jira_ai_tool_calls_total` metric registered | `grep jira_ai_tool_calls_total /metrics` returns result |

---

## Merge Readiness Checklist

Complete before closing Workstream D:

- [ ] `go test -race ./...` — all pass
- [ ] `golangci-lint run ./...` — 0 issues
- [ ] `go vet ./...` — 0 warnings
- [ ] `go build ./cmd/jira-mcp/...` — success
- [ ] `internal/ai` ≥ 80% coverage
- [ ] All carry-forward baselines still green
- [ ] No secrets or PII in log output
- [ ] No external model/API calls in `internal/ai`
- [ ] `docs/phases/phase-03/notes-workstream-d.md` written (deviations, follow-ups)
- [ ] `docs/validation.md` results columns filled in
- [ ] `docs/plan.md` Workstream D status updated to ✅ Complete
- [ ] `docs/tasks.md` all T3D tasks marked complete
