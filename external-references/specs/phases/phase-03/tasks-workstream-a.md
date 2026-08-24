# Phase 3 / Workstream A Tasks — Performance Optimization (Snapshot)

**Phase:** Phase 3 / Workstream A
**Snapshot date:** 2026-06-30
**Status:** ✅ Complete

> Frozen snapshot. Do not edit. See `docs/tasks.md` for current work.

---

## Phase 3 / Workstream A: Performance Optimization

### Objectives

Improve throughput, latency consistency, memory efficiency, and large-result handling for production workloads. All work must be evidence-driven: baselines first, implementation second.

**Phase 3 entry criteria met:**
- [x] Workstream A selected as first candidate
- [x] Tasks broken into small, verifiable units
- [x] Validation procedures defined in `validation-workstream-a.md`
- [x] Risks documented in `plan.md`

---

### T3A-01: Establish performance baselines ✅

**Goal:** Capture baseline benchmark results for all performance-sensitive modules before any optimization work begins.

**Phase:** 3 / Workstream A  
**Links:** SPEC-013, `plan.md`  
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

### T3A-02: Add background cache sweep goroutine to client lifecycle ✅

**Goal:** Ensure expired cache entries are evicted proactively on a configurable interval so memory growth from stale entries is bounded.

**Phase:** 3 / Workstream A  
**Links:** SPEC-007, SPEC-013  
**Expected changes:** `internal/jira/client.go`, `internal/config/config.go` (if `CleanupInterval` is not already exposed), `internal/cache/memory_test.go`.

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

### T3A-03: Implement streaming export for large result sets ✅

**Goal:** Allow CSV and JSON exports to write directly to an `io.Writer` rather than buffering the entire result in memory, so exports of 5000+ issues do not allocate proportionally large byte slices.

**Phase:** 3 / Workstream A  
**Links:** SPEC-010, SPEC-013  
**Expected changes:** `internal/export/csv.go`, `internal/export/json.go`, new `internal/export/stream_test.go`.

**Steps:**
1. Add `ExportCSVStream(issues []map[string]any, options *CSVExportOptions, w io.Writer) error` to `CSVExporter`.
2. Add `ExportJSONStream(issues []map[string]any, options *JSONExportOptions, w io.Writer) error` to the JSON exporter.
3. Keep the existing `ExportToCSV` / `ExportToJSON` methods intact and backed by the stream variants (`bytes.Buffer` wrapper) so no callers break.
4. Add `BenchmarkCSVStream` and `BenchmarkJSONStream` benchmarks in `internal/export/stream_test.go` for 1000 and 5000 issues.
5. Update export tool handlers in `internal/tools/` to use the stream variants when an `io.Writer` target is available.

**Verification:**
```bash
go test ./internal/export/... -v
go test -bench=BenchmarkCSV -benchmem ./internal/export/...
go test -bench=BenchmarkJSON -benchmem ./internal/export/...
go vet ./internal/export/...
```

**Dependencies:** T3A-01 (baseline allocs must be recorded before comparison is meaningful).

---

### T3A-04: Profile and reduce full-text search allocations ✅

**Goal:** Identify and eliminate top allocating paths in `internal/search/fulltext.go` and `internal/search/fuzzy.go` using CPU and memory profiles, then verify improvement against T3A-01 baselines.

**Phase:** 3 / Workstream A  
**Links:** SPEC-009, SPEC-013  
**Expected changes:** `internal/search/fulltext.go`, `internal/search/fuzzy.go`, possibly `internal/search/fulltext_test.go`.

**Steps:**
1. Generate CPU and memory profiles for `BenchmarkFullTextSearch`.
2. Record top-3 allocation sites in `baselines.md`.
3. Move per-call `regexp.MustCompile(...)` to compiled values cached at the struct level.
4. Replace per-call Levenshtein matrix allocation with `sync.Pool` on `FuzzyMatcher`.
5. Re-run benchmarks and record the delta.
6. All existing search tests must still pass.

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

### T3A-05: Tune HTTP transport connection pool settings ✅

**Goal:** Ensure `MaxIdleConns`, `MaxIdleConnsPerHost`, `MaxConnsPerHost`, and `IdleConnTimeout` are driven by documented, tunable config defaults.

**Phase:** 3 / Workstream A  
**Links:** SPEC-004, SPEC-013  
**Expected changes:** `internal/config/config.go`, `internal/jira/client.go`, `internal/config/config_test.go`.

**Steps:**
1. Document current defaults and rationale above the `HTTPConfig` struct.
2. Set evidence-based defaults: `MaxIdleConns=100`, `MaxIdleConnsPerHost=10`, `MaxConnsPerHost=20`, `IdleConnTimeout=90s`, `TLSHandshakeTimeout=10s`, `ResponseHeaderTimeout=30s`.
3. Add `Validate()` on `HTTPConfig` — rejects out-of-range values with a clear error.
4. Call `cfg.HTTP.Validate()` in `NewFromConfig` before constructing the transport.
5. Add unit tests for `HTTPConfig.Validate()` covering valid configs and each out-of-range condition.

**Verification:**
```bash
go test ./internal/config/... -v
go vet ./internal/config/... ./internal/jira/...
```

**Dependencies:** T3A-01, T3A-02.

---

### T3A-06: Add query result caching for JQL searches ✅

**Goal:** Cache JQL search results using a short TTL (default 30s) keyed on a stable hash of the JQL string + field list, so repeated identical queries avoid redundant Jira API calls.

**Phase:** 3 / Workstream A  
**Links:** SPEC-008, SPEC-013  
**Expected changes:** `internal/jira/client.go`, `internal/jira/client_test.go`, `internal/config/config.go`.

**Steps:**
1. Add `SearchCacheTTL time.Duration` and `SearchCacheEnabled bool` to `config.CacheConfig`.
2. Implement `searchCacheKey` — stable SHA-256 hex key (first 16 bytes).
3. In `Client.SearchJQL`, check cache before HTTP call; store on miss.
4. Add `jira_search_cache_hit_total` and `jira_search_cache_miss_total` counters.
5. Add `InvalidateProjectSearchCache(projectKey string)` using `DeletePrefix`.
6. Write unit tests: cache hit, cache miss, cache disabled, invalidation.

**Verification:**
```bash
go test ./internal/jira/... -v -run TestSearchCache
go test ./internal/cache/... -v -run TestDeletePrefix
go test -bench=BenchmarkJQLSearch -benchmem ./internal/jira/
go vet ./internal/jira/... ./internal/cache/... ./internal/metrics/...
```

**Dependencies:** T3A-01, T3A-02, T3A-05.

---

### T3A-07: Benchmark and validate batch operation throughput ✅

**Goal:** Measure and document the throughput of bulk operations and identify any per-item overhead.

**Phase:** 3 / Workstream A  
**Links:** SPEC-002, SPEC-013  
**Expected changes:** `internal/jira/client_test.go` or `internal/jira/bulk_bench_test.go`. Potentially `internal/tools/` if a batch path can avoid repeated cache lookups per item.

**Steps:**
1. Identify tool handlers iterating over a list with per-item Jira client calls.
2. Add `BenchmarkBulk*` benchmarks with N=10, 50, 100 items using an `httptest.Server` mock.
3. Confirm HTTP connection reuse across loop iterations.
4. Document findings in `baselines.md`.
5. Extract pre-loop any cacheable resource fetched inside the loop.

**Verification:**
```bash
go test -bench=BenchmarkBulk -benchmem ./internal/jira/...
go test ./internal/tools/... -v
go vet ./internal/tools/... ./internal/jira/...
```

**Dependencies:** T3A-01, T3A-05.

---

### T3A-08: Export pipeline — stream large paginated results without full collect ✅

**Goal:** Allow the export tools to export from a `JQLSearchIterator` page-by-page rather than calling `CollectAll` first.

**Phase:** 3 / Workstream A  
**Links:** SPEC-010, SPEC-013  
**Expected changes:** `internal/export/csv.go`, `internal/export/json.go`, `internal/jira/pagination.go`, `internal/tools/`.

**Steps:**
1. Add `ExportCSVFromIterator(ctx, iter, options, w)` to `CSVExporter`.
2. Add `ExportJSONFromIterator(ctx, iter, options, w)` to the JSON exporter.
3. Each function must write header/opening, loop via `iter.Next()`, write footer/closing; context cancellation aborts cleanly.
4. Update export tool handlers to use the iterator variant when a `JQLSearchIterator` is available.
5. Add `BenchmarkExportFromIterator` with 20 pages × 500 issues.
6. Add error path tests: iterator error mid-stream.

**Verification:**
```bash
go test ./internal/export/... -v
go test -bench=BenchmarkExportFromIterator -benchmem ./internal/export/...
go vet ./internal/export/... ./internal/tools/...
```

**Dependencies:** T3A-01, T3A-03, T3A-06.

---

### T3A-09: Add Phase 3 performance metrics to Prometheus endpoint ✅

**Goal:** Expose benchmark-relevant counters and histograms on `/metrics` so production performance can be validated from live traffic.

**Phase:** 3 / Workstream A  
**Links:** SPEC-005, SPEC-013  
**Expected changes:** `internal/metrics/`, `internal/jira/client.go`, `internal/search/fulltext.go`, `internal/export/`.

**New metrics added:**
- `jira_search_duration_seconds` histogram (labels: `type=jql|fulltext|fuzzy`)
- `jira_export_rows_total` counter (labels: `format=csv|json|excel`)
- `jira_export_duration_seconds` histogram (labels: `format=csv|json|excel`)
- `jira_cache_size` gauge (current LRU entry count)
- `jira_cache_evictions_total` counter

**Steps:**
1. Register metrics following existing patterns; do not duplicate names.
2. Instrument `SearchJQL`, `FullTextSearch`, `ExportCSVStream`, `ExportJSONStream`.
3. Add `RecordCacheStats(stats CacheStats)` to the metrics collector; call from cleanup goroutine.
4. Add unit tests verifying each metric is incremented by its instrumented path.

**Verification:**
```bash
go test ./internal/metrics/... -v
go test ./internal/jira/... -v -run TestMetrics
go test ./internal/export/... -v -run TestMetrics
curl http://localhost:9090/metrics | grep -E "jira_search_duration|jira_export|jira_cache"
go vet ./internal/metrics/... ./internal/jira/... ./internal/export/...
```

**Dependencies:** T3A-02, T3A-03, T3A-06.

---

### T3A-10: Workstream A — validation, regression check, and phase snapshot prep ✅

**Goal:** Confirm all Workstream A tasks collectively meet Phase 3 exit criteria, with no regression in correctness, coverage, or existing validation gates.

**Phase:** 3 / Workstream A  
**Links:** SPEC-013, `validation-workstream-a.md`, `plan.md`

**Steps:**
1. Run full test suite: `go test ./...`
2. Run coverage check: `go test ./internal/... -coverprofile=coverage.out`
3. Run all Workstream A benchmarks; record final results in `baselines.md`.
4. Confirm all 5 new Prometheus metrics appear on `/metrics`.
5. Run lint: `golangci-lint run ./...`
6. Update `plan.md` readiness checklist — mark all Workstream A items done.
7. Create `notes-workstream-a.md` capturing: what changed, what was measured, deviations, follow-ups.
8. Update root `plan.md` Phase 3 status.

**Verification:**
```bash
go test ./...
go test ./internal/... -cover
go test -bench=. -benchmem ./...
golangci-lint run ./...
```

**Dependencies:** T3A-01 through T3A-09 all complete.
