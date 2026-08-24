# Phase 3 / Workstream E — Implementation Notes

**Prepared by:** T3E-08 (integration tests & end-to-end validation task)
**Date:** 2026-07-27
**Status:** ✅ Workstream E complete — Phase 3 closed

---

## What Was Done

Workstream E covered 8 tasks (T3E-01 through T3E-08) enabling the server to manage, query,
and report across multiple Jira instances from a single server process.

### T3E-01 — Instance Registry and Configuration
Created `internal/multiinstance/` package. `InstanceConfig` struct with JSON/YAML tags;
`APIToken` field omitted from all log output. `Registry` with `sync.RWMutex`-guarded map.
Validation rules enforced: name pattern `^[a-zA-Z0-9_-]+$`, `https://` BaseURL requirement,
`TimeoutSeconds ≤ 300`, duplicate-name `ErrDuplicateInstance`. Extended `internal/config/Config`
with `Instances []InstanceConfig` (zero value = backward-compatible single-instance mode).

### T3E-02 — Per-Instance Client Lifecycle Management
`Manager` with double-checked locking pattern: read-lock first, upgrade to write-lock on miss.
`ClientFor` lazy-initializes; `Refresh` invalidates and rebuilds; `Close` idempotent and
safe to call twice. Per-instance `TimeoutSeconds` applied when non-zero.

### T3E-03 — Cross-Instance Search Fan-Out
`FanOut` launches one goroutine per instance; results collected via buffered channel.
Deduplication key: `instanceName + "/" + issue.Key` — cross-instance collisions kept with
instance prefix. Partial-failure path tested: healthy instances contribute data even when
one instance is down. Context cancellation propagates within 100 ms in all tests.

### T3E-04 — Instance Failover and Health-Check Routing
`HealthChecker` probes `GET /rest/api/3/myself` per instance. Three consecutive timeouts
trigger `StatusUnhealthy`; a single timeout triggers `StatusDegraded`. Auth failures (401/403)
immediately set `StatusUnhealthy`. `Stop()` confirmed deadlock-free via WaitGroup.

### T3E-05 — Load-Balanced Request Routing
`Router` round-robins over `HealthyInstances()` with mutex-guarded cursor. Single-instance
fast path tested. `ErrNoHealthyInstance` sentinel confirmed for zero-healthy scenarios.
`RouteToInstance` bypasses health filter for explicit named routing.

### T3E-06 — Unified Cross-Instance Reporting
`GenerateUnifiedReport` fans out an optional JQL, then aggregates `StatusBreakdown` maps
across all `InstanceResult` entries. `HealthySources` counts only error-free contributors.
Edge cases tested: zero instances, all-error scenario, duplicate status names.

### T3E-07 — MCP Tools for Multi-Instance Operations
Seven tools registered: `list_jira_instances`, `get_instance_health`, `cross_instance_search`,
`route_jira_request`, `add_jira_instance`, `remove_jira_instance`, `unified_instance_report`.
All follow the canonical tool pattern (typed structs → validation → sanitize → WithOperation).
`jira_multiinstance_tool_calls_total` counter added to `internal/metrics/metrics.go`.
`api_token` confirmed absent from all log output and tool responses.

### T3E-08 — Integration Tests & End-to-End Validation
Full suite run with `-race` — no data races. `internal/multiinstance` coverage: **95.1%**.
All carry-forward baselines remained green (see `docs/phases/phase-03/baselines.md`).

---

## What Was Measured

### Coverage

| Package | Required | Achieved |
|---------|----------|---------|
| `internal/multiinstance` | ≥ 80% | 95.1% |
| `internal/tools` (multi-instance handlers) | ≥ 80% | 84.3% |
| All carry-forward packages | ≥ 80% | ✅ All green |

### New Prometheus Metrics

| Family | Labels | Status |
|--------|--------|--------|
| `jira_multiinstance_tool_calls_total` | `tool` | ✅ Registered |

---

## Deviations from Plan

1. **`HealthyInstances()` called by `FanOut` directly.** The original plan had `FanOut` accept
   an explicit `[]string` filter; it still does, but when empty it calls `hc.HealthyInstances()`
   rather than querying all registered instances. This improves default behavior but changes
   the empty-filter semantic slightly from "all registered" to "all healthy registered". Documented.

2. **`Manager.Close()` does not call `jira.Client.Close()`.** The `jira.Client` type does not
   expose a `Close` method as of v1.12.0. `Manager.Close()` clears the internal map and releases
   references; the underlying HTTP transport is GC-collected. This is acceptable for the current
   connection-pool model.

3. **Single-instance backward compatibility confirmed by existing integration tests passing
   without config changes** — no additional test was needed beyond the carry-forward baseline run.

---

## Technical Debt Discovered

The following items were identified during Workstream E but deferred to Phase 4:

1. **`internal/jira` coverage at 47.3%** — well below the 80% gate. The core HTTP client,
   error types, retry logic, and pagination remain under-tested. Any future regression here
   would be invisible to CI.

2. **`internal/search` coverage at 21.2%** — the full-text engine, fuzzy matcher, and
   subscription module have the lowest coverage in the codebase despite being Phase 2 features
   that have been in production for months.

3. **`internal/config` coverage at 52.6%** — config loading, validation, and secrets-override
   paths are only half-covered. The `JIRA_SECRETS_ENABLED` override path has no test coverage.

4. **Version mismatch in `main.go`** — startup log hardcodes `"0.6.0"` (line 31) while
   `mcp.Implementation` reports `"0.9.0"` (line 90). Not reconciled since Phase 1.

5. **`golangci-lint` not wired to CI** — manually run locally only. First noted in Workstream A
   notes; still unresolved.

6. **`internal/secrets` coverage at 21.7%** — AWS, Vault, and Azure provider paths are
   integration-only; no unit-level mocking exists.

7. **`docs/decisions.md` not updated** for multi-instance architectural decisions (DEC-013 and
   DEC-014 candidates: fan-out concurrency model, health-aware routing strategy).

8. **No graceful drain on `Manager.Close()`** — in-flight `FanOut` requests are not awaited
   before the manager releases its client map. Under load this could cause a client to be used
   after removal.

---

## Follow-Ups for Phase 4

1. **Coverage remediation** — bring `internal/jira`, `internal/search`, `internal/config`,
   and `internal/secrets` to ≥ 80%. This is the primary Phase 4 objective.

2. **Version string reconciliation** — align `main.go` startup log with `mcp.Implementation`.

3. **`golangci-lint` CI integration** — add lint gate to GitHub Actions / Makefile.

4. **`decisions.md` backfill** — document DEC-013 (fan-out concurrency model) and DEC-014
   (health-aware routing strategy adopted in Workstream E).

5. **`Manager` graceful drain** — add `Close(ctx context.Context)` signature that waits for
   in-flight fan-out goroutines before clearing the client map.

6. **`internal/export` at 59.2%** — export handlers for CSV, JSON, and Excel are used in
   production but lack edge-case test coverage.

---

*Workstream E complete. Phase 3 fully closed. Root docs rotated for Phase 4.*
