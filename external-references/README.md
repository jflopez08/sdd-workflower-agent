# Jira MCP Server

A Model Context Protocol (MCP) server that provides seamless integration with Jira Cloud and Jira Service Management. This server enables AI assistants like Claude and Bob to interact with Jira through a standardized interface, supporting issue management, JQL searches, user operations, service desk requests, and persistent search management.

## Quick Reference

| Metric | Value |
|--------|-------|
| **Current Version** | v1.18.5 |
| **Status** | Production Ready |
| **Go Version** | 1.26.1+ |
| **Tools** | 70 (56 Platform + 14 JSM) |
| **Test Coverage** | 88.1% (core modules) |

## Key Capabilities

- **Full Jira Platform API** — 56 tools covering issue management, JQL search, users, watchers, attachments, sprints, and versions
- **Jira Service Management** — 14 JSM tools for customer requests, SLA tracking, queues, approvals, and request types
- **AI-Powered Triage** — Natural language query parsing, issue categorisation, auto-tagging, comment sentiment analysis, and priority prediction
- **Saved Searches & Export** — Persistent search management with templates, subscriptions, CSV/JSON/Excel export, and bulk operations
- **Production-Ready** — Typed error handling, LRU caching, token-bucket rate limiting, exponential backoff, and Prometheus metrics
- **Secrets Management** — AWS Secrets Manager, HashiCorp Vault, and Azure Key Vault integration

## Quick Start

```bash
# 1. Prerequisites: Go 1.26.1+, Git, Jira Cloud account with API token

# 2. Clone and build
git clone <repository-url>
cd jira-mcp
go build -o bin/jira-mcp ./cmd/jira-mcp

# 3. Configure
export JIRA_BASE_URL="https://your-domain.atlassian.net"
export JIRA_USERNAME="your-email@example.com"
export JIRA_API_TOKEN="your-api-token"

# 4. Run
./bin/jira-mcp stdio
```

## Documentation

| Guide | Description |
|-------|-------------|
| **[Installation Guide](INSTALL.md)** | Build from source, cross-compile, platform-specific troubleshooting |
| **[Usage Guide](USAGE.md)** | Configuration, all environment variables, running the server |
| **[Tools Reference](md-docs/TOOLS.md)** | Complete 70-tool API reference with input/output schemas |
| **[Integration Guide](md-docs/INTEGRATION.md)** | Bob, Claude Desktop, and generic MCP client setup |
| **[Architecture](md-docs/ARCHITECTURE.md)** | Internal design, typed API, developer docs |
| **[Operations](md-docs/OPERATIONS.md)** | Monitoring, metrics, alerting, and operational runbooks |
| **[Full Specification](docs/)** | Project roadmap, requirements, decisions, and risk register |

## Prerequisites

- **Go 1.26.1 or higher** — [Download Go](https://golang.org/dl/)
- **Jira Cloud instance** with API access
- **API token** — generate at: Account Settings → Security → API tokens
- **MCP-compatible client** — [Bob](https://bob.ibm.com), [Claude Desktop](https://claude.ai/download), or any MCP client

## Support

See [CHANGELOG.md](CHANGELOG.md) for release notes and version history.

Open an issue or check the [Full Specification](docs/) for project roadmap and decisions.
