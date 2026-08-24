# Installing Jira MCP Server

This file covers installing the Jira MCP Server binary — either via the one-line installer
scripts (recommended) or by building from source. For configuration and usage after
installation see [USAGE.md](USAGE.md) or the [README](README.md).

---

## Option 1: Pre-built Installer (macOS, Linux, Windows)

Pre-built release binaries are available for all supported platforms. The installer scripts
download the latest (or a pinned) release, verify the SHA-256 checksum, install the binary,
and update your PATH automatically.

### Prerequisites

A GitHub Enterprise (GHE) personal access token with the following minimum permissions is
required to download the installer script and release assets from `github.ibm.com`:

| Permission | Scope | Why |
|---|---|---|
| **Contents** | Read | Download the `install.sh` / `install.ps1` script from the repository |
| **Releases** | Read (via Contents) | Fetch release metadata and download binary assets |

> **Classic PAT:** Select the `repo` scope (read-only access to private repositories is
> sufficient — `public_repo` alone is not enough for GHE private repos).
>
> **Fine-grained PAT:** Grant **Contents → Read** on the `jfls/jira-mcp` repository.
> No other permissions are needed.

### macOS / Linux — `install.sh`

The installer requires a GitHub Enterprise personal access token. You can supply it in two ways:

**Option A — temp variable (one-time export):**

```bash
# Set the token for this shell session only
export GHE_TOKEN="ghp_your_token_here"

# Install the latest release
curl -fsSL -H "Authorization: token $GHE_TOKEN" \
  https://raw.github.ibm.com/jfls/jira-mcp/main/install.sh | bash

# Install a specific version
VERSION=v1.18.5 curl -fsSL -H "Authorization: token $GHE_TOKEN" \
  https://raw.github.ibm.com/jfls/jira-mcp/main/install.sh | bash
```

**Option B — 1Password CLI (recommended; avoids storing the token in shell history):**

```bash
# Requires the 1Password CLI (op) — https://developer.1password.com/docs/cli/get-started
# Replace "op://vault/item/field" with your actual secret reference
GHE_TOKEN=$(op read "op://Private/GHE Token/credential") \
  curl -fsSL -H "Authorization: token $GHE_TOKEN" \
  https://raw.github.ibm.com/jfls/jira-mcp/main/install.sh | bash

# Install a specific version with 1Password
GHE_TOKEN=$(op read "op://Private/GHE Token/credential") \
  VERSION=v1.18.5 \
  curl -fsSL -H "Authorization: token $GHE_TOKEN" \
  https://raw.github.ibm.com/jfls/jira-mcp/main/install.sh | bash
```

> **Tip:** You can also use `op run` to inject secrets automatically:
> ```bash
> op run --env-file=.env -- bash -c 'curl -fsSL -H "Authorization: token $GHE_TOKEN" \
>   https://raw.github.ibm.com/jfls/jira-mcp/main/install.sh | bash'
> ```
> where `.env` contains `GHE_TOKEN=op://Private/GHE Token/credential`.

**Environment variables (set before running):**

| Variable | Default | Description |
|---|---|---|
| `VERSION` | latest | Release tag to install (e.g. `v1.18.5`) |
| `INSTALL_DIR` | `~/go/bin` | Directory to place the `jira-mcp` binary |
| `GHE_HOST` | `github.ibm.com` | GitHub Enterprise hostname |
| `REPO` | `jfls/jira-mcp` | Repository path |

**Supported platforms:** macOS arm64/amd64, Linux amd64/arm64.

After installation, the binary is placed at `$INSTALL_DIR/jira-mcp`. If `$INSTALL_DIR` is not
already on your `PATH`, the script adds it to your shell rc file (`.zshrc`, `.bashrc`, or
`.profile`) automatically.

---

### Windows — `install.ps1`

The installer requires a GitHub Enterprise personal access token. You can supply it in two ways:

**Option A — temp variable (current session only):**

```powershell
# Set the token for this session only (not persisted)
$env:GHE_TOKEN = "ghp_your_token_here"
$headers = @{ Authorization = "token $env:GHE_TOKEN" }

# Install the latest release
irm -Headers $headers https://raw.github.ibm.com/jfls/jira-mcp/main/install.ps1 | iex

# Install a specific version
$env:VERSION = "v1.18.5"
irm -Headers $headers https://raw.github.ibm.com/jfls/jira-mcp/main/install.ps1 | iex
```

**Option B — 1Password CLI (recommended; avoids storing the token in session history):**

```powershell
# Requires the 1Password CLI (op) — https://developer.1password.com/docs/cli/get-started
# Replace "op://vault/item/field" with your actual secret reference
$env:GHE_TOKEN = op read "op://Private/GHE Token/credential"
$headers = @{ Authorization = "token $env:GHE_TOKEN" }

# Install the latest release
irm -Headers $headers https://raw.github.ibm.com/jfls/jira-mcp/main/install.ps1 | iex

# Install a specific version
$env:VERSION = "v1.18.5"
irm -Headers $headers https://raw.github.ibm.com/jfls/jira-mcp/main/install.ps1 | iex

# Clear the token from the session when done
Remove-Item Env:GHE_TOKEN
```

**Environment variables (set before running):**

| Variable | Default | Description |
|---|---|---|
| `$env:VERSION` | latest | Release tag to install (e.g. `v1.18.5`) |
| `$env:INSTALL_DIR` | `%LOCALAPPDATA%\Programs\jira-mcp` | Directory to place `jira-mcp.exe` |
| `$env:GHE_HOST` | `github.ibm.com` | GitHub Enterprise hostname |
| `$env:REPO` | `jfls/jira-mcp` | Repository path |

**Requirements:** PowerShell 5.1 or later (PowerShell 7+ recommended).

**Supported platforms:** Windows amd64, Windows arm64.

After installation, the binary is placed at `$InstallDir\jira-mcp.exe`. The script
automatically adds `$InstallDir` to the current user's `PATH` (User scope) and to the
current session so you can run `jira-mcp` immediately. Open a new terminal to pick up the
permanent PATH change.

---

## Option 2: Build from Source

### Quick Reference

| Platform           | Architecture | Output binary                     |
|--------------------|--------------|-----------------------------------|
| macOS              | arm64        | `bin/jira-mcp`                    |
| macOS              | amd64        | `bin/jira-mcp`                    |
| Linux              | amd64        | `bin/jira-mcp`                    |
| Linux              | arm64        | `bin/jira-mcp`                    |
| Windows            | amd64        | `bin\jira-mcp.exe`                |

---

## Prerequisites

- **Go 1.26.1 or later** — [Download Go](https://golang.org/dl/)
- **Git** — for cloning the repository

Verify your Go installation:

```bash
go version
```

---

## Clone the Repository

```bash
git clone <repository-url>
cd jira-mcp
```

---

## Build Instructions by Platform

### macOS / Linux

```bash
# Build the MCP server
go build -o bin/jira-mcp ./cmd/jira-mcp

# Build the CLI tool (optional)
go build -o bin/jira-cli ./cmd/jira-cli

# Make binaries executable (if needed)
chmod +x bin/jira-mcp
chmod +x bin/jira-cli

# Verify the builds
./bin/jira-mcp --version
./bin/jira-cli version
```

Output binaries:
- `bin/jira-mcp` — MCP server
- `bin/jira-cli` — CLI tool (optional)

### Windows (PowerShell)

```powershell
# Build the MCP server
go build -o bin\jira-mcp.exe .\cmd\jira-mcp

# Build the CLI tool (optional)
go build -o bin\jira-cli.exe .\cmd\jira-cli

# Verify the builds
.\bin\jira-mcp.exe --version
.\bin\jira-cli.exe version
```

Output binaries:
- `bin\jira-mcp.exe` — MCP server
- `bin\jira-cli.exe` — CLI tool (optional)

### Windows (Command Prompt)

```cmd
REM Build the MCP server
go build -o bin\jira-mcp.exe .\cmd\jira-mcp

REM Build the CLI tool (optional)
go build -o bin\jira-cli.exe .\cmd\jira-cli

REM Verify the builds
.\bin\jira-mcp.exe --version
.\bin\jira-cli.exe version
```

---

## Cross-Compilation

Build binaries for any platform from any operating system:

```bash
# Linux (amd64)
GOOS=linux GOARCH=amd64 go build -o bin/jira-mcp-linux-amd64 ./cmd/jira-mcp

# macOS (amd64 — Intel)
GOOS=darwin GOARCH=amd64 go build -o bin/jira-mcp-darwin-amd64 ./cmd/jira-mcp

# macOS (arm64 — Apple Silicon)
GOOS=darwin GOARCH=arm64 go build -o bin/jira-mcp-darwin-arm64 ./cmd/jira-mcp

# Windows (amd64)
GOOS=windows GOARCH=amd64 go build -o bin/jira-mcp-windows-amd64.exe ./cmd/jira-mcp

# Linux (arm64)
GOOS=linux GOARCH=arm64 go build -o bin/jira-mcp-linux-arm64 ./cmd/jira-mcp
```

---

## Build with Optimizations

For production deployments, strip debugging information to reduce binary size by ~30%:

```bash
# macOS / Linux
go build -ldflags="-s -w" -o bin/jira-mcp ./cmd/jira-mcp

# Windows (PowerShell)
go build -ldflags="-s -w" -o bin\jira-mcp.exe .\cmd\jira-mcp
```

---

## Troubleshooting

**`go: command not found`**
- Ensure Go is installed and added to your PATH.
- Restart your terminal after installing Go.

**Module errors or missing dependencies**

```bash
go mod download
go mod verify
go build -o bin/jira-mcp ./cmd/jira-mcp
```

**Permission denied (macOS/Linux)**

```bash
chmod +x bin/jira-mcp
```

**Windows Defender or antivirus blocking execution**
- Add the `bin` directory to your antivirus exclusions.
- Or sign the binary with a code signing certificate.

---

## Next Steps

After building the binary, configure the server and connect it to your MCP client:

- [USAGE.md](USAGE.md) — environment variables, configuration file, and common scenarios
- [INTEGRATION.md](INTEGRATION.md) — MCP client setup (Claude Desktop, VS Code, Bob)
- [README.md](../README.md) — project overview and documentation index
