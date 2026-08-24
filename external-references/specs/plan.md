# Jira MCP Server - Multi-Phase Roadmap

## Roadmap Overview

This document outlines the complete technical roadmap for the Jira MCP Server project, organized into phases with clear objectives, deliverables, and dependencies.

### Phase Summary

| Phase | Status | Objectives | Version |
|-------|--------|------------|---------|
| Phase 1 | ✅ Complete | Core functionality, reliability, production readiness | v0.1.0 - v1.4.0 |
| Phase 2 | ✅ Complete | Advanced search, query improvements, export capabilities | v1.5.0 - v1.8.0 |
| Phase 3 (Workstreams A + B) | ✅ Complete | Performance optimization, advanced analytics | v1.8.3 - v1.9.0 |
| Phase 3 (Workstream C) | ✅ Complete | Real-time features (webhook receiver, event bus, SSE) | v1.10.0 |
| Phase 3 (Workstream D) | ✅ Complete | AI-assisted enhancements | v1.11.0 |
| Phase 3 (Workstream E) | ✅ Complete | Multi-instance support | v1.12.0 |
| Phase 4 | ✅ Complete | Technical debt: coverage remediation, lint CI, version fix, graceful drain | v1.13.0 |
| Phase 5 | ✅ Complete | Support Engineer Experience: error-string search, duplicate detection, support templates | v1.14.0 – v1.16.0 |
| Phase 6 | ✅ Complete | Documentation Restructure & Build Automation | v1.17.0 – v1.18.5 |

---

## Architecture Overview

### System Components

```
┌─────────────────────────────────────────────────────────────┐
│                        MCP Client (Bob)                      │
└────────────────────────┬────────────────────────────────────┘
                         │ MCP Protocol (stdio/SSE)
┌────────────────────────▼────────────────────────────────────┐
│                    Jira MCP Server                           │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   Tools      │  │   Logging    │  │   Metrics    │     │
│  │  (70 tools)  │  │  (Structured)│  │ (Prometheus) │     │
│  └──────┬───────┘  └──────────────┘  └──────────────┘     │
│         │                                                    │
│  ┌──────▼───────────────────────────────────────────┐     │
│  │              Jira Client                          │     │
│  │  ┌──────────┐ ┌──────────┐ ┌──────────┐         │     │
│  │  │  Cache   │ │ Rate     │ │  Retry   │         │     │
│  │  │  (LRU)   │ │ Limiter  │ │  Logic   │         │     │
│  │  └──────────┘ └──────────┘ └──────────┘         │     │
│  └───────────────────────┬──────────────────────────┘     │
└──────────────────────────┼────────────────────────────────┘
                           │ HTTPS + Auth
┌──────────────────────────▼────────────────────────────────┐
│              Jira Platform API v3                          │
│         (Jira Cloud / Jira Server)                         │
└────────────────────────────────────────────────────────────┘
```

### Component Responsibilities

1. **Tools Layer** (`internal/tools/`)
   - MCP tool registration and input validation
   - Request/response transformation
   - Error handling and logging

2. **Jira Client** (`internal/jira/`)
   - HTTP client with authentication
   - Request construction and response parsing
   - Typed API methods for all Jira operations

3. **Infrastructure** (`internal/`)
   - Cache: LRU cache with TTL for performance
   - Rate Limiter: Token bucket algorithm
   - Retry: Exponential backoff for transient failures
   - Logging: Structured JSON logging
   - Metrics: Prometheus-compatible metrics
   - Config: Centralized configuration management

4. **Security** (`internal/security/`, `internal/secrets/`)
   - Request sanitization and injection prevention
   - Secrets management (AWS, Vault, Azure)
   - Credential handling and rotation

---

## Data Model

### Core Entities

#### Issue
```go
type Issue struct {
    ID     string       `json:"id"`
    Key    string       `json:"key"`
    Self   string       `json:"self"`
    Fields *IssueFields `json:"fields"`
}

type IssueFields struct {
    Summary     string          `json:"summary"`
    Description string          `json:"description,omitempty"`
    Status      *Status         `json:"status,omitempty"`
    Priority    *Priority       `json:"priority,omitempty"`
    Assignee    *User           `json:"assignee,omitempty"`
    Reporter    *User           `json:"reporter,omitempty"`
    Project     *Project        `json:"project,omitempty"`
    IssueType   *IssueType      `json:"issuetype,omitempty"`
    Created     Time            `json:"created,omitempty"`
    Updated     Time            `json:"updated,omitempty"`
    Labels      []string        `json:"labels,omitempty"`
    Components  []*Component    `json:"components,omitempty"`
    Unknowns    map[string]any  `json:"-"` // Custom fields
}
```

#### Search Results
```go
type SearchResults struct {
    Issues         []*Issue `json:"issues"`
    Total          int      `json:"total"`
    MaxResults     int      `json:"maxResults"`
    StartAt        int      `json:"startAt"`
    NextPageToken  string   `json:"nextPageToken,omitempty"`
}
```

### Data Lifecycle

1. **Issue Creation**: Validate → Create → Cache → Return
2. **Issue Updates**: Validate → Update → Invalidate Cache → Return
3. **Issue Search**: Check Cache → Query API → Cache Results → Return
4. **Bulk Operations**: Validate All → Execute Batch → Report Results

### Migration Notes

- **Custom Fields**: Stored in `Unknowns` map, accessed via `GetCustomField()`
- **Time Formats**: Multiple Jira timestamp formats supported via custom `Time` type
- **Backward Compatibility**: Original `map[string]any` methods maintained alongside typed versions

---

## Interfaces & API Contracts

### MCP Tool Schema

All tools follow this structure:
```json
{
  "name": "tool_name",
  "description": "Clear description of what the tool does",
  "inputSchema": {
    "type": "object",
    "properties": {
      "param1": {
        "type": "string",
        "description": "Parameter description"
      }
    },
    "required": ["param1"]
  }
}
```

### Error Response Schema

```json
{
  "error": {
    "type": "AuthenticationError|AuthorizationError|NotFoundError|ValidationError|RateLimitError|NetworkError|APIError",
    "message": "Human-readable error message",
    "statusCode": 401,
    "method": "GET",
    "url": "/rest/api/3/issue/ABC-123",
    "body": "Truncated response body (500 chars max)"
  }
}
```

### Authentication

- **Method**: HTTP Basic Auth with API token
- **Header**: `Authorization: Basic base64(username:api_token)`
- **Token Storage**: Environment variables or secrets managers
- **Rotation**: Supported via configuration reload

### Versioning

- **API Version**: Jira Platform API v3 (stable)
- **Tool Versioning**: Semantic versioning (MAJOR.MINOR.PATCH)
- **Breaking Changes**: Major version bump required

---

## Failure Modes & Resilience

### Retry Strategy

```go
type RetryConfig struct {
    MaxRetries      int           // Default: 3
    InitialBackoff  time.Duration // Default: 1s
    MaxBackoff      time.Duration // Default: 30s
    Multiplier      float64       // Default: 2.0
}
```

**Retryable Errors:**
- 5xx server errors
- Network timeouts
- Connection refused
- Rate limit errors (429) with backoff

**Non-Retryable Errors:**
- 4xx client errors (except 429)
- Authentication failures (401)
- Authorization failures (403)
- Validation errors (400)

### Timeout Handling

- **Request Timeout**: 30s default (configurable)
- **Context Cancellation**: Propagated through all operations
- **Graceful Shutdown**: In-flight requests complete before shutdown

### Idempotency

- **GET Operations**: Naturally idempotent
- **POST/PUT Operations**: Client-side retry with same payload
- **DELETE Operations**: 404 treated as success on retry

### Partial Failures

- **Bulk Operations**: Continue on individual failures, report all results
- **Pagination**: Resume from last successful page
- **Search**: Return partial results with error indication

---

## Security & Privacy

### Sensitive Data Handling

1. **Credentials**
   - Never logged or included in error messages
   - Stored in environment variables or secrets managers
   - Masked in configuration dumps

2. **Request Sanitization**
   - JQL injection prevention via parameterization
   - Input validation for all tool parameters
   - URL encoding for user-provided values

3. **Response Sanitization**
   - PII detection and redaction in logs
   - Truncated error bodies (500 char limit)
   - Sensitive fields excluded from debug logs

### Logging Rules

```go
// ✅ Safe to log
logger.Info("Issue created", "issue_key", "ABC-123", "duration_ms", 150)

// ❌ Never log
logger.Debug("Request body", "body", requestBody) // May contain PII
logger.Error("Auth failed", "token", apiToken)    // Credentials
```

### Secrets Management

Supported providers:
- **AWS Secrets Manager**: `aws://secret-name`
- **HashiCorp Vault**: `vault://path/to/secret`
- **Azure Key Vault**: `azure://vault-name/secret-name`
- **Environment Variables**: `env://JIRA_API_TOKEN`

---

## Observability

### Structured Logging

**Log Levels:**
- `DEBUG`: Request/response bodies, detailed flow
- `INFO`: Operation start/complete, timing
- `WARN`: Retries, cache misses, non-critical issues
- `ERROR`: Failures, exceptions, critical issues

**Standard Fields:**
```json
{
  "timestamp": "2026-05-28T20:00:00Z",
  "level": "info",
  "operation": "jira_search",
  "issue_key": "ABC-123",
  "duration_ms": 150,
  "status_code": 200,
  "method": "POST",
  "url": "/rest/api/3/search/jql"
}
```

### Metrics

**Prometheus Metrics:**
- `jira_requests_total{method, status}` - Total requests
- `jira_request_duration_seconds{method}` - Request latency histogram
- `jira_errors_total{type}` - Errors by type
- `jira_cache_hits_total` - Cache hit rate
- `jira_cache_misses_total` - Cache miss rate
- `jira_rate_limit_wait_seconds` - Rate limit wait time

### Health Checks

- **Liveness**: `/health/live` - Server is running
- **Readiness**: `/health/ready` - Can serve requests (Jira reachable)

### Tracing

- Context propagation for request IDs
- Operation timing at each layer
- Correlation IDs for distributed tracing

---

## Risks & Tradeoffs

### Technical Risks

1. **Jira API Rate Limits**
   - **Risk**: Exceeding rate limits causes 429 errors
   - **Mitigation**: Token bucket rate limiter, configurable limits
   - **Tradeoff**: Slower throughput vs. API stability

2. **Large Response Handling**
   - **Risk**: Memory exhaustion from large responses
   - **Mitigation**: 10MB response size limit, streaming where possible
   - **Tradeoff**: May truncate very large responses

3. **Cache Staleness**
   - **Risk**: Cached data becomes outdated
   - **Mitigation**: Configurable TTLs, cache invalidation on updates
   - **Tradeoff**: Performance vs. data freshness

4. **Dependency Vulnerabilities**
   - **Risk**: Security issues in third-party libraries
   - **Mitigation**: Regular dependency updates, security scanning
   - **Tradeoff**: Maintenance overhead vs. security

### Operational Risks

1. **Jira API Changes**
   - **Risk**: Breaking changes in Jira API
   - **Mitigation**: Version pinning, comprehensive tests
   - **Impact**: May require code updates

2. **Secrets Rotation**
   - **Risk**: API tokens expire or rotate
   - **Mitigation**: Support for secrets managers with auto-rotation
   - **Impact**: Requires configuration management

3. **Performance Degradation**
   - **Risk**: Slow Jira responses impact user experience
   - **Mitigation**: Timeouts, caching, monitoring
   - **Impact**: May need to adjust timeouts or cache TTLs

---

## Phase 1: Core Functionality & Production Readiness

**Status:** ✅ COMPLETE  
**Version:** v0.1.0 - v1.4.0  
**Duration:** 2026-01-15 to 2026-03-30

### Objectives

1. Establish robust foundation with error handling and reliability
2. Implement complete Jira Platform API coverage
3. Add comprehensive Jira Service Management support
4. Achieve production-ready quality with testing and documentation
5. Enable enterprise deployment with monitoring and security

### Deliverables

#### Documentation & Foundation (v0.1.0)
- ✅ Complete README with installation, configuration, and troubleshooting
- ✅ Structured error types (7 categories)
- ✅ Context support for request lifecycle
- ✅ Enhanced response parsing with validation
- ✅ Comprehensive unit tests (88.1% coverage)

#### Infrastructure (v0.1.0 - v0.3.0)
- ✅ Structured logging with configurable levels
- ✅ Retry logic with exponential backoff
- ✅ Rate limiting with token bucket algorithm
- ✅ Metrics and monitoring (Prometheus)
- ✅ Health check endpoints

#### Jira Platform API (v0.2.0 - v0.4.0)
- ✅ Extended Jira Platform tools (56 total)
  - Issue operations (CRUD, transitions, comments)
  - User and project management
  - Attachments and watchers
  - Changelog and notifications
  - Sprints and agile boards
- ✅ Pagination helper with generic iterators
- ✅ Strongly-typed field structs with custom field support

#### Configuration & Caching (v0.6.0 - v0.7.0)
- ✅ Configuration management (env vars, YAML files)
- ✅ Response caching with LRU eviction
- ✅ Connection pooling optimization

#### Security & Enterprise (v0.8.0 - v1.0.0)
- ✅ Secrets management (AWS, Vault, Azure)
- ✅ Request sanitization and injection prevention
- ✅ Integration tests with Docker support

#### Service Management (v1.1.0 - v1.4.0)
- ✅ Complete JSM support (14 tools)
  - Request management
  - Queue operations
  - Approvals workflow
  - SLA tracking
  - Participant management
- ✅ CLI tool (jira-cli) for testing
- ✅ Example configurations and workflows
- ✅ Production deployment guides

### Non-Goals for Phase 1

- Advanced search features (deferred to Phase 2)
- Export and reporting capabilities (deferred to Phase 2)
- Saved searches and templates (deferred to Phase 2)
- GraphQL support
- Webhook receivers

### Dependencies

- Go 1.26.1+ for generics support
- Jira Cloud/Server with API v3 access
- Valid API token with appropriate permissions

### Exit Criteria

- ✅ All 56 Jira Platform tools implemented and tested
- ✅ All 14 JSM tools implemented and tested
- ✅ >80% test coverage for core modules (achieved 88.1%)
- ✅ Complete documentation with examples
- ✅ Integration tests passing
- ✅ Production deployment successful
- ✅ Zero critical bugs

---

## Phase 2: Advanced Search & Query Improvements

**Status:** ✅ COMPLETE  
**Version:** v1.5.0 - v1.8.0  
**Duration:** 2026-04-01 to 2026-05-12

### Objectives

1. Enable advanced filtering without JQL knowledge
2. Implement intelligent full-text search
3. Add comprehensive export and reporting
4. Provide saved searches and reusable templates
5. Support dynamic smart filters

### Deliverables

#### Advanced Search Filters (v1.5.0)
- ✅ Structured filter builder (no JQL required)
- ✅ Query builder with operators (equals, contains, in, greater than, etc.)
- ✅ Filter templates for common scenarios
- ✅ Logic operators (AND, OR, NOT)
- ✅ Grouping and sorting support
- ✅ Statistics and aggregations

#### Full-Text Search (v1.6.0)
- ✅ Fuzzy matching with typo tolerance
- ✅ Relevance scoring with configurable weights
- ✅ Text highlighting in results
- ✅ Search across multiple fields (summary, description, comments)
- ✅ Case-sensitive and whole-word options
- ✅ Project and issue type filtering

#### Export & Reporting (v1.7.0)
- ✅ CSV export with customizable columns
- ✅ JSON export (full and minimal formats)
- ✅ Excel export with formatting
- ✅ Report generation (summary, timeline, grouping)
- ✅ Chart data for visualization
- ✅ Configurable date formats

#### Saved Searches & Smart Filters (v1.8.0)
- ✅ Save searches with name and description
- ✅ Search templates with parameters
- ✅ Smart filters with dynamic criteria
- ✅ Search subscriptions and notifications
- ✅ Folder organization
- ✅ Usage analytics and metrics
- ✅ Search suggestions and auto-complete

### Non-Goals for Phase 2

- Real-time search updates (pull-based only)
- Natural language query parsing (structured filters only)
- Advanced analytics (basic statistics only)
- Custom report templates (predefined formats only)

### Dependencies

- Phase 1 completion (core functionality)
- Existing search infrastructure
- Storage for saved searches (in-memory)

### Exit Criteria

- ✅ All 4 search enhancements implemented
- ✅ Query builder supports 10+ operators
- ✅ Full-text search with fuzzy matching working
- ✅ Export to 3 formats (CSV, JSON, Excel)
- ✅ Saved searches with templates functional
- ✅ Smart filters with dynamic criteria working
- ✅ Comprehensive tests for all features
- ✅ Documentation updated with examples

---

## Phase 3: Performance & Advanced Features (✅ Complete)

**Status:** ✅ Complete — Workstream A ✅ Complete (2026-06-30) · Workstream B ✅ Complete (2026-07-01) · Workstream C ✅ Complete (2026-07-03) · Workstream D ✅ Complete (2026-07-09) · Workstream E ✅ Complete (2026-07-27)
**Version:** v1.12.0
**Duration:** Started 2026-06-30; Workstream A complete 2026-06-30; Workstream B complete 2026-07-01; Workstream C complete 2026-07-03; Workstream D complete 2026-07-09; Workstream E complete 2026-07-27

### Objectives

1. Optimize performance for large-scale operations
2. Add advanced analytics and insights
3. Implement webhook support for real-time updates
4. Enhance AI agent capabilities
5. Support multi-instance management

### Deliverables

#### Performance Optimization (Workstream A — ✅ Complete, 2026-06-30)
- [x] Query optimization and caching strategies (T3A-06: JQL search cache)
- [x] Batch operation improvements (T3A-07: throughput verified, single-request batching confirmed)
- [x] Streaming for large result sets (T3A-03: ExportCSVStream/ExportJSONStream; T3A-08: iterator-based export)
- [x] Connection pooling enhancements (T3A-05: evidence-based HTTP transport defaults, HTTPConfig.Validate)
- [x] Memory usage optimization (T3A-04: −92% allocs in full-text search; T3A-02: cache sweep lifecycle)

#### Advanced Analytics (Workstream B — ✅ Complete, 2026-07-01)
- [x] Trend analysis — `ComputeTrend`, `TrendReport` in `internal/reports/trend.go`
- [x] Burndown and velocity charts — `ComputeBurndown`, `ComputeVelocity` in `internal/reports/burndown.go`
- [x] Custom metric definitions — `ComputeMetrics`, `MetricDefinition` in `internal/reports/metrics.go`
- [x] Dashboard generation — `GenerateDashboard`, `DashboardReport` in `internal/reports/dashboard.go`
- [x] Anomaly detection — `DetectTrendAnomalies`, `DetectOutlierIssues` in `internal/reports/anomaly.go`
- [x] 6 new analytics MCP tools — `internal/tools/jira_analytics.go`
- [x] Prometheus analytics metrics — 3 new metric families (calls, duration, errors)

#### Real-Time Features (Workstream C — ✅ Complete, 2026-07-03)
- [x] `internal/webhook` — typed event structs, HMAC-SHA256 signature validation, HTTP handler (T3C-01, T3C-02)
- [x] `internal/eventbus` — thread-safe pub/sub `MemoryBus` with drop-safe fan-out (T3C-03, T3C-04)
- [x] `internal/sse` — Server-Sent Events transport on `/events/stream` with keep-alive (T3C-05)
- [x] 3 new MCP tools: `subscribe_jira_events`, `unsubscribe_jira_events`, `list_jira_subscriptions` (T3C-06)
- [x] 3 new Prometheus metric families: webhook events, SSE connections, eventbus drops (T3C-07)
- [x] Integration + E2E tests: webhook → bus → SSE pipeline (T3C-08)

#### AI Agent Enhancements (Workstream D — ✅ Complete, 2026-07-09)
- [x] Natural language query parsing — `internal/ai/query_parser.go`
- [x] Intelligent issue categorization — `internal/ai/categorizer.go`
- [x] Auto-tagging and labeling — `internal/ai/tagger.go`
- [x] Sentiment analysis on comments — `internal/ai/sentiment.go`
- [x] Priority prediction — `internal/ai/predictor.go`
- [x] 6 new AI MCP tools — `internal/tools/jira_ai.go`
- [x] Prometheus `jira_ai_tool_calls_total` counter

#### Multi-Instance Support (Workstream E — ✅ Complete, 2026-07-27)
- [x] Instance registry and per-instance configuration — `internal/multiinstance/registry.go` (T3E-01)
- [x] Per-instance client lifecycle management — `internal/multiinstance/manager.go` (T3E-02)
- [x] Cross-instance JQL search fan-out — `internal/multiinstance/fanout.go` (T3E-03)
- [x] Instance failover and health-check routing — `internal/multiinstance/health.go` (T3E-04)
- [x] Load-balanced request routing — `internal/multiinstance/router.go` (T3E-05)
- [x] Unified cross-instance reporting — `internal/multiinstance/unified_report.go` (T3E-06)
- [x] 7 new multi-instance MCP tools — `internal/tools/jira_multiinstance.go` (T3E-07)
- [x] Integration tests & end-to-end validation — `test/integration/multiinstance_test.go` (T3E-08); `internal/multiinstance` coverage 95.1%
- [x] Phase snapshot — `docs/phases/phase-03/notes-workstream-e.md`

### Dependencies

- Phase 1 and Phase 2 completion ✅
- User feedback and feature requests ✅
- Performance benchmarking results ✅ (Workstream A)
- Resource availability ✅

### Exit Criteria

- All 5 workstreams complete ✅
- Performance benchmarks met ✅ (Workstream A: −92% allocs in full-text search, validated HTTP transport defaults)
- `internal/multiinstance` test coverage ≥ 80% ✅ (95.1%)
- All carry-forward baselines green ✅
- Phase snapshot committed to `docs/phases/phase-03/` ✅

---

## Phase 4: Technical Debt & Platform Hardening

**Status:** ✅ COMPLETE
**Version:** v1.13.0
**Duration:** 2026-07-27 to 2026-07-28
**Depends on:** Phase 3 complete ✅ (v1.12.0)

### Objectives

1. Bring all core packages to the ≥ 80% test coverage gate
2. Eliminate version string mismatch in `main.go`
3. Wire `golangci-lint` into the CI pipeline
4. Backfill `decisions.md` with Phase 3 architectural decisions (DEC-013, DEC-014)
5. Harden `Manager.Close()` with graceful in-flight drain

### Deliverables

#### Housekeeping (T4-01)
- [x] `serverVersion` constant in `cmd/jira-mcp/main.go` — consistent across startup log and `mcp.Implementation`
- [x] `golangci-lint run ./...` wired to `make lint` and CI pipeline
- [x] `docs/decisions.md` — DEC-013 (fan-out concurrency model) and DEC-014 (health-aware routing) added

#### Coverage Remediation (T4-02 through T4-06)
- [x] `internal/jira`: 47.3% → **85.4%** ✅
- [x] `internal/search`: 21.2% → **82.4%** ✅
- [x] `internal/config`: 52.6% → **100.0%** ✅
- [x] `internal/secrets`: 21.7% → **82.0%** ✅
- [x] `internal/export`: 59.2% → **91.5%** ✅

#### Reliability Hardening (T4-07)
- [x] `Manager.Close(ctx context.Context) error` — waits for in-flight `FanOut` goroutines via `sync.WaitGroup` before releasing client map

#### Phase Snapshot (T4-08)
- [x] `docs/phases/phase-04/` created with frozen plan, tasks, validation, notes

### Non-Goals for Phase 4

- No new MCP tools
- No new Jira API integrations
- No UI or dashboard changes
- No multi-instance feature additions (deferred to Phase 5)
- Support-engineer-specific search improvements (deferred to Phase 5)

### Dependencies

- Phase 3 all workstreams complete ✅
- `golangci-lint` available on build machine (install if absent)

### Exit Criteria

- ✅ All 5 under-covered packages reach ≥ 80% coverage
- ✅ `go test -race ./...` — all pass
- ✅ `golangci-lint run ./...` — 0 issues
- ✅ `go build ./cmd/jira-mcp/...` — success
- ✅ `serverVersion` constant consistent in `main.go`
- ✅ DEC-013 and DEC-014 in `docs/decisions.md`
- ✅ Phase 4 snapshot committed to `docs/phases/phase-04/`

---

## Phase 5: Support Engineer Experience

**Status:** ✅ Complete
**Version:** v1.14.0 – v1.16.0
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

- [x] **New tool: `jira_search_by_error`** — dedicated error/exception search tool
  - Inputs: `errorMessage` (string), `exceptionClass` (string), `stackTraceFragment` (string), `project` (string, optional), `component` (string, optional), `maxResults` (int, optional)
  - Executes quoted-phrase JQL (`text ~ "exact phrase"`) against description and comment fields — no tokenisation
  - Returns issues ranked by match density and recency
  - Security: inputs sanitised with `security.SanitizeUserInput` before JQL insertion; quoted phrases prevent JQL injection
- [x] **Fix `jira_text_search` default search fields** — change default from `[summary, description]` to `[summary, description, comments]` in `getSearchableFields()` (`internal/search/fulltext.go`)
- [x] **Add verbatim/phrase-match mode to `jira_text_search`** — when `fuzzyMatch: false`, bypass tokeniser and use a quoted JQL phrase instead of individual token clauses
- [x] **Fix ADF description extraction** — `scoreIssue` in `internal/search/fulltext.go` silently returns `""` for ADF-format descriptions (the `.(string)` assertion fails on a `map[string]any` ADF tree); add an ADF-to-plain-text converter or fall back to Jira's full-text index for description matching
- [x] **Enrich `parse_jira_query` with exception-class pattern detection** — add a pre-processing pass to `internal/ai/query_parser.go` that detects exception/error class patterns (`[A-Z][a-zA-Z]+Exception`, `[A-Z][a-zA-Z]+Error`) and routes them to a `text ~` JQL clause
- [x] **Stop-word list audit** — tokens `io`, `db`, `no`, `at`, `in` appear in common error strings; audit `buildStopWords()` in `internal/search/fulltext.go` and remove tokens that are meaningful in technical error context

#### Workstream B — Duplicate Detection & Similarity (v1.15.0)

- [x] **New tool: `jira_find_similar_issues`** — duplicate and similarity detection
  - Inputs: `issueKey` (string, optional — reference issue) or `errorSnippet` (string, optional — free-text), `project` (string, optional), `maxResults` (int, optional)
  - At least one of `issueKey` or `errorSnippet` must be provided
  - Computes similarity across: shared exception class tokens, shared component/label, overlapping description token set
  - Returns issues grouped by similarity band (high / medium / low) with a `similarityScore` and suggested link type (`duplicateOf` / `relatesTo`)
  - Implementation: fetch candidate issues via `jira_search_by_error`, score pairwise similarity using existing `FuzzyMatcher`
- [x] **Add `component` and `label` group-by to `jira_generate_report`** — add `component` and `label` to the `groupBy` switch in `internal/tools/jira_export.go` and `internal/reports/`; these are the natural support triage axes

#### Workstream C — Support Templates, Reports & UX (v1.16.0)

- [x] **Add support-oriented built-in templates** — add to `GetBuiltInTemplates()` in `internal/search/templates.go`:
  - *Issues by Error Message* — `text ~ "{{errorMessage}}" ORDER BY created DESC`
  - *Issues by Exception Class* — `(description ~ "{{exceptionClass}}" OR comment ~ "{{exceptionClass}}") ORDER BY updated DESC`
  - *Open Issues by Component and Priority* — `component = "{{component}}" AND priority IN (High, Highest) AND status != Done ORDER BY priority DESC`
  - *Issues by Affected Version* — `affectedVersion = "{{version}}" AND status != Done ORDER BY priority DESC`
  - *Customer-Reported Issues (Last N Days)* — `reporter = "{{reporter}}" AND created >= -{{days}}d ORDER BY created DESC`
  - *Unresolved Critical Issues by Label* — `labels = "{{label}}" AND priority = Critical AND resolution = Unresolved ORDER BY created ASC`
- [x] **New tool: `jira_error_pattern_report`** — error-pattern frequency and recurrence analysis
  - Inputs: `jql` (string, base query scoping the error set), `granularity` (daily/weekly/monthly), `startDate` (optional), `endDate` (optional)
  - Output: frequency histogram (new vs reopened per period), first-seen date, last-seen date, total count, affected versions (if field present), open vs resolved split
  - Implementation: extends `reports.ComputeTrend` with reopened-issue tracking and version aggregation
- [x] **Improve tool descriptions for support discoverability** — update `jira_advanced_search` and `jira_text_search` descriptions to include error-message search examples and guidance on the `~` (contains) operator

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

## Phase 6: Documentation Restructure & Build Automation

**Status:** ✅ COMPLETE

**Duration:** 2026-07-30 – 2026-08-15 (estimated)

**Version Range:** v1.17.0 – v1.18.0

### Motivation

Phase 5 delivery (v1.16.0) identified critical documentation and build automation gaps that harm both user experience and contributor velocity:

1. **README.md Bloat** — 1,360+ lines mixing overview, installation, configuration, API reference, and internal architecture. Users need to search 15 minutes to find basic setup instructions. Content is 30% redundant with `config.example.yaml` and internal docs.

2. **Version Chaos** — Four conflicting version sources: README says v1.8.2, AGENTS.md says v1.13.0, main.go hardcodes v0.9.0, git tags show v1.16.0. Single source of truth needed.

3. **Missing Installation & Usage Guides** — Detailed build instructions (lines 168-308) and configuration reference (lines 319-765) waste README real estate and prevent reuse in automated contexts.

4. **Tool Registry Bloat** — 70 tools listed with examples across 450+ lines. Better served by auto-generated reference (`docs/TOOLS.md`) or API documentation.

5. **No Self-Update Mechanism** — Users must manually download and replace binary for updates. Cross-platform install/update script (`install.sh`, `install.ps1`) is a quick win for UX.

### Objectives

1. **Reduce README from 1,360 to ~150 lines** — Keep only overview, quick start, prerequisites, doc index
2. **Achieve single version source of truth** — Fix main.go, README, AGENTS.md to use git tags
3. **Create focused documentation files** — INSTALL.md, USAGE.md, docs/TOOLS.md, docs/INTEGRATION.md, docs/ARCHITECTURE.md
4. **Implement universal install/update scripts** — Cross-platform shell and PowerShell scripts for binary installation and updates
5. **Improve documentation discoverability** — Clear navigation from README to specialized docs

### Deliverables

#### Workstream A — Documentation Restructure (v1.17.0)

1. **Create INSTALL.md** — Extract build instructions (lines 168-308 from README)
   - Platform-specific instructions (macOS/Linux/Windows)
   - Cross-compilation guide
   - Troubleshooting
   - ~100 lines

2. **Create USAGE.md** — Extract configuration & running (lines 309-765 from README)
   - Quick reference to env vars and config file
   - Link to `config.example.yaml` for full reference
   - Common configuration scenarios
   - Metrics and monitoring setup
   - ~300 lines

3. **Create docs/TOOLS.md** — Extract tool registry & API reference
   - Extract and consolidate lines 65-160 (tool list) + 930-1380+ (detailed API docs)
   - 70 tools with descriptions and examples
   - Auto-generate or maintain as living reference
   - ~500 lines

4. **Create docs/INTEGRATION.md** — Bob/Claude Desktop setup (lines 804-846)
   - MCP client configuration
   - Bob integration examples
   - Claude Desktop setup
   - Generic MCP client instructions
   - ~100 lines

5. **Create docs/ARCHITECTURE.md** — Internal design & dev docs
   - Move typed API section (lines 850-928)
   - Developer setup guide
   - Code organization reference
   - Link to AGENTS.md for implementation details
   - ~150 lines

6. **Rewrite README.md** — New structure (~150 lines)
   - 1-sentence description
   - Quick reference table
   - 5-7 key capabilities
   - Quick start (4 steps)
   - Prerequisites
   - Clear doc navigation links

7. **Fix Version References**
   - Update README line 5: v1.8.2 → v1.16.0
   - Update README line 2457: v1.11.0 → v1.16.0
   - Update AGENTS.md line 8: v1.13.0 → v1.16.0
   - Update main.go line 25: Replace hardcoded v0.9.0 with git-tag-derived version or version file

8. **Establish Single Version Source of Truth**
   - Document that git tags are authoritative
   - Implement version derivation in build process (via `git describe` or version file)
   - Add CI validation step to ensure all version refs match

#### Workstream B — Install/Update Scripts (v1.18.0) ✅ Complete, 2026-08-07

1. **Create install.sh** (Bash — macOS/Linux)
   - Detect OS (uname -s) and architecture (uname -m)
   - Download correct binary from GitHub Enterprise releases
   - Extract and move to `/usr/local/bin/jira-mcp`
   - Verify checksum
   - Print success message with usage
   - ~80 lines

2. **Create install.ps1** (PowerShell — Windows)
   - Detect Windows architecture (32-bit, 64-bit, ARM64)
   - Download correct `.exe` from GitHub Enterprise releases
   - Move to user's path (e.g., `%USERPROFILE%\AppData\Local\Programs\jira-mcp`)
   - Add to PATH if needed
   - Print success message with usage
   - ~100 lines

3. **Create scripts/build-release.sh** (Release automation)
   - Build cross-platform binaries (Linux amd64/arm64, macOS amd64/arm64, Windows amd64)
   - Generate checksums (SHA256)
   - Package as `.tar.gz` (Linux/macOS), `.exe` (Windows)
   - Tag GitHub Enterprise release
   - Upload artifacts
   - Generate release notes
   - ~150 lines

4. **Update INSTALL.md** — Reference the new scripts
   - Quick start: `curl -fsSL https://.../install.sh | bash`
   - PowerShell equivalent: `irm https://.../install.ps1 | iex`
   - Fallback: manual build instructions

5. **Add `jira-mcp update` Command** (Optional — Phase 6 stretch goal)
   - Embedded in binary for seamless in-tool updates
   - Uses `go-selfupdate` library + GitHub Enterprise API
   - Requires GHE token via env var, config, or 1Password CLI (`op read` / `op run`)
   - Automatic OS/arch detection
   - ~200 lines of Go

### Non-Goals for Phase 6

- CI/CD pipeline setup (out of scope — handled by team infrastructure)
- Homebrew Tap or Scoop bucket integration (Phase 7+)
- Docker image distribution (Phase 7+)
- Localization or translation (Phase 7+)
- Automated documentation generation from code (deferred pending tool selection)

### Dependencies

- All Phase 5 deliverables complete (v1.16.0 tag exists)
- Git repository with GitHub Enterprise access for script testing
- Release artifacts structure established (from prior releases)

### Exit Criteria

**Workstream A (v1.17.0) — ✅ Complete**
- ✅ README.md reduced to ~150 lines with clear doc index
- ✅ All version references consistent (v1.17.0 across README, AGENTS.md, git tags)
- ✅ main.go version string no longer hardcoded (uses git describe or version file)
- ✅ INSTALL.md, USAGE.md, docs/TOOLS.md, docs/INTEGRATION.md, docs/ARCHITECTURE.md created and complete
- ✅ docs/ → md-docs/ restructure complete; OPERATIONS.md renamed from operations.md
- ✅ VERSION file created as single source of truth (DEC-018)
- ✅ Stale version references fixed (0.6.0 / 0.9.0 mismatches resolved)
- ✅ requirements.md contradicted Non-Goals removed
- ✅ DEC-015 through DEC-018 added to decisions.md
- ✅ spec-index.md updated with Phase 4–6 entries
- ✅ Phase 5 deliverables marked complete
- ✅ `go test -race ./...` — all pass
- ✅ `go build ./cmd/jira-mcp/...` — success

**Workstream B (v1.18.0) — ✅ Complete**
- ✅ install.sh tested on macOS and Linux (amd64/arm64)
- ✅ install.ps1 tested on Windows (PowerShell 5.1+)
- ✅ All cross-platform scripts functional and documented
- ✅ Release automation script working end-to-end
- ✅ CI validation gate added: version refs must match git tag
- ✅ All links in documentation verified (no broken refs)
- ✅ Phase 6 snapshot committed to `docs/phases/phase-06/`
- ✅ Binary builds and runs with new version string from git

---

## Implementation Notes

### Code Organization

```
jira-mcp/
├── cmd/
│   ├── jira-mcp/        # MCP server entry point
│   └── jira-cli/        # CLI tool for testing
├── internal/
│   ├── jira/            # Jira client and types
│   ├── tools/           # MCP tool implementations
│   ├── cache/           # Caching layer
│   ├── config/          # Configuration management
│   ├── logging/         # Structured logging
│   ├── metrics/         # Prometheus metrics
│   ├── search/          # Search features
│   ├── export/          # Export functionality
│   ├── reports/         # Report generation
│   ├── security/        # Security utilities
│   ├── secrets/         # Secrets management
│   ├── storage/         # Data persistence
│   └── validation/      # Input validation
├── test/
│   └── integration/     # Integration tests
├── docs/                # Documentation
├── examples/            # Example configurations
└── release/             # Release artifacts
```

### Testing Strategy

1. **Unit Tests**: Test individual functions and methods
2. **Integration Tests**: Test against real Jira instance
3. **Mock Tests**: Use httptest for HTTP client testing
4. **Table-Driven Tests**: Comprehensive scenario coverage
5. **Coverage Reports**: HTML reports for visualization

### Deployment Strategy

1. **Binary Distribution**: Pre-built binaries for all platforms
2. **Docker Images**: Containerized deployment
3. **CI/CD Integration**: GitHub Actions, GitLab CI, Jenkins
4. **Configuration Management**: Environment variables, config files, secrets managers

---

## Version History

- **v0.1.0** (2026-01-15): Initial implementation with core features
- **v0.2.0** (2026-01-25): Extended Jira Platform tools
- **v0.3.0** (2026-02-05): Rate limiting and metrics
- **v0.4.0** (2026-02-15): Pagination and JSM support
- **v0.5.0** (2026-02-20): Strongly-typed structs
- **v0.6.0** (2026-02-25): Configuration management
- **v0.7.0** (2026-03-01): Response caching
- **v0.8.0** (2026-03-05): Secrets management
- **v1.0.0** (2026-03-15): Production release
- **v1.1.0** (2026-03-20): Complete JSM support
- **v1.4.0** (2026-03-30): CLI tool and examples
- **v1.5.0** (2026-04-10): Advanced search filters
- **v1.6.0** (2026-04-20): Full-text search
- **v1.7.0** (2026-05-01): Export and reporting
- **v1.8.0** (2026-05-10): Saved searches and smart filters
- **v1.8.1** (2026-05-12): Build system fixes
- **v1.9.0** (2026-07-01): Phase 3 Workstreams A + B complete — streaming export, JQL cache, search allocation −92%, HTTP transport validation, 5 new Prometheus metrics; trend analysis, burndown/velocity, anomaly detection, dashboard generation, 6 analytics MCP tools
- **v1.10.0** (2026-07-03): Phase 3 Workstream C complete — real-time features (webhook receiver, event bus, SSE), 3 MCP tools, 3 Prometheus metric families
- **v1.11.0** (2026-07-09): Phase 3 Workstream D complete — `internal/ai` package, natural language query parsing, issue categorization, auto-tagging, sentiment analysis, priority prediction, 6 MCP tools
- **v1.12.0** (2026-07-27): Phase 3 Workstream E — multi-instance support (registry, manager, fan-out, health-check, router, unified reporting, 7 MCP tools)
- **v1.13.0** (2026-07-28): Phase 4 — Technical debt remediation: coverage for `internal/jira`, `internal/search`, `internal/config`, `internal/secrets`, `internal/export`; version string fix; golangci-lint CI gate; `Manager` graceful drain
- **v1.14.0** (2026-07-29): Phase 5 Workstream A — `jira_search_by_error`, full-text engine fixes (ADF, default fields, verbatim mode, stop-word audit), `parse_jira_query` exception-class detection
- **v1.15.0** (2026-07-29): Phase 5 Workstream B — `jira_find_similar_issues`, `component`/`label` group-by in reports
- **v1.16.0** (2026-07-29): Phase 5 Workstream C — support templates, `jira_error_pattern_report`, tool description improvements
- **v1.17.0** (2026-08-07): Phase 6 Workstream A — documentation restructure complete: docs/ → md-docs/ restructure, INSTALL.md/USAGE.md/TOOLS.md/INTEGRATION.md/ARCHITECTURE.md/OPERATIONS.md added, VERSION file as single version SoT (DEC-018), stale version refs fixed, requirements.md Non-Goals corrected, DEC-015–DEC-018 added, spec-index.md Phase 4–6 entries, Phase 5 deliverables marked complete
- **v1.18.0** (2026-08-07): Phase 6 Workstream B — cross-platform install and build automation scripts complete: install.sh (macOS/Linux), install.ps1 (Windows), scripts/build-release.sh cross-platform release automation, INSTALL.md updated with script quick-start; Phase 6 fully complete
- **v1.18.1** (2026-08-07): Patch — installer script fixes: GHE_TOKEN forwarding and SAML redirect bypass in install.sh/install.ps1; fixed unbound tmp_dir variable in EXIT trap; fixed double-v binary naming; fixed release packaging binary discovery; HTML redirect detection; raw.github.ibm.com URL corrections in INSTALL.md; 1Password CLI documentation added
- **v1.18.2** (2026-08-07): Patch — macOS Gatekeeper fix: Darwin binaries now ad-hoc signed with `codesign --sign -` in `scripts/build.sh`; unsigned binaries were previously rejected by Gatekeeper (signal 9 on install from `curl | bash` pipe)
- **v1.18.3** (2026-08-07): Patch — tarball PAX header suppression and codesign refresh: scripts/release.sh prefixed with `COPYFILE_DISABLE=1` to prevent BSD tar embedding `com.apple.provenance` PAX headers (prevents GNU tar warnings on Linux); install.sh now executes `xattr -c` and re-applies ad-hoc code signing after extracting release archive (fixes macOS 15 Sequoia Gatekeeper SIGKILL on extracted binaries)
- **v1.18.4** (2026-08-08): Patch — cross-platform archive compatibility: scripts/release.sh prefixed with `COPYFILE_DISABLE=1` to suppress macOS PAX extended headers in release tarballs; install.sh adds OS-aware `--warning=no-unknown-keyword` on Linux extraction to silence GNU tar PAX header warnings
- **v1.18.5** (2026-08-13): Patch — Windows installer fix: `scripts/release.sh` now appends `.exe` to the plain-name binary copy when the target OS is Windows, resolving the "Binary not found after extraction" failure in `install.ps1`

