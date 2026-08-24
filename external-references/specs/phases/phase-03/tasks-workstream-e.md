# Current Tasks - Jira MCP Server

**Current Phase:** Phase 3 / Workstream E: Multi-Instance Support
**Last Update:** 2026-07-09
**Status:** 🚧 In Progress

> **Note:** Artifacts (final code, test results, benchmark data) will be delivered at workstream close.
> This file tracks task definitions and expected outcomes — not deliverable state.
>
> Previous workstreams: A ([snapshot](phases/phase-03/tasks-workstream-a.md)) · B ([snapshot](phases/phase-03/tasks-workstream-b.md)) · C ([snapshot](phases/phase-03/tasks-workstream-c.md)) · D ([snapshot](phases/phase-03/tasks-workstream-d.md))

---

## Phase 3 / Workstream E: Multi-Instance Support

### Overview

This workstream enables the Jira MCP server to manage, query, and report across multiple Jira
instances from a single server process. It introduces a typed instance registry, per-instance
client lifecycle, cross-instance JQL search fan-out, failover/health-check logic, load-balanced
request routing, and unified analytics reports that aggregate data across all registered instances.

**Target version:** v1.12.0
**Depends on:** Phase 3 Workstreams A, B, C, and D (complete)

---

### Task Index

| ID | Title | Status | Depends On |
|----|-------|--------|------------|
| T3E-01 | Instance registry and configuration | ✅ Complete | — |
| T3E-02 | Per-instance client lifecycle management | ✅ Complete | T3E-01 |
| T3E-03 | Cross-instance search fan-out | ✅ Complete | T3E-02 |
| T3E-04 | Instance failover and health-check routing | ✅ Complete | T3E-02 |
| T3E-05 | Load-balanced request routing | ✅ Complete | T3E-04 |
| T3E-06 | Unified cross-instance reporting | ✅ Complete | T3E-03, T3E-05 |
| T3E-07 | MCP tools for multi-instance operations | ✅ Complete | T3E-01–T3E-06 |
| T3E-08 | Integration tests & end-to-end validation | ✅ Complete | T3E-01–T3E-07 |

---

### T3E-01 — Instance Registry and Configuration

**Goal:** Define a typed `InstanceConfig` and `Registry` that load and validate multiple Jira
instance definitions from configuration, making each instance addressable by a stable name key.

**Phase:** 3 / Workstream E
**Requirement refs:** SPEC-017 (Multi-Instance Support)
**Dependencies:** None

**Expected changes:**
- `internal/multiinstance/registry.go` — `InstanceConfig`, `Registry`, `NewRegistry`, `Register`, `Get`, `List`, `Remove`
- `internal/multiinstance/registry_test.go`
- `internal/config/config.go` — extend `Config` with `Instances []InstanceConfig`

**Design:**

```go
// InstanceConfig describes a single Jira instance.
type InstanceConfig struct {
    Name     string `json:"name" yaml:"name"`         // stable identifier, e.g. "prod", "staging"
    BaseURL  string `json:"base_url" yaml:"base_url"` // https://company.atlassian.net
    Username string `json:"username" yaml:"username"`
    APIToken string `json:"api_token" yaml:"api_token"` // never logged
    // Optional overrides
    TimeoutSeconds int  `json:"timeout_seconds" yaml:"timeout_seconds"` // 0 = global default
    CacheEnabled   bool `json:"cache_enabled" yaml:"cache_enabled"`
    Tags           []string `json:"tags" yaml:"tags"` // e.g. ["production", "eu"]
}

type Registry struct {
    mu        sync.RWMutex
    instances map[string]*InstanceConfig
}

func NewRegistry(configs []InstanceConfig) (*Registry, error) // validates all configs; returns error on duplicate names or missing required fields
func (r *Registry) Register(cfg InstanceConfig) error         // add or update; validates; locks
func (r *Registry) Get(name string) (*InstanceConfig, error)  // returns ErrNotFound if absent
func (r *Registry) List() []InstanceConfig                    // sorted by name
func (r *Registry) Remove(name string) error                  // idempotent
```

Validation rules:
- `Name` must be non-empty, match `^[a-zA-Z0-9_-]+$`, max 64 chars.
- `BaseURL` must be non-empty and parse as a valid `https://` URL.
- `Username` and `APIToken` must be non-empty.
- Duplicate `Name` within the same `Registry` returns `ErrDuplicateInstance`.
- `TimeoutSeconds` ≤ 300 (5 min cap); 0 means use global default.

**Steps:**
1. Create `internal/multiinstance/` package.
2. Define `InstanceConfig` struct with JSON/YAML tags; `APIToken` field must never appear in log output.
3. Implement `Registry` with RWMutex-guarded `map[string]*InstanceConfig`.
4. Implement `NewRegistry`, `Register`, `Get`, `List`, `Remove`.
5. Extend `internal/config/Config` with `Instances []InstanceConfig` (zero value = no extra instances).
6. Write table-driven unit tests: valid single instance, duplicate name error, missing required fields, empty name, bad URL scheme (`http://` rejected), `List` returns sorted slice, `Remove` idempotent.

**Verification:**
```bash
go test -v -run TestRegistry ./internal/multiinstance/...
go vet ./internal/multiinstance/...
```
Expected: all pass, zero vet warnings.

---

### T3E-02 — Per-Instance Client Lifecycle Management

**Goal:** Maintain a live `jira.Client` for each registered instance, creating clients on-demand
and tearing them down when an instance is removed or reconfigured.

**Phase:** 3 / Workstream E
**Requirement refs:** SPEC-017
**Dependencies:** T3E-01

**Expected changes:**
- `internal/multiinstance/manager.go` — `Manager`, `NewManager`, `ClientFor`, `Refresh`, `Close`
- `internal/multiinstance/manager_test.go`

**Design:**

```go
type Manager struct {
    registry *Registry
    mu       sync.RWMutex
    clients  map[string]*jira.Client // keyed by instance name
    logger   *logging.Logger
}

func NewManager(registry *Registry, logger *logging.Logger) *Manager
func (m *Manager) ClientFor(name string) (*jira.Client, error) // lazy-init; returns existing if healthy
func (m *Manager) Refresh(name string) error                    // re-create client for named instance
func (m *Manager) Close() error                                 // close all managed clients; flush resources
```

- `ClientFor` acquires a write lock only when the client does not yet exist or has been invalidated.
- Clients are constructed using `jira.NewClient(cfg.BaseURL, cfg.Username, cfg.APIToken, ...)` with
  per-instance timeout from `cfg.TimeoutSeconds` if non-zero.
- `Refresh` invalidates the existing client (releases connection pool) and constructs a new one.
- `Close` calls `client.Close()` (if the method exists) for every managed client; ignores nil clients.

**Steps:**
1. Implement `Manager` with `sync.RWMutex`-guarded client map.
2. Implement `ClientFor` — double-checked locking pattern: read lock first, upgrade to write lock only on miss.
3. Implement `Refresh` — write lock; replace existing entry.
4. Implement `Close` — iterate clients; best-effort close.
5. Unit tests: `ClientFor` for unknown instance returns error; second call returns same pointer; `Refresh` returns new pointer; `Close` called once does not panic on second call.

**Verification:**
```bash
go test -v -run TestManager ./internal/multiinstance/...
go vet ./internal/multiinstance/...
```
Expected: all pass, zero vet warnings.

---

### T3E-03 — Cross-Instance Search Fan-Out

**Goal:** Execute a JQL query against all (or a named subset of) registered instances concurrently
and merge the results into a unified, deduplicated response sorted by score or creation date.

**Phase:** 3 / Workstream E
**Requirement refs:** SPEC-017
**Dependencies:** T3E-02

**Expected changes:**
- `internal/multiinstance/fanout.go` — `FanOut`, `FanOutResult`, `InstanceResult`
- `internal/multiinstance/fanout_test.go`

**Design:**

```go
type InstanceResult struct {
    InstanceName string
    Issues       []jira.Issue
    Error        error        // nil on success; non-nil means partial failure
    Duration     time.Duration
}

type FanOutResult struct {
    Results      []InstanceResult
    MergedIssues []jira.Issue // deduplicated; keyed by "<instanceName>/<issueKey>"
    TotalFound   int
    Errors       []string     // per-instance error messages; empty on full success
}

// FanOut executes jql against all instances in manager (or filtered by instanceNames if non-empty).
// maxPerInstance caps results per instance (0 = server default, max 200).
// Context cancellation propagates to all in-flight requests.
func FanOut(ctx context.Context, m *Manager, jql string, instanceNames []string, maxPerInstance int) FanOutResult
```

Concurrency model:
- One goroutine per instance; results collected via a buffered channel sized to instance count.
- Each goroutine uses `m.ClientFor(name)` and calls `client.SearchIssues(ctx, jql, maxPerInstance)`.
- Partial failures (one instance down) do not block results from healthy instances.
- Deduplication key: `instanceName + "/" + issue.Key`. Cross-instance duplicate keys are kept
  with the instance name prefixed to avoid key collision in unified output.

**Steps:**
1. Implement `FanOut` — spin goroutines, collect `InstanceResult` via channel, build `FanOutResult`.
2. Merged issues sorted by `fields.created` descending (most recent first).
3. Partial-failure path: `FanOutResult.Errors` populated; `MergedIssues` contains results from healthy instances.
4. `instanceNames` filter: empty = all registered instances; non-empty = validate each name exists before launching.
5. Table-driven tests: single instance success; two instances success → merged + sorted; one instance error → partial result; empty JQL → valid empty response; context cancel mid-flight → all goroutines exit within 100 ms.

**Verification:**
```bash
go test -v -run TestFanOut ./internal/multiinstance/...
go test -race -run TestFanOut ./internal/multiinstance/...
go vet ./internal/multiinstance/...
```
Expected: all pass including race detector, zero vet warnings.

---

### T3E-04 — Instance Failover and Health-Check Routing

**Goal:** Probe each registered instance on a background schedule, mark unhealthy instances,
and surface health status so that routing decisions can skip degraded instances gracefully.

**Phase:** 3 / Workstream E
**Requirement refs:** SPEC-017
**Dependencies:** T3E-02

**Expected changes:**
- `internal/multiinstance/health.go` — `HealthChecker`, `InstanceHealth`, `HealthStatus`
- `internal/multiinstance/health_test.go`

**Design:**

```go
type HealthStatus string

const (
    StatusHealthy   HealthStatus = "healthy"
    StatusDegraded  HealthStatus = "degraded"
    StatusUnhealthy HealthStatus = "unhealthy"
    StatusUnknown   HealthStatus = "unknown"   // not yet probed
)

type InstanceHealth struct {
    Name        string
    Status      HealthStatus
    LastChecked time.Time
    Latency     time.Duration
    Error       string // last error message; empty if healthy
}

type HealthChecker struct {
    manager  *Manager
    interval time.Duration
    timeout  time.Duration
    mu       sync.RWMutex
    health   map[string]*InstanceHealth
    stop     chan struct{}
}

func NewHealthChecker(m *Manager, interval, timeout time.Duration) *HealthChecker
func (hc *HealthChecker) Start(ctx context.Context)            // launches background probe loop
func (hc *HealthChecker) Stop()                                // signals stop; waits for loop exit
func (hc *HealthChecker) Status(name string) InstanceHealth    // returns last known health
func (hc *HealthChecker) HealthyInstances() []string           // names of StatusHealthy instances
func (hc *HealthChecker) ProbeOnce(ctx context.Context) error  // synchronous probe of all instances
```

Probe logic:
- For each instance, call `GET /rest/api/3/myself` with the per-instance client; measure latency.
- Success (2xx) → `StatusHealthy`.
- HTTP 401/403 → `StatusUnhealthy` (auth failure; no retry benefit).
- Network error or timeout → count consecutive failures; `StatusDegraded` after 1, `StatusUnhealthy` after 3.
- `HealthyInstances()` used by `FanOut` when `instanceNames` is empty to skip unhealthy instances.

**Steps:**
1. Implement `HealthChecker` struct and `NewHealthChecker`.
2. Implement `ProbeOnce` — parallel probe per instance; update `health` map under write lock.
3. Implement `Start` — ticker loop calling `ProbeOnce`; exits on `ctx.Done()` or `Stop()`.
4. Implement `Stop` — close `stop` channel; wait for goroutine to exit (use `sync.WaitGroup`).
5. Implement `Status`, `HealthyInstances`.
6. Table-driven tests: healthy response → `StatusHealthy`; 401 → `StatusUnhealthy`; timeout → `StatusDegraded`; three consecutive failures → `StatusUnhealthy`; `Stop` does not deadlock.

**Verification:**
```bash
go test -v -run TestHealthChecker ./internal/multiinstance/...
go test -race -run TestHealthChecker ./internal/multiinstance/...
go vet ./internal/multiinstance/...
```
Expected: all pass including race detector, zero vet warnings.

---

### T3E-05 — Load-Balanced Request Routing

**Goal:** Route single-instance tool requests to the least-loaded healthy instance (or a
specific named instance when the caller specifies one), using a simple round-robin + health-aware
strategy.

**Phase:** 3 / Workstream E
**Requirement refs:** SPEC-017
**Dependencies:** T3E-04

**Expected changes:**
- `internal/multiinstance/router.go` — `Router`, `NewRouter`, `Route`, `RouteToInstance`
- `internal/multiinstance/router_test.go`

**Design:**

```go
type Router struct {
    manager *Manager
    health  *HealthChecker
    mu      sync.Mutex
    cursor  int // round-robin position
}

func NewRouter(m *Manager, hc *HealthChecker) *Router

// Route returns the next healthy client via round-robin over HealthyInstances().
// Returns ErrNoHealthyInstance if no healthy instances exist.
func (r *Router) Route(ctx context.Context) (*jira.Client, string, error)

// RouteToInstance returns the client for a specific named instance (regardless of health status).
// Callers should check health separately if needed.
func (r *Router) RouteToInstance(name string) (*jira.Client, error)
```

- `Route` is safe for concurrent use; `cursor` increments under `mu`.
- If all instances are unhealthy, returns `ErrNoHealthyInstance` (typed sentinel error).
- When only one instance is registered, `Route` always returns it (single-instance fast path).

**Steps:**
1. Implement `Router`, `NewRouter`.
2. Implement `Route` — call `hc.HealthyInstances()`, round-robin with mutex-guarded cursor.
3. Implement `RouteToInstance` — delegate to `m.ClientFor`.
4. Table-driven tests: two healthy instances → alternating selection; one healthy, one degraded → only healthy selected; zero healthy → `ErrNoHealthyInstance`; single instance → always returned; concurrent `Route` calls pass race detector.

**Verification:**
```bash
go test -v -run TestRouter ./internal/multiinstance/...
go test -race -run TestRouter ./internal/multiinstance/...
go vet ./internal/multiinstance/...
```
Expected: all pass including race detector, zero vet warnings.

---

### T3E-06 — Unified Cross-Instance Reporting

**Goal:** Aggregate analytics reports (issue counts by status, open-bug trends, SLA summary)
across all healthy instances, merging per-instance `reports.*` output into a single unified view.

**Phase:** 3 / Workstream E
**Requirement refs:** SPEC-017
**Dependencies:** T3E-03, T3E-05

**Expected changes:**
- `internal/multiinstance/unified_report.go` — `UnifiedReport`, `GenerateUnifiedReport`
- `internal/multiinstance/unified_report_test.go`

**Design:**

```go
type InstanceSummary struct {
    InstanceName  string
    IssueCount    int
    OpenCount     int
    InProgressCount int
    DoneCount     int
    StatusBreakdown map[string]int // full status → count
    Error         string          // non-empty if this instance failed
}

type UnifiedReport struct {
    GeneratedAt     time.Time
    Instances       []InstanceSummary
    TotalIssues     int
    TotalOpen       int
    TotalInProgress int
    TotalDone       int
    HealthySources  int // number of instances that contributed data
    Errors          []string
}

// GenerateUnifiedReport runs a summary JQL (e.g. a project filter or empty for all)
// against all healthy instances via FanOut, then aggregates the InstanceSummary data.
func GenerateUnifiedReport(ctx context.Context, m *Manager, hc *HealthChecker, jql string) UnifiedReport
```

Aggregation rules:
- `TotalIssues` = sum of all `InstanceSummary.IssueCount`.
- Status breakdown: accumulate per-instance `StatusBreakdown` maps; instances that error contribute
  zero counts but their error message appears in `UnifiedReport.Errors`.
- `HealthySources` = count of instances with non-empty issue data and no error.

**Steps:**
1. Implement `GenerateUnifiedReport` — call `FanOut`; for each `InstanceResult` build `InstanceSummary` by
   iterating `issue.Fields.Status.Name`; accumulate totals.
2. Implement aggregate totals from `InstanceSummary` slice.
3. Table-driven tests: two instances, known issue statuses → correct per-instance and total counts;
   one instance error → partial report with error recorded; zero instances → empty `UnifiedReport`;
   duplicate status names across instances merged correctly.

**Verification:**
```bash
go test -v -run TestUnifiedReport ./internal/multiinstance/...
go vet ./internal/multiinstance/...
```
Expected: all pass, zero vet warnings.

---

### T3E-07 — MCP Tools for Multi-Instance Operations

**Goal:** Expose Workstream E capabilities through seven MCP tools so AI agents can manage
instances, route queries, fan-out searches, and retrieve unified reports via the MCP protocol.

**Phase:** 3 / Workstream E
**Requirement refs:** SPEC-017, Functional Goal 1 (API Coverage)
**Dependencies:** T3E-01–T3E-06

**Expected changes:**
- `internal/tools/jira_multiinstance.go` — `RegisterMultiInstanceTools`
- `internal/tools/jira_multiinstance_test.go`
- `cmd/jira-mcp/main.go` — call `RegisterMultiInstanceTools`

**Tools to register:**

#### `list_jira_instances`
- **Input:** none required; optional `tag` (string) to filter by tag.
- **Action:** Call `registry.List()`; filter by tag if provided.
- **Output:** `{"instances": [{"name": "...", "base_url": "...", "tags": [...], "health": "..."}], "total": N}`.

#### `get_instance_health`
- **Input:** `instance_name` (string, optional — omit to get all).
- **Action:** Call `hc.Status(name)` or `hc.HealthyInstances()` for all.
- **Output:** `{"instance": "...", "status": "...", "latency_ms": N, "last_checked": "...", "error": "..."}` or array form.

#### `cross_instance_search`
- **Input:** `jql` (string, required), `instances` ([]string, optional — empty = all healthy), `max_per_instance` (int, optional, default 50, max 200).
- **Action:** Call `FanOut(ctx, manager, jql, instances, maxPerInstance)`.
- **Output:** `{"total_found": N, "healthy_sources": N, "issues": [{...issue with "instance" field appended}], "errors": [...]}`.

#### `route_jira_request`
- **Input:** `jql` (string, required), `prefer_instance` (string, optional).
- **Action:** If `prefer_instance` set, call `router.RouteToInstance(name)` + `SearchIssues`; else call `router.Route` + `SearchIssues`.
- **Output:** `{"routed_to": "...", "issue_count": N, "issues": [...]}`.

#### `add_jira_instance`
- **Input:** `name` (string, required), `base_url` (string, required), `username` (string, required), `api_token` (string, required), `tags` ([]string, optional).
- **Action:** Build `InstanceConfig`; call `registry.Register(cfg)`; call `manager.Refresh(name)` to initialize client.
- **Output:** `{"name": "...", "status": "registered"}`.
- **Security:** `api_token` must not appear in logs or output.

#### `remove_jira_instance`
- **Input:** `instance_name` (string, required).
- **Action:** Call `registry.Remove(name)`; clean up client in manager.
- **Output:** `{"name": "...", "status": "removed"}`.

#### `unified_instance_report`
- **Input:** `jql` (string, optional, default `""`), `include_errors` (bool, optional, default `true`).
- **Action:** Call `GenerateUnifiedReport(ctx, manager, hc, jql)`.
- **Output:** `{"generated_at": "...", "total_issues": N, "total_open": N, "total_in_progress": N, "total_done": N, "healthy_sources": N, "instances": [...InstanceSummary], "errors": [...]}`.

**Implementation rules (same as `jira_ai.go` pattern):**
- Typed input struct per tool with `json` + `jsonschema` tags.
- `security.SanitizeUserInput` on all user string inputs; `api_token` excluded from any logging.
- `validation.*` helpers for required-field and range checks.
- `logger.WithOperation("tool_name").Info(...)` at entry and exit.
- Record Prometheus metrics via `metrics.RecordMultiInstanceToolCall(toolName)` (added in this task).

**Steps:**
1. Add `RecordMultiInstanceToolCall(toolName string)` to `internal/metrics/metrics.go` — new counter `jira_multiinstance_tool_calls_total{tool}`.
2. Implement all 7 tool handlers in `internal/tools/jira_multiinstance.go`.
3. Register with `RegisterMultiInstanceTools(server *mcp.Server, registry *multiinstance.Registry, manager *multiinstance.Manager, hc *multiinstance.HealthChecker, router *multiinstance.Router, logger *logging.Logger)`.
4. Wire up `NewRegistry`, `NewManager`, `NewHealthChecker`, `NewRouter` in `cmd/jira-mcp/main.go`; call `RegisterMultiInstanceTools`.
5. Write table-driven unit tests for each tool handler using `testutil.NewMockServer()`.
6. Test: valid input → correct output shape; missing required field → validation error; `api_token` not in response; sanitize called on `jql`/`instance_name`/`name`.

**Verification:**
```bash
go test -v -run TestMultiInstanceTool ./internal/tools/...
go vet ./internal/tools/...
go build ./cmd/jira-mcp/...
```
Expected: all pass, binary builds cleanly, zero vet warnings.

---

### T3E-08 — Integration Tests & End-to-End Validation

**Goal:** Verify all Workstream E features end-to-end and confirm all exit criteria are met.

**Phase:** 3 / Workstream E
**Dependencies:** T3E-01–T3E-07

**Expected changes:**
- `test/integration/multiinstance_test.go`
- `docs/phases/phase-03/notes-workstream-e.md` (post-execution)

**Steps:**
1. Write `TestRegistryLifecycle` — register, list, remove, duplicate-name error.
2. Write `TestManagerClientLifecycle` — lazy init, refresh, close; uses `testutil.NewMockServer()` as instance endpoint.
3. Write `TestFanOutConcurrency` — two mock instances; assert merged results sorted by creation date; assert partial failure path.
4. Write `TestHealthCheckerProbe` — mock instance returning 200; assert `StatusHealthy`; mock returning 401 → `StatusUnhealthy`.
5. Write `TestRouterRoundRobin` — two healthy mock instances; assert alternating selection over 10 calls.
6. Write `TestUnifiedReportEndToEnd` — two mock instances with known issue sets; assert aggregate totals correct.
7. Write `TestCrossInstanceSearchTool` — use mock server(s); call `cross_instance_search` handler; assert output shape.
8. Run full test suite with race detector.
9. Run `go vet ./...` — confirm zero warnings.
10. Run coverage — confirm `internal/multiinstance` ≥ 80%.
11. Confirm all carry-forward baselines still green (see `docs/validation.md` baseline table).
12. Write `docs/phases/phase-03/notes-workstream-e.md` capturing deviations, lessons learned, follow-ups.

**Verification:**
```bash
go test -race ./...
go test -coverprofile=coverage.out ./internal/...
go tool cover -func=coverage.out
go vet ./...
```
Expected: all pass; `internal/multiinstance` ≥ 80%; all carry-forward packages still at or above their baseline coverage.

---

## Maintenance Tasks (Ongoing)

| ID | Title | Status |
|----|-------|--------|
| M-01 | Monitor Production Performance | 🔄 Ongoing |
| M-02 | Dependency Updates | 🔄 Ongoing |
| M-03 | Documentation Maintenance | 🔄 Ongoing |
