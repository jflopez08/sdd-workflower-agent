# Current Validation - Jira MCP Server

**Current Status:** ✅ Production Ready / 📋 Phase 3 Workstream A validation defined
**Last Validation:** 2026-05-12
**Next Validation:** Per T3A task execution (T3A-01 first)

---

## Production Validation Summary

| Category | Status | Last Checked |
|----------|--------|--------------|
| All Tools Working | ✅ Pass | 2026-05-12 |
| Performance Targets | ✅ Pass | 2026-05-12 |
| Security Compliance | ✅ Pass | 2026-05-12 |
| Test Coverage | ✅ Pass | 2026-05-12 |
| Documentation | ✅ Pass | 2026-05-12 |
| Build System | ✅ Pass | 2026-05-12 |

---

## Current System Validation

### System Health Check

**Validation:**
```bash
# Check server health
curl http://localhost:9090/health/ready
# Expected: 200 OK

# Check metrics
curl http://localhost:9090/metrics | grep jira_
# Expected: Metrics present

# Verify all tools registered
grep "RegisterTool" cmd/jira-mcp/main.go | wc -l
# Expected: 101
```

**Result:** ✅ All systems operational

---

### Tool Count Verification

**Requirement:** 101 tools (70 Phase 1 + 31 Phase 2)

**Validation:**
```bash
# Count Jira Platform tools
grep "RegisterTool" cmd/jira-mcp/main.go | grep "jira_" | wc -l
# Expected: 56

# Count JSM tools
grep "RegisterTool" cmd/jira-mcp/main.go | grep "jsm_" | wc -l
# Expected: 14

# Count Phase 2 tools
grep "RegisterTool" cmd/jira-mcp/main.go | grep -E "advanced_search|text_search|export|save_search|search_folder|search_template|smart_filter|search_subscription" | wc -l
# Expected: 31

# Total
grep "RegisterTool" cmd/jira-mcp/main.go | wc -l
# Expected: 101
```

**Result:** ✅ PASS - 101 tools registered

---

### Performance Validation

**Requirements:**
- P95 latency < 2s for uncached operations
- Cache hit rate 60-80%
- Query building < 100ms
- Full-text search < 500ms
- Export 1000+ issues/second

**Validation:**
```bash
# Check metrics
curl http://localhost:9090/metrics | grep -E "jira_request_duration|jira_cache"

# Run benchmarks
go test -bench=. ./internal/jira
go test -bench=. ./internal/search
go test -bench=. ./internal/export
```

**Result:** ✅ PASS - All performance targets met

---

### Security Validation

**Requirements:**
- No credentials in logs
- Input validation 100% coverage
- Request sanitization implemented
- Secrets management supported

**Validation:**
```bash
# Check for credentials in logs
grep -i "token\|password\|secret" /var/log/jira-mcp/server.log
# Expected: No matches

# Run security tests
go test ./internal/validation -v
go test ./internal/security -v
go test ./internal/secrets -v
```

**Result:** ✅ PASS - Security requirements met

---

### Test Coverage Validation

**Requirement:** >80% coverage for core modules

**Validation:**
```bash
# Check core module coverage
go test ./internal/jira -cover
# Expected: >80%

go test ./internal/cache -cover
# Expected: >80%

go test ./internal/config -cover
# Expected: >80%

# Generate coverage report
go test ./... -coverprofile=coverage.out
go tool cover -html=coverage.out -o coverage.html
```

**Result:** ✅ PASS - 88.1% coverage for core modules

---

## Completed Phase Validation

### Phase 1 Validation ✅
**Status:** Complete and validated  
**Date:** 2026-03-30  
**Details:** See [`phases/phase-01/validation.md`](phases/phase-01/validation.md)

**Summary:**
- 70 tools implemented and tested
- 88.1% test coverage achieved
- All performance targets met
- Zero critical bugs
- Production deployment successful

---

### Phase 2 Validation ✅
**Status:** Complete and validated  
**Date:** 2026-05-12  
**Details:** See [`phases/phase-02/validation.md`](phases/phase-02/validation.md)

**Summary:**
- 31 new tools implemented and tested
- All search features working
- Export formats validated
- Saved searches functional
- Performance targets exceeded

---

## Phase 3 / Workstream A Validation

### V3A-01: Baseline benchmarks captured

**Requirement:** Benchmark suites exist and produce reproducible results before any optimization work begins.

**Pass criteria:**
- `go test -bench=. -benchmem -count=3 ./internal/jira/...` — completes without error; includes `BenchmarkJQLSearch`, `BenchmarkCollectAll`
- `go test -bench=. -benchmem -count=3 ./internal/search/...` — completes; includes `BenchmarkFullTextSearch`, `BenchmarkFuzzyMatch`
- `go test -bench=. -benchmem -count=3 ./internal/export/...` — completes; includes `BenchmarkCSVExport`, `BenchmarkExcelExport`
- `go test -bench=. -benchmem -count=3 ./internal/cache/...` — completes; includes `BenchmarkCacheGet`, `BenchmarkCacheSet`
- Results recorded in `docs/phases/phase-03/baselines.md` with Go version, platform, and timestamp

**Fail criteria:** Any benchmark panics, crashes, or is missing. Baselines file absent.

---

### V3A-02: Cache sweep lifecycle correctness

**Requirement:** Expired entries are swept proactively; sweep goroutine stops on context cancellation; stats track sweep activity.

**Pass criteria:**
```bash
go test ./internal/cache/... -v -run TestCacheCleanup
# TestCacheCleanupOnShutdown passes — goroutine stops within 100ms of context cancel
# TestCacheCleanupExpired passes — expired entries removed after sweep
go test ./internal/jira/... -v -run TestCacheCleanup
go vet ./internal/cache/... ./internal/jira/...
```

**Fail criteria:** Goroutine leaks (detected with `goleak`), entries not removed after TTL + sweep interval, stats not updated.

---

### V3A-03: Streaming export — allocation improvement

**Requirement:** Streaming CSV and JSON export allocates measurably less than batch export for 5000+ issues, with no behavioral regression.

**Pass criteria:**
```bash
go test ./internal/export/... -v
# All existing export tests pass unchanged
go test -bench=BenchmarkCSVStream -benchmem ./internal/export/...
go test -bench=BenchmarkJSONStream -benchmem ./internal/export/...
# allocs/op for stream variants < 20% of batch variants at 5000 issues
go vet ./internal/export/...
```

**Fail criteria:** Existing `ExportToCSV` / `ExportToJSON` callers break. Stream output differs from batch output for the same input. Allocation improvement not achieved.

---

### V3A-04: Full-text search allocation reduction

**Requirement:** `BenchmarkFullTextSearch` and `BenchmarkFuzzyMatch` allocs/op decrease vs T3A-01 baselines; no behavioral changes to search results.

**Pass criteria:**
```bash
go test ./internal/search/... -v
# All existing search tests pass
go test -bench=BenchmarkFullTextSearch -benchmem ./internal/search/
go test -bench=BenchmarkFuzzyMatch -benchmem ./internal/search/
# allocs/op lower than documented baseline in docs/phases/phase-03/baselines.md
go vet ./internal/search/...
```

**Fail criteria:** Search results change for any existing test fixture. Profile-identified allocation sites still present at the same rate.

---

### V3A-05: HTTP transport config validation

**Requirement:** `HTTPConfig.Validate()` rejects out-of-range values with clear error messages; documented defaults are applied.

**Pass criteria:**
```bash
go test ./internal/config/... -v
# HTTPConfig.Validate() tests cover: valid config, MaxConnsPerHost > 100, zero timeout, negative values
go vet ./internal/config/... ./internal/jira/...
```

**Fail criteria:** Invalid config values are accepted silently. Defaults not documented in struct comment.

---

### V3A-06: JQL search result caching

**Requirement:** Identical JQL queries within TTL window hit cache; write operations invalidate matching entries; caching can be disabled.

**Pass criteria:**
```bash
go test ./internal/jira/... -v -run TestSearchCache
# Cache hit: HTTP call count == 1 for two identical JQL calls within TTL
# Cache miss: different JQL hits HTTP each time
# Cache disabled: no caching occurs
# Invalidation: project write clears matching search cache entries
go test ./internal/cache/... -v -run TestDeletePrefix
go test -bench=BenchmarkJQLSearch -benchmem ./internal/jira/
go vet ./internal/jira/... ./internal/cache/... ./internal/metrics/...
```

**Fail criteria:** Cache not invalidated after write operations to same project. Stale results returned beyond TTL. Caching occurs when `SearchCacheEnabled = false`.

---

### V3A-07: Bulk operation throughput baseline documented

**Requirement:** Bulk operation benchmarks exist and per-item overhead from redundant cache fetches is eliminated where safe.

**Pass criteria:**
```bash
go test -bench=BenchmarkBulk -benchmem ./internal/jira/...
go test ./internal/tools/... -v
# No behavioral change to any tool handler
go vet ./internal/tools/... ./internal/jira/...
# Findings documented in docs/phases/phase-03/baselines.md
```

**Fail criteria:** Any tool handler changes behavior. Idempotency guarantee broken for non-idempotent operations.

---

### V3A-08: Paginated export without full collect

**Requirement:** Iterator-based export variants complete a 10 000-issue export with peak allocation < 2× single-page allocation; context cancellation aborts cleanly; mid-stream iterator errors are propagated.

**Pass criteria:**
```bash
go test ./internal/export/... -v
# BenchmarkExportFromIterator passes
# Error propagation test: mid-stream error returns error, writer receives partial output
go test -bench=BenchmarkExportFromIterator -benchmem ./internal/export/...
go vet ./internal/export/... ./internal/tools/...
```

**Fail criteria:** `CollectAll` still called for exports using iterator. Context cancellation leaves goroutines running. Mid-stream error is swallowed.

---

### V3A-09: Phase 3 Prometheus metrics present

**Requirement:** All 5 new metric families appear on `/metrics` and are incremented by their instrumented paths.

**Pass criteria:**
```bash
go test ./internal/metrics/... -v
go test ./internal/jira/... -v -run TestMetrics
go test ./internal/export/... -v -run TestMetrics
# Unit tests confirm each metric increments on its path
# Integration smoke test:
curl http://localhost:9090/metrics | grep -E "jira_search_duration_seconds|jira_export_rows_total|jira_export_duration_seconds|jira_cache_size|jira_cache_evictions_total"
# All 5 families present
go vet ./internal/metrics/... ./internal/jira/... ./internal/export/...
```

**Fail criteria:** Any metric family absent. Duplicate Prometheus registration panics. Metric not incremented by its code path.

---

### V3A-10: Workstream A regression gate (merge readiness)

**Requirement:** Full suite passes, coverage maintained, lint clean, benchmarks recorded, no new warnings.

**Pass criteria:**
```bash
go test ./...
# Exit 0

go test ./internal/... -coverprofile=coverage.out
go tool cover -func=coverage.out | grep total
# total coverage ≥ 80%

go test -bench=. -benchmem ./...
# All benchmarks complete; results recorded

golangci-lint run ./...
# Zero new warnings vs pre-Phase-3 baseline
```

**Fail criteria:** Any test fails. Coverage drops below 80%. New lint warnings introduced. Any benchmark panics or times out.

---

## Phase 3 / Workstream B Validation ✅ Complete (2026-07-01)

### V3B-00a: `internal/search` coverage ≥ 80%

**Requirement:** Package-level coverage reaches or exceeds 80% after test additions.

**Pass criteria:**
```bash
go test ./internal/search/... -race -coverprofile=search.out
go tool cover -func=search.out | grep total
# total ≥ 80.0%
```

**Result:** ✅ 82.4% achieved.
**Fail criteria:** Coverage below 80%. Any race detected.

---

### V3B-00b: `internal/jira` coverage ≥ 80%

**Requirement:** Package-level coverage reaches or exceeds 80% after test additions.

**Pass criteria:**
```bash
go test ./internal/jira/... -race -coverprofile=jira.out
go tool cover -func=jira.out | grep total
# total ≥ 80.0%
```

**Result:** ✅ 82.8% achieved.
**Fail criteria:** Coverage below 80%. Any race detected.

---

### V3B-00c: `golangci-lint` reports zero warnings

**Requirement:** `.golangci.yml` present at repo root; lint run produces no issues.

**Pass criteria:**
```bash
golangci-lint run ./...   # exit 0, zero issues
go vet ./...              # exit 0
```

**Result:** ✅ Zero issues after fixing 4 pre-existing formatting/ineffassign issues. See `notes-workstream-b.md`.
**Fail criteria:** Any new lint warning. `.golangci.yml` absent.

---

### V3B-01: Trend analysis correctness

**Requirement:** `ComputeTrend` produces contiguous buckets over the requested range, correct net-open accumulation, and valid rolling averages.

**Pass criteria:**
```bash
go test ./internal/reports/... -v -run TestTrend
go test ./internal/reports/... -race
go vet ./internal/reports/...
```

- Daily granularity over 30 days → exactly 30 contiguous `TrendBucket` entries
- Zero-activity gaps are filled (not omitted)
- `RollingAvg == 0` for buckets with fewer than 7 predecessors
- Empty issue slice → `TrendReport` with zero totals, no panic
- Invalid granularity → descriptive error returned

**Result:** ✅ All assertions pass.
**Fail criteria:** Incorrect bucket count. Panic on any input. Missing gap fill.

---

### V3B-02: Burndown and velocity correctness

**Requirement:** `ComputeBurndown` produces a contiguous daily series; `ComputeVelocity` computes correct average and trend slope.

**Pass criteria:**
```bash
go test ./internal/reports/... -v -run TestBurndown
go test ./internal/reports/... -v -run TestVelocity
go test ./internal/reports/... -race
```

- 14-day sprint → exactly 14 contiguous `BurndownPoint` entries
- `VelocityReport` with 3 sprints → non-zero `AverageVelocity`, valid `TrendSlope`
- Unrecognised story-points field → graceful fallback to 0, no error
- `endDate` before `startDate` → descriptive error

**Result:** ✅ All assertions pass.
**Fail criteria:** Wrong point count. Panic on missing field. No error on inverted dates.

---

### V3B-03: Custom metric definitions correctness

**Requirement:** `ComputeMetrics` supports all 6 aggregations; filter and dot-path navigation work correctly.

**Pass criteria:**
```bash
go test ./internal/reports/... -v -run TestMetric
go test ./internal/reports/... -race
go vet ./internal/reports/...
```

- `AggP95` over 100 float values → correct percentile (within 1% tolerance)
- `AggCount` with filter → subset count only
- Three-level dot-path → correct value extraction
- Missing field → `Missing` counter incremented, `Value == 0`
- Invalid `MetricDefinition` → descriptive error returned

**Result:** ✅ All assertions pass.

---

### V3B-04: Anomaly detection correctness

**Requirement:** Z-score detection flags true spikes; IQR detection flags true outlier tails; no false positives on flat data.

**Pass criteria:**
```bash
go test ./internal/reports/... -v -run TestAnomaly
go test ./internal/reports/... -race
go vet ./internal/reports/...
```

- Synthetic `TrendReport` with one bucket 4× baseline → exactly one `AnomalyFlag` with `Severity == "high"`
- `DetectOutlierIssues` on known distribution → flags only values beyond 1.5×IQR
- All-identical values (stddev == 0) → no flags, no panic
- `windowSize < 2` or `threshold ≤ 0` → descriptive error

**Result:** ✅ All assertions pass.

---

### V3B-05: Analytics MCP tools registered and functional

**Requirement:** All 6 analytics tools registered; each handles valid requests, empty results, and invalid inputs correctly.

**Pass criteria:**
```bash
go test ./internal/tools/... -v -run TestAnalytics
go test ./internal/tools/... -race
go build ./cmd/jira-mcp/...
# Startup log confirms 6 analytics tools registered
```

- Valid request → structured analytics result returned
- Empty JQL result → empty/zero report, no error
- Invalid `granularity` → descriptive error
- Invalid date format → descriptive error
- All 6 tools present: `jira_get_trend_report`, `jira_get_burndown`, `jira_get_velocity`, `jira_compute_metrics`, `jira_detect_anomalies`, `jira_detect_outlier_issues`

**Result:** ✅ All tools registered and tested.
**Fail criteria:** Any tool absent at startup. Panic on invalid input. Build failure.

---

### V3B-06: Analytics Prometheus metrics present

**Requirement:** All 3 new analytics metric families appear on the `/metrics` endpoint.

**Pass criteria:**
```bash
curl http://localhost:9090/metrics | grep jira_analytics
# Expected: jira_analytics_calls_total, jira_analytics_duration_seconds, jira_analytics_errors_total
go test ./internal/metrics/... -v -run TestAnalyticsMetrics
```

**Result:** ✅ All 3 families confirmed in `prometheus.go`.
**Fail criteria:** Any family absent. Duplicate registration panic.

---

### V3B-07: Workstream B full regression gate

**Requirement:** Full suite passes, all required packages ≥ 80%, lint clean, build clean.

**Pass criteria:**
```bash
go test ./... -race                          # all pass, exit 0
go test ./internal/... -coverprofile=cov.out
go tool cover -func=cov.out | grep -E "internal/(search|jira|reports)"
# internal/search ≥ 80%, internal/jira ≥ 80%, internal/reports ≥ 80%
golangci-lint run ./...                      # zero new warnings
go build ./cmd/jira-mcp/... ./cmd/jira-cli/... # clean build
```

**Results (2026-07-01):**
- `go test ./... -race` → ✅ All pass
- `internal/search` → ✅ 82.4%
- `internal/jira` → ✅ 82.8%
- `internal/reports` → ✅ 88.1%
- `golangci-lint` → ✅ 0 issues
- Build → ✅ Clean

**Fail criteria:** Any test failure, coverage below threshold, lint warning, or build error.

---

## Ongoing Validation Tasks

### Daily Checks
- [ ] Health endpoint responding
- [ ] Metrics being collected
- [ ] No error spikes in logs
- [ ] API rate limits not exceeded

### Weekly Checks
- [ ] Review error logs for patterns
- [ ] Check cache hit rates
- [ ] Monitor performance metrics
- [ ] Review user feedback

### Monthly Checks
- [ ] Run full test suite
- [ ] Update dependencies
- [ ] Security scan
- [ ] Performance benchmarks
- [ ] Documentation review

---

## Validation Procedures

### For New Features

When adding new features, validate:

1. **Functionality**
   ```bash
   # Run feature tests
   go test ./internal/... -run TestNewFeature -v
   ```

2. **Performance**
   ```bash
   # Run benchmarks
   go test -bench=BenchmarkNewFeature ./internal/...
   ```

3. **Security**
   ```bash
   # Check for vulnerabilities
   go test ./internal/validation -v
   go test ./internal/security -v
   ```

4. **Integration**
   ```bash
   # Run integration tests
   go test -tags=integration ./test/integration -v
   ```

5. **Documentation**
   - Update README.md
   - Add examples
   - Update API documentation

---

### For Bug Fixes

When fixing bugs, validate:

1. **Regression Test**
   ```bash
   # Add test for bug
   # Verify test fails before fix
   # Verify test passes after fix
   go test ./internal/... -run TestBugFix -v
   ```

2. **Related Functionality**
   ```bash
   # Run all tests in affected module
   go test ./internal/affected-module -v
   ```

3. **Integration**
   ```bash
   # Run integration tests
   go test -tags=integration ./test/integration -v
   ```

---

### For Releases

Before releasing, validate:

1. **All Tests Pass**
   ```bash
   go test ./...
   ```

2. **Build Succeeds**
   ```bash
   ./scripts/build.sh vX.Y.Z
   ```

3. **Integration Tests Pass**
   ```bash
   go test -tags=integration ./test/integration -v
   ```

4. **Performance Benchmarks**
   ```bash
   go test -bench=. ./...
   ```

5. **Security Scan**
   ```bash
   go list -json -m all | nancy sleuth
   ```

6. **Documentation Updated**
   - README.md
   - CHANGELOG.md
   - Release notes

---

## Validation Checklist Template

Use this checklist for validating new work:

### Functionality
- [ ] All new features working as expected
- [ ] Edge cases handled
- [ ] Error messages clear and actionable
- [ ] Input validation implemented

### Testing
- [ ] Unit tests added
- [ ] Integration tests added (if applicable)
- [ ] Test coverage >80% for new code
- [ ] All tests passing

### Performance
- [ ] Benchmarks run
- [ ] Performance targets met
- [ ] No memory leaks
- [ ] No race conditions

### Security
- [ ] Input validation implemented
- [ ] No credentials in logs
- [ ] Request sanitization applied
- [ ] Security scan passed

### Documentation
- [ ] README.md updated
- [ ] API documentation updated
- [ ] Examples added
- [ ] CHANGELOG.md updated

### Code Quality
- [ ] Code formatted (`gofmt`)
- [ ] No linter warnings
- [ ] Code reviewed
- [ ] Constitution rules followed

---

## Validation History

### v1.9.0 — Workstream B (2026-07-01)
- ✅ Workstream B (Advanced Analytics) complete
- ✅ 6 analytics MCP tools registered and tested
- ✅ `internal/reports` coverage 88.1%
- ✅ `internal/search` coverage 82.4%, `internal/jira` coverage 82.8%
- ✅ 3 Prometheus analytics metric families added
- ✅ golangci-lint zero issues

### v1.9.0 — Workstream A (2026-06-30)
- ✅ Workstream A (Performance Optimization) complete
- ✅ Full test suite pass
- ✅ 5 new Prometheus metrics added
- ✅ −92% allocs in full-text search
- ✅ Streaming export, JQL cache, HTTP config validation

### v1.8.1 (2026-05-12)
- ✅ Build system fixes validated
- ✅ All 101 tools verified working
- ✅ Performance targets confirmed
- ✅ Security compliance verified

### v1.8.0 (2026-05-10)
- ✅ Phase 2 complete validation
- ✅ 31 new tools validated
- ✅ Saved searches functional
- ✅ Smart filters working

### v1.7.0 (2026-05-01)
- ✅ Export functionality validated
- ✅ Report generation working
- ✅ Bulk operations tested

### v1.6.0 (2026-04-20)
- ✅ Full-text search validated
- ✅ Fuzzy matching working
- ✅ Search suggestions functional

### v1.5.0 (2026-04-10)
- ✅ Advanced search validated
- ✅ Query builder working
- ✅ Search templates functional

### v1.4.0 (2026-03-30)
- ✅ Phase 1 complete validation
- ✅ 70 tools verified
- ✅ Production deployment successful

---

## Notes

- All validation procedures are documented and repeatable
- Automated validation runs in CI/CD pipeline
- Manual validation required for production releases
- Validation results archived for audit trail
- See phase-specific validation documents for detailed test cases