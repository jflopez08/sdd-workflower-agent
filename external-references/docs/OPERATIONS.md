# Jira MCP Server - Operational Playbooks & Maintenance Guide

This document provides operational procedures, alerting runbooks, debugging playbooks, escalation guidelines, rollback protocols, and health check validation procedures for maintaining the Jira MCP Server in production.

---

## 1. Overview & Operational Principles

During the maintenance phase, operational stability, predictable performance, and rapid incident response are paramount.

### Core Telemetry Endpoints
- **Metrics Endpoint:** `/metrics` (Prometheus format)
- **Liveness Health Probe:** `/health/live` (Returns HTTP 200 when server binary is running)
- **Readiness Health Probe:** `/health/ready` (Returns HTTP 200 when upstream Jira connection and core services are healthy)

### Operational Service Level Objectives (SLOs)
| Metric | Target / Threshold |
|---|---|
| **Server Availability** | 99.9% successful tool executions over rolling 30 days |
| **P95 Latency (Cached)** | < 50 ms |
| **P95 Latency (Uncached)** | < 2.0 s |
| **Error Rate** | < 1.0% of total tool requests |
| **Rate Limit Violations** | < 10 threshold events per hour |

---

## 2. Alert Index & Decision Trees

### ALERT-01: High Error Rate (`jira_errors_total` / `jira_requests_total` > 5%)
- **Trigger:** Error rate exceeds 5% of total requests over a 5-minute evaluation window.
- **Severity:** P1 (Critical) if error rate > 25%; P2 (High) if 5–25%.
- **Impact:** MCP clients receive tool execution errors, blocking automated workflows and AI agents.

#### Root Cause Decision Tree
```text
High Error Rate Detected
├── 401 / 403 Unauthorized / Forbidden
│   ├── Expired or revoked Personal Access Token (PAT) / API Token
│   └── Insufficient permissions for requested project/issue
├── 429 Rate Limit Exceeded
│   └── Upstream Jira rate limit hit (see ALERT-03)
├── 500 / 502 / 503 / 504 Upstream Server Errors
│   ├── Upstream Jira outage or scheduled maintenance
│   └── Network instability / proxy timeout
└── 400 Bad Request / Payload Error
    ├── ADF (Atlassian Document Format) structural schema mismatch
    └── Unsupported JQL syntax or missing required field
```

#### Step-by-Step Remediation
1. Inspect server logs for structured error entries:
   ```bash
   kubectl logs -l app=jira-mcp-server --tail=100 | grep '"level":"ERROR"'
   ```
2. Filter error counts by status code from Prometheus metrics:
   ```promql
   sum(rate(jira_errors_total[5m])) by (code, tool)
   ```
3. **If 401/403:** Verify `JIRA_API_TOKEN` / `JIRA_PAT` validity by testing upstream API directly:
   ```bash
   curl -s -u "user@example.com:$JIRA_API_TOKEN" "$JIRA_URL/rest/api/2/myself"
   ```
   If expired, update secret and restart server or invoke credential reload.
4. **If 500/502/503:** Check Atlassian Status page (if Jira Cloud) or internal Jira infrastructure status.
5. **If 400 ADF error:** Verify payload against Jira field schema or run tool with verbatim mode if rich-text parsing fails.

---

### ALERT-02: High Latency (P95 Request Duration > 5s)
- **Trigger:** `jira_request_duration_seconds{quantile="0.95"}` > 5.0 seconds over 5 minutes.
- **Severity:** P2 (High).
- **Impact:** Tool calls time out for client applications (default client timeout: 30s).

#### Root Cause Decision Tree
```text
High Latency Detected
├── Uncached Heavy JQL Search / Large Attachment Download
│   ├── Complex JQL without project/index constraints
│   └── Bulk attachment download or unpaginated export
├── Cache Miss Storm / High Invalidation
│   ├── Write-heavy workload frequently purging LRU cache
│   └── Per-type TTL misconfiguration (DEC-015)
└── Upstream Jira Slowness or Network Bottleneck
    ├── Jira DB slow query execution
    └── High network latency / TCP retransmissions
```

#### Step-by-Step Remediation
1. Identify high-duration tools from metrics:
   ```promql
   histogram_quantile(0.95, sum(rate(jira_request_duration_seconds_bucket[5m])) by (le, tool))
   ```
2. Check cache hit ratio:
   ```promql
   sum(rate(jira_cache_hits_total[5m])) / (sum(rate(jira_cache_hits_total[5m])) + sum(rate(jira_cache_misses_total[5m])))
   ```
3. If cache hit ratio is < 40%, verify per-type TTL config (`JIRA_CACHE_TTL_MINUTES`).
4. Advise users/agents to supply specific field selectors (`fields="summary,status"`) rather than `*all` for large searches.

---

### ALERT-03: Excessive Rate Limiting (`jira_rate_limit_hits_total` > 10 hits/hour)
- **Trigger:** Upstream Jira returns 429 status code or client rate limiter pauses execution > 10 times in 1 hour.
- **Severity:** P2 (Medium).
- **Impact:** Client requests delayed or rejected due to rate limiting backoff.

#### Root Cause Decision Tree
```text
Rate Limiting Alert
├── Automated Agent Loop
│   └── Agent continuously polling Jira in an unrestricted retry loop
├── High-Volume Bulk Operations
│   └── Unthrottled bulk issue creation/update batch
└── Aggressive Client Concurrency
    └── Local RPS setting exceeds Jira tenant quota
```

#### Step-by-Step Remediation
1. Identify requesting client/tool causing rate limit hits from logs:
   ```bash
   grep "rate limit" /var/log/jira-mcp-server.log
   ```
2. Adjust local client rate limit setting (`JIRA_RATE_LIMIT_RPS`) to match upstream tenant limits.
3. Verify client-side exponential backoff configuration in `config.yaml`.
4. Ensure bulk tools use batched endpoints (`jira_batch_create_issues`) rather than concurrent single calls.

---

### ALERT-04: Cache Hit Rate Degradation (< 40% Steady-State Hit Rate)
- **Trigger:** Cache hit ratio drops below 40% over a 15-minute window during normal operations.
- **Severity:** P3 (Low / Informational).
- **Impact:** Increased load on upstream Jira API and higher average latency.

#### Root Cause Decision Tree
```text
Low Cache Hit Rate
├── Cache Invalidation Surge
│   └── Frequent write operations (create/update/transition) purging project cache
├── Cache Capacity Eviction
│   └── `max_entries` reached, causing LRU key eviction
└── TTL Expiration Gap
    └── Configured TTL too short for stable entity types (users/projects)
```

#### Step-by-Step Remediation
1. Check cache eviction metrics:
   ```promql
   rate(jira_cache_evictions_total[15m])
   ```
2. Increase cache capacity if evictions are high:
   ```env
   JIRA_CACHE_MAX_ENTRIES=2000
   ```
3. Confirm DEC-015 per-type TTL policy is active:
   - User profiles: Long TTL (60m)
   - Project metadata: Medium TTL (15m)
   - Issue data: Short TTL (5m)

---

### ALERT-05: Multi-Instance Routing Failure / Target Unhealthy
- **Trigger:** `jira_instance_health_status == 0` for any registered instance or router failure counter increases.
- **Severity:** P2 (Medium).
- **Impact:** Cross-instance queries fail or skip the unhealthy instance; single-instance routed calls fail.

#### Root Cause Decision Tree
```text
Multi-Instance Failure
├── Target Instance Network Unreachable
│   └── Target URL invalid or DNS/firewall blocking connectivity
├── Target Credentials Revoked
│   └── Token invalid for specified target instance
└── All Instances Unhealthy (`AllInstancesUnhealthyError`)
    └── Global network outage or common auth provider failure
```

#### Step-by-Step Remediation
1. Check instance health status in metrics:
   ```promql
   jira_instance_health_status
   ```
2. Trigger manual health check evaluation via health endpoint or logs.
3. Test target instance directly using `curl` with configured target URL and PAT.
4. If a target instance is permanently down, temporarily remove it from `config.yaml` or registry config.

---

## 3. Debugging Playbooks

### Playbook 1: Tool Call Timing Out (30s Client Timeout)
**Symptoms:** MCP client receives `context deadline exceeded` or 30-second timeout error.

1. **Locate Tool Call Details:**
   Search logs for the corresponding trace ID or tool invocation:
   ```bash
   grep "context deadline exceeded" /var/log/jira-mcp-server.log -B 2 -A 5
   ```
2. **Reproduce with Minimal Scope:**
   Call the tool with strict filters (e.g., limit results to 5 items, request specific fields):
   ```json
   {
     "jql": "project = PROJ AND updated >= -1d",
     "fields": "summary,status,assignee",
     "limit": 5
   }
   ```
3. **Inspect Connection Pool & Context:**
   Verify that HTTP client idle connection pool is not exhausted (`JIRA_MAX_IDLE_CONNS`).
4. **Check Upstream Jira Performance:**
   Measure direct upstream API response time:
   ```bash
   time curl -s -u "$JIRA_USER:$JIRA_TOKEN" "$JIRA_URL/rest/api/2/search?jql=project=PROJ&maxResults=5"
   ```

---

### Playbook 2: Memory or Goroutine Leak
**Symptoms:** Memory usage (RSS) steadily increases over time or goroutine count spikes continuously.

1. **Inspect Goroutine & Memory Metrics:**
   ```promql
   go_goroutines
   go_memstats_alloc_bytes
   ```
2. **Collect pprof Profile (if pprof enabled):**
   ```bash
   go tool pprof http://localhost:8080/debug/pprof/goroutine
   go tool pprof http://localhost:8080/debug/pprof/heap
   ```
3. **Common Causes & Fixes:**
   - **Unclosed SSE Client Connections:** Ensure client disconnects trigger context cancellation cleanup in `/events/stream`.
   - **Background Health Check Ticker:** Verify multi-instance background checkers stop cleanly on manager shutdown (`Manager.Close()`).
   - **Unbounded LRU Cache:** Ensure `JIRA_CACHE_MAX_ENTRIES` is enforced.

---

### Playbook 3: Jira API Authentication / Authorization Failure (401/403)
**Symptoms:** Multiple tools fail with `401 Unauthorized` or `403 Forbidden`.

1. **Verify Configured Credentials:**
   Check environment variable sourcing:
   ```bash
   env | grep JIRA_
   ```
2. **Test Auth Directly:**
   ```bash
   curl -i -u "$JIRA_USER:$JIRA_API_TOKEN" "$JIRA_URL/rest/api/2/myself"
   ```
3. **Verify Project / Permission Scheme:**
   If 403 occurs on specific issues or Service Desk queues:
   - Check if user account has browse project / Service Desk agent permissions.
   - Verify if issue belongs to a restricted project (`JIRA_INTERNAL_ONLY_PROJECTS`).
4. **Credential Hot Swap:**
   Update secret file or environment variable and restart the server container.

---

### Playbook 4: Multi-Instance Router Routing to Dead Instance
**Symptoms:** Router sends requests to an offline or erroring target instance.

1. **Check Router Health Registry State:**
   Review server logs for `HealthyInstances()` evaluation logs:
   ```bash
   grep "health check" /var/log/jira-mcp-server.log | tail -n 20
   ```
2. **Verify Health Check Ticker Interval:**
   Ensure `JIRA_MULTI_HEALTH_CHECK_INTERVAL` is set appropriately (default: 30s).
3. **Force Instance Health Re-evaluation:**
   Query health endpoint or restart multi-instance manager service.
4. **Isolate Faulty Instance:**
   Update multi-instance configuration to disable the failing instance key until resolved.

---

### Playbook 5: Webhook HMAC Validation Failure
**Symptoms:** Incoming webhooks from Jira return `401 Unauthorized` with signature error.

1. **Verify Shared Webhook Secret:**
   Confirm `JIRA_WEBHOOK_SECRET` environment variable matches secret configured in Jira Webhook Admin UI.
2. **Inspect HMAC Header:**
   Ensure Jira is sending header `X-Hub-Signature` or `X-Hub-Signature-256`.
3. **Check Payload Body Integrity:**
   Ensure reverse proxies or ingress controllers are not altering or decoding request body before signature verification.

---

## 4. Escalation Path & Response SLAs

### Severity Level Definitions & Response Targets

| Severity | Description | Response SLA | Resolution SLA | Escalation Target |
|---|---|---|---|---|
| **P1 - Critical** | Complete service outage, total tool execution failure, server panic/crash loop | **15 minutes** | **2 hours** | Primary On-Call Engineer |
| **P2 - High** | Error rate > 5%, P95 latency > 5s, single instance down in multi-instance mode | **1 hour** | **8 hours** | Secondary On-Call / Maintainer |
| **P3 - Medium** | Degradation in cache hit rate, non-critical tool failure, rate limit warnings | **1 business day** | **3 business days** | Engineering Maintenance Team |
| **P4 - Low** | Documentation discrepancy, minor metric anomaly, feature/enhancement request | **3 business days** | **Next release cycle** | Maintenance Backlog |

### Escalation Protocol
1. **On-Call Engineer:** Primary responder triages incident using Section 3 Playbooks.
2. **Jira Administrator Team:** Escalate if issue is confirmed to stem from upstream Jira infrastructure, permission changes, or global rate limiting.
3. **Lead Maintainer:** Escalate if issue is due to a core codebase bug, memory leak, or security vulnerability.

---

## 5. Rollback Procedure & Incident Communication

### Safe Rollback Procedure

1. **Determine Target Rollback Version:**
   Identify last known stable release version tag (e.g., `v1.17.0`).
2. **Execute Deployment Rollback:**
   - **Container / Kubernetes:**
     ```bash
     kubectl rollout undo deployment/jira-mcp-server -n mcp
     ```
   - **Binary Deployment:**
     ```bash
     ./install.sh --version v1.18.4
     systemctl restart jira-mcp-server
     ```
3. **Clear In-Memory Cache:**
   Restarting server automatically resets in-memory LRU cache to prevent stale data contamination.
4. **Execute Post-Deployment Health Check:**
   Run all checks in Section 6 to confirm service restoration.

### Incident Communication Template

```markdown
### [INCIDENT STATUS UPDATE] Jira MCP Server

- **Status:** [Investigating | Identified | Monitoring | Resolved]
- **Severity Level:** [P1 - Critical | P2 - High | P3 - Medium]
- **Incident Start Time:** YYYY-MM-DD HH:MM UTC
- **Affected Services:** [e.g., JQL Search / Webhooks / All Tools]
- **Impact Summary:** [Brief explanation of user/agent impact]
- **Root Cause:** [Summary of root cause if identified]
- **Mitigation / Action Taken:** [e.g., Rolled back binary to v1.18.0, updated PAT]
- **Next Update Expected:** HH:MM UTC
```

---

## 6. Post-Deployment Health Check Validation Checklist

Execute this checklist after any deployment, upgrade, configuration change, or rollback:

- [ ] **1. Liveness Probe Check**
  ```bash
  curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/health/live
  # Expected output: 200
  ```

- [ ] **2. Readiness Probe Check**
  ```bash
  curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/health/ready
  # Expected output: 200
  ```

- [ ] **3. Metrics Endpoint Verification**
  ```bash
  curl -s http://localhost:8080/metrics | grep "jira_requests_total"
  # Expected output: Valid Prometheus metrics stream
  ```

- [ ] **4. Core Tool Execution Smoke Test**
  Test execution of a basic read tool:
  ```bash
  # Execute jira_get_all_projects via MCP client or HTTP interface
  # Confirm response status is SUCCESS and valid JSON is returned
  ```

- [ ] **5. Log Health Inspection**
  ```bash
  journalctl -u jira-mcp-server -n 50 --no-pager | grep -i "error"
  # Expected: No unexpected unhandled panic or ERROR logs
  ```

- [ ] **6. Multi-Instance Routing Verification (If Multi-Instance Enabled)**
  ```bash
  curl -s http://localhost:8080/metrics | grep "jira_instance_health_status"
  # Expected output: 1 for all configured healthy target instances
  ```

---

## Document Revision History

- **v1.0** (2026-07-30): Initial operational playbooks, alert index, debugging playbooks, escalation path, rollback procedure, and health check validation checklist created for maintenance phase (GAP-11).
- **v1.1** (2026-08-07): File moved from `docs/operations.md` to `md-docs/OPERATIONS.md` and renamed as part of Phase 6 documentation restructure (v1.17.0, T6A-07). Updated rollback example versions to reflect current stable baseline.
- **v1.2** (2026-08-07): Updated rollback version references from `v1.16.0` to `v1.17.0` to reflect the `v1.18.0` release baseline.
- **v1.3** (2026-08-07): Updated rollback version references from `v1.17.0` to `v1.18.0` to reflect the `v1.18.1` patch release baseline. `v1.18.1` fixes GHE_TOKEN forwarding, SAML redirect bypass, unbound tmp_dir variable, double-v binary naming, and HTML redirect detection in the installer scripts.
- **v1.4** (2026-08-07): Updated rollback version references from `v1.18.0` to `v1.18.1` to reflect the `v1.18.2` patch release baseline. `v1.18.2` fixes macOS Gatekeeper binary rejection (signal 9 on install) by adding ad-hoc code signing (`codesign --sign -`) to Darwin binaries in `scripts/build.sh`.
- **v1.5** (2026-08-13): Updated rollback version references from `v1.18.1` to `v1.18.4` to reflect the `v1.18.5` patch release baseline. `v1.18.5` fixes Windows installer "Binary not found after extraction" by appending `.exe` to the plain-name binary copy in `scripts/release.sh` when the target OS is Windows.
