# Current Tasks — Jira MCP Server

**Current Phase:** Phase 4 — Technical Debt & Platform Hardening
**Last Update:** 2026-07-27
**Status:** 📋 Ready to execute

> **Note:** Phase 3 (all workstreams) is complete. Root artifacts rotated.
> Phase 3 snapshots: [tasks-workstream-e.md](phases/phase-03/tasks-workstream-e.md) ·
> [validation-workstream-e.md](phases/phase-03/validation-workstream-e.md) ·
> [notes-workstream-e.md](phases/phase-03/notes-workstream-e.md)
>
> **Phase 5 (Support Engineer Experience)** is defined below and will become the active
> phase once Phase 4 completes (v1.13.0).

---

## Phase 4 — Technical Debt & Platform Hardening

### Overview

Phase 4 targets accumulated technical debt and platform hardening that was deferred across
Phases 1–3. The primary driver is bringing under-covered core packages to the project-wide
≥ 80% test coverage gate, eliminating known code quality gaps, and closing process holes
(version string mismatch, missing CI lint gate, undocumented architectural decisions).

No new features are introduced in Phase 4 unless they are direct prerequisite fixes
for coverage or correctness.

**Target version:** v1.13.0
**Depends on:** Phase 3 complete (v1.12.0) ✅

---

### Task Index

| ID | Title | Status | Depends On |
|----|-------|--------|------------|
| T4-01 | Housekeeping: version string, lint CI, decisions.md backfill | ✅ Complete | — |
| T4-02 | `internal/jira` coverage remediation (47.3% → ≥ 80%) | ✅ Complete | T4-01 |
| T4-03 | `internal/search` coverage remediation (21.2% → ≥ 80%) | ✅ Complete | T4-01 |
| T4-04 | `internal/config` coverage remediation (52.6% → ≥ 80%) | ✅ Complete | T4-01 |
| T4-05 | `internal/secrets` coverage remediation (21.7% → ≥ 80%) | ✅ Complete | T4-01 |
| T4-06 | `internal/export` coverage remediation (59.2% → ≥ 80%) | ✅ Complete | T4-01 |
| T4-07 | `Manager` graceful drain — `Close(ctx)` with in-flight wait | ✅ Complete | T4-02, T4-03 |
| T4-08 | Phase 4 validation run & phase snapshot | ✅ Complete | T4-01–T4-07 |

---

### T4-01 — Housekeeping: version string, lint CI, decisions.md backfill

**Goal:** Eliminate known process debt that has no code-change dependencies and unblocks
clean execution of subsequent coverage tasks.

**Phase:** 4
**Dependencies:** None

**Expected changes:**
- `cmd/jira-mcp/main.go` — align startup log version string with `mcp.Implementation`
- `.github/workflows/ci.yml` — lint gate already present (`golangci/golangci-lint-action@v6`);
  confirm it passes with zero issues (no file change needed unless it is absent)
- `docs/decisions.md` — add DEC-013 (fan-out concurrency model) and DEC-014 (health-aware
  routing strategy)
- `AGENTS.md` — update version reference from `v1.8.1` to `v1.13.0` (line 11)

**Steps:**

1. **Version string fix** — in `cmd/jira-mcp/main.go` line 31, change the hardcoded `"0.6.0"`
   log message to match the `mcp.Implementation` version at line 90 (`"0.9.0"`). Add a single
   constant `const serverVersion = "0.9.0"` at package level; use it in both places.

2. **`golangci-lint` CI gate** — `.github/workflows/ci.yml` already contains a `Lint` step
   using `golangci/golangci-lint-action@v6`. Run `ls .github/workflows/` to confirm. If the
   file is absent, create it with a `lint` job that runs `golangci-lint run ./...`. Either way,
   run `make lint` locally and confirm 0 issues before proceeding.

3. **`decisions.md` backfill** — add two entries following the existing DEC-00x format in
   `docs/decisions.md` (see the header pattern used by existing entries: `## DEC-XXX — Title`,
   then **Status**, **Context**, **Decision**, **Rationale**, **Alternatives Considered**,
   **Consequences**):
   - **DEC-013:** Fan-out concurrency model — one goroutine per instance, buffered channel,
     partial-failure semantics; alternatives considered (sequential, worker pool)
   - **DEC-014:** Health-aware routing strategy — `HealthyInstances()` filter + round-robin
     cursor; alternatives considered (random, weighted, sticky-session)

4. **`AGENTS.md` version update** — find the line that reads `**Version:** v1.8.1` (line 11)
   and update it to `v1.13.0` to match the Phase 4 target version.

**Verification:**
```bash
# Version string consistent
grep -n "serverVersion\|0\.9\.0" cmd/jira-mcp/main.go

# Lint gate (CI file present and passing)
ls .github/workflows/ci.yml
make lint   # 0 issues

# Build still passes
go build ./cmd/jira-mcp/...

# decisions.md has both entries
grep "DEC-013\|DEC-014" docs/decisions.md

# AGENTS.md version updated
grep "v1.13.0" AGENTS.md
```
Expected: no grep misses, `make lint` exits 0, binary builds cleanly.

---

### T4-02 — `internal/jira` coverage remediation (47.3% → ≥ 80%)

**Goal:** Add unit tests for the core HTTP client, typed error helpers, retry logic, and
pagination iterator so that regressions in the Jira client layer are caught by CI.

**Phase:** 4
**Dependencies:** T4-01
**Requirement refs:** Constitution §Testing Rules (≥ 80% for all core modules)

**Expected changes:**
- `internal/jira/client_test.go` — **exists** (`client_test.go`, `client_extra_test.go`,
  `client_cleanup_test.go`); extend with missing 4xx/5xx and body-cap scenarios
- `internal/jira/errors_test.go` — **exists** with some tests; extend all 7 typed predicates
- `internal/jira/retry_test.go` — **does not exist**; create it
- `internal/jira/pagination_test.go` — **exists**; extend with cursor-advance, empty-last-page,
  and context-cancel scenarios

**Priority gaps to cover (identified by coverage profile):**

| Sub-path | Focus |
|----------|-------|
| `client.go` | `doWithoutRetry`: HTTP 4xx/5xx → typed error; response body capped at 10 MB; `Content-Type` routing |
| `errors.go` | `IsRetryable`, `IsAuthenticationError`, `IsNotFoundError`, `IsRateLimited` — all 7 typed predicates |
| `retry.go` | Exponential backoff jitter; max-attempts exhaustion; non-retryable passthrough |
| `pagination.go` | `JQLSearchIterator`: `nextPageToken` cursor advance; empty last page; context cancel mid-iteration |

**Steps:**
1. Run `go test -coverprofile=coverage.out ./internal/jira/...` to produce a baseline profile.
2. Open `go tool cover -html=coverage.out` to identify uncovered branches.
3. Add table-driven tests for each gap in the table above.
4. Use `testutil.NewMockServer()` for HTTP scenarios; **do not** call `doWithoutRetry` directly.
5. Re-run coverage; confirm ≥ 80% for `internal/jira`.

**Verification:**
```bash
go test -v ./internal/jira/...
go test -race ./internal/jira/...
go test -coverprofile=coverage.out ./internal/jira/...
go tool cover -func=coverage.out | grep "internal/jira"
go vet ./internal/jira/...
```
Expected: all pass; `internal/jira` total ≥ 80%; race detector clean.

---

### T4-03 — `internal/search` coverage remediation (21.2% → ≥ 80%)

**Goal:** Add tests for the full-text search engine, fuzzy matcher, saved-search template
expansion, subscription manager, and smart filter evaluator.

**Phase:** 4
**Dependencies:** T4-01
**Requirement refs:** Constitution §Testing Rules

**Expected changes:**
- All five test files listed below already exist; extend them (do not recreate):
  - `internal/search/fulltext_test.go` / `fulltext_search_test.go` — extend edge-case coverage
  - `internal/search/fuzzy_test.go` — extend Unicode and boundary cases
  - `internal/search/templates_test.go` — extend error and no-op paths
  - `internal/search/subscriptions_test.go` — extend idempotent remove and list-sorted cases
  - `internal/search/smart_filters_test.go` — extend composition and type-mismatch paths

> **⚠ Effort note:** 21% → 80% is the largest single-package jump in Phase 4 (five sub-paths
> across ~17 existing test files). Timebox this task — if it exceeds 1 day of effort, split the
> remaining sub-paths into a follow-up T4-03b before moving to T4-04.

**Priority gaps to cover:**

| Sub-path | Focus |
|----------|-------|
| `fulltext.go` | `Search`: empty corpus; tokenise edge cases (unicode, punctuation); relevance score ordering |
| `fuzzy.go` | `CalculateSimilarity`: identical strings (score=1.0); completely different; Unicode pairs |
| `templates.go` | `ExpandTemplate`: known params substituted; missing param → error; no-op template unchanged |
| `subscriptions.go` | `Add`, `Remove`, `List`: idempotent remove; list sorted; max-subscription limit (verify limit constant exists in `subscriptions.go` before writing limit test — skip if not implemented) |
| `smart_filter.go` | `Evaluate`: AND/OR/NOT composition; type mismatch → false; empty criteria → all-match |

**Steps:**
1. Run coverage profile to identify exact uncovered lines.
2. Write table-driven tests bottom-up: pure functions first, then stateful managers.
3. `sync.Pool` fuzzy matrix (introduced in T3A-04) must be exercised under `-race`.
4. No external HTTP calls needed — all units are pure Go logic.

**Verification:**
```bash
go test -v ./internal/search/...
go test -race ./internal/search/...
go test -coverprofile=coverage.out ./internal/search/...
go tool cover -func=coverage.out | grep "internal/search"
go vet ./internal/search/...
```
Expected: ≥ 80% for `internal/search`; race detector clean.

---

### T4-04 — `internal/config` coverage remediation (52.6% → ≥ 80%)

**Goal:** Add tests for config loading, environment variable override, validation paths,
and the `JIRA_SECRETS_ENABLED` override branch that currently has zero coverage.

**Phase:** 4
**Dependencies:** T4-01
**Requirement refs:** Constitution §Testing Rules

**Expected changes:**
- `internal/config/config_test.go` — new/extended tests

**Priority gaps to cover:**

| Scenario | Focus |
|----------|-------|
| YAML load | Valid YAML with all fields populated → struct matches; unknown field → no panic |
| Env override | `JIRA_BASE_URL`, `JIRA_USERNAME`, `JIRA_API_TOKEN` override YAML values |
| `JIRA_SECRETS_ENABLED=true` | Secrets-enabled path skips config-file credentials (mock `SecretsLoader`) |
| Validation | Missing `BaseURL` → error; missing credentials when secrets disabled → error |
| `Instances` list | Multiple `InstanceConfig` entries in YAML load into `Config.Instances` |
| `HTTPConfig.Validate` | Boundary values from T3A-05 exercised through `Config.Validate()` |

**Steps:**
1. Use `os.Setenv` / `t.Cleanup(os.Unsetenv)` for env-var tests; never leave global env dirty.
2. For the `JIRA_SECRETS_ENABLED` branch: check whether a `SecretsLoader` interface already
   exists in `internal/config/config.go` or `internal/secrets/manager.go`. The secrets package
   defines a `Provider` interface (`internal/secrets/manager.go`). If `config.go` accepts a
   `Provider`-compatible interface for injection, use that; otherwise define a minimal
   `SecretsLoader` interface in the test file and inject it via the config loading path.
   Do not call real AWS/Vault/Azure endpoints.
3. Ensure `Config.Instances` round-trips through YAML correctly with all optional fields.

**Verification:**
```bash
go test -v ./internal/config/...
go test -race ./internal/config/...
go test -coverprofile=coverage.out ./internal/config/...
go tool cover -func=coverage.out | grep "internal/config"
go vet ./internal/config/...
```
Expected: ≥ 80% for `internal/config`; no environment leakage between tests.

---

### T4-05 — `internal/secrets` coverage remediation (21.7% → ≥ 80%)

**Goal:** Unit-test the AWS, Vault, and Azure secrets provider wrappers using interface mocks
so that the provider dispatch, error translation, and caching logic are covered without
real cloud credentials.

**Phase:** 4
**Dependencies:** T4-01
**Requirement refs:** Constitution §Testing Rules

**Expected changes:**
- `internal/secrets/aws_test.go`, `vault_test.go`, `azure_test.go` — new tests
- `internal/secrets/provider_test.go` — dispatch and error paths

**Priority gaps to cover:**

| Provider | Focus |
|----------|-------|
| AWS | `GetSecret` success; `GetSecret` not-found → typed error; `GetSecret` access-denied → error |
| Vault | KV v1 and v2 path resolution; token auth; error on empty secret |
| Azure | Key Vault URL construction; version=latest vs pinned; 404 → typed error |
| Dispatch | Provider selection by `JIRA_SECRETS_PROVIDER` env var; unknown provider → error |
| Cache | Second call for same key returns cached value (no second provider call) |

**Steps:**
1. The `secrets.Provider` interface already exists in `internal/secrets/manager.go` (methods:
   `GetCredentials(ctx) (*Credentials, error)`, `Name() string`, `Close() error`). Use this
   as the mock target — there is no separate `SecretClient` interface to define. For providers
   that wrap HTTP clients (AWS, Azure), mock at the HTTP level with `testutil.NewMockServer()`;
   for Vault, mock similarly or use a struct stub implementing `Provider`.
2. Vault has both token auth and AppRole auth paths. If both branches exist in `vault.go`,
   both must be covered — check the file before writing tests and add a case for each auth
   path present.
3. Do not call real AWS/Vault/Azure endpoints in unit tests — use `t.Skip` only for optional
   live integration tests.
4. Test cache invalidation separately from fetch logic (i.e., confirm no second provider call
   occurs on a cache-hit).

**Verification:**
```bash
go test -v ./internal/secrets/...
go test -race ./internal/secrets/...
go test -coverprofile=coverage.out ./internal/secrets/...
go tool cover -func=coverage.out | grep "internal/secrets"
go vet ./internal/secrets/...
```
Expected: ≥ 80% for `internal/secrets`; no real cloud calls in unit tests.

---

### T4-06 — `internal/export` coverage remediation (59.2% → ≥ 80%)

**Goal:** Add tests for edge-case and error paths in CSV, JSON, and Excel exporters,
including the streaming-iterator path introduced in T3A-08.

**Phase:** 4
**Dependencies:** T4-01
**Requirement refs:** Constitution §Testing Rules

**Expected changes:**
- `internal/export/csv_test.go`, `json_test.go`, `excel_test.go` — extended tests

**Priority gaps to cover:**

| Exporter | Focus |
|----------|-------|
| CSV | Empty result set → valid CSV header only; special chars in fields (comma, newline, quote) |
| JSON | Zero-length slice → `[]` not `null`; field ordering stable across runs |
| Excel | Sheet name collision; cell value exceeds 32 767 char limit → truncated gracefully |
| Streaming (T3A-08) | `ExportCSVFromIterator`: context cancel mid-page → error returned, writer flushed; no goroutine leak |
| Streaming | `ExportJSONFromIterator`: partial write on first page, error on second → error propagated |

**Steps:**
1. Use `bytes.Buffer` as `io.Writer` for unit tests; assert byte-exact output on small payloads.
2. For streaming tests, reuse or extend the `mockIterator` / `newMockIteratorWithError` helpers
   already established in `internal/export/iterator_test.go` (introduced in T3A-08). Do not
   duplicate this scaffolding in `csv_test.go` or `json_test.go` — move it to a shared
   `export_test_helpers_test.go` file if necessary, or call the existing constructors directly.
3. `ExcelExporter` tests may use `excelize` in-memory; do not write to disk.

**Verification:**
```bash
go test -v ./internal/export/...
go test -race ./internal/export/...
go test -coverprofile=coverage.out ./internal/export/...
go tool cover -func=coverage.out | grep "internal/export"
go vet ./internal/export/...
```
Expected: ≥ 80% for `internal/export`; race detector clean.

---

### T4-07 — `Manager` graceful drain — `Close(ctx)` with in-flight wait

**Goal:** Ensure that `Manager.Close()` waits for all in-flight `FanOut` goroutines to finish
before releasing the client map, preventing use-after-close data races under load.

**Phase:** 4
**Dependencies:** T4-02 (jira client tests must be green before touching manager)

**Expected changes:**
- `internal/multiinstance/manager.go` — replace `Close() error` with `Close(ctx context.Context) error`;
  add `inflight sync.WaitGroup` field; add `Acquire() func()` method; add atomic bool drain guard
- `internal/multiinstance/fanout.go` — **add `m.Acquire()`/`release()` calls** around goroutine
  launches so the WaitGroup is actually incremented/decremented (without this the drain is a no-op)
- `internal/multiinstance/manager_test.go` — extend with drain, double-close, and post-drain
  acquire tests
- `cmd/jira-mcp/main.go` — pass context to `manager.Close(ctx)` in shutdown path

**Design:**

```go
// Manager tracks in-flight operations via a WaitGroup.
// FanOut callers increment/decrement the WaitGroup.
// Close waits for all in-flight calls to finish before releasing clients.

func (m *Manager) Acquire() func()  // increments WaitGroup; returns release func
func (m *Manager) Close(ctx context.Context) error  // waits for drain or ctx deadline; then closes all clients
```

**Steps:**
1. Add `inflight sync.WaitGroup` and `draining atomic.Bool` fields to `Manager`.
2. Implement `Acquire() func()`: if `draining` is set, return an error-sentinel (see step 3);
   otherwise call `m.inflight.Add(1)` and return a release func that calls `m.inflight.Done()`.
   **`Acquire()` must return `(func(), error)` so callers can detect post-drain calls** — this
   matches the validation §T4-07 test case "New acquire after close begins → Acquire returns
   error".
3. Update `Close(ctx)`: set `draining` to true (prevents new acquires); wait for WaitGroup
   drain in a goroutine; `select` on WaitGroup-done channel or `ctx.Done()`; return `ctx.Err()`
   on deadline; close all clients only after drain completes or context expires.
4. **Update `fanout.go`**: call `m.Acquire()` before launching each goroutine; defer the
   returned release func inside the goroutine. This is the actual call site — without it the
   WaitGroup is never incremented.
5. Update `manager_test.go` with explicit test cases for:
   - In-flight drain: slow `FanOut` (50 ms delay); `Close(ctx)` unblocks after work completes
   - Double close: second `Close` call returns without deadlock
   - New acquire after close begins: `Acquire()` returns error once `draining` is true
6. Update `main.go` shutdown: define `const drainTimeout = 10 * time.Second` (no magic
   literals); use it as `context.WithTimeout(ctx, drainTimeout)` when calling `manager.Close`.

**Verification:**
```bash
go test -v -run TestManagerClose ./internal/multiinstance/...
go test -race -run TestManagerClose ./internal/multiinstance/...
go build ./cmd/jira-mcp/...
go vet ./internal/multiinstance/...
```
Expected: no data race; `Close` blocks until in-flight work completes; binary builds cleanly.

---

### T4-08 — Phase 4 Validation Run & Phase Snapshot

**Goal:** Confirm all Phase 4 exit criteria are met, record final coverage numbers,
and snapshot Phase 4 artifacts to `docs/phases/phase-04/`.

**Phase:** 4
**Dependencies:** T4-01 through T4-07

**Expected changes:**
- `docs/phases/phase-04/` — new directory with plan, tasks, validation, notes snapshots
- `docs/plan.md` — Phase 4 status updated to ✅ Complete
- `docs/validation.md` — results columns filled in
- `docs/phases/README.md` — Phase Status table updated with Phase 4 completion row
- `AGENTS.md` — version reference updated to v1.13.0 (if not already done in T4-01)

**Steps:**
1. Run full test suite: `go test -race ./...` — must pass.
2. Run coverage: `go test -coverprofile=coverage.out ./internal/...` — confirm all 5 target
   packages now at ≥ 80%.
3. Run `golangci-lint run ./...` — 0 issues.
4. Run `go vet ./...` — 0 warnings.
5. Run `go build ./cmd/jira-mcp/...` — binary must build cleanly.
6. Confirm `serverVersion` constant in `main.go` is consistent (T4-01).
7. Create `docs/phases/phase-04/` directory.
8. **Before deleting anything:** snapshot the current root files:
   ```bash
   cp docs/plan.md docs/phases/phase-04/plan.md
   cp docs/tasks.md docs/phases/phase-04/tasks.md
   cp docs/validation.md docs/phases/phase-04/validation.md
   ```
   Commit the snapshot first before any rotation edits to root files.
9. Write `docs/phases/phase-04/notes.md` with the following required headings:

   ```markdown
   # Phase 4 Notes

   ## Completion Date
   YYYY-MM-DD

   ## Deviations from Plan
   <!-- What changed from the original plan and why (scope additions, removals, timeline) -->

   ## Lessons Learned
   <!-- What went well; what could improve; technical insights discovered during execution -->

   ## Risks Discovered
   <!-- New risks identified during Phase 4; mitigation strategies applied or recommended -->

   ## Phase 5 Follow-ups
   <!-- Technical debt or unfinished items to address in Phase 5; dependencies to revisit -->
   ```

10. Update `docs/plan.md` Phase 4 status to ✅ Complete; update version history with v1.13.0.
11. Update `docs/phases/README.md` Phase Status table — add/update the Phase 4 row:
    ```
    | Phase 4 | v1.13.0 | ✅ COMPLETE | YYYY-MM-DD |
    ```
    (Match the existing column order: Phase · Version · Status · Snapshot Date)
12. **Root file rotation:** Phase 5 tasks and validation are already pre-populated in root
    `tasks.md` and `validation.md`. Do NOT delete the Phase 4 sections until **after** the
    snapshot in step 8 is committed. Once confirmed, remove Phase 4 sections from the root
    files so Phase 5 content becomes the active root.

**Verification:**
```bash
go test -race ./...
go test -coverprofile=coverage.out ./internal/...
go tool cover -func=coverage.out | grep -E "internal/(jira|search|config|secrets|export)"
golangci-lint run ./...
go vet ./...
go build ./cmd/jira-mcp/...
```
Expected: all gates green; all 5 previously under-covered packages ≥ 80%.

---

## Phase 5 — Support Engineer Experience

### Overview

Phase 5 addresses the gap identified in the 2026-07-27 tool-gap analysis: the MCP server
has no tools optimised for Support Engineers searching Jira by error messages, exception
class names, and stack-trace fragments. Three workstreams deliver new tools, engine fixes,
and support-oriented templates across v1.14.0 – v1.16.0.

**Target version:** v1.16.0
**Depends on:** Phase 4 complete (v1.13.0)

---

### Task Index

| ID | Title | Status | Depends On |
|----|-------|--------|------------|
| T5A-01 | New tool: `jira_search_by_error` | 🔲 Pending | — |
| T5A-02 | Fix `jira_text_search` default search fields (add `comments`) | 🔲 Pending | — |
| T5A-03 | Add verbatim/phrase-match mode to `jira_text_search` | 🔲 Pending | T5A-02 |
| T5A-04 | Fix ADF description extraction in `fulltext.go` | 🔲 Pending | — |
| T5A-05 | Enrich `parse_jira_query` with exception-class pattern detection | 🔲 Pending | — |
| T5A-06 | Stop-word list audit — remove error-context tokens | 🔲 Pending | T5A-02 |
| T5B-01 | New tool: `jira_find_similar_issues` | 🔲 Pending | T5A-01, T5A-04 |
| T5B-02 | Add `component` and `label` group-by to `jira_generate_report` | 🔲 Pending | — |
| T5C-01 | Add 6 support-oriented built-in templates | 🔲 Pending | — |
| T5C-02 | New tool: `jira_error_pattern_report` | 🔲 Pending | T5A-01 |
| T5C-03 | Improve tool descriptions for support discoverability | 🔲 Pending | T5A-01, T5A-03 |
| T5-08 | Phase 5 validation run & phase snapshot | 🔲 Pending | T5A-01–T5C-03 |

---

### T5A-01 — New tool: `jira_search_by_error`

**Goal:** Provide a dedicated tool that accepts a raw error message, exception class, or
stack-trace fragment and executes a safe quoted-phrase JQL search — without tokenising the
input.

**Phase:** 5 / Workstream A
**Target version:** v1.14.0
**Dependencies:** None

**Expected changes:**
- `internal/tools/jira_support.go` — new file; `RegisterSupportTools(server, c, logger)`
- `cmd/jira-mcp/main.go` — register `RegisterSupportTools`

**Design:**

```go
type SearchByErrorInput struct {
    ErrorMessage        string `json:"errorMessage,omitempty"`
    ExceptionClass      string `json:"exceptionClass,omitempty"`
    StackTraceFragment  string `json:"stackTraceFragment,omitempty"`
    Project             string `json:"project,omitempty"`
    Component           string `json:"component,omitempty"`
    MaxResults          int    `json:"maxResults,omitempty"`
}
```

- At least one of `errorMessage`, `exceptionClass`, `stackTraceFragment` must be provided.
- Each non-empty input produces a `text ~ "phrase"` JQL clause (OR-combined).
- Optional `project` and `component` are AND-appended.
- All string inputs pass through `security.SanitizeUserInput` before JQL insertion.
- Results sorted by `updated DESC`; returned fields: key, summary, status, priority, project, created, updated.

**Steps:**
1. Create `internal/tools/jira_support.go` with `RegisterSupportTools`.
2. Define `SearchByErrorInput` and `SearchByErrorOutput` structs with JSON + jsonschema tags.
3. Implement JQL builder: quote each phrase, sanitise, AND with project/component if present.
4. Call `c.SearchJQL(ctx, jql, maxResults, "", fields)`.
5. Follow standard `validation.*` → `security.Sanitize*` → `logger.WithOperation(...)` pattern.
6. Register in `main.go`.
7. Write table-driven tests in `internal/tools/jira_support_test.go` using `testutil.NewMockServer()`.

**Verification:**
```bash
go test -v -run TestSearchByError ./internal/tools/...
go test -race ./internal/tools/...
go build ./cmd/jira-mcp/...
go vet ./internal/tools/...
```
Expected: tests pass; binary builds cleanly; race detector clean.

---

### T5A-02 — Fix `jira_text_search` default search fields

**Goal:** Change the default search fields from `[summary, description]` to
`[summary, description, comments]` so that stack traces stored in comments are included
in relevance scoring by default.

**Phase:** 5 / Workstream A
**Target version:** v1.14.0
**Dependencies:** None

**Expected changes:**
- `internal/search/fulltext.go` — `getSearchableFields()`: update default slice

**Steps:**
1. In `getSearchableFields()`, change the default return from
   `[]SearchableField{FieldSummary, FieldDescription}` to
   `[]SearchableField{FieldSummary, FieldDescription, FieldComments}`.
2. Update the tool description in `internal/tools/jira_text_search.go` to reflect
   that comments are searched by default.
3. Extend existing `jira_text_search` tests to assert `SearchedIn` includes `"comments"`.

**Verification:**
```bash
go test -v -run TestTextSearch ./internal/search/...
go test -v -run TestTextSearch ./internal/tools/...
go test -race ./internal/search/... ./internal/tools/...
```
Expected: tests pass; `SearchedIn` response includes `"comments"` when no fields specified.

---

### T5A-03 — Add verbatim/phrase-match mode to `jira_text_search`

**Goal:** When `fuzzyMatch: false`, bypass the tokeniser and execute a quoted JQL phrase
search instead of individual token clauses, preserving fully-qualified class names and
hex addresses.

**Phase:** 5 / Workstream A
**Target version:** v1.14.0
**Dependencies:** T5A-02

**Expected changes:**
- `internal/search/fulltext.go` — `buildJQLQuery()`: detect `fuzzyMatch: false` path
- `internal/tools/jira_text_search.go` — pass `FuzzyMatch` flag into `FullTextSearchRequest`

**Design:**
- When `req.FuzzyMatch == false` AND `req.WholeWord == false`, emit:
  `text ~ "\"<raw query>\""` (Jira quoted-phrase syntax) instead of token-by-token clauses.
- The raw query must be sanitised before insertion; double-quotes inside the query must be
  escaped as `\"`.

**Steps:**
1. Update `FullTextSearchRequest` to carry a `VerbatimMode bool` flag.
2. In `buildJQLQuery()`, check `VerbatimMode`: if true, construct a single quoted-phrase JQL clause.
3. In `jira_text_search.go` handler, set `VerbatimMode = !in.FuzzyMatch`.
4. Escape inner double-quotes in the raw query string before embedding in JQL.
5. Add table-driven tests: verbatim mode with `NullPointerException`, with a phrase containing
   special characters, and with an empty string (should error).

**Verification:**
```bash
go test -v -run TestVerbatimMode ./internal/search/...
go test -race ./internal/search/...
go vet ./internal/search/...
```
Expected: verbatim mode emits a single `text ~ "..."` clause; token-mode unchanged.

---

### T5A-04 — Fix ADF description extraction in `fulltext.go`

**Goal:** Issues with ADF-format descriptions (the majority in Jira Cloud) currently
score zero in `jira_text_search` because `fields["description"].(string)` silently
fails on a `map[string]any` ADF tree. Fix the extractor so ADF content is converted
to a plain-text string before scoring.

**Phase:** 5 / Workstream A
**Target version:** v1.14.0
**Dependencies:** None

**Expected changes:**
- `internal/search/fulltext.go` — `extractFieldText()` `FieldDescription` case

**Design:**
```go
// extractADFText recursively walks an ADF node tree and concatenates text leaf nodes.
func extractADFText(node map[string]any) string
```
- If `fields["description"].(string)` succeeds → return as-is (legacy plain text).
- If it is a `map[string]any` → call `extractADFText(node)`.
- `extractADFText` walks the `content` array recursively; for nodes with `type == "text"`,
  append the `text` field; for other nodes recurse into `content`.

**Steps:**
1. Add `extractADFText(node map[string]any) string` to `fulltext.go`.
2. Update the `FieldDescription` case in `extractFieldText()` to try string first, then ADF.
3. Write table-driven tests with a minimal ADF tree containing a known exception class;
   assert non-zero score is returned.

**Verification:**
```bash
go test -v -run TestADFExtraction ./internal/search/...
go test -race ./internal/search/...
go vet ./internal/search/...
```
Expected: ADF description containing a search token contributes a non-zero field score.

---

### T5A-05 — Enrich `parse_jira_query` with exception-class pattern detection

**Goal:** Add a pre-processing pass to the natural-language query parser so that queries
containing exception/error class names (e.g. `NullPointerException`, `OutOfMemoryError`)
are routed to a `text ~` JQL clause rather than being treated as generic keyword tokens.

**Phase:** 5 / Workstream A
**Target version:** v1.14.0
**Dependencies:** None

**Expected changes:**
- `internal/ai/query_parser.go` — pre-processing step before main rule engine

**Design:**
- Regex: `\b[A-Z][a-zA-Z0-9]*(?:Exception|Error|Fault|Panic)\b`
- If one or more matches: emit `text ~ "ClassName"` clauses (OR-combined) in addition to
  any other parsed clauses.
- Detected class names are removed from the remaining query before the main parser runs,
  preventing double-interpretation.

**Steps:**
1. Add `detectExceptionClasses(query string) []string` to `internal/ai/query_parser.go`.
2. In `ParseQuery`, call the detector first; if matches found, prepend `text ~` clauses.
3. Write table-driven tests: query with `NullPointerException`, with `OutOfMemoryError`,
   with a plain keyword (no exception class should be detected), and with both.

**Verification:**
```bash
go test -v -run TestParseQueryExceptionDetection ./internal/ai/...
go test -race ./internal/ai/...
go vet ./internal/ai/...
```
Expected: exception-class tokens produce `text ~` clauses; plain tokens unaffected.

---

### T5A-06 — Stop-word list audit

**Goal:** Remove tokens from `buildStopWords()` that are semantically significant in
technical error contexts: `io`, `db`, `no`, `at`, `in`, `do`, `up`, `off`.

**Phase:** 5 / Workstream A
**Target version:** v1.14.0
**Dependencies:** T5A-02

**Expected changes:**
- `internal/search/fulltext.go` — `buildStopWords()`: remove listed tokens

**Steps:**
1. Remove `at`, `in`, `off`, `up`, `no`, and any other token ≤ 3 chars that appears in
   common Java/Go/Python stack traces or error messages.
2. Verify the stop-word list still removes genuinely non-informative tokens
   (`a`, `an`, `the`, `is`, `be`, etc.).
3. Add a regression test: tokenising `"error at io.db.connect"` must produce tokens
   that include `at`, `io`, and `db`.

**Verification:**
```bash
go test -v -run TestTokenize ./internal/search/...
go test -race ./internal/search/...
```
Expected: error-context tokens survive tokenisation.

---

### T5B-01 — New tool: `jira_find_similar_issues`

**Goal:** Given a reference issue key or a free-text error snippet, return other Jira issues
grouped by similarity band, helping support engineers quickly identify duplicates or related
reports.

**Phase:** 5 / Workstream B
**Target version:** v1.15.0
**Dependencies:** T5A-01 (uses `SearchByError` logic), T5A-04 (ADF fix for accurate scoring)

**Expected changes:**
- `internal/tools/jira_support.go` — add `registerFindSimilarIssuesTool` to `RegisterSupportTools`

**Design:**

```go
type FindSimilarIssuesInput struct {
    IssueKey     string `json:"issueKey,omitempty"`
    ErrorSnippet string `json:"errorSnippet,omitempty"`
    Project      string `json:"project,omitempty"`
    MaxResults   int    `json:"maxResults,omitempty"`
}

type SimilarIssueGroup struct {
    Band            string        `json:"band"` // "high" | "medium" | "low"
    Issues          []SearchIssue `json:"issues"`
    SuggestedLink   string        `json:"suggestedLink"` // "duplicateOf" | "relatesTo"
}
```

- If `issueKey` provided: fetch that issue's description + summary as the seed text.
- If `errorSnippet` provided: use directly as seed.
- Build a candidate set via `SearchByError` logic (quoted-phrase JQL).
- Score each candidate against seed using `FuzzyMatcher.CalculateSimilarity` on key token sets.
- Group into bands: high ≥ 0.8, medium ≥ 0.5, low < 0.5; exclude score = 0.
- Exclude the seed issue itself from results.

**Steps:**
1. Add `registerFindSimilarIssuesTool` in `jira_support.go`.
2. Define input/output structs.
3. Implement seed extraction (fetch issue if `issueKey` given).
4. Reuse the candidate-search JQL builder from T5A-01.
5. Score and group candidates.
6. Write table-driven tests with mock HTTP server returning known issues.

**Verification:**
```bash
go test -v -run TestFindSimilarIssues ./internal/tools/...
go test -race ./internal/tools/...
go vet ./internal/tools/...
```
Expected: groups correctly partitioned; seed issue excluded; race detector clean.

---

### T5B-02 — Add `component` and `label` group-by to `jira_generate_report`

**Goal:** Support engineers group errors by component and label. Add these two group-by
options to `jira_generate_report`.

**Phase:** 5 / Workstream B
**Target version:** v1.15.0
**Dependencies:** None

**Expected changes:**
- `internal/tools/jira_export.go` — `groupIssues()`: add `component` and `label` cases
- `internal/tools/jira_advanced_search.go` — `groupIssues()`: add matching cases

**Steps:**
1. In `groupIssues()` (both files), add:
   - `case "component"`: extract `fields.components[0].name` (first component, fallback `"none"`)
   - `case "label"`: extract `fields.labels[0]` (first label, fallback `"unlabelled"`)
2. Update `validation.ValidateSearchGroupBy` to accept `"component"` and `"label"`.
3. Add table-driven tests for both new group-by values.

**Verification:**
```bash
go test -v -run TestGroupBy ./internal/tools/...
go test -race ./internal/tools/...
go vet ./internal/tools/...
```
Expected: `component` and `label` group-by produce correct groupings.

---

### T5C-01 — Add 6 support-oriented built-in templates

**Goal:** Add support-triage templates to `GetBuiltInTemplates()` so support engineers can
discover and apply common search patterns without writing JQL.

**Phase:** 5 / Workstream C
**Target version:** v1.16.0
**Dependencies:** None

**Expected changes:**
- `internal/search/templates.go` — `GetBuiltInTemplates()`: append 6 new entries

**Templates to add:**

| Name | Template | Category |
|------|----------|----------|
| Issues by Error Message | `text ~ "{{errorMessage}}" ORDER BY created DESC` | support |
| Issues by Exception Class | `(description ~ "{{exceptionClass}}" OR comment ~ "{{exceptionClass}}") ORDER BY updated DESC` | support |
| Open Issues by Component and Priority | `component = "{{component}}" AND priority IN (High, Highest) AND status != Done ORDER BY priority DESC` | support |
| Issues by Affected Version | `affectedVersion = "{{version}}" AND status != Done ORDER BY priority DESC` | support |
| Customer-Reported Issues (Last N Days) | `reporter = "{{reporter}}" AND created >= -{{days}}d ORDER BY created DESC` | support |
| Unresolved Critical Issues by Label | `labels = "{{label}}" AND priority = Critical AND resolution = Unresolved ORDER BY created ASC` | support |

**Steps:**
1. Append the 6 `CreateTemplateInput` structs to the return slice in `GetBuiltInTemplates()`.
2. Each entry must have `Category: "support"` and `Shared: true`.
3. Add unit tests asserting all 6 templates are present and have the `"support"` category.

**Verification:**
```bash
go test -v -run TestBuiltInTemplates ./internal/search/...
go vet ./internal/search/...
```
Expected: 6 new templates present; category `"support"` set on all.

---

### T5C-02 — New tool: `jira_error_pattern_report`

**Goal:** Provide a frequency histogram and recurrence summary for a specific error pattern,
answering "how often does this error occur and is it getting worse?".

**Phase:** 5 / Workstream C
**Target version:** v1.16.0
**Dependencies:** T5A-01 (`jira_search_by_error` establishes the candidate set pattern)

**Expected changes:**
- `internal/tools/jira_support.go` — add `registerErrorPatternReportTool` to `RegisterSupportTools`
- `internal/reports/` — extend or add `error_pattern.go` with `ComputeErrorPatternReport`

**Design:**

```go
type ErrorPatternReportInput struct {
    JQL         string `json:"jql"`
    Granularity string `json:"granularity"` // daily | weekly | monthly
    StartDate   string `json:"startDate,omitempty"`
    EndDate     string `json:"endDate,omitempty"`
}

type ErrorPatternReportOutput struct {
    Histogram       []ErrorPeriodBucket `json:"histogram"`
    FirstSeen       string              `json:"firstSeen"`
    LastSeen        string              `json:"lastSeen"`
    TotalCount      int                 `json:"totalCount"`
    OpenCount       int                 `json:"openCount"`
    ResolvedCount   int                 `json:"resolvedCount"`
    AffectedVersions []string           `json:"affectedVersions,omitempty"`
}

type ErrorPeriodBucket struct {
    Period   string `json:"period"`
    NewCount int    `json:"newCount"`
    ReopenedCount int `json:"reopenedCount"`
}
```

- Builds on `reports.ComputeTrend` for the histogram buckets.
- Reopened count derived from issues whose `status` transitioned back to open
  (detected via changelog if available, else approximated from `resolutiondate` being reset).
- Affected versions extracted from `fixVersions` and `versions` fields if present.

**Steps:**
1. Add `ComputeErrorPatternReport` to `internal/reports/error_pattern.go`.
2. Add `registerErrorPatternReportTool` in `jira_support.go`.
3. Validate `granularity` with existing `validateGranularity` helper.
4. Write table-driven tests with mock issues spanning multiple periods.

**Verification:**
```bash
go test -v -run TestErrorPatternReport ./internal/reports/...
go test -v -run TestErrorPatternReport ./internal/tools/...
go test -race ./internal/reports/... ./internal/tools/...
go vet ./internal/reports/... ./internal/tools/...
```
Expected: histogram buckets correct; firstSeen/lastSeen accurate; race detector clean.

---

### T5C-03 — Improve tool descriptions for support discoverability

**Goal:** Update the descriptions of `jira_text_search` and `jira_advanced_search` to
include error-message search examples and explain the `~` (contains) operator, so support
engineers can discover the right tool without prior JQL knowledge.

**Phase:** 5 / Workstream C
**Target version:** v1.16.0
**Dependencies:** T5A-01, T5A-03

**Expected changes:**
- `internal/tools/jira_text_search.go` — `jira_text_search` description string
- `internal/tools/jira_advanced_search.go` — `jira_advanced_search` description string

**Steps:**
1. Update `jira_text_search` description to mention: searching by error message, exception
   class names, stack-trace fragments; note that `fuzzyMatch: false` uses exact phrase mode.
2. Update `jira_advanced_search` description to include a one-line example:
   `filters: [{field: "text", operator: "~", value: "NullPointerException"}]`.
3. No logic changes — description strings only.

**Verification:**
```bash
go build ./cmd/jira-mcp/...
go vet ./internal/tools/...
```
Expected: binary builds; descriptions updated in compiled tool registry.

---

### T5-08 — Phase 5 Validation Run & Phase Snapshot

**Goal:** Confirm all Phase 5 exit criteria are met, record final test results, and snapshot
Phase 5 artifacts to `docs/phases/phase-05/`.

**Phase:** 5
**Dependencies:** T5A-01 through T5C-03

**Steps:**
1. Run full test suite: `go test -race ./...` — must pass.
2. Run coverage: `go test -coverprofile=coverage.out ./internal/...` — all Phase 4 gates remain ≥ 80%.
3. Run `golangci-lint run ./...` — 0 issues.
4. Run `go vet ./...` — 0 warnings.
5. Run `go build ./cmd/jira-mcp/...` — binary must build cleanly.
6. Verify all 9 Phase 5 deliverables are complete (T5A-01 – T5C-03).
7. Create `docs/phases/phase-05/` directory.
8. Copy `docs/plan.md`, `docs/tasks.md`, `docs/validation.md` to `docs/phases/phase-05/`.
9. Write `docs/phases/phase-05/notes.md` — deviations, lessons learned, follow-ups.
10. Update `docs/plan.md` Phase 5 status to ✅ Complete; add v1.14.0 – v1.16.0 to version history.
11. Update `docs/phases/README.md` Phase Status table.

**Verification:**
```bash
go test -race ./...
go test -coverprofile=coverage.out ./internal/...
golangci-lint run ./...
go vet ./...
go build ./cmd/jira-mcp/...
```
Expected: all gates green; all Phase 5 tools registered and tested.

---

## Maintenance Tasks (Ongoing)

| ID | Title | Status |
|----|-------|--------|
| M-01 | Monitor Production Performance | 🔄 Ongoing |
| M-02 | Dependency Updates | 🔄 Ongoing |
| M-03 | Documentation Maintenance | 🔄 Ongoing |
