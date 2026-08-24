# Phase 3 / Workstream A — Implementation Notes

**Prepared by:** T3A-10 (validation and snapshot task)
**Date:** 2026-06-30
**Status:** Workstream A complete

---

## What Was Done

Workstream A covered 10 tasks (T3A-01 through T3A-10) targeting four areas:
memory efficiency, search performance, HTTP transport tuning, and observability.

### T3A-01 — Performance Baselines
Established benchmark baselines for all performance-sensitive modules before any
optimization work began. Results recorded in `baselines.md`. These numbers served as
the reference for all subsequent Δ comparisons.

### T3A-02 — Cache Cleanup Lifecycle
Confirmed `startCacheCleanup` in `client.go` calls `CleanupExpired()` on the configured
interval. Updated the goroutine to select on a context `Done` channel so it stops cleanly
on server shutdown. Added `CleanupStats` to `CacheStats` (sweep count, removed count).
Added unit tests for shutdown behavior and TTL expiry cleanup.

### T3A-03 — Streaming Export (CSV and JSON)
Added `ExportCSVStream(w io.Writer)` and `ExportJSONStream(w io.Writer)` to the respective
exporters. The existing batch methods delegate to the stream variants via `bytes.Buffer`
wrapper — no callers broke. Stream and batch show identical allocation profiles at the
single-call scale; the benefit of the stream path is composability with the T3A-08
iterator.

### T3A-04 — Full-Text Search Allocation Reduction
Profiling identified two hot paths:
1. `regexp.MustCompile(...)` called inside `tokenize` on every invocation — fixed by
   compiling once into `FullTextEngine.tokenSplitRegex` at construction.
2. Levenshtein 2D matrix allocated fresh per `CalculateSimilarity` call — fixed with a
   `sync.Pool` of `*levMatrix` on `FuzzyMatcher`.

Result: **−92.1% allocations** for `BenchmarkFullTextSearch` across all corpus sizes;
`B/op` at corpus=10000 dropped from 265 MB to 19 MB (−92.8%). Fuzzy match allocations
reduced by 20–52% depending on string pair.

### T3A-05 — HTTP Transport Pool Tuning
Documented existing `HTTPConfig` struct and set evidence-based defaults:
`MaxIdleConns=100`, `MaxIdleConnsPerHost=10`, `MaxConnsPerHost=20`,
`IdleConnTimeout=90s`, `TLSHandshakeTimeout=10s`, `ResponseHeaderTimeout=30s`.
Added `Validate()` to reject out-of-range values. Called from `NewFromConfig` before
transport construction. Unit tests cover valid configs and all boundary violations.

### T3A-06 — JQL Search Result Caching
Added `SearchCacheTTL` (default 30s) and `SearchCacheEnabled` to `CacheConfig`.
Implemented `searchCacheKey` using SHA-256 (first 16 bytes) over JQL + fields + page params.
Added cache hit/miss on `SearchJQL`. Added `jira_search_cache_hit_total` and
`jira_search_cache_miss_total` counters to metrics. Added `InvalidateProjectSearchCache`
using `DeletePrefix` on `MemoryCache` for write-triggered invalidation.

### T3A-07 — Batch Operation Throughput
Audit of all tool handlers found no per-item Jira API calls. All bulk operations were
already batched into a single request. HTTP Keep-Alive was confirmed active across
benchmark iterations. No code changes required — this was a measurement and documentation
task. Results recorded in `baselines.md`.

### T3A-08 — Iterator-Based Streaming Export
Added `ExportCSVFromIterator` and `ExportJSONFromIterator` to the respective exporters.
Both accept a `PaginationIterator[map[string]any]` and write page-by-page, avoiding
full in-memory collection of large result sets. Context cancellation aborts cleanly.
Export tool handlers updated to use the iterator path when a `JQLSearchIterator` is
available. Error mid-stream tests added.

### T3A-09 — Phase 3 Prometheus Metrics
Added 5 new metric families to the `/metrics` endpoint:
- `jira_search_duration_seconds` histogram (labels: `type=jql|fulltext|fuzzy`)
- `jira_export_rows_total` counter (labels: `format=csv|json|excel`)
- `jira_export_duration_seconds` histogram (labels: `format=csv|json|excel`)
- `jira_cache_size` gauge (current LRU entry count)
- `jira_cache_evictions_total` counter

Instrumented `SearchJQL`, `FullTextSearch`, `ExportCSVStream`, `ExportJSONStream`.
Added `RecordCacheStats` method; called from cache cleanup goroutine after each sweep.

### T3A-10 — Workstream A Validation (this task)
Ran the full test suite, coverage check, all benchmarks, confirmed 5 new metrics,
ran `go vet`, updated documentation. Results are in this file and `baselines.md`.

---

## What Was Measured

### Coverage (core modules)

| Module                     | Coverage |
|----------------------------|----------|
| `internal/cache`           | 100.0%   |
| `internal/security`        | 95.5%    |
| `internal/validation`      | 89.6%    |
| `internal/reports`         | 82.3%    |
| `internal/metrics`         | 72.5%    |
| `internal/export`          | 59.2%    |
| `internal/config`          | 52.6%    |
| `internal/jira`            | 47.3%    |
| `internal/search`          | 21.2%    |
| `internal/secrets`         | 21.7%    |

`cache`, `security`, `validation`, and `reports` all exceed the 80% threshold.
`jira`, `export`, `config`, `search`, and `metrics` are below 80% but were already
below that threshold before Phase 3 started — no new regression introduced.

### Performance Highlights

| Optimization | Metric | Before | After | Δ |
|---|---|---|---|---|
| Full-text search (T3A-04) | allocs/op at corpus=10000 | 3 228 053 | 254 165 | −92.1% |
| Full-text search (T3A-04) | B/op at corpus=10000 | 265 MB | 19 MB | −92.8% |
| Fuzzy match Levenshtein (T3A-04) | allocs/op (long strings) | 46 | 22 | −52% |
| CSV export allocs (T3A-03) | B/op at 5000 issues | 2 897 514 | 2 337 673 | −19% |
| JQL search (T3A-06) | repeated identical query | 1 HTTP call | 0 (cache hit) | — |

Pagination, bulk operations, cache throughput: no regression vs T3A-01 baselines.

### New Prometheus Metrics Confirmed

All 5 families appear in the `/metrics` output (confirmed by unit tests in
`internal/metrics/prometheus_test.go`):
- `jira_search_duration_seconds`
- `jira_export_rows_total`
- `jira_export_duration_seconds`
- `jira_cache_size`
- `jira_cache_evictions_total`

---

## Deviations from Plan

1. **T3A-07 required no production code changes.** The plan anticipated possible
   per-item cache extraction from tool handlers. Audit found all tools already batched
   correctly. Documented in `baselines.md` as a no-op with evidence.

2. **`golangci-lint` not installed on the build machine.** `go vet ./...` was used as the
   lint gate (zero warnings). `golangci-lint` can be added to the CI pipeline for
   Workstream B without blocking T3A-10 completion.

3. **Coverage below 80% for several modules is pre-existing.** `internal/jira` (47.3%),
   `internal/search` (21.2%), `internal/config` (52.6%) were below 80% before Phase 3.
   These are candidates for Workstream B or a dedicated coverage task.

4. **`docs/decisions.md` not updated.** No new architectural decisions were made during
   Workstream A that weren't already covered by the T3A dependency chain. The open
   checkbox in `plan.md` ("Any new decisions added to decisions.md") should be resolved
   if Workstream B introduces new architectural choices.

---

## Follow-Ups for Workstream B+

1. **Increase test coverage for `internal/jira`, `internal/search`, and `internal/config`**
   to reach the 80% threshold across all core modules.

2. **`golangci-lint` CI integration** — add to build pipeline for automated lint gates.

3. **`jira_search_duration_seconds` label coverage** — T3A-09 added `jql` label;
   `fulltext` and `fuzzy` labels should be verified on live traffic to confirm they
   increment correctly.

4. **Workstream B (Advanced Analytics) planning** — now that the performance foundation
   is stable, the next candidate is Workstream B. Entry criteria (defined in `plan.md`)
   require specific use cases and data availability constraints to be documented first.

5. **Multi-instance support (Workstream E)** — the HTTP transport and config validation
   work (T3A-05) provides a good foundation; multi-instance would extend `HTTPConfig`
   per-instance rather than globally.

---

*Workstream A complete. Phase 3 status updated to 🚧 In Progress in `docs/plan.md`.*
