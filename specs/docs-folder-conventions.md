# `docs/` Folder Conventions

**Applies to:** Every project that uses the SDD Workflow skills.

The `docs/` folder is the home for **user-facing and operational reference documentation** —
guides that help people install, configure, use, and operate the software. Future projects must
always name this folder `docs/` (not `md-docs/`, not `documentation/`, not `wiki/`).

This convention was derived from the `md-docs/` structure used in the `jira-mcp` reference
project. In that project the folder was named `md-docs/`; going forward, the canonical name
is `docs/` for all new projects.

---

## Canonical Layout

```text
docs/
├── INSTALL.md         # How to build from source, cross-compile, platform troubleshooting
├── USAGE.md           # Configuration, environment variables, running the server/app
├── TOOLS.md           # Complete API/tool reference with input/output schemas
├── INTEGRATION.md     # How to integrate with clients (Claude Desktop, Bob, generic MCP clients)
├── ARCHITECTURE.md    # Internal design, module structure, developer documentation
└── OPERATIONS.md      # Monitoring, metrics, alerting, operational runbooks
```

Not every project requires all six documents. Scale to the project's complexity:
- **Minimal (library or CLI tool):** `INSTALL.md` + `USAGE.md`
- **Server or API:** Add `TOOLS.md` + `ARCHITECTURE.md`
- **Production service:** Full set including `OPERATIONS.md` + `INTEGRATION.md`

---

## Document Specifications

### `docs/INSTALL.md` — Installation Guide

Covers how to acquire, build, and install the software. Distinct from `README.md`'s quick start
in that it provides exhaustive options.

**Must include:**
- Prerequisites (language runtime version, toolchain requirements)
- Build from source instructions
- Cross-compilation or platform-specific build notes (if applicable)
- Binary installation (from releases, package manager, etc.)
- Verification step (`binary --version` or equivalent)
- Common troubleshooting (platform-specific errors, PATH issues, permissions)

**Format example (headers):**
```markdown
# Installation Guide
## Prerequisites
## Build from Source
## Install Pre-built Binaries
### macOS
### Linux
### Windows
## Verify Installation
## Troubleshooting
```

---

### `docs/USAGE.md` — Usage Guide

Covers how to configure and run the software in all supported modes.

**Must include:**
- All environment variables or configuration options with types, defaults, and examples
- Running modes (e.g. `stdio`, `http`, `daemon`)
- Configuration file format and location (if applicable)
- Startup and shutdown procedures
- Authentication / credentials setup

**Format example (headers):**
```markdown
# Usage Guide
## Configuration
### Environment Variables
### Configuration File
## Running
### stdio mode
### HTTP mode
## Authentication
## Examples
```

---

### `docs/TOOLS.md` — Tools / API Reference

Complete reference for every tool, endpoint, or command the software exposes.

**Each tool entry must include:**
- Tool/command name
- Purpose (one sentence)
- Input schema (parameter names, types, required/optional, defaults)
- Output schema (field names, types, meaning)
- Example request and response

**Format example (per tool):**
```markdown
## `tool_name`

**Purpose:** One-sentence description.

**Input:**
| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `param1`  | string | ✅ | — | What it controls |

**Output:** JSON object with fields ...

**Example:**
```json
{ "param1": "value" }
```
```

---

### `docs/INTEGRATION.md` — Integration Guide

How to connect the software to external clients or systems.

**Must include:**
- Supported clients and versions
- Step-by-step setup for each supported client
- Configuration snippets (JSON, YAML, TOML as appropriate)
- Authentication setup per client
- Troubleshooting common integration errors

---

### `docs/ARCHITECTURE.md` — Architecture Reference

Internal design documentation for contributors and advanced operators.

**Must include:**
- High-level component diagram (ASCII or Mermaid)
- Module/package structure and responsibilities
- Key data flows (request lifecycle, error propagation)
- Significant design decisions (or cross-reference to `specs/decisions.md`)
- Developer onboarding notes (where to add new tools/features)
- Testing strategy overview

---

### `docs/OPERATIONS.md` — Operations Runbook

Monitoring, alerting, and operational procedures for production deployments.

**Must include:**
- Metrics exposed (Prometheus, StatsD, etc.) with descriptions
- Health check endpoints and expected responses
- Alert thresholds and escalation procedures
- Common operational issues and remediation steps
- Upgrade procedure (version bumps, migration steps)
- Backup and recovery (if applicable)

---

## What Does NOT Belong in `docs/`

The following belong in `specs/` (SDD artifacts), not in `docs/`:

| Belongs in `specs/` | Reason |
|--------------------|--------|
| `requirements.md` | Project scope and goals document |
| `plan.md` | Technical roadmap |
| `tasks.md` | Implementation task list |
| `validation.md` | Acceptance criteria |
| `constitution.md` | Governance rules |
| `decisions.md` | Decision register |
| `risk-register.md` | Risk tracking |

The following belong at the **project root**, not in `docs/`:

| Belongs at root | Reason |
|-----------------|--------|
| `README.md` | First-contact project overview |
| `CONTRIBUTING.md` | Contributor workflow and version policy |
| `CHANGELOG.md` | Release history |
| `VERSION` | Single source of truth for the current version |

---

## Relationship to Root Files

`docs/` documents are linked from `README.md`. The `README.md` Documentation table should
reference every file in `docs/` with a short description. Example:

```markdown
## Documentation

| Guide | Description |
|-------|-------------|
| [Installation Guide](docs/INSTALL.md) | Build from source, cross-compile, troubleshooting |
| [Usage Guide](docs/USAGE.md) | Configuration, environment variables, running the server |
| [Tools Reference](docs/TOOLS.md) | Complete API reference with input/output schemas |
| [Integration Guide](docs/INTEGRATION.md) | Client setup for Claude Desktop, Bob, generic MCP |
| [Architecture](docs/ARCHITECTURE.md) | Internal design and developer documentation |
| [Operations](docs/OPERATIONS.md) | Monitoring, metrics, alerting, runbooks |
| [Full Specification](specs/) | Project roadmap, requirements, decisions, risk register |
```
