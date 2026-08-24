# Architecture — Jira MCP Server

> **Audience:** Library users embedding this package directly in Go code, and contributors working on the server internals. End users configuring the server as an MCP tool do not need this document — see [USAGE.md](USAGE.md) instead.

---

## Contents

1. [Overview](#overview)
2. [Typed API](#typed-api)
3. [Code Organization](#code-organization)
4. [Component Responsibilities](#component-responsibilities)
5. [Developer Setup](#developer-setup)
6. [Related Documentation](#related-documentation)

---

## Overview

The Jira MCP Server is a Go application that exposes Jira Platform and Jira Service Management operations as [Model Context Protocol](https://modelcontextprotocol.io) tools. The server runs over stdio transport and communicates with Jira Cloud via REST API using Basic Auth (email + API token).

All business logic lives in `internal/` packages. `cmd/jira-mcp/main.go` is a thin entry point that wires configuration, the Jira client, and tool registrations together.

---

## Typed API

Available since v0.5.0. The Jira client provides strongly-typed structs for all Jira entities, offering type safety and better IDE support when embedding the client directly in Go code.

### Key Features

- **Type-safe structs** — Strongly-typed representations of all Jira entities (`Issue`, `User`, `Status`, `Priority`, `Project`, etc.)
- **Custom field support** — Flexible handling of Jira custom fields through the `Unknowns` map in `IssueFields`
- **Date/time handling** — Custom `Time` and `Date` types that handle Jira's multiple date formats automatically
- **Fluent builder API** — `IssueBuilder` for constructing issues with type safety
- **Backward compatible** — Original `map[string]any` methods remain available alongside typed variants

> **Note:** MCP tools continue to return `map[string]any` for compatibility with the MCP SDK's schema generation. The typed API is available for direct Go client usage and internal operations only.

### Available Typed Methods

```go
// User operations
func (c *Client) GetMyselfTyped(ctx context.Context) (*User, error)
func (c *Client) SearchUsersTyped(ctx context.Context, query string, maxResults int) ([]User, error)

// Issue operations
func (c *Client) GetIssueTyped(ctx context.Context, issueKey string, fields, expand []string) (*Issue, error)
func (c *Client) SearchJQLTyped(ctx context.Context, jql string, maxResults int, nextPageToken string, fields []string) (*SearchResult, error)

// Project operations
func (c *Client) ListProjectsTyped(ctx context.Context) ([]Project, error)
func (c *Client) GetProjectTyped(ctx context.Context, projectKey string) (*Project, error)
```

All typed methods are defined in [`internal/jira/`](../internal/jira/).

### Using the IssueBuilder

The `IssueBuilder` provides a fluent API for constructing issues:

```go
issue := NewIssueBuilder().
    SetProject("PROJ").
    SetIssueType("Task").
    SetSummary("Implement new feature").
    SetDescription("Detailed description here").
    SetPriority("High").
    SetAssignee("user@example.com").
    AddLabel("backend").
    AddLabel("api").
    SetCustomField("customfield_10001", "Custom value").
    Build()
```

### Custom Field Access

```go
// Get a custom field value
if value, ok := issue.Fields.GetCustomField("customfield_10001"); ok {
    fmt.Printf("Custom field value: %v\n", value)
}

// Set a custom field value
issue.Fields.SetCustomField("customfield_10001", "New value")
```

### Date/Time Handling

The typed API automatically handles Jira's date formats:

```go
// Time fields (with timezone)
created := issue.Fields.Created.Time()  // Returns time.Time
fmt.Printf("Created: %s\n", created.Format(time.RFC3339))

// Date fields (date only)
dueDate := issue.Fields.DueDate.Time()  // Returns time.Time at midnight UTC
fmt.Printf("Due: %s\n", dueDate.Format("2006-01-02"))
```

---

## Code Organization

```
jira-mcp/
├── cmd/
│   ├── jira-mcp/        # MCP server entry point
│   └── jira-cli/        # CLI tool for testing
├── internal/
│   ├── jira/            # Jira HTTP client, typed structs, errors, pagination, retry, rate limiting
│   ├── tools/           # MCP tool registrations (thin wrappers delegating to jira/)
│   ├── cache/           # In-memory caching layer (TTL: users 30 m, projects 15 m, issues 5 m)
│   ├── config/          # Configuration loading (env vars, YAML, secrets override)
│   ├── logging/         # Structured JSON logging to stderr (never stdout)
│   ├── metrics/         # Prometheus metrics
│   ├── search/          # Full-text search engine
│   ├── export/          # CSV / JSON / Excel export
│   ├── reports/         # Trend analysis, burndown, velocity, anomaly detection
│   ├── security/        # Input sanitization (SanitizeJQL, SanitizeIssueKey, etc.)
│   ├── secrets/         # AWS / Vault / Azure secrets manager integration
│   ├── storage/         # Saved-search persistence
│   └── validation/      # Parameter validation helpers
├── test/
│   └── integration/     # Integration tests (skipped when env vars absent)
├── docs/                # Project documentation
├── examples/            # Example configurations
└── scripts/             # Build and release scripts
```

**Dependency rule:** `jira/` must never import `tools/`. Infrastructure packages (`cache`, `metrics`, etc.) must never import `jira/` or `tools/`. See [`docs/decisions.md`](../docs/decisions.md) for the architectural decision record.

Tool implementations in [`internal/tools/`](../internal/tools/) follow a strict 5-step pattern — see [`AGENTS.md`](../AGENTS.md) for the canonical example and rules.

---

## Component Responsibilities

| Package | Responsibility |
|---------|---------------|
| `cmd/jira-mcp` | Entry point: parse config, wire client + tools, start stdio server |
| `internal/jira` | HTTP client, Jira types, error taxonomy, pagination iterators, retry/backoff, rate limiter |
| `internal/tools` | Register MCP tools; validate + sanitize inputs; delegate to `jira/`; format output |
| `internal/cache` | TTL-based in-memory cache keyed by request fingerprint |
| `internal/config` | Load YAML config and env overrides; validate required fields |
| `internal/logging` | `logging.NewLogger()` — JSON to stderr, safe for MCP stdio transport |
| `internal/metrics` | Prometheus counters/histograms for tool calls, cache hits, API latency |
| `internal/search` | Full-text index, fuzzy matching, relevance scoring |
| `internal/export` | Stream search results to CSV, JSON, or Excel |
| `internal/reports` | Analytics: trend analysis, burndown, velocity, anomaly detection |
| `internal/security` | Per-type sanitizers: `SanitizeJQL`, `SanitizeIssueKey`, `SanitizeProjectKey`, `SanitizeAccountID` |
| `internal/secrets` | Secrets manager adapters (AWS Secrets Manager, HashiCorp Vault, Azure Key Vault) |
| `internal/storage` | Saved-search persistence; guarded by `cfg.SearchStorage.Enabled` |
| `internal/validation` | Reusable parameter validators shared across tool packages |

---

## Developer Setup

### Prerequisites

- **Go 1.26.1** or higher (`go version` to check)
- Git
- A Jira Cloud instance with API access (for integration tests only; unit tests use mocks)

### Module Path

All internal imports use the IBM module path:

```
github.ibm.com/jfls/jira-mcp-server/internal/...
```

Do not use `github.com/...`. See `go.mod` at the repository root.

### Build

```bash
# Install dependencies
go mod download

# Build the MCP server binary
go build -o bin/jira-mcp ./cmd/jira-mcp

# Cross-compile
GOOS=linux  GOARCH=amd64  go build -o bin/jira-mcp-linux   ./cmd/jira-mcp
GOOS=darwin GOARCH=arm64  go build -o bin/jira-mcp-mac     ./cmd/jira-mcp
GOOS=windows GOARCH=amd64 go build -o bin/jira-mcp.exe     ./cmd/jira-mcp
```

The `Makefile` also exposes:

```bash
make build   # → ./jira-mcp binary (with ldflags version injection)
make test    # go test -race ./...
make lint    # golangci-lint run ./...
make vet     # go vet ./...
make cover   # go test -coverprofile=coverage.out ./internal/...
```

### Running Tests

```bash
# All unit tests with race detection
go test -race ./...

# Run a single test by name
go test -v -run TestName ./internal/package/...

# Coverage report (≥ 80% enforced for all core modules)
go test -coverprofile=coverage.out ./internal/...
go tool cover -html=coverage.out

# Integration tests (skipped automatically when env vars are absent)
export JIRA_TEST_BASE_URL="https://your.atlassian.net"
export JIRA_TEST_USERNAME="you@example.com"
export JIRA_TEST_API_TOKEN="your-token"
go test -v ./test/integration/...
```

Unit tests use [`internal/testutil/helpers.go`](../internal/testutil/helpers.go) for HTTP mocks (`testutil.NewMockServer()`, `testutil.JSONResponse()`, `testutil.MockIssue()`). Test files live in the **same package** as the code under test.

### Critical Rules for Contributors

- **Never write to stdout.** `main.go` hands stdout to the MCP protocol. Use `logging.NewLogger()` (writes JSON to stderr). Any `fmt.Print*`, `log.Print*`, or unconfigured `slog` call corrupts the MCP stream.
- **All HTTP work goes through `retryableRequest()`.** Never call `doWithoutRetry()` from a tool or new client method.
- **Use typed sanitizers.** Prefer `SanitizeJQL`, `SanitizeIssueKey`, etc. over the generic `SanitizeUserInput` for typed inputs.
- **Cache TTLs must vary:** users 30 m · projects 15 m · issues 5 m.
- **`RegisterSavedSearchTools()` is conditional** — guarded by `cfg.SearchStorage.Enabled` AND `storage.NewSearchStorage()` success. Do not assume saved-search tools exist at runtime.

---

## Related Documentation

| Document | Purpose |
|----------|---------|
| [`AGENTS.md`](../AGENTS.md) | Implementation phases, coding rules, canonical tool pattern, testing conventions |
| [`docs/decisions.md`](../docs/decisions.md) | Architectural Decision Records (DEC-001 through DEC-018) |
| [`docs/plan.md`](../docs/plan.md) | Project roadmap, phase deliverables, version history |
| [`docs/requirements.md`](../docs/requirements.md) | Functional goals, non-goals, constraints |
| [`docs/spec-index.md`](../docs/spec-index.md) | Index of all specification documents |
| [`INSTALL.md`](INSTALL.md) | Build from source, cross-compile, installation troubleshooting |
| [`USAGE.md`](USAGE.md) | Configuration, environment variables, running the server |
| [`md-docs/TOOLS.md`](TOOLS.md) | Complete tool reference |
