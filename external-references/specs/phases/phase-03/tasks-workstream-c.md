# Current Tasks - Jira MCP Server

**Current Phase:** Phase 3 / Workstream C: Real-Time Features
**Last Update:** 2026-07-01
**Status:** 📋 Ready to Execute

> **Note:** Artifacts (final code, test results, benchmark data) will be delivered at workstream close.
> This file tracks task definitions and expected outcomes — not deliverable state.

---

## Phase 3 / Workstream C: Real-Time Features

### Overview

This workstream adds a real-time event layer on top of the existing Jira MCP server:
a webhook receiver that accepts inbound Jira event payloads, an in-process event bus
that fans events out to registered subscribers, and a Server-Sent Events (SSE)
transport that streams live Jira notifications to connected MCP clients.

**Target version:** v1.10.0  
**Depends on:** Phase 3 Workstreams A and B (complete)

---

### Task Index

| ID | Title | Status | Depends On |
|----|-------|--------|------------|
| T3C-01 | Webhook payload types & validation | ✅ Complete | — |
| T3C-02 | Webhook receiver HTTP handler | ✅ Complete | T3C-01 |
| T3C-03 | In-process event bus | ✅ Complete | T3C-01 |
| T3C-04 | Event filtering & routing rules | ✅ Complete | T3C-03 |
| T3C-05 | SSE transport & live notification endpoint | ✅ Complete | T3C-03, T3C-04 |
| T3C-06 | MCP tools: subscribe, unsubscribe, list events | ✅ Complete | T3C-03, T3C-04 |
| T3C-07 | Prometheus metrics for real-time layer | ✅ Complete | T3C-02, T3C-05 |
| T3C-08 | Integration tests & end-to-end validation | ✅ Complete | T3C-01–T3C-07 |

---

### T3C-01 — Webhook Payload Types & Validation

**Goal:** Define strongly-typed Go structs for all relevant Jira webhook event payloads and validate them at the boundary.

**Phase:** 3 / Workstream C  
**Requirement refs:** Functional Goal 4 (Reliability), Non-functional Goal 3 (Security)

**Expected changes:**
- `internal/webhook/types.go` — event type constants + payload structs
- `internal/webhook/validate.go` — signature verification (HMAC-SHA256), field validation
- `internal/webhook/types_test.go`
- `internal/webhook/validate_test.go`

**Steps:**
1. Create `internal/webhook/` package.
2. Define `EventType` string constants (e.g., `EventIssueCreated`, `EventIssueUpdated`, `EventIssueDeleted`, `EventCommentCreated`, `EventSprintStarted`, `EventSprintClosed`).
3. Define `WebhookEvent` envelope struct: `ID`, `Timestamp`, `Type EventType`, `IssueKey string`, `Payload json.RawMessage`.
4. Define per-type payload structs: `IssueEventPayload`, `CommentEventPayload`, `SprintEventPayload`.
5. Implement `ValidateSignature(secret, body []byte, sigHeader string) error` using HMAC-SHA256.
6. Implement `ParseEvent(body []byte) (*WebhookEvent, error)` — unmarshal envelope, validate type is known.
7. Write table-driven unit tests: valid signature, tampered body, unknown event type, malformed JSON.

**Verification:**
```bash
go test -v -run TestWebhook ./internal/webhook/...
go vet ./internal/webhook/...
```
Expected: all pass, zero vet warnings.

**Dependencies:** None

---

### T3C-02 — Webhook Receiver HTTP Handler

**Goal:** Expose a `/webhooks/jira` HTTP endpoint that authenticates, parses, and enqueues inbound Jira webhook events.

**Phase:** 3 / Workstream C

**Expected changes:**
- `internal/webhook/handler.go` — `Handler` struct + `ServeHTTP`
- `internal/webhook/handler_test.go`
- `cmd/jira-mcp/main.go` — mount handler on auxiliary HTTP server

**Steps:**
1. Implement `Handler` with fields: `Secret []byte`, `Bus EventBus` (interface, injected).
2. `ServeHTTP`: enforce POST-only, read body (cap at 1 MB), call `ValidateSignature`, call `ParseEvent`, publish to `Bus`, return `202 Accepted`.
3. On validation failure return `400`; on signature failure return `401`; on unknown event type return `422` with structured JSON error body.
4. Mount `Handler` on a separate HTTP mux (port configurable via `JIRA_WEBHOOK_PORT`, default `9091`) to keep it off the metrics port.
5. Write handler tests using `httptest.NewRecorder`: valid event → 202, bad signature → 401, wrong method → 405, oversized body → 413.

**Verification:**
```bash
go test -v -run TestHandler ./internal/webhook/...
go build ./cmd/jira-mcp/...
```
Expected: tests pass, binary builds cleanly.

**Dependencies:** T3C-01

---

### T3C-03 — In-Process Event Bus

**Goal:** Implement a thread-safe publish/subscribe event bus that fans webhook events out to registered channel subscribers.

**Phase:** 3 / Workstream C

**Expected changes:**
- `internal/eventbus/bus.go` — `EventBus` interface + `MemoryBus` implementation
- `internal/eventbus/bus_test.go`

**Steps:**
1. Define interface:
   ```go
   type EventBus interface {
       Publish(ctx context.Context, event webhook.WebhookEvent) error
       Subscribe(id string, filter Filter) (<-chan webhook.WebhookEvent, error)
       Unsubscribe(id string) error
   }
   ```
2. Implement `MemoryBus`: subscriber map guarded by `sync.RWMutex`; each subscriber holds a buffered channel (capacity 64); on `Publish` fan out to matching subscribers (non-blocking send — drop if buffer full and increment a drop counter).
3. `MemoryBus` must implement graceful shutdown: `Close()` drains and closes all subscriber channels.
4. Enforce max-subscribers limit (default 100) — return error on exceed.
5. Table-driven tests: publish with no subscribers, publish with 3 subscribers, subscriber receives only filtered events, slow subscriber causes drop (not block), `Close` unblocks all receivers.

**Verification:**
```bash
go test -race -v -run TestMemoryBus ./internal/eventbus/...
```
Expected: all pass with `-race`, zero data races.

**Dependencies:** T3C-01

---

### T3C-04 — Event Filtering & Routing Rules

**Goal:** Allow subscribers to filter events by type, project key, or issue key so that clients only receive relevant events.

**Phase:** 3 / Workstream C

**Expected changes:**
- `internal/eventbus/filter.go` — `Filter` struct + `Matches` method
- `internal/eventbus/filter_test.go`

**Steps:**
1. Define `Filter` struct:
   ```go
   type Filter struct {
       EventTypes  []webhook.EventType // empty = all types
       ProjectKeys []string            // empty = all projects
       IssueKeys   []string            // empty = all issues
   }
   ```
2. Implement `Filter.Matches(event webhook.WebhookEvent) bool` — all non-empty fields are ANDed; within a field the values are ORed.
3. Validate `Filter` in `MemoryBus.Subscribe`: reject if `EventTypes` contains an unknown type constant.
4. Write tests: empty filter matches everything, type filter, project filter, multi-field AND logic, unknown type rejected.

**Verification:**
```bash
go test -v -run TestFilter ./internal/eventbus/...
```
Expected: all pass.

**Dependencies:** T3C-03

---

### T3C-05 — SSE Transport & Live Notification Endpoint

**Goal:** Stream filtered Jira events to HTTP clients over Server-Sent Events on `/events/stream`.

**Phase:** 3 / Workstream C

**Expected changes:**
- `internal/sse/handler.go` — `SSEHandler` struct + `ServeHTTP`
- `internal/sse/handler_test.go`
- `cmd/jira-mcp/main.go` — mount on auxiliary server

**Steps:**
1. `SSEHandler.ServeHTTP`:
   - Parse `?filter=` query param (JSON-encoded `eventbus.Filter`).
   - Subscribe on `EventBus` with a per-request UUID.
   - Set headers: `Content-Type: text/event-stream`, `Cache-Control: no-cache`, `X-Accel-Buffering: no`.
   - Loop: select on subscriber channel or `ctx.Done()`; on event marshal to JSON and write `data: <json>\n\n`; flush immediately.
   - `defer Unsubscribe(id)` on handler exit.
2. Keep-alive: send `: ping\n\n` comment every 15 s to prevent proxy disconnection.
3. Max connection duration: 60 minutes (configurable via `JIRA_SSE_MAX_CONN_SECONDS`); close gracefully after timeout.
4. Tests with `httptest.NewRecorder`: one event delivered, filter discards non-matching event, client disconnect causes unsubscribe.

**Verification:**
```bash
go test -v -run TestSSE ./internal/sse/...
go build ./cmd/jira-mcp/...
```
Expected: tests pass, binary builds cleanly.

**Dependencies:** T3C-03, T3C-04

---

### T3C-06 — MCP Tools: subscribe_jira_events, unsubscribe_jira_events, list_jira_subscriptions

**Goal:** Expose the event bus through three MCP tools so AI agents can manage live event subscriptions.

**Phase:** 3 / Workstream C

**Expected changes:**
- `internal/tools/jira_realtime.go` — `RegisterRealtimeTools`
- `internal/tools/jira_realtime_test.go`
- `cmd/jira-mcp/main.go` — call `RegisterRealtimeTools`

**Steps:**

**`subscribe_jira_events`**
- Input: `subscriber_id` (string, required), `event_types` ([]string, optional), `project_keys` ([]string, optional), `issue_keys` ([]string, optional).
- Action: validate input with `validation.*` helpers; call `bus.Subscribe(id, filter)`.
- Output: `{"subscriber_id": "...", "status": "subscribed", "filter": {...}}`.

**`unsubscribe_jira_events`**
- Input: `subscriber_id` (string, required).
- Action: call `bus.Unsubscribe(id)`.
- Output: `{"subscriber_id": "...", "status": "unsubscribed"}`.

**`list_jira_subscriptions`**
- Input: none.
- Action: call `bus.Subscriptions()` — add `Subscriptions() []SubscriptionInfo` to `EventBus` interface.
- Output: array of `{"id": "...", "filter": {...}, "pending_events": <int>}`.

Follow the patterns in `internal/tools/jira_analytics.go`: typed input struct with `json` + `jsonschema` tags, `security.SanitizeUserInput` on string fields, `logger.WithOperation` logging.

**Verification:**
```bash
go test -v -run TestRealtimeTool ./internal/tools/...
go vet ./internal/tools/...
```
Expected: all pass, zero vet warnings.

**Dependencies:** T3C-03, T3C-04

---

### T3C-07 — Prometheus Metrics for Real-Time Layer

**Goal:** Expose observability counters for the webhook receiver and SSE transport.

**Phase:** 3 / Workstream C

**Expected changes:**
- `internal/metrics/prometheus.go` — 3 new metric families
- `internal/metrics/metrics.go` — new `Record*` methods
- `internal/metrics/metrics_test.go` — extend existing tests

**Metric families to add:**

| Metric | Type | Labels |
|--------|------|--------|
| `jira_webhook_events_total` | Counter | `event_type`, `status` (`accepted`/`rejected`) |
| `jira_sse_connections_active` | Gauge | — |
| `jira_eventbus_drops_total` | Counter | `subscriber_id` |

**Steps:**
1. Register each metric in `init()` alongside existing families.
2. Add `RecordWebhookEvent(eventType, status string)`, `SetSSEConnections(n int)`, `RecordEventDrop(subscriberID string)` methods to `Metrics`.
3. Call `RecordWebhookEvent` in `webhook.Handler`, `SetSSEConnections` in `sse.SSEHandler`, `RecordEventDrop` in `eventbus.MemoryBus`.
4. Add unit tests verifying counter increments and gauge updates.

**Verification:**
```bash
go test -v -run TestMetrics ./internal/metrics/...
curl http://localhost:9090/metrics | grep -E "jira_webhook_events_total|jira_sse_connections_active|jira_eventbus_drops_total"
```

**Dependencies:** T3C-02, T3C-05

---

### T3C-08 — Integration Tests & End-to-End Validation

**Goal:** Verify the full real-time pipeline (webhook → bus → SSE) under realistic conditions and confirm all Workstream C exit criteria are met.

**Phase:** 3 / Workstream C

**Expected changes:**
- `test/integration/realtime_test.go`
- `docs/phases/phase-03/notes-workstream-c.md` (post-execution)

**Steps:**
1. Write `TestWebhookToSSEPipeline`: POST a signed fake webhook event to the receiver → assert SSE stream delivers it within 1 s.
2. Write `TestWebhookSignatureRejection`: POST with invalid HMAC → assert 401, no event on bus.
3. Write `TestSSEFilterIsolation`: two subscribers with different project key filters → assert each receives only matching events.
4. Write `TestEventBusDrop`: fill subscriber buffer → assert `jira_eventbus_drops_total` increments, receiver does not block.
5. Run full test suite with race detector.
6. Confirm `go vet ./...` and `golangci-lint run ./...` are clean.
7. Run coverage report — confirm new packages ≥ 80%.

**Verification:**
```bash
go test -race ./...
go test -coverprofile=coverage.out ./internal/...
go tool cover -func=coverage.out
golangci-lint run ./...
go vet ./...
```
Expected: all pass; `internal/webhook`, `internal/eventbus`, `internal/sse` each ≥ 80%.

**Dependencies:** T3C-01 through T3C-07

---

## Maintenance Tasks (Ongoing)

| ID | Title | Status |
|----|-------|--------|
| M-01 | Monitor Production Performance | 🔄 Ongoing |
| M-02 | Dependency Updates | 🔄 Ongoing |
| M-03 | Documentation Maintenance | 🔄 Ongoing |
