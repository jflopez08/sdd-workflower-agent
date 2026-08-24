# Jira MCP Server — Usage Guide

This file covers running and configuring the Jira MCP Server after it has been built.
For build and installation instructions see [INSTALL.md](INSTALL.md).
For MCP client setup (Bob, Claude Desktop, etc.) see [INTEGRATION.md](INTEGRATION.md).

---

## Quick Start

Once you have a binary (see [INSTALL.md](INSTALL.md)) and a Jira API token, run the server with the three required environment variables:

```bash
export JIRA_BASE_URL="https://your-domain.atlassian.net"
export JIRA_USERNAME="your-email@example.com"
export JIRA_API_TOKEN="your-api-token-here"
./bin/jira-mcp stdio
```

The server communicates over stdio and is designed to be launched by an MCP host (Bob, Claude Desktop, etc.). It does not run as a standalone HTTP service by default.

---

## Configuration Priority

Settings are resolved in this order — higher entries win:

1. **Environment variables** (highest priority)
2. **Configuration file** (YAML, optional)
3. **Default values** (lowest priority)

---

## Required Environment Variables

| Variable | Config File | Description | Example |
|----------|-------------|-------------|---------|
| `JIRA_BASE_URL` | `jira.base_url` | Your Jira Cloud instance URL | `https://acme.atlassian.net` |
| `JIRA_USERNAME` | `jira.username` | Your Jira account email | `user@example.com` |
| `JIRA_API_TOKEN` | `jira.api_token` | Your Jira API token | `ATATT3xFfGF0...` |

To obtain a Jira API token: **Account Settings → Security → API tokens → Create API token**.

---

## Optional Environment Variables

All optional settings can be supplied via environment variable or config file. Environment variables always take precedence.

### Core Settings

| Variable | Config File | Description | Values | Default |
|----------|-------------|-------------|--------|---------|
| `JIRA_CONFIG_FILE` | N/A | Path to YAML config file | File path | None |
| `JIRA_LOG_LEVEL` | `logging.level` | Logging verbosity | `debug`, `info`, `warn`, `error` | `info` |
| `JIRA_LOG_FORMAT` | `logging.format` | Log output format | `json`, `text` | `json` |

### HTTP Client Settings

| Variable | Config File | Description | Values | Default |
|----------|-------------|-------------|--------|---------|
| `JIRA_HTTP_TIMEOUT` | `http.timeout` | HTTP request timeout | Duration (e.g. `30s`, `1m`) | `25s` |
| `JIRA_HTTP_MAX_IDLE_CONNS` | `http.max_idle_conns` | Maximum idle connections (global) | Positive integer | `100` |
| `JIRA_HTTP_MAX_IDLE_CONNS_PER_HOST` | `http.max_idle_conns_per_host` | Maximum idle connections per host | Positive integer | `10` |
| `JIRA_HTTP_MAX_CONNS_PER_HOST` | `http.max_conns_per_host` | Maximum connections per host (0 = unlimited) | Non-negative integer | `0` |
| `JIRA_HTTP_IDLE_CONN_TIMEOUT` | `http.idle_conn_timeout` | Idle connection timeout | Duration | `90s` |
| `JIRA_HTTP_TLS_HANDSHAKE_TIMEOUT` | `http.tls_handshake_timeout` | TLS handshake timeout | Duration | `10s` |
| `JIRA_HTTP_EXPECT_CONTINUE_TIMEOUT` | `http.expect_continue_timeout` | Expect: 100-continue timeout | Duration | `1s` |
| `JIRA_HTTP_RESPONSE_HEADER_TIMEOUT` | `http.response_header_timeout` | Response header timeout | Duration | `10s` |
| `JIRA_HTTP_DISABLE_KEEP_ALIVES` | `http.disable_keep_alives` | Disable HTTP keep-alives | `true`, `false` | `false` |
| `JIRA_HTTP_DISABLE_COMPRESSION` | `http.disable_compression` | Disable compression | `true`, `false` | `false` |
| `JIRA_HTTP_MAX_RESPONSE_HEADER_BYTES` | `http.max_response_header_bytes` | Max response header bytes (0 = default 10 MB) | Non-negative integer | `0` |

### Retry Settings

| Variable | Config File | Description | Values | Default |
|----------|-------------|-------------|--------|---------|
| `JIRA_RETRY_MAX_RETRIES` | `retry.max_retries` | Maximum retry attempts | Positive integer | `3` |
| `JIRA_RETRY_INITIAL_BACKOFF` | `retry.initial_backoff` | Initial backoff duration | Duration | `1s` |
| `JIRA_RETRY_MAX_BACKOFF` | `retry.max_backoff` | Maximum backoff duration | Duration | `30s` |
| `JIRA_RETRY_MULTIPLIER` | `retry.multiplier` | Backoff multiplier | Float > 1.0 | `2.0` |

### Rate Limiting Settings

| Variable | Config File | Description | Values | Default |
|----------|-------------|-------------|--------|---------|
| `JIRA_RATE_LIMIT_RPS` | `rate_limit.requests_per_second` | Maximum requests per second | Positive float | `10.0` |
| `JIRA_RATE_LIMIT_BURST` | `rate_limit.burst` | Maximum burst size | Positive integer | `20` |

The rate limiter uses a token bucket algorithm. When Jira's rate limit response headers indicate that remaining capacity has dropped below 20%, the rate is automatically reduced by 50% and restored when limits reset.

### Cache Settings

| Variable | Config File | Description | Values | Default |
|----------|-------------|-------------|--------|---------|
| `JIRA_CACHE_ENABLED` | `cache.enabled` | Enable in-memory response cache | `true`, `false` | `false` |
| `JIRA_CACHE_MAX_SIZE` | `cache.max_size` | Maximum cached entries (LRU eviction) | Positive integer | `100` |
| `JIRA_CACHE_USER_TTL` | `cache.user_ttl` | User lookup cache TTL | Duration | `30m` |
| `JIRA_CACHE_PROJECT_TTL` | `cache.project_ttl` | Project metadata cache TTL | Duration | `15m` |
| `JIRA_CACHE_ISSUE_TTL` | `cache.issue_ttl` | Issue details cache TTL | Duration | `5m` |
| `JIRA_CACHE_CLEANUP_INTERVAL` | `cache.cleanup_interval` | Expired-entry cleanup interval | Duration | `10m` |

Write operations (create, update, transition) automatically invalidate the entire cache.

### Saved Searches Settings

| Variable | Config File | Description | Values | Default |
|----------|-------------|-------------|--------|---------|
| `JIRA_SEARCH_STORAGE_ENABLED` | `search_storage.enabled` | Enable saved searches feature | `true`, `false` | `true` |
| `JIRA_SEARCH_STORAGE_PATH` | `search_storage.storage_path` | Path to searches storage file | File path | `~/.jira-mcp/searches.json` |

When enabled, 27 additional MCP tools are registered for managing saved searches, smart filters, templates, subscriptions, and folder organization.

### Metrics and Monitoring

| Variable | Description | Values | Default |
|----------|-------------|--------|---------|
| `JIRA_METRICS_ADDR` | HTTP address for metrics/health server | `host:port` (e.g. `:9090`) | Disabled |

When set, a secondary HTTP server is started with the following endpoints:

| Endpoint | Description |
|----------|-------------|
| `/health` | Full health check with Jira connectivity |
| `/health/live` | Kubernetes liveness probe (always 200 when running) |
| `/health/ready` | Kubernetes readiness probe (checks Jira connectivity) |
| `/metrics` | Prometheus text format metrics |
| `/metrics/json` | JSON format metrics |
| `/alerts` | Active alerts based on metric thresholds |
| `/debug/pprof/` | Runtime profiling (goroutines, GC, memory) |

---

## Configuration File

Set `JIRA_CONFIG_FILE` to point at a YAML file for persistent configuration. See [`config.example.yaml`](../config.example.yaml) for a complete reference with all available options and defaults.

Minimal example:

```yaml
jira:
  base_url: "https://your-domain.atlassian.net"
  username: "your-email@example.com"
  api_token: "your-api-token-here"

logging:
  level: "info"
  format: "json"
```

Full example (all tuneable sections):

```yaml
jira:
  base_url: "https://your-domain.atlassian.net"
  username: "your-email@example.com"
  api_token: "your-api-token-here"

http:
  timeout: 25s
  max_idle_conns: 100
  max_idle_conns_per_host: 10
  max_conns_per_host: 0
  tls_handshake_timeout: 10s

retry:
  max_retries: 3
  initial_backoff: 1s
  max_backoff: 30s

rate_limit:
  requests_per_second: 10.0
  burst: 20

cache:
  enabled: false
  max_size: 100
  user_ttl: 30m
  project_ttl: 15m
  issue_ttl: 5m

logging:
  level: "info"
  format: "json"
```

---

## Common Scenarios

### Conservative rate limiting (shared Jira instance)

```bash
export JIRA_RATE_LIMIT_RPS="5.0"
export JIRA_RATE_LIMIT_BURST="10"
./bin/jira-mcp stdio
```

### Aggressive rate limiting (dedicated Jira instance)

```bash
export JIRA_RATE_LIMIT_RPS="20.0"
export JIRA_RATE_LIMIT_BURST="40"
./bin/jira-mcp stdio
```

### Enable caching for repeated lookups

```bash
export JIRA_CACHE_ENABLED="true"
export JIRA_CACHE_MAX_SIZE="200"
export JIRA_CACHE_USER_TTL="1h"
export JIRA_CACHE_PROJECT_TTL="30m"
export JIRA_CACHE_ISSUE_TTL="2m"
./bin/jira-mcp stdio
```

### Enable Prometheus metrics

```bash
export JIRA_METRICS_ADDR=":9090"
./bin/jira-mcp stdio
```

Prometheus scrape config:

```yaml
scrape_configs:
  - job_name: 'jira-mcp'
    static_configs:
      - targets: ['localhost:9090']
    scrape_interval: 15s
```

Kubernetes health checks:

```yaml
livenessProbe:
  httpGet:
    path: /health/live
    port: 9090
  initialDelaySeconds: 10
  periodSeconds: 10

readinessProbe:
  httpGet:
    path: /health/ready
    port: 9090
  initialDelaySeconds: 5
  periodSeconds: 5
```

### Debug logging

```bash
export JIRA_LOG_LEVEL="debug"
./bin/jira-mcp stdio
```

Log output is structured JSON written to **stderr** (stdout is reserved for MCP protocol):

```json
{
  "time": "2024-01-15T10:30:45Z",
  "level": "INFO",
  "msg": "HTTP response",
  "operation": "jira_get_issue",
  "issue_key": "PROJ-123",
  "method": "GET",
  "url": "https://example.atlassian.net/rest/api/3/issue/PROJ-123",
  "status_code": 200,
  "duration_ms": 245,
  "body_size": 1024
}
```

### Disable saved searches (minimal footprint)

```bash
export JIRA_SEARCH_STORAGE_ENABLED="false"
./bin/jira-mcp stdio
```

---

## Environment Setup

### Option 1: 1Password (recommended)

Store credentials in a 1Password `.env` file and inject them at launch:

```bash
op run --env-file /path/to/.env -- /path/to/jira-mcp stdio
```

### Option 2: `.env` file

Create a `.env` file (add to `.gitignore` — never commit):

```bash
export JIRA_BASE_URL="https://your-domain.atlassian.net"
export JIRA_USERNAME="your-email@example.com"
export JIRA_API_TOKEN="your-api-token-here"
```

Load and run:

```bash
source .env
./bin/jira-mcp stdio
```

### Option 3: Direct export

```bash
export JIRA_BASE_URL="https://your-domain.atlassian.net"
export JIRA_USERNAME="your-email@example.com"
export JIRA_API_TOKEN="your-api-token-here"
./bin/jira-mcp stdio
```

### Option 4: Config file only

```bash
export JIRA_CONFIG_FILE="./config.yaml"
./bin/jira-mcp stdio
```

### Option 5: Config file with environment overrides

```bash
export JIRA_CONFIG_FILE="./config.yaml"
export JIRA_LOG_LEVEL="debug"
export JIRA_RATE_LIMIT_RPS="20.0"
./bin/jira-mcp stdio
```

---

## Bob Integration

Add the server to Bob's MCP configuration (typically `~/.bob/settings/mcp.json`).

**With 1Password:**

```json
{
  "mcpServers": {
    "jira": {
      "command": "op",
      "args": [
        "run",
        "--env-file",
        "/path/to/your/.env",
        "--",
        "/path/to/jira-mcp/bin/jira-mcp",
        "stdio"
      ]
    }
  }
}
```

**Without 1Password:**

```json
{
  "mcpServers": {
    "jira": {
      "command": "/path/to/jira-mcp/bin/jira-mcp",
      "args": ["stdio"],
      "env": {
        "JIRA_BASE_URL": "https://your-domain.atlassian.net",
        "JIRA_USERNAME": "your-email@example.com",
        "JIRA_API_TOKEN": "your-api-token-here"
      }
    }
  }
}
```

> **Security note:** Storing credentials directly in a config file is less secure. Prefer 1Password or another secrets manager.

For Claude Desktop, VS Code, and other MCP clients see [INTEGRATION.md](INTEGRATION.md).
