# Jira MCP Server — MCP Client Integration

This file covers connecting the Jira MCP Server to MCP-compatible clients (Bob, Claude Desktop,
or any other host that implements the [Model Context Protocol](https://modelcontextprotocol.io/)).
For build instructions see [INSTALL.md](INSTALL.md).
For environment variables and server configuration see [USAGE.md](USAGE.md).
For the full list of available tools see [TOOLS.md](TOOLS.md).

---

## What is MCP?

The Model Context Protocol (MCP) is an open standard that lets AI assistants call external tools
and data sources through a structured, transport-agnostic interface. MCP hosts (clients such as Bob
or Claude Desktop) spawn the server as a child process and communicate over **stdio**. The server
never starts an HTTP port on its own — it is always driven by the host.

---

## Bob MCP Configuration

Bob stores its MCP server list in a JSON config file. The exact path depends on your Bob
installation; typically `~/.bob/config.json` or the path shown by `bob config path`.

### With 1Password (recommended)

Store credentials in a 1Password-managed `.env` file and use `op run` to inject them at launch.
This keeps secrets out of config files entirely.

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

**Setup steps:**

1. Install the [1Password CLI](https://developer.1password.com/docs/cli/get-started/).
2. Create an `.env` file in 1Password that contains `op://` references, for example:

   ```
   JIRA_BASE_URL=op://Personal/Jira/base_url
   JIRA_USERNAME=op://Personal/Jira/username
   JIRA_API_TOKEN=op://Personal/Jira/api_token
   ```

3. Save the file locally at the path used in `--env-file`.
4. Paste the JSON above into your Bob config and update both paths.

See [`examples/env/1password.env`](examples/env/) and
[`examples/bob-configs/`](examples/bob-configs/) for annotated example files.

### Without 1Password (env vars inline)

If you are not using a secrets manager, pass credentials directly in the `"env"` object:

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

> **Warning:** Storing credentials directly in a config file is less secure. The file is
> typically world-readable and may be synced to cloud storage. Use 1Password or another
> secrets manager whenever possible.

---

## Claude Desktop Configuration

Claude Desktop reads its MCP server list from a JSON config file. The path is platform-specific:

| Platform | Config file location |
|----------|---------------------|
| macOS | `~/Library/Application Support/Claude/claude_desktop_config.json` |
| Windows | `%APPDATA%\Claude\claude_desktop_config.json` |
| Linux | `~/.config/Claude/claude_desktop_config.json` |

Add a `"jira"` entry to the `"mcpServers"` object (create the file if it does not exist):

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

### With 1Password on Claude Desktop

Wrap the binary with `op run` the same way as Bob:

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

Restart Claude Desktop after editing the config file for changes to take effect.

---

## Generic MCP Client Integration

Any client that implements the MCP stdio transport can use this server. The server:

- Accepts connections over **stdin / stdout** (`stdio` subcommand).
- Requires the three environment variables `JIRA_BASE_URL`, `JIRA_USERNAME`, and `JIRA_API_TOKEN`
  to be present in the process environment at start-up.
- Announces its capabilities on the first `initialize` handshake and lists available tools in
  response to `tools/list`.

General integration pattern:

```json
{
  "mcpServers": {
    "jira": {
      "command": "/path/to/jira-mcp",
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

Consult your client's documentation for the exact config schema. For the MCP specification see
<https://modelcontextprotocol.io/>.

---

## Related Documentation

- [INSTALL.md](INSTALL.md) — Build the binary from source
- [USAGE.md](USAGE.md) — Environment variables, config file, logging, caching
- [TOOLS.md](TOOLS.md) — Full tool reference (70 tools)
- [`examples/bob-configs/`](examples/bob-configs/) — Annotated Bob config examples
- [`examples/env/`](examples/env/) — Annotated `.env` examples (plain, 1Password, AWS)
