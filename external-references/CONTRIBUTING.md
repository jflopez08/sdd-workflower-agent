# Contributing to Jira MCP Server

## Version Management Policy

### Source of Truth

The `VERSION` file in the repository root is the single authoritative version source.
All other version references must match it exactly.

**Format:** `MAJOR.MINOR.PATCH` without a `v` prefix — e.g., `1.18.5`.

### Where Versions Appear

| Location | Format | How it gets its value |
|----------|--------|----------------------|
| `VERSION` | `1.18.5` | **Authoritative source — edited manually on release** |
| `README.md` | `v1.18.5` | Updated manually; CI validates match |
| `AGENTS.md` | `v1.18.5` | Updated manually; CI validates match |
| Binary `--version` | `jira-mcp v1.18.5` | Injected at build time via `ldflags` |
| Git tag | `v1.18.5` | Created after `VERSION` is updated and pushed |

### How Versions Are Set at Build Time

`main.go` declares:

```go
var serverVersion = "dev" // Set via -ldflags at build time
```

The Makefile injects the version at build:

```bash
make build
# → go build -ldflags "-X main.serverVersion=$(cat VERSION)" -o jira-mcp ./cmd/jira-mcp
```

The release build script (`scripts/build.sh`) accepts a version argument or falls back to
the git tag, and should also pass `-X main.serverVersion=<VERSION>` when building release binaries.

### Release Checklist

When cutting a new release:

1. Update `VERSION` with the new version (no `v` prefix).
2. Update the `| **Current Version** |` row in `README.md` to `v<VERSION>`.
3. Update the `**Version:**` line in `AGENTS.md` to `v<VERSION>`.
4. Update `AGENTS.md` project-rules block version if present.
5. Commit: `chore(release): bump version to v<VERSION>`.
6. Push and let CI validate consistency.
7. Tag: `git tag -a v<VERSION> -m "Release v<VERSION>"`.
8. Push the tag: `git push origin v<VERSION>`.
9. Run `./scripts/build.sh v<VERSION>` and `./scripts/release.sh v<VERSION>`.

### CI Validation

The GitHub Actions workflow (`.github/workflows/ci.yml`) runs a **Validate Version Consistency**
step on every push and pull request. It:

1. Reads the raw version from `VERSION`.
2. Extracts the version from `README.md` (the `| **Current Version** |` table row).
3. Extracts the version from `AGENTS.md` (the `**Version:**` line).
4. Fails the build if any value differs from `VERSION`.

The CI also builds the binary with `ldflags` and runs `./jira-mcp --version` to confirm
the embedded version is correct.

If the CI version-check step fails, the most common cause is forgetting to update
`README.md` or `AGENTS.md` after editing `VERSION`. Fix all three together and re-push.

---

## Development Workflow

### Build

```bash
make build    # produces ./jira-mcp with version embedded from VERSION file
```

### Test

```bash
make test     # go test -race ./...
make vet      # go vet ./...
make cover    # coverage report for internal/...
```

### Lint

```bash
make lint     # golangci-lint run ./...
```

### Code Style

Follow the [project constitution](docs/constitution.md). Key rules:

- **No stdout writes** — use `logging.NewLogger()` (writes JSON to stderr) to avoid
  corrupting the MCP stdio stream.
- **IBM module path** — imports use `github.ibm.com/jfls/jira-mcp-server/internal/...`.
- **New tools** follow the 5-step pattern in `internal/tools/jira_advanced_search.go`.
- **Security** — use typed sanitizers from `internal/security/sanitize.go`.

### Integration Tests

Integration tests skip automatically when environment variables are absent:

```bash
export JIRA_TEST_BASE_URL="https://your.atlassian.net"
export JIRA_TEST_USERNAME="you@example.com"
export JIRA_TEST_API_TOKEN="your-token"
go test -v ./test/integration/...
```
