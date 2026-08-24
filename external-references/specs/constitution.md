# Jira MCP Server - Project Constitution

This document defines the non-negotiable rules and standards for the Jira MCP Server project. All code changes, pull requests, and agent operations must comply with these rules.

---

## Coding Standards

### Naming Conventions

#### Go Code
- **Packages**: lowercase, single word (e.g., `jira`, `cache`, `metrics`)
- **Exported Types**: PascalCase (e.g., `Client`, `SearchResults`, `IssueFields`)
- **Unexported Types**: camelCase (e.g., `retryConfig`, `cacheEntry`)
- **Functions/Methods**: PascalCase for exported, camelCase for unexported
- **Constants**: PascalCase for exported, camelCase for unexported
- **Interfaces**: Noun or adjective ending in "er" (e.g., `Cache`, `Iterator`, `Retrier`)

#### MCP Tools
- **Tool Names**: snake_case with prefix (e.g., `jira_search`, `jsm_get_request`)
- **Parameters**: camelCase in JSON schema (e.g., `issueKey`, `maxResults`)
- **Prefixes**: 
  - `jira_` for Jira Platform tools
  - `jsm_` for Jira Service Management tools

#### Files
- **Go Files**: snake_case (e.g., `client.go`, `query_builder.go`)
- **Test Files**: `*_test.go` suffix (e.g., `client_test.go`)
- **Config Files**: kebab-case (e.g., `config.example.yaml`)

### Code Formatting

- **Formatter**: Use `gofmt` or `goimports` for all Go code
- **Line Length**: Soft limit of 120 characters, hard limit of 150
- **Indentation**: Tabs for Go code (per Go convention)
- **Imports**: Group standard library, third-party, and internal packages
  ```go
  import (
      // Standard library
      "context"
      "fmt"
      
      // Third-party
      "github.com/prometheus/client_golang/prometheus"
      
      // Internal
      "github.ibm.com/jfls/jira-mcp-server/internal/jira"
  )
  ```

### Error Handling

#### Required Patterns
```go
// ✅ Always wrap errors with context
if err != nil {
    return fmt.Errorf("failed to create issue: %w", err)
}

// ✅ Use typed errors for API responses
if err := client.do(ctx, req, &result); err != nil {
    if jira.IsAuthenticationError(err) {
        return handleAuthError(err)
    }
    return err
}

// ✅ Check error types before retry
if jira.IsRetryable(err) {
    return retry(operation)
}
```

#### Forbidden Patterns
```go
// ❌ Never ignore errors
_ = client.do(ctx, req, &result)

// ❌ Never panic in library code (only in main/init)
if err != nil {
    panic(err)
}

// ❌ Never return generic errors without context
if err != nil {
    return err
}
```

### Documentation

#### Required Documentation
- **Package Comments**: Every package must have a package-level comment
  ```go
  // Package jira provides a client for the Jira Platform API v3.
  // It includes support for authentication, rate limiting, caching,
  // and comprehensive error handling.
  package jira
  ```

- **Exported Types**: All exported types must have comments
  ```go
  // Client represents a Jira API client with authentication,
  // rate limiting, and caching capabilities.
  type Client struct {
      // ...
  }
  ```

- **Exported Functions**: All exported functions must have comments
  ```go
  // SearchJQL executes a JQL query and returns matching issues.
  // It supports pagination via nextPageToken and respects rate limits.
  func (c *Client) SearchJQL(ctx context.Context, jql string, opts *SearchOptions) (*SearchResults, error) {
      // ...
  }
  ```

- **Complex Logic**: Non-obvious code must have inline comments explaining why

---

## Architecture Rules

### Layering

```
┌─────────────────────────────────────┐
│         cmd/ (Entry Points)         │  ← No business logic
└─────────────────┬───────────────────┘
                  │
┌─────────────────▼───────────────────┐
│      internal/tools/ (MCP Layer)    │  ← Tool registration, validation
└─────────────────┬───────────────────┘
                  │
┌─────────────────▼───────────────────┐
│     internal/jira/ (Client Layer)   │  ← API client, types, errors
└─────────────────┬───────────────────┘
                  │
┌─────────────────▼───────────────────┐
│  internal/* (Infrastructure Layer)  │  ← Cache, logging, metrics, etc.
└─────────────────────────────────────┘
```

#### Layer Rules

1. **Dependency Direction**: Always downward, never upward
   - ✅ `tools/` can import `jira/` and `internal/*`
   - ✅ `jira/` can import `internal/*` (except `tools/`)
   - ❌ `jira/` cannot import `tools/`
   - ❌ `internal/*` cannot import `jira/` or `tools/`

2. **No Circular Dependencies**: Packages must form a DAG

3. **Interface Segregation**: Define interfaces in consumer packages
   ```go
   // ✅ Define interface where it's used
   package tools
   
   type JiraClient interface {
       SearchJQL(ctx context.Context, jql string) (*SearchResults, error)
   }
   ```

### Module Boundaries

#### `internal/jira/` - Jira Client
- **Responsibility**: Jira API communication
- **Exports**: Client, types, errors, pagination
- **Imports**: Only infrastructure packages (cache, logging, metrics)
- **No**: MCP-specific logic, tool implementations

**Cache TTL policy (DEC-015):** The Jira client must use per-type TTLs:
- Users: 30 minutes
- Projects: 15 minutes
- Issues: 5 minutes

Uniform/flat TTL is prohibited. See `docs/decisions.md` DEC-015.

#### `internal/tools/` - MCP Tools
- **Responsibility**: MCP tool registration and handling
- **Exports**: Tool registration functions
- **Imports**: `jira/` and infrastructure packages
- **No**: Direct HTTP calls, business logic

#### `internal/cache/` - Caching
- **Responsibility**: Generic caching interface and implementations
- **Exports**: Cache interface, memory implementation
- **Imports**: Only standard library
- **No**: Jira-specific logic

#### `internal/config/` - Configuration
- **Responsibility**: Configuration loading and validation
- **Exports**: Config struct, Load functions
- **Imports**: Only standard library and YAML parser
- **No**: Business logic, API calls

---

## Dependency Policy

### Allowed Dependencies

#### Standard Library
- ✅ All standard library packages are allowed
- ✅ Prefer standard library over third-party when possible

#### Required Third-Party
- ✅ `gopkg.in/yaml.v3` - YAML configuration parsing
- ✅ `github.com/prometheus/client_golang` - Metrics
- ✅ `github.com/mark3labs/mcp-go` - MCP SDK

#### Conditional Third-Party
- ✅ AWS SDK - Only if AWS secrets manager is used
- ✅ Vault SDK - Only if HashiCorp Vault is used
- ✅ Azure SDK - Only if Azure Key Vault is used

### Forbidden Dependencies

- ❌ Web frameworks (gin, echo, fiber) - Not needed for MCP server
- ❌ ORMs (gorm, sqlx) - No database required
- ❌ Heavy logging frameworks - Use stdlib `log/slog`
- ❌ Alternative HTTP clients - Use stdlib `net/http`
- ❌ JSON alternatives - Use stdlib `encoding/json`

### Dependency Approval Process

1. **Evaluate Need**: Can this be done with stdlib or existing dependencies?
2. **Check License**: Must be permissive (MIT, Apache 2.0, BSD)
3. **Check Maintenance**: Active maintenance, recent commits
4. **Check Security**: No known vulnerabilities
5. **Document**: Add to this constitution with justification

---

## Security & Privacy Rules

### Credentials

#### Required
```go
// ✅ Never log credentials
logger.Info("Authentication successful", "user", username)

// ✅ Mask credentials in config dumps
func (c *Config) String() string {
    return fmt.Sprintf("Config{BaseURL: %s, Username: %s, APIToken: ***}", 
        c.BaseURL, c.Username)
}

// ✅ Use secrets managers for production
token, err := secrets.Get(ctx, "jira-api-token")
```

#### Forbidden
```go
// ❌ Never log API tokens
logger.Debug("Request", "token", apiToken)

// ❌ Never include credentials in errors
return fmt.Errorf("auth failed with token %s", token)

// ❌ Never commit credentials
const APIToken = "abc123..." // NEVER DO THIS
```

### Input Validation

#### Required
```go
// ✅ Validate all user inputs
if issueKey == "" {
    return ValidationError{Message: "issueKey is required"}
}

// ✅ Sanitize JQL inputs
jql = sanitizeJQL(jql)

// ✅ Validate numeric ranges
if maxResults < 1 || maxResults > 100 {
    return ValidationError{Message: "maxResults must be 1-100"}
}
```

#### Forbidden
```go
// ❌ Never trust user input
jql := fmt.Sprintf("project = %s", userInput) // SQL injection risk

// ❌ Never skip validation
result := client.SearchJQL(ctx, userInput, nil) // No validation
```

### Logging Redaction

#### Required Redaction
- API tokens and passwords
- Session IDs and cookies
- Personal Identifiable Information (PII)
- Credit card numbers
- Social security numbers

#### Safe to Log
- Issue keys (e.g., "ABC-123")
- Project keys (e.g., "PROJ")
- Usernames (not passwords)
- HTTP status codes
- Request durations
- Error types (not full error messages with PII)

---

## Testing Rules

### Test Coverage Requirements

- **Core Modules**: Minimum 80% coverage
  - `internal/jira/` - Required: 80%+
  - `internal/cache/` - Required: 80%+
  - `internal/config/` - Required: 80%+
  
- **Tool Implementations**: Minimum 80% coverage
  - `internal/tools/` - Required: 80%+ (currently ~16.6%; deferred per DEC-015 follow-up —
    see T6A-17 for tracking task)

- **Infrastructure**: Minimum 80% coverage
  - `internal/metrics/` - Required: 80%+ (currently 75.5%; deferred per T6A-17)
  - `internal/logging/` - Required: 80%+

### Test Organization

```go
// ✅ Use table-driven tests
func TestSearchJQL(t *testing.T) {
    tests := []struct {
        name    string
        jql     string
        want    int
        wantErr bool
    }{
        {"valid query", "project = ABC", 5, false},
        {"empty query", "", 0, true},
    }
    
    for _, tt := range tests {
        t.Run(tt.name, func(t *testing.T) {
            // Test implementation
        })
    }
}

// ✅ Use subtests for related scenarios
func TestClient(t *testing.T) {
    t.Run("Authentication", func(t *testing.T) { /* ... */ })
    t.Run("RateLimiting", func(t *testing.T) { /* ... */ })
}
```

### Test Requirements

#### Unit Tests
- **Required**: All exported functions must have unit tests
- **Mocking**: Use `httptest.Server` for HTTP mocking
- **Isolation**: Tests must not depend on external services
- **Speed**: Unit tests must complete in <1 second each

#### Integration Tests
- **Location**: `test/integration/`
- **Requirements**: Docker or real Jira instance
- **Tagging**: Use build tags `//go:build integration`
- **Cleanup**: Always clean up test data

#### Test Helpers
- **Location**: `internal/testutil/`
- **Purpose**: Shared test utilities and mocks
- **No Production Code**: Test helpers must not be imported by production code

---

## Pull Request & Review Gates

### PR Requirements

#### Before Creating PR
- [ ] All tests passing locally
- [ ] Code formatted with `gofmt`
- [ ] No linter warnings (`golangci-lint run`)
- [ ] Test coverage meets requirements
- [ ] Documentation updated (if needed)
- [ ] CHANGELOG.md updated (if user-facing change)

#### PR Description Must Include
- **What**: Brief description of changes
- **Why**: Reason for changes (issue link, requirement)
- **How**: Technical approach (if non-obvious)
- **Testing**: How changes were tested
- **Breaking Changes**: Any breaking changes (if applicable)

### Review Checklist

#### Code Quality
- [ ] Follows naming conventions
- [ ] Proper error handling (no ignored errors)
- [ ] Appropriate logging (no credentials logged)
- [ ] Input validation present
- [ ] No obvious performance issues

#### Architecture
- [ ] Respects layer boundaries
- [ ] No circular dependencies
- [ ] Appropriate module placement
- [ ] Interface usage is justified

#### Testing
- [ ] Tests cover new code
- [ ] Tests cover edge cases
- [ ] Tests are deterministic (no flaky tests)
- [ ] Integration tests added (if needed)

#### Documentation
- [ ] Public APIs documented
- [ ] Complex logic explained
- [ ] README updated (if needed)
- [ ] Examples added (if new feature)

### Merge Requirements

- ✅ At least 1 approval from code owner
- ✅ All CI checks passing
- ✅ No merge conflicts
- ✅ Branch up to date with main
- ✅ All review comments resolved

---

## Agent Rules

### Agent Behavior Constraints

#### Allowed Operations
- ✅ Create new files for new features
- ✅ Modify existing files with surgical edits
- ✅ Add tests for new code
- ✅ Update documentation
- ✅ Fix bugs with minimal changes
- ✅ Refactor within single function/method

#### Forbidden Operations
- ❌ Broad refactoring across multiple files
- ❌ Changing architecture without approval
- ❌ Removing tests without justification
- ❌ Modifying core interfaces without discussion
- ❌ Adding dependencies without approval
- ❌ Changing error handling patterns

### Agent Code Changes

#### Required for Every Change
```go
// ✅ Add tests for new code
func TestNewFeature(t *testing.T) { /* ... */ }

// ✅ Update existing tests if behavior changes
func TestExistingFeature(t *testing.T) { 
    // Updated test expectations
}

// ✅ Add documentation for new exports
// NewFeature does X and returns Y.
func NewFeature() error { /* ... */ }
```

#### Diff Size Limits
- **Single File**: Maximum 500 lines changed
- **Multiple Files**: Maximum 1000 lines total
- **Refactoring**: Requires explicit approval

### Agent Testing Requirements

#### Before Submitting Changes
1. Run all tests: `go test ./...`
2. Check coverage: `go test -cover ./...`
3. Run linter: `golangci-lint run`
4. Verify build: `go build ./cmd/...`

#### Test Update Rules
- **New Code**: Must add tests
- **Bug Fix**: Must add regression test
- **Refactor**: Existing tests must still pass
- **Breaking Change**: Update all affected tests

---

## Phase Planning & Change Control

### Scope Lock

- On Day 1 of a phase, the approved phase scope is locked.
- No new work may be added to the phase after scope lock without an explicit steering decision.
- Clarifications that do not change deliverables, acceptance criteria, or dependencies do not require a scope change.

### Change Request Process

- Any mid-phase change to scope, deliverables, dependencies, or validation criteria must be documented in a separate decision record.
- The decision record must capture the rationale, expected impact, affected tasks, and any validation changes.
- Approved changes must update the relevant phase artifacts so traceability remains current.

### Phase Checkpoint

- At 50% task completion, perform a formal checkpoint against the phase exit criteria.
- Review progress against deliverables, validation gates, and unresolved risks.
- Escalate blockers or scope threats immediately rather than carrying them silently to phase close.

### Phase Close Gate

- A phase may close only when all phase tasks are either marked complete or explicitly deferred.
- Every deferred item must include a documented follow-up path and rationale.
- Phase closure must confirm the phase still satisfies its documented exit gates.

---

## Versioning & Release

### Semantic Versioning

Follow [Semantic Versioning 2.0.0](https://semver.org/):

- **MAJOR** (X.0.0): Breaking changes to public API
  - Removing tools
  - Changing tool input schemas
  - Removing configuration options
  
- **MINOR** (0.X.0): New features, backward compatible
  - Adding new tools
  - Adding optional parameters
  - New configuration options
  
- **PATCH** (0.0.X): Bug fixes, backward compatible
  - Fixing bugs
  - Performance improvements
  - Documentation updates

### Release Process

1. **Version Bump**: Update version in relevant files
2. **Changelog**: Draft `release-notes/RELEASE_NOTES.md` (human-authored; tracked in git)
3. **Testing**: Run full test suite including integration tests
4. **Build**: `./scripts/build.sh <VERSION>` — binaries → `dist/`
5. **Package**: `./scripts/release.sh <VERSION>` — archives → `release/` (machine-generated, git-ignored)

> **Preferred path (Phase 6+):** Use `./scripts/build-release.sh <VERSION>` to run steps 4,
> 5, and 6 (tag + push) in a single script. The individual scripts remain available for
> partial workflows (build-only or release-only). See `INSTALL.md` for full release guide.
6. **Tag**: Create and push git tag
7. **Release**: `gh release create` with `--notes-file release-notes/RELEASE_NOTES.md`
8. **Cleanup**: `./scripts/cleanup.sh` — removes `dist/` and `release/`; `release-notes/` is preserved
9. **Verify**: Test release binaries

> **Layout rule:** `release-notes/` is source-controlled human content. `release/` and `dist/` are
> build artifacts — both are git-ignored and safe to delete after publishing.

### Breaking Change Policy

- **Deprecation Period**: Minimum **2 minor versions** before removal
- **Migration Guide**: Required for all breaking changes
- **Announcement**: Communicate in release notes and README; emit deprecation warnings in tool responses during the notice window

---

## Monitoring & Operations

### Required Metrics

All production deployments must expose:
- Request count by tool and status
- Request duration histogram
- Error count by type
- Cache hit/miss rate
- Rate limit wait time

### Required Logs

All operations must log:
- Operation start (INFO level)
- Operation complete with duration (INFO level)
- Errors with full context (ERROR level)
- Retries and backoff (WARN level)

### Health Checks

- **Liveness**: `/health/live` - Server is running
- **Readiness**: `/health/ready` - Can serve requests

### Alerting Thresholds

- **Error Rate**: Alert if >5% of requests fail
- **Latency**: Alert if P95 >5 seconds
- **Rate Limit**: Alert if rate limit hit >10 times/hour

---

## Post-Phase-6 Maintenance Policy

After Phase 6 ships, the project enters **maintenance mode**. No new feature phases are
planned; work is limited to bug fixes, security patches, and minor improvements.

### Production Stability Tier

This project is classified **Production Stable** once the Phase 6 release tag is cut.
That classification carries the following obligations:

| Obligation | Rule |
|---|---|
| Breaking changes | **Blocked** unless accompanied by a security advisory or critical correctness fix |
| Backward-compat window | Minimum **2 minor versions** before any breaking change lands (see Breaking Change Policy) |
| Release cadence | Patch releases as needed; no fixed minor-release schedule |

### Response-Time SLAs

| Severity | Definition | Target response | Target resolution |
|---|---|---|---|
| **Security** | CVE or credential-exposure risk | 24 hours | 7 calendar days |
| **Critical bug** | Data loss, panic, or complete tool failure | 3 calendar days | 7 calendar days |
| **Minor bug** | Degraded behaviour with workaround available | Best-effort | Next patch cycle |
| **Enhancement** | New capability requests | Acknowledged; no commitment | Deferred or declined |

> **Note:** SLAs apply from the time an issue is *triaged and confirmed*, not from initial
> report. Security issues should be reported privately (see `SECURITY.md` if present).

### Coverage Gate for Future Work

Per DEC-020 (see `docs/decisions.md`), the deferred coverage debt must be resolved before
any new functional work is merged. Specifically:

- `internal/tools` and `internal/metrics` must reach **80 %** statement coverage, or
- A new ADR must explicitly waive the gate with a documented rationale.

This gate is enforced in CI and may not be bypassed without a constitution exception.

### Operational Runbooks

On-call procedures, incident response playbooks, and environment-specific deployment
notes live in **`docs/OPERATIONS.md`** (to be created when the project is deployed to a
production environment). Until that file exists, refer to the `README.md` quick-start
section for setup guidance.

---

## Non-Goal Management Policy

This section governs how out-of-scope items in [`requirements.md`](../docs/requirements.md#non-goals) are audited, challenged, and — when necessary — formally promoted into scope.

### Non-Goal Audit Cadence

#### Phase-Start Audit
At the beginning of each phase, the team must:
1. Review the **Non-Goals** section of `requirements.md`.
2. Confirm each item is still intentionally out of scope for the upcoming phase.
3. Flag any item that a new feature request, dependency, or capability change may have contradicted.
4. Record the outcome as a single bullet in the phase's opening notes (or in `phases/phase-xx/notes.md` if the phase has already been bootstrapped).

**Pass criterion**: Every non-goal has been explicitly re-confirmed or escalated. No silent carryover.

#### Phase-Close Audit
At phase close (before snapshotting), the team must:
1. Repeat the phase-start audit steps above.
2. Verify that no work delivered during the phase implicitly crossed a non-goal boundary.
3. If a boundary was crossed, raise a change-control decision (see below) **before** the snapshot is frozen.

**Pass criterion**: Phase snapshot `notes.md` contains a "Non-Goal Audit: ✅ clean" entry, or an ADR reference for each exception found.

### Change-Control Decision Process

If a feature request, bug fix, or dependency contradicts a stated non-goal, the team must make an explicit decision before any implementation work begins. The decision must be recorded as an entry in [`decisions.md`](../docs/decisions.md) using one of three outcomes:

| Outcome | When to use | Required fields in `decisions.md` |
|---------|-------------|-----------------------------------|
| **Accept as scope change** | Non-goal is formally retired or narrowed | Decision ID, rationale, updated non-goals section ref, affected tasks |
| **Defer** | Work is acknowledged but pushed beyond current phase | Decision ID, rationale, target condition for re-evaluation |
| **Reject** | Request is confirmed out of scope; non-goal stands | Decision ID, rationale, requester notified |

**No implementation work may begin until a decision entry exists.** A PR that touches functionality described in a non-goal must cite a corresponding decision ID in the PR description; otherwise it will be blocked at review.

#### Retiring a Non-Goal
When a decision outcome is "Accept as scope change":
1. Update `requirements.md`: move the item from **Non-Goals** to **Former Non-Goals**, including the delivery version and phase reference.
2. Update `plan.md`: add or amend the phase deliverables to reflect the expanded scope.
3. Add a `constitution.md` version history entry (this section).

### Annual Refresh Cycle

Once per calendar year (or at a major project milestone, whichever comes first), the team must:
1. Review the entire **Non-Goals** section of `requirements.md` for continued relevance.
2. Remove or retire items that are no longer meaningful (e.g., the technology landscape has changed).
3. Add new non-goals that reflect scope boundaries discovered during the year.
4. Record the refresh as a `constitution.md` version history entry and a `decisions.md` entry.

**Trigger conditions** — any one is sufficient to require a refresh:
- Calendar year has elapsed since the last refresh.
- A major version bump (e.g., v2.0.0) is being prepared.
- More than two non-goals have been retired in a single phase.

### Non-Goal Reference

The canonical non-goals list lives in [`requirements.md § Non-Goals`](../docs/requirements.md#non-goals). This constitution section governs the **process**; that document governs the **content**.

---

## Exceptions & Waivers

### Requesting an Exception

1. **Document Reason**: Why is the exception needed?
2. **Document Impact**: What are the risks?
3. **Document Mitigation**: How will risks be mitigated?
4. **Get Approval**: Requires approval from 2+ maintainers
5. **Document Exception**: Add to this constitution

### Current Exceptions

None at this time.

---

## Constitution Updates

### Update Process

1. **Propose Change**: Create PR with constitution update
2. **Discuss**: Allow 1 week for discussion
3. **Vote**: Requires approval from majority of maintainers
4. **Document**: Update version history below

### Version History

- **v1.0** (2026-05-28): Initial constitution
- **v1.1** (2026-07-30): Corrected import path example — replaced placeholder with real IBM module path (github.ibm.com/jfls/jira-mcp-server)
- **v1.2** (2026-07-30): Aligned coverage thresholds for internal/tools and internal/metrics to 80%+ gate; added deferred notes referencing DEC-020
- **v1.3** (2026-07-30): Added Post-Phase-6 Maintenance Policy (GAP-05): production stability tier, response-time SLAs, coverage gate for future work, and OPERATIONS.md stub reference; updated Breaking Change Policy deprecation window from 1 to 2 minor versions
- **v1.4** (2026-07-30): Added Non-Goal Management Policy (GAP-07) — phase-start/close audit cadence, change-control decision process (accept/defer/reject), non-goal retirement procedure, annual refresh cycle, and link to requirements.md § Non-Goals
- **v1.5** (2026-07-30): Coverage thresholds raised to 80% for tools/ and metrics/ (T6A-15); updated deferred notes to reference DEC-015 and T6A-17; per-type cache TTL rule added (DEC-015); build-release.sh noted in Release Process
- **v1.6** (2026-08-07): Updated Operational Runbooks reference from docs/operations.md → md-docs/OPERATIONS.md (docs restructure, v1.17.0); updated VERSION file SoT note per DEC-018; updated Versioning & Release section to reflect VERSION file as authoritative source over hardcoded strings
- **v1.7** (2026-08-07): Phase 6 Workstream B complete (v1.18.0) — build-release.sh, install.sh, install.ps1 delivered; Release Process section reflects automated cross-platform build and publish workflow; Phase 6 fully complete
- **v1.8** (2026-08-07): v1.18.1 patch release — installer script fixes noted (GHE_TOKEN forwarding, SAML redirect bypass, tmp_dir trap fix, double-v binary naming, HTML redirect detection, raw.github.ibm.com URL corrections); no constitution rule changes required; Release Process stable
- **v1.9** (2026-08-07): v1.18.2 patch release — macOS Gatekeeper fix noted (ad-hoc code signing for Darwin binaries in `scripts/build.sh`); no constitution rule changes required; Release Process stable
- **v1.10** (2026-08-07): v1.18.3 patch release — tarball PAX header suppression (scripts/release.sh `COPYFILE_DISABLE=1` prevents `com.apple.provenance` headers) and codesign refresh (install.sh: xattr -c + local ad-hoc signing for extracted binaries); Release Process documentation stable
- **v1.11** (2026-08-08): v1.18.4 patch release — cross-platform archive compatibility: COPYFILE_DISABLE=1 suppresses macOS PAX headers in release tarballs; install.sh OS-aware GNU tar `--warning=no-unknown-keyword` on Linux silences PAX header warnings; no constitution rule changes required; Release Process stable
- **v1.12** (2026-08-13): v1.18.5 patch release — Windows installer fix: `scripts/release.sh` now appends `.exe` to the plain-name binary copy when the target OS is Windows, resolving "Binary not found after extraction" in `install.ps1`; no constitution rule changes required; Release Process stable
