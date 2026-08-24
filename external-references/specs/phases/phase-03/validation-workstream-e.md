# Validation — Phase 3 / Workstream E: Multi-Instance Support

**Current Phase:** Phase 3 / Workstream E: Multi-Instance Support
**Created:** 2026-07-09
**Status:** 📋 Acceptance criteria defined — awaiting execution

> **Note:** Actual results (pass/fail, coverage numbers, benchmark output) will be recorded here at workstream close.
> All criteria below are **pre-defined acceptance gates**, not post-hoc observations.
>
> Previous workstream validation: A ([snapshot](phases/phase-03/validation-workstream-a.md)) · B ([snapshot](phases/phase-03/validation-workstream-b.md)) · C ([snapshot](phases/phase-03/validation-workstream-c.md)) · D ([snapshot](phases/phase-03/validation-workstream-d.md))

---

## Carry-Forward Baseline (from Workstreams A + B + C + D)

The following production health gates must remain green throughout Workstream E execution.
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
| Core coverage — `internal/ai` | ≥ 80% | _TBD from WS-D_ |
| golangci-lint | 0 issues | ✅ Pass (2026-07-03) |
| go vet | 0 warnings | ✅ Pass (2026-07-03) |
| Binary build | `go build ./cmd/jira-mcp/...` — success | ✅ Pass (2026-07-03) |
| Health endpoint | `/health/ready` 200 OK | ✅ Pass (2026-07-03) |
| SSE endpoint | `/events/stream` returns `text/event-stream` | ✅ Pass (2026-07-03) |
| Webhook receiver | `/webhooks/jira` accepts signed POST → 202 | ✅ Pass (2026-07-03) |

---

## Workstream E Acceptance Criteria

### T3E-01 — Instance Registry and Configuration

| Test Case | Input | Expected Output | Result |
|-----------|-------|-----------------|--------|
| Valid single instance | `InstanceConfig{Name: "prod", BaseURL: "https://a.net", Username: "u", APIToken: "t"}` | Registered without error | _TBD_ |
| Duplicate name | Register "prod" twice | `ErrDuplicateInstance` returned | _TBD_ |
| Missing name | `Name: ""` | Validation error returned | _TBD_ |
| Invalid name chars | `Name: "prod instance"` (space) | Validation error returned | _TBD_ |
| HTTP URL rejected | `BaseURL: "http://..."` | Validation error — must be https | _TBD_ |
| Missing BaseURL | `BaseURL: ""` | Validation error returned | _TBD_ |
| Timeout cap | `TimeoutSeconds: 400` | Validation error (>300) | _TBD_ |
| List sorted | Register "zz", "aa", "mm" | `List()` returns ["aa", "mm", "zz"] | _TBD_ |
| Remove idempotent | `Remove("nonexistent")` | No error | _TBD_ |
| Config extension | `Config.Instances` set via YAML | Loaded into `Registry` without error | _TBD_ |

```bash
go test -v -run TestRegistry ./internal/multiinstance/...
go vet ./internal/multiinstance/...
```

---

### T3E-02 — Per-Instance Client Lifecycle Management

| Test Case | Action | Expected Outcome | Result |
|-----------|--------|------------------|--------|
| Unknown instance | `ClientFor("unknown")` | `ErrNotFound` returned | _TBD_ |
| Lazy init | First `ClientFor("prod")` | Client created, pointer returned | _TBD_ |
| Second call same | Second `ClientFor("prod")` | Same pointer as first call | _TBD_ |
| Refresh creates new | `Refresh("prod")` then `ClientFor("prod")` | Different pointer from first call | _TBD_ |
| Close safe | `Close()` called twice | No panic, no error on second call | _TBD_ |
| Concurrent access | 100 goroutines calling `ClientFor` | No data race (race detector) | _TBD_ |

```bash
go test -v -run TestManager ./internal/multiinstance/...
go test -race -run TestManager ./internal/multiinstance/...
go vet ./internal/multiinstance/...
```

---

### T3E-03 — Cross-Instance Search Fan-Out

| Test Case | Setup | Expected Outcome | Result |
|-----------|-------|------------------|--------|
| Single instance success | 1 mock instance, 3 issues | `MergedIssues` len=3, `TotalFound=3`, `Errors=[]` | _TBD_ |
| Two instances merged | 2 mock instances, 2+3 issues | `MergedIssues` len=5, sorted by created desc | _TBD_ |
| Partial failure | Instance A healthy (2 issues), Instance B errors | `MergedIssues` len=2, `Errors` len=1 | _TBD_ |
| Instance filter | `instanceNames=["prod"]` with two registered | Only "prod" queried | _TBD_ |
| Unknown instance filter | `instanceNames=["ghost"]` | Error returned for unknown name | _TBD_ |
| Empty JQL | `jql=""` | Valid empty-or-full result, no panic | _TBD_ |
| Context cancel | Cancel after 10ms | All goroutines exit, no hang | _TBD_ |
| Dedup key | Two instances with same issue key | Both kept with instance prefix | _TBD_ |

```bash
go test -v -run TestFanOut ./internal/multiinstance/...
go test -race -run TestFanOut ./internal/multiinstance/...
go vet ./internal/multiinstance/...
```

---

### T3E-04 — Instance Failover and Health-Check Routing

| Test Case | Mock Response | Expected Status | Result |
|-----------|--------------|-----------------|--------|
| 200 OK | `/rest/api/3/myself` returns 200 | `StatusHealthy` | _TBD_ |
| 401 Unauthorized | Returns 401 | `StatusUnhealthy` | _TBD_ |
| 403 Forbidden | Returns 403 | `StatusUnhealthy` | _TBD_ |
| Network timeout (1st failure) | Timeout | `StatusDegraded` | _TBD_ |
| Network timeout (3rd failure) | 3 consecutive timeouts | `StatusUnhealthy` | _TBD_ |
| Recovery after failure | Fails then succeeds | Returns to `StatusHealthy` | _TBD_ |
| `HealthyInstances` filter | 2 instances: 1 healthy, 1 unhealthy | Returns only healthy name | _TBD_ |
| `Stop` no deadlock | Call `Start` then `Stop` | Returns promptly, no hang | _TBD_ |

```bash
go test -v -run TestHealthChecker ./internal/multiinstance/...
go test -race -run TestHealthChecker ./internal/multiinstance/...
go vet ./internal/multiinstance/...
```

---

### T3E-05 — Load-Balanced Request Routing

| Test Case | Setup | Expected Outcome | Result |
|-----------|-------|------------------|--------|
| Two healthy instances | 10 calls to `Route` | Alternates between the two | _TBD_ |
| One healthy, one unhealthy | 4 calls to `Route` | Always returns healthy instance | _TBD_ |
| Zero healthy instances | All unhealthy | `ErrNoHealthyInstance` returned | _TBD_ |
| Single instance | 1 registered | Always returned (fast path) | _TBD_ |
| Named routing | `RouteToInstance("staging")` | Returns staging client exactly | _TBD_ |
| Unknown named routing | `RouteToInstance("ghost")` | `ErrNotFound` returned | _TBD_ |
| Concurrent calls | 50 goroutines calling `Route` | No data race (race detector) | _TBD_ |

```bash
go test -v -run TestRouter ./internal/multiinstance/...
go test -race -run TestRouter ./internal/multiinstance/...
go vet ./internal/multiinstance/...
```

---

### T3E-06 — Unified Cross-Instance Reporting

| Test Case | Setup | Expected Outcome | Result |
|-----------|-------|------------------|--------|
| Two instances, known statuses | Instance A: 2 Open, 1 Done; Instance B: 1 InProgress | `TotalOpen=2`, `TotalDone=1`, `TotalInProgress=1`, `TotalIssues=4` | _TBD_ |
| One instance error | Instance A ok, Instance B errors | Partial report; `Errors` contains B's error | _TBD_ |
| Zero instances | Empty registry | `UnifiedReport{}` with zero counts, no panic | _TBD_ |
| Same status name across instances | Both instances have "In Progress" issues | Counts accumulated correctly | _TBD_ |
| `HealthySources` count | 2 contributing, 1 error | `HealthySources=2` | _TBD_ |

```bash
go test -v -run TestUnifiedReport ./internal/multiinstance/...
go vet ./internal/multiinstance/...
```

---

### T3E-07 — MCP Tools for Multi-Instance Operations

| Tool | Test Case | Expected Outcome | Result |
|------|-----------|------------------|--------|
| `list_jira_instances` | 2 instances registered | Returns list with name, base_url, health, tags | _TBD_ |
| `list_jira_instances` | Tag filter matches 1 of 2 | Returns only matching instance | _TBD_ |
| `get_instance_health` | Named instance healthy | Returns `status: healthy`, latency, last_checked | _TBD_ |
| `get_instance_health` | No `instance_name` | Returns health for all instances | _TBD_ |
| `cross_instance_search` | Valid JQL, 2 mock instances | `total_found`, `issues` with `instance` field, `errors=[]` | _TBD_ |
| `cross_instance_search` | Missing `jql` | Validation error returned | _TBD_ |
| `cross_instance_search` | `max_per_instance=300` (over limit) | Validation error | _TBD_ |
| `route_jira_request` | `prefer_instance` set | Routed to named instance | _TBD_ |
| `route_jira_request` | No preference, 2 healthy | Routes via round-robin | _TBD_ |
| `add_jira_instance` | Valid inputs | `{"status": "registered"}` | _TBD_ |
| `add_jira_instance` | Missing `name` | Validation error | _TBD_ |
| `add_jira_instance` | `api_token` in response body | Must NOT appear | _TBD_ |
| `remove_jira_instance` | Known instance | `{"status": "removed"}` | _TBD_ |
| `remove_jira_instance` | Unknown instance | Error returned | _TBD_ |
| `unified_instance_report` | 2 mock instances | Correct aggregate totals | _TBD_ |
| All tools | `security.SanitizeUserInput` called on string inputs | Confirmed in code review | _TBD_ |
| All tools | `logger.WithOperation` called | Confirmed in code review | _TBD_ |
| Prometheus | `jira_multiinstance_tool_calls_total` increments | Counter confirms each tool call | _TBD_ |

```bash
go test -v -run TestMultiInstanceTool ./internal/tools/...
go vet ./internal/tools/...
go build ./cmd/jira-mcp/...
```

---

### T3E-08 — Integration Tests & End-to-End Validation

| Test | What It Validates | Result |
|------|-------------------|--------|
| `TestRegistryLifecycle` | Register, list, remove, duplicate-name error | _TBD_ |
| `TestManagerClientLifecycle` | Lazy init, refresh, close via mock server | _TBD_ |
| `TestFanOutConcurrency` | Two mock instances; merged, sorted; partial failure path | _TBD_ |
| `TestHealthCheckerProbe` | 200 → healthy; 401 → unhealthy via mock | _TBD_ |
| `TestRouterRoundRobin` | 10 calls alternate across 2 mock instances | _TBD_ |
| `TestUnifiedReportEndToEnd` | Aggregate totals correct across 2 mock instances | _TBD_ |
| `TestCrossInstanceSearchTool` | End-to-end tool call; output shape correct | _TBD_ |
| `go test -race ./...` | No data races in any package | _TBD_ |
| `go vet ./...` | Zero warnings | _TBD_ |
| Coverage: `internal/multiinstance` | ≥ 80% | _TBD_ |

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
| `internal/multiinstance` | ≥ 80% | _TBD_ |
| `internal/tools` (multi-instance handlers) | ≥ 80% | _TBD_ |

---

## Non-Functional Gates

### Security

| Check | Expected Result |
|-------|----------------|
| No secrets or PII logged | Confirmed by `grep` over log output |
| `api_token` never appears in tool response or logs | Confirmed in code review |
| `security.SanitizeUserInput` called on all tool string inputs | Confirmed in code review |
| No new external dependencies introduced | `go mod tidy` — no new entries |

### Reliability

| Check | Expected Result |
|-------|----------------|
| All carry-forward baselines still green | `go test -race ./...` passes |
| Fan-out goroutines exit on context cancel | Unit tests confirm ≤ 100ms exit |
| `HealthChecker.Stop()` does not deadlock | Unit tests confirm |
| `Manager.Close()` is safe to call twice | Unit tests confirm |
| `Registry` operations safe under concurrent access | Race detector passes |

### Backwards Compatibility

| Check | Expected Result |
|-------|----------------|
| Existing 70+ Jira tools unaffected | `go test ./internal/tools/...` passes |
| Existing AI tools unaffected | `go test -run TestAITool ./internal/tools/...` passes |
| Existing real-time tools unaffected | `go test -run TestRealtimeTool ./internal/tools/...` passes |
| `/metrics` existing families still present | Confirmed by grep |
| New `jira_multiinstance_tool_calls_total` metric registered | `grep jira_multiinstance_tool_calls_total /metrics` returns result |
| Single-instance mode (no `Instances` in config) works as before | Existing integration tests pass |

---

## Merge Readiness Checklist

Complete before closing Workstream E:

- [ ] `go test -race ./...` — all pass
- [ ] `golangci-lint run ./...` — 0 issues
- [ ] `go vet ./...` — 0 warnings
- [ ] `go build ./cmd/jira-mcp/...` — success
- [ ] `internal/multiinstance` ≥ 80% coverage
- [ ] All carry-forward baselines still green
- [ ] No secrets or PII in log output
- [ ] `api_token` never logged or returned in tool response
- [ ] Single-instance mode unaffected (no config regression)
- [ ] `docs/phases/phase-03/notes-workstream-e.md` written (deviations, follow-ups)
- [ ] `docs/validation.md` results columns filled in
- [ ] `docs/plan.md` Workstream E status updated to ✅ Complete
- [ ] `docs/tasks.md` all T3E tasks marked complete
