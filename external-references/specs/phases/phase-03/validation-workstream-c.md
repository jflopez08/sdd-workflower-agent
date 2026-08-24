# Validation — Phase 3 / Workstream C: Real-Time Features

**Current Phase:** Phase 3 / Workstream C: Real-Time Features
**Created:** 2026-07-01
**Status:** 📋 Awaiting execution — criteria defined, not yet measured

> **Note:** Actual results (pass/fail, coverage numbers, benchmark output) will be recorded here at workstream close.
> All criteria below are **pre-defined acceptance gates**, not post-hoc observations.

---

## Carry-Forward Baseline (from Workstreams A + B)

The following production health gates must remain green throughout Workstream C execution.
Any regression is a blocking defect.

| Category | Gate | Baseline |
|----------|------|----------|
| Full test suite | `go test -race ./...` — all pass | ✅ Pass (2026-07-01) |
| Core coverage — `internal/search` | ≥ 80% | 82.4% |
| Core coverage — `internal/jira` | ≥ 80% | 82.8% |
| Core coverage — `internal/reports` | ≥ 80% | 88.1% |
| golangci-lint | 0 issues | ✅ Pass (2026-07-01) |
| go vet | 0 warnings | ✅ Pass (2026-07-01) |
| Binary build | `go build ./cmd/jira-mcp/...` — success | ✅ Pass (2026-07-01) |
| Health endpoint | `/health/ready` 200 OK | ✅ Pass (2026-07-01) |

---

## Workstream C Acceptance Criteria

### T3C-01 — Webhook Types & Validation

| # | Check | Expected Result |
|---|-------|----------------|
| 1 | `go test -v -run TestWebhook ./internal/webhook/...` | All pass |
| 2 | `go vet ./internal/webhook/...` | Zero warnings |
| 3 | `ValidateSignature` with correct HMAC | Returns `nil` |
| 4 | `ValidateSignature` with tampered body | Returns error |
| 5 | `ParseEvent` with unknown `type` value | Returns typed error, not panic |
| 6 | `ParseEvent` with malformed JSON | Returns error, not panic |
| 7 | All 6 `EventType` constants defined | Confirmed in `types.go` |

---

### T3C-02 — Webhook Receiver HTTP Handler

| # | Check | Expected Result |
|---|-------|----------------|
| 1 | `go test -v -run TestHandler ./internal/webhook/...` | All pass |
| 2 | POST valid signed payload | HTTP 202 Accepted |
| 3 | POST with invalid HMAC signature | HTTP 401 |
| 4 | GET request to `/webhooks/jira` | HTTP 405 Method Not Allowed |
| 5 | POST with body > 1 MB | HTTP 413 |
| 6 | POST with unknown event type | HTTP 422 with JSON error body |
| 7 | `go build ./cmd/jira-mcp/...` after handler mount | Success |
| 8 | `JIRA_WEBHOOK_PORT` env var respected | Handler listens on configured port |

---

### T3C-03 — In-Process Event Bus

| # | Check | Expected Result |
|---|-------|----------------|
| 1 | `go test -race -v -run TestMemoryBus ./internal/eventbus/...` | All pass, zero data races |
| 2 | `Publish` with no subscribers | Returns `nil`, does not block |
| 3 | `Publish` with 3 subscribers | All 3 receive event within 100 ms |
| 4 | Slow subscriber (buffer full) | `Publish` does not block; drop counter increments |
| 5 | Subscribe beyond max limit (> 100) | Returns error |
| 6 | `Close()` while receiver waiting | Receiver channel closed, goroutine exits |

---

### T3C-04 — Event Filtering & Routing Rules

| # | Check | Expected Result |
|---|-------|----------------|
| 1 | `go test -v -run TestFilter ./internal/eventbus/...` | All pass |
| 2 | `Filter{}` (all empty) | Matches every event |
| 3 | `EventTypes: [EventIssueCreated]` | Matches only issue-created events |
| 4 | `ProjectKeys: ["PROJ"]` | Matches only events for project PROJ |
| 5 | `EventTypes + ProjectKeys` both set | Both conditions must match (AND) |
| 6 | `EventTypes` with unknown constant | `Subscribe` returns validation error |

---

### T3C-05 — SSE Transport

| # | Check | Expected Result |
|---|-------|----------------|
| 1 | `go test -v -run TestSSE ./internal/sse/...` | All pass |
| 2 | Connect to `/events/stream` | Response headers: `Content-Type: text/event-stream` |
| 3 | Publish matching event | Client receives `data: <json>\n\n` within 500 ms |
| 4 | Publish non-matching event (filtered) | Client receives nothing |
| 5 | Client disconnects | `Unsubscribe` called; no goroutine leak |
| 6 | Keep-alive `: ping` comment | Sent every ≤ 15 s during idle connection |
| 7 | Connection exceeds max duration | Stream closes gracefully; no panic |

---

### T3C-06 — MCP Tools

| # | Check | Expected Result |
|---|-------|----------------|
| 1 | `go test -v -run TestRealtimeTool ./internal/tools/...` | All pass |
| 2 | `go vet ./internal/tools/...` | Zero warnings |
| 3 | `subscribe_jira_events` — valid input | Returns `{"status":"subscribed"}` |
| 4 | `subscribe_jira_events` — unknown event type | Returns validation error |
| 5 | `subscribe_jira_events` — empty `subscriber_id` | Returns validation error |
| 6 | `unsubscribe_jira_events` — existing id | Returns `{"status":"unsubscribed"}` |
| 7 | `unsubscribe_jira_events` — unknown id | Returns typed not-found error |
| 8 | `list_jira_subscriptions` | Returns array; includes pending event count |
| 9 | `RegisterRealtimeTools` called in `main.go` | Confirmed in source |

---

### T3C-07 — Prometheus Metrics

| # | Check | Expected Result |
|---|-------|----------------|
| 1 | `go test -v -run TestMetrics ./internal/metrics/...` | All pass |
| 2 | `jira_webhook_events_total{event_type="issue_created",status="accepted"}` | Present in `/metrics` after first accepted event |
| 3 | `jira_webhook_events_total{status="rejected"}` | Increments on signature failure |
| 4 | `jira_sse_connections_active` | Increments on connect, decrements on disconnect |
| 5 | `jira_eventbus_drops_total` | Increments when slow subscriber buffer is full |

```bash
# Smoke-check after startup
curl http://localhost:9090/metrics | grep -E "jira_webhook_events_total|jira_sse_connections_active|jira_eventbus_drops_total"
```

---

### T3C-08 — Integration & End-to-End

| # | Check | Expected Result |
|---|-------|----------------|
| 1 | `TestWebhookToSSEPipeline` | SSE client receives event within 1 s of POST |
| 2 | `TestWebhookSignatureRejection` | 401 returned; bus receives no event |
| 3 | `TestSSEFilterIsolation` | Each subscriber receives only matching events |
| 4 | `TestEventBusDrop` | Drop counter increments; webhook handler is not blocked |
| 5 | `go test -race ./...` | All pass, zero races |

---

## New Package Coverage Gates

| Package | Required | Measured At Close |
|---------|----------|-------------------|
| `internal/webhook` | ≥ 80% | _TBD_ |
| `internal/eventbus` | ≥ 80% | _TBD_ |
| `internal/sse` | ≥ 80% | _TBD_ |

```bash
go test -coverprofile=coverage.out ./internal/...
go tool cover -func=coverage.out | grep -E "internal/webhook|internal/eventbus|internal/sse"
```

---

## Non-Functional Gates

### Security

| Check | Expected Result |
|-------|----------------|
| No HMAC secret logged in any log line | Confirmed by `grep` over log output |
| Webhook body read cap enforced at 1 MB | HTTP 413 returned for oversized payloads |
| `security.SanitizeUserInput` called on all tool string inputs | Confirmed in code review |

### Reliability

| Check | Expected Result |
|-------|----------------|
| Slow subscriber cannot block `Publish` | Verified by `TestEventBusDrop` |
| `MemoryBus.Close()` unblocks all receivers | Verified by unit test |
| SSE goroutine exits on client disconnect | Confirmed by goroutine count check in test |

### Backwards Compatibility

| Check | Expected Result |
|-------|----------------|
| Existing 70+ Jira tools unaffected | `go test ./internal/tools/...` passes |
| Existing analytics tools unaffected | `go test -run TestAnalytics ./internal/tools/...` passes |
| `/metrics` existing families still present | `grep jira_search\|jira_cache\|jira_analytics` in `/metrics` returns results |

---

## Merge Readiness Checklist

Complete before closing Workstream C:

- [ ] `go test -race ./...` — all pass
- [ ] `golangci-lint run ./...` — 0 issues
- [ ] `go vet ./...` — 0 warnings
- [ ] `go build ./cmd/jira-mcp/...` — success
- [ ] `internal/webhook` coverage ≥ 80%
- [ ] `internal/eventbus` coverage ≥ 80%
- [ ] `internal/sse` coverage ≥ 80%
- [ ] All carry-forward baselines still green
- [ ] No HMAC secrets or subscriber IDs in log output
- [ ] `docs/phases/phase-03/notes-workstream-c.md` written (deviations, follow-ups)
- [ ] `docs/validation.md` results columns filled in
- [ ] `docs/plan.md` Workstream C status updated to ✅ Complete
- [ ] `docs/tasks.md` all T3C tasks marked complete

---

## Ongoing Validation (Post-Workstream)

| Cadence | Check |
|---------|-------|
| Daily | `/health/ready` returns 200; `jira_sse_connections_active` gauge not stuck |
| Weekly | Review `jira_eventbus_drops_total` for abnormal subscriber pressure |
| Monthly | Full test suite, lint, coverage report, dependency audit |
