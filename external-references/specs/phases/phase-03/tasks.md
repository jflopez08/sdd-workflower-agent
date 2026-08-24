# Current Tasks - Jira MCP Server

**Current Phase:** Phase 3 — Workstream A: Performance Optimization  
**Last Update:** 2026-06-01  
**Status:** 📋 Ready to Execute — Workstream A approved

---

## Phase 3 / Workstream A: Performance Optimization

### Objectives

Improve throughput, latency consistency, memory efficiency, and large-result handling for production workloads. All work must be evidence-driven: baselines first, implementation second.

**Phase 3 entry criteria met:**
- [x] Workstream A selected as first candidate
- [x] Tasks broken into small, verifiable units
- [x] Validation procedures defined in [`validation.md`](validation.md)
- [x] Risks documented in [`phases/phase-03/plan.md`](phases/phase-03/plan.md)

---

### T3A-01: Establish performance baselines

**Goal:** Capture baseline benchmark results for all performance-sensitive modules before any optimization work begins.

**Phase:** 3 / Workstream A  
**Links:** SPEC-013, [`phases/phase-03/plan.md`](phases/phase-03/plan.md)  
**Expected changes:** No production code changes. New benchmark files in `internal/jira/`, `internal/search/`, `internal/export/`, `internal/cache/`.

**Steps:**
1. Add `BenchmarkJQLSearch` and `BenchmarkCollectAll` benchmarks to `internal/jira/pagination_test.go` covering page sizes 10, 50, 100, 1000.
2. Add `BenchmarkFullTextSearch` to `internal/search/fulltext_test.go` with corpora of 100, 1000, and 10 000 issues.
3. Add `BenchmarkFuzzyMatch` to `internal/search/fuzzy_test.go` with varied string lengths.
4. Add `BenchmarkCSVExport` and `BenchmarkExcelExport` to `internal/export/` test files covering 100, 1000, 5000 issues.
5. Add `BenchmarkCacheGet` and `BenchmarkCacheSet` to `internal/cache/memory_test.go` under concurrent load (use `b.RunParallel`).
6. Run all benchmarks and record results as `docs/phases/phase-03/baselines.md` with Go version, platform, and timestamp.

**Verification:**
```bash
go test -bench=. -benchmem -count=3 ./internal/jira/... > /tmp/bench-jira.txt
go test -bench=. -benchmem -count=3 ./internal/search/... > /tmp/bench-search.txt
go test -bench=. -benchmem -count=3 ./internal/export/... > /tmp/bench-export.txt
go test -bench=. -benchmem -count=3 ./internal/cache/... > /tmp/bench-cache.txt
# All benchmarks must complete without error
# Results saved to docs/phases/phase-03/baselines.md
```

**Dependencies:** None. First task; all others depend on this.

---

### T3A-02: Add background cache sweep goroutine to client lifecycle

**Goal:** Ensure expired cache entries are evicted proactively on a configurable interval so memory growth from stale entries is bounded.

**Phase:** 3 / Workstream A  
**Links:** SPEC-007, SPEC-013  
**Expected changes:** `internal/jira/client.go`, `internal/config/config.go` (if `CleanupInterval` is not already exposed), `internal/cache/memory_test.go`.

**Background:** `MemoryCache.CleanupExpired()` exists in [`internal/cache/memory.go`](../internal/cache/memory.go) but `startCacheCleanup()` in `client.go` must be confirmed to call it on the configured interval. This task verifies and hardens that path.

**Steps:**
1. Read `client.go:startCacheCleanup` — confirm it calls `CleanupExpired()` on the interval from `cfg.Cache.CleanupInterval`.
2. If the goroutine does not respect context cancellation (server shutdown), update it to select on a context `Done` channel.
3. Add a `CleanupStats` field to `CacheStats` recording total sweep runs and total removed entries since start.
4. Expose the updated stats via the existing `Cache.Stats()` return value (no interface change needed; extend `CacheStats` struct).
5. Add a unit test `TestCacheCleanupOnShutdown` in `internal/cache/memory_test.go` that verifies the sweep goroutine stops when context is cancelled.
6. Add a unit test that inserts N entries with 1ms TTL, sleeps, triggers `CleanupExpired`, and asserts `Size == 0`.

**Verification:**
```bash
go test ./internal/cache/... -v -run TestCacheCleanup
go test ./internal/jira/... -v -run TestCacheCleanup
go vet ./internal/cache/... ./internal/jira/...
```

**Dependencies:** T3A-01 (baselines captured first so any cache perf change is measurable).

---

### T3A-03: Implement streaming export for large result sets

**Goal:** Allow CSV and JSON exports to write directly to an `io.Writer` rather than buffering the entire result in memory, so exports of 5000+ issues do not allocate proportionally large byte slices.

**Phase:** 3 / Workstream A  
**Links:** SPEC-010, SPEC-013  
**Expected changes:** `internal/export/csv.go`, `internal/export/json.go`, new `internal/export/stream_test.go`.

**Steps:**
1. Add `ExportCSVStream(issues []map[string]any, options *CSVExportOptions, w io.Writer) error` to `CSVExporter`. Reuse field extraction logic from the existing `ExportToCSV`; write each row immediately rather than accumulating in `bytes.Buffer`.
2. Add `ExportJSONStream(issues []map[string]any, options *JSONExportOptions, w io.Writer) error` to the JSON exporter. Emit opening `[`, then each JSON-encoded issue followed by `,` or `]`, to avoid a full in-memory `json.Marshal` of the slice.
3. Keep the existing `ExportToCSV` / `ExportToJSON` methods intact and backed by the stream variants (`bytes.Buffer` wrapper) so no callers break.
4. Add `BenchmarkCSVStream` and `BenchmarkJSONStream` benchmarks in `internal/export/stream_test.go` for 1000 and 5000 issues. Compare allocations against the original batch variants.
5. Update export tool handlers in `internal/tools/` to use the stream variants when an `io.Writer` target is available; fall back to batch otherwise.

**Verification:**
```bash
go test ./internal/export/... -v
go test -bench=BenchmarkCSV -benchmem ./internal/export/...
go test -bench=BenchmarkJSON -benchmem ./internal/export/...
# Streaming variants must allocate < 20% of batch variant allocs/op at 5000 issues
go vet ./internal/export/...
```

**Dependencies:** T3A-01 (baseline allocs must be recorded before comparison is meaningful).

---

### T3A-04: Profile and reduce full-text search allocations

**Goal:** Identify and eliminate top allocating paths in `internal/search/fulltext.go` and `internal/search/fuzzy.go` using CPU and memory profiles, then verify improvement against T3A-01 baselines.

**Phase:** 3 / Workstream A  
**Links:** SPEC-009, SPEC-013  
**Expected changes:** `internal/search/fulltext.go`, `internal/search/fuzzy.go`, possibly `internal/search/fulltext_test.go`.

**Steps:**
1. Generate CPU and memory profiles for `BenchmarkFullTextSearch` (from T3A-01):
   ```bash
   go test -bench=BenchmarkFullTextSearch -cpuprofile=cpu.prof -memprofile=mem.prof ./internal/search/
   go tool pprof -top cpu.prof
   go tool pprof -top mem.prof
   ```
2. Record top-3 allocation sites in `docs/phases/phase-03/baselines.md`.
3. Where regex patterns are constructed per-call in `fulltext.go`, move them to compiled `*regexp.Regexp` values cached at the `FullTextSearcher` struct level (not package-level globals).
4. In `fuzzy.go`, review the Levenshtein matrix allocation per `CalculateSimilarity` call — replace with a pre-allocated matrix on `FuzzyMatcher` (protected by the existing or new sync.Pool if concurrent access is needed).
5. Re-run `BenchmarkFullTextSearch` and `BenchmarkFuzzyMatch` and record the delta.
6. All existing search tests must still pass — no behavioral changes.

**Verification:**
```bash
go test ./internal/search/... -v
go test -bench=BenchmarkFullTextSearch -benchmem ./internal/search/
go test -bench=BenchmarkFuzzyMatch -benchmem ./internal/search/
go vet ./internal/search/...
# allocs/op for BenchmarkFullTextSearch must decrease vs T3A-01 baseline
```

**Dependencies:** T3A-01.

---

### T3A-05: Tune HTTP transport connection pool settings

**Goal:** Ensure `MaxIdleConns`, `MaxIdleConnsPerHost`, `MaxConnsPerHost`, and `IdleConnTimeout` in [`internal/jira/client.go`](../internal/jira/client.go) are driven by documented, tunable config defaults that reflect realistic Jira Cloud concurrency patterns rather than whatever Go's `http.Transport` defaults happen to be.

**Phase:** 3 / Workstream A  
**Links:** SPEC-004, SPEC-013  
**Expected changes:** `internal/config/config.go` (default values), `internal/jira/client.go` (comment + validation), `internal/config/config_test.go`.

**Steps:**
1. Read `internal/config/config.go` — find the `HTTP` section defaults.
2. Document current defaults and the rationale for each field in a comment block above the `HTTPConfig` struct.
3. Set evidence-based defaults:
   - `MaxIdleConns: 100`
   - `MaxIdleConnsPerHost: 10`
   - `MaxConnsPerHost: 20`
   - `IdleConnTimeout: 90s`
   - `TLSHandshakeTimeout: 10s`
   - `ResponseHeaderTimeout: 30s`
4. Add a `Validate()` method on `HTTPConfig` that returns an error if any value is outside a safe operational range (e.g., `MaxConnsPerHost > 100` is rejected with a clear message).
5. Call `cfg.HTTP.Validate()` in `NewFromConfig` before constructing the transport.
6. Add unit tests for `HTTPConfig.Validate()` covering valid configs and each out-of-range condition.

**Verification:**
```bash
go test ./internal/config/... -v
go vet ./internal/config/... ./internal/jira/...
# Config validation test must cover valid + boundary cases
```

**Dependencies:** T3A-01 (have baseline), T3A-02 (cache lifecycle stable before client changes).

---

### T3A-06: Add query result caching for JQL searches

**Goal:** Cache JQL search results using a short TTL (configurable, default 30s) keyed on a stable hash of the JQL string + field list, so repeated identical queries from AI agents within a session avoid redundant Jira API calls.

**Phase:** 3 / Workstream A  
**Links:** SPEC-008, SPEC-013  
**Expected changes:** `internal/jira/client.go` (or a dedicated `search_cache.go`), `internal/jira/client_test.go`, `internal/config/config.go`.

**Steps:**
1. Add `SearchCacheTTL time.Duration` and `SearchCacheEnabled bool` to `config.CacheConfig`.
2. Implement `searchCacheKey(jql string, fields []string, pageSize int, pageToken string) string` — produce a stable SHA-256 hex key (use `crypto/sha256`; truncate to first 16 bytes for compactness). Add this as a package-private function in `internal/jira/`.
3. In `Client.SearchJQL`, check the cache before making the HTTP call. On miss, execute and store the raw response map with `SearchCacheTTL`. On cache hit, return the cached value directly.
4. Add a `jira_search_cache_hit_total` and `jira_search_cache_miss_total` counter to `internal/metrics/` and increment them from `SearchJQL`.
5. Ensure cached entries are invalidated on any write operation to the same project (issue create/update/transition): add a `InvalidateProjectSearchCache(projectKey string)` helper that performs a prefix-scan delete on the cache (extend `Cache` interface with `DeletePrefix(prefix string)` or implement in `MemoryCache` directly).
6. Write unit tests:
   - Cache hit: same JQL called twice, HTTP client called once.
   - Cache miss: different JQL bypasses cache.
   - Cache disabled: no caching occurs.
   - Invalidation: create/update operation clears matching cache entries.

**Verification:**
```bash
go test ./internal/jira/... -v -run TestSearchCache
go test ./internal/cache/... -v -run TestDeletePrefix
go test -bench=BenchmarkJQLSearch -benchmem ./internal/jira/
go vet ./internal/jira/... ./internal/cache/... ./internal/metrics/...
# Repeated identical JQL must show cache hit in stats
```

**Dependencies:** T3A-01, T3A-02 (cache lifecycle stable), T3A-05 (client config validation in place).

---

### T3A-07: Benchmark and validate batch operation throughput

**Goal:** Measure and document the throughput of bulk operations (bulk issue creation, bulk field updates, bulk transitions) and identify any per-item overhead that can be reduced without changing Jira API constraints.

**Phase:** 3 / Workstream A  
**Links:** SPEC-002, SPEC-013  
**Expected changes:** `internal/jira/client_test.go` or a new `internal/jira/bulk_bench_test.go`. Potentially `internal/tools/` if a batch path can avoid repeated cache lookups per item.

**Steps:**
1. Identify all tool handlers in `internal/tools/` that iterate over a list and call the Jira client once per item (e.g., bulk create, bulk link, bulk label). Use `grep -rn "for.*range" internal/tools/` to find candidates.
2. For each candidate, add a `BenchmarkBulk*` benchmark that exercises the handler with N=10, 50, 100 items using an `httptest.Server` mock that returns 200ms latency.
3. Check whether each loop shares a single HTTP connection or creates a new one per iteration. Document findings in `docs/phases/phase-03/baselines.md`.
4. If any tool re-fetches the same cacheable resource (e.g., project metadata) inside the loop, extract the fetch to before the loop and pass it in — this is the minimal safe optimization.
5. Do not pipeline Jira API calls that are not idempotent or that have ordering guarantees required by callers.
6. Record post-optimization benchmark deltas.

**Verification:**
```bash
go test -bench=BenchmarkBulk -benchmem ./internal/jira/...
go test ./internal/tools/... -v
go vet ./internal/tools/... ./internal/jira/...
# No behavioral changes; only allocation/time improvements
```

**Dependencies:** T3A-01, T3A-05.

---

### T3A-08: Export pipeline — stream large paginated results without full collect

**Goal:** Allow the export tools to export results from a `JQLSearchIterator` page-by-page rather than calling `CollectAll` first, so exporting 10 000+ issues does not require holding all issues in memory simultaneously.

**Phase:** 3 / Workstream A  
**Links:** SPEC-010, SPEC-013  
**Expected changes:** `internal/export/csv.go`, `internal/export/json.go`, `internal/jira/pagination.go`, `internal/tools/` (export tool handlers).

**Steps:**
1. Add `ExportCSVFromIterator(ctx context.Context, iter PaginationIterator[map[string]any], options *CSVExportOptions, w io.Writer) error` to `CSVExporter`.
2. Add `ExportJSONFromIterator(ctx context.Context, iter PaginationIterator[map[string]any], options *JSONExportOptions, w io.Writer) error` to the JSON exporter.
3. Each function must: write the header/opening, then call `iter.Next()` in a loop writing each page's rows, then write the footer/closing. Context cancellation must abort cleanly.
4. Update the export tool handlers in `internal/tools/` to use the iterator-based variant when a `JQLSearchIterator` is available. The existing batch path remains as fallback.
5. Add a `BenchmarkExportFromIterator` in `internal/export/` using a mock iterator that returns 20 pages × 500 issues. Compare peak RSS allocation with `runtime.ReadMemStats` before/after.
6. Add error path tests: iterator returns error mid-stream — output writer must receive a partial-but-valid-up-to-error stream and the function must return the error.

**Verification:**
```bash
go test ./internal/export/... -v
go test -bench=BenchmarkExportFromIterator -benchmem ./internal/export/...
go vet ./internal/export/... ./internal/tools/...
# Peak allocs for 10k-issue export must be < 2x single-page allocs
```

**Dependencies:** T3A-01, T3A-03 (streaming write layer), T3A-06 (search cache in place).

---

### T3A-09: Add Phase 3 performance metrics to Prometheus endpoint

**Goal:** Expose benchmark-relevant counters and histograms on the existing `/metrics` endpoint so production performance can be validated from live traffic rather than only from synthetic benchmarks.

**Phase:** 3 / Workstream A  
**Links:** SPEC-005, SPEC-013  
**Expected changes:** `internal/metrics/`, `internal/jira/client.go`, `internal/search/fulltext.go`, `internal/export/`.

**New metrics to add:**
- `jira_search_duration_seconds` histogram (labels: `type=jql|fulltext|fuzzy`) — already partially present; verify Phase 2 coverage and add missing labels.
- `jira_export_rows_total` counter (labels: `format=csv|json|excel`) — total rows exported.
- `jira_export_duration_seconds` histogram (labels: `format=csv|json|excel`) — time to complete an export.
- `jira_cache_size` gauge — current LRU entries (from `CacheStats.Size`).
- `jira_cache_evictions_total` counter — from `CacheStats.Evictions`.

**Steps:**
1. Read `internal/metrics/` to understand existing metric registration patterns. Do not duplicate registered names.
2. Add the above metrics following the existing registration approach.
3. Instrument `SearchJQL`, `FullTextSearch`, `CSVExporter.ExportCSVStream`, `JSONExporter.ExportJSONStream` to record observations.
4. Instrument cache stats: add a `RecordCacheStats(stats CacheStats)` method to the metrics collector that updates the gauge and counter.
5. Call `RecordCacheStats` from the cache cleanup goroutine after each sweep.
6. Add unit tests that verify each metric is incremented/observed by its instrumented path.

**Verification:**
```bash
go test ./internal/metrics/... -v
go test ./internal/jira/... -v -run TestMetrics
go test ./internal/export/... -v -run TestMetrics
curl http://localhost:9090/metrics | grep -E "jira_search_duration|jira_export|jira_cache"
# All 5 new metric families must appear in the output
go vet ./internal/metrics/... ./internal/jira/... ./internal/export/...
```

**Dependencies:** T3A-02, T3A-03, T3A-06.

---

### T3A-10: Workstream A — validation, regression check, and phase snapshot prep

**Goal:** Confirm all Workstream A tasks collectively meet the Phase 3 exit criteria for performance optimization, with no regression in correctness, coverage, or existing validation gates.

**Phase:** 3 / Workstream A  
**Links:** SPEC-013, [`validation.md`](validation.md), [`phases/phase-03/plan.md`](phases/phase-03/plan.md)

**Steps:**
1. Run the full test suite and confirm it passes:
   ```bash
   go test ./...
   ```
2. Run coverage check and confirm core modules remain above 80%:
   ```bash
   go test ./internal/... -coverprofile=coverage.out
   go tool cover -func=coverage.out | tail -1
   ```
3. Run all Workstream A benchmarks and compare against T3A-01 baselines. Record final results in `docs/phases/phase-03/baselines.md`.
4. Confirm all 5 new Prometheus metrics appear on the metrics endpoint.
5. Run lint:
   ```bash
   golangci-lint run ./...
   ```
6. Update `docs/phases/phase-03/plan.md` readiness checklist — mark all Workstream A items done.
7. Create `docs/phases/phase-03/notes.md` capturing: what changed, what was measured, deviations from the plan, follow-ups for Workstream B+.
8. When all checks pass, update root `plan.md` Phase 3 status from `📋 Planned` to `🚧 In Progress (Workstream A complete)`.

**Verification:**
```bash
go test ./...                          # all pass
go test ./internal/... -cover          # >80% for all core modules
go test -bench=. -benchmem ./...       # all benchmarks run without error
golangci-lint run ./...                # zero new warnings
```

**Dependencies:** T3A-01 through T3A-09 all complete.

---

## Maintenance Tasks

### M-01: Monitor Production Performance
**Status:** 🔄 Ongoing

```bash
curl http://localhost:9090/metrics
curl http://localhost:9090/health/ready
tail -f /var/log/jira-mcp/server.log
```

---

### M-02: Dependency Updates
**Status:** 🔄 Ongoing

```bash
go list -u -m all
go list -json -m all | nancy sleuth
go get -u ./...
go mod tidy
```

---

### M-03: Documentation Maintenance
**Status:** 🔄 Ongoing

---

## Completed Phases

### Phase 1: Core Functionality & Production Readiness ✅
**Status:** Complete (v0.1.0 - v1.4.0)  
**Completion Date:** 2026-03-30  
**Details:** See [`phases/phase-01/`](phases/phase-01/)

**Key Deliverables:**
- 70 tools (56 Platform + 14 JSM)
- Comprehensive error handling
- Rate limiting and retry logic
- Caching and metrics
- Secrets management
- Integration tests

### Phase 2: Advanced Search & Query Improvements ✅
**Status:** Complete (v1.5.0 - v1.8.0)  
**Completion Date:** 2026-05-12  
**Details:** See [`phases/phase-02/`](phases/phase-02/)

**Key Deliverables:**
- 31 new tools (total: 101)
- Advanced search filters
- Full-text search with fuzzy matching
- Export (CSV, JSON, Excel)
- Saved searches and smart filters
- Search templates and subscriptions

---

## Task Status Legend

- 🔄 **Ongoing** - Continuous maintenance task
- 📋 **Planned** - Scheduled for future phase
- 🚧 **In Progress** - Currently being worked on
- ✅ **Complete** - Task finished and verified
- ⏸️ **Paused** - Temporarily on hold
- ❌ **Cancelled** - No longer needed

---

## Notes

- Phase 3 Workstream A tasks are executable — all preconditions met
- Tasks are ordered by dependency; T3A-01 must run first
- Phase 3 Workstreams B–E remain in backlog pending Workstream A completion
- See [`plan.md`](plan.md) for overall roadmap
- See [`requirements.md`](requirements.md) for project requirements
- See [`constitution.md`](constitution.md) for project rules
- See [`phases/phase-03/plan.md`](phases/phase-03/plan.md) for Workstream A context

---

## Phase 3 / Workstream B: Advanced Analytics ✅ Complete (2026-07-01)

### Objectives

Extend the existing report and search foundations with analytics capabilities that give AI agents
and development teams actionable decision-support: trend analysis, burndown/velocity reporting,
forecasting, and anomaly detection. All work is incremental, evidence-grounded, and backward
compatible.

**Workstream B entry criteria met:**
- [x] Specific user-facing analytics use cases are defined (trend, burndown, velocity, anomaly)
- [x] Data availability and correctness constraints documented (uses existing Jira API fields only)
- [x] Output formats agreed (structured Go types consumable by export and MCP tools)
- [x] Performance impact constraints documented (analytics computed from search result slices; no new polling or background goroutines unless explicitly requested)
- [x] Risks documented in `plan.md` (this directory)

**Preconditions from Workstream A carry forward:**
- [x] T3B-00a: Bring `internal/search` coverage ≥ 80% — achieved 82.4%
- [x] T3B-00b: Bring `internal/jira` coverage ≥ 80% — achieved 82.8%
- [x] T3B-00c: Add `golangci-lint` to CI pipeline — `.golangci.yml` added, zero warnings

---

### T3B-00a: Raise `internal/search` test coverage to ≥ 80% ✅

**Status:** Complete (82.4% achieved)
**Goal:** Close the coverage gap in `internal/search` (was 21.2%) before Workstream B adds new surface area.
**Expected changes:** `internal/search/*_test.go` — extended table-driven tests across analytics, fulltext, fuzzy, saved, smart_filters, subscriptions, suggestions, templates.
**Verification:** `go test ./internal/search/... -race -coverprofile=search.out && go tool cover -func=search.out | grep total` → ≥ 80%
**Dependencies:** None. Ran in parallel with T3B-00b.

---

### T3B-00b: Raise `internal/jira` test coverage to ≥ 80% ✅

**Status:** Complete (82.8% achieved)
**Goal:** Close the coverage gap in `internal/jira` (was 47.3%) before Workstream B analytics queries.
**Expected changes:** `internal/jira/client_test.go`, `internal/jira/query_builder_test.go`, `internal/jira/types_test.go`, `internal/jira/errors_test.go`.
**Verification:** `go test ./internal/jira/... -race -coverprofile=jira.out && go tool cover -func=jira.out | grep total` → ≥ 80%
**Dependencies:** None. Ran in parallel with T3B-00a.

---

### T3B-00c: Add `golangci-lint` to the CI build pipeline ✅

**Status:** Complete
**Goal:** Automate lint gating on every build.
**Expected changes:** `.golangci.yml` (new; enables errcheck, govet, staticcheck, gosimple, ineffassign, unused, gofmt; timeout 5m).
**Verification:** `golangci-lint run ./...` → zero warnings; `go vet ./...` → zero warnings.
**Dependencies:** None. Completed before T3B-01 so new code is gated from the start.

---

### T3B-01: Implement issue trend analysis in `internal/reports` ✅

**Status:** Complete
**Goal:** Add `TrendAnalyzer`/`ComputeTrend` to `internal/reports` — daily/weekly/monthly issue-creation/resolution bucketing, net-open, rolling 7-period average.
**Files:** `internal/reports/trend.go` (new), `internal/reports/trend_test.go` (new).
**Key types:** `TrendBucket`, `TrendReport`.
**Verification:** `go test ./internal/reports/... -v -run TestTrend && go test ./internal/reports/... -race && go vet ./internal/reports/...`
**Dependencies:** T3B-00c.

---

### T3B-02: Implement sprint burndown and velocity computation ✅

**Status:** Complete
**Goal:** Add `BurndownCalculator`/`ComputeBurndown` and `VelocityCalculator`/`ComputeVelocity` to `internal/reports`.
**Files:** `internal/reports/burndown.go` (new), `internal/reports/burndown_test.go` (new).
**Key types:** `BurndownPoint`, `BurndownReport`, `VelocityEntry`, `VelocityReport`.
**Design constraint:** Works purely from a flat issue slice (no direct Jira sprint API call).
**Verification:** `go test ./internal/reports/... -v -run TestBurndown && go test ./internal/reports/... -v -run TestVelocity && go test ./internal/reports/... -race`
**Dependencies:** T3B-01, T3B-00c.

---

### T3B-03: Implement configurable metric definitions in `internal/reports` ✅

**Status:** Complete
**Goal:** `ComputeMetrics` over dot-path fields; count/sum/avg/p50/p95/p99 aggregations.
**Files:** `internal/reports/metrics.go` (new), `internal/reports/metrics_test.go` (new).
**Key types:** `MetricAggregation`, `MetricDefinition`, `MetricResult`.
**Verification:** `go test ./internal/reports/... -v -run TestMetric && go test ./internal/reports/... -race && go vet ./internal/reports/...`
**Dependencies:** T3B-00c.

---

### T3B-04: Add anomaly detection for issue volume and cycle time ✅

**Status:** Complete
**Goal:** Z-score rolling-window anomaly detection (`DetectTrendAnomalies`) and IQR outlier detection (`DetectOutlierIssues`). Pure Go — no external ML library.
**Files:** `internal/reports/anomaly.go` (new), `internal/reports/anomaly_test.go` (new).
**Key types:** `AnomalyFlag`, `AnomalyReport`.
**Verification:** `go test ./internal/reports/... -v -run TestAnomaly && go test ./internal/reports/... -race && go vet ./internal/reports/...`
**Dependencies:** T3B-01 (uses `TrendReport`), T3B-00c.

---

### T3B-05: Add analytics MCP tools to `internal/tools` ✅

**Status:** Complete
**Goal:** Expose 6 analytics MCP tools via `RegisterAnalyticsTools`. Delegates to `internal/reports`.
**Files:** `internal/tools/jira_analytics.go` (new), `internal/tools/jira_analytics_test.go` (new).
**New tools:** `jira_get_trend_report`, `jira_get_burndown`, `jira_get_velocity`, `jira_compute_metrics`, `jira_detect_anomalies`, `jira_detect_outlier_issues`.
**Modified:** `cmd/jira-mcp/main.go` (added `RegisterAnalyticsTools` call).
**Verification:** `go test ./internal/tools/... -v -run TestAnalytics && go test ./internal/tools/... -race && go build ./cmd/jira-mcp/...`
**Dependencies:** T3B-01, T3B-02, T3B-03, T3B-04.

---

### T3B-06: Add analytics Prometheus metrics and dashboard report output format ✅

**Status:** Complete
**Goal:** Instrument 6 analytics tools with Prometheus observability; add `DashboardReport` bundling all analytics sections.
**Files:** `internal/reports/dashboard.go` (new), `internal/reports/dashboard_test.go` (new).
**Modified:** `internal/metrics/metrics.go` (RecordAnalyticsCall/Duration/Error), `internal/metrics/prometheus.go` (3 new families), `internal/reports/generator.go` (ReportTypeDashboard).
**New metrics:** `jira_analytics_calls_total`, `jira_analytics_duration_seconds`, `jira_analytics_errors_total`.
**Verification:** `go test ./internal/reports/... -v -run TestDashboard && go test ./internal/metrics/... -v -run TestAnalyticsMetrics && go test ./internal/reports/... -race`
**Dependencies:** T3B-01 through T3B-05, T3B-00c.

---

### T3B-07: Workstream B — validation, regression check, and coverage confirmation ✅

**Status:** Complete (2026-07-01)
**Goal:** Confirm all Workstream B tasks meet Phase 3 exit criteria with no regression.

**Final verification results:**
- `go test ./... -race` → ✅ All pass
- `internal/search` coverage → ✅ 82.4% (≥80%)
- `internal/jira` coverage → ✅ 82.8% (≥80%)
- `internal/reports` coverage → ✅ 88.1% (≥80%)
- `golangci-lint run ./...` → ✅ 0 issues
- `go build ./cmd/jira-mcp/... ./cmd/jira-cli/...` → ✅ Clean
- 3 Prometheus analytics metric families → ✅ Present
- 6 analytics MCP tools registered → ✅ Confirmed

**See:** `notes-workstream-b.md` for deviations and follow-ups.

**Dependencies:** T3B-00a, T3B-00b, T3B-00c, T3B-01 through T3B-06 all complete.
