# Changelog

All notable changes to the Jira MCP Server project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [v1.18.5] - 2026-08-13

### Fixed

- **Windows installer — "Binary not found after extraction"**: `scripts/release.sh`
  was copying the plain-name binary into the archive without an `.exe` extension
  (`jira-mcp` instead of `jira-mcp.exe`). `install.ps1` searches for
  `jira-mcp\jira-mcp.exe`, so the search always failed. The packaging script now
  appends `.exe` to the plain-name copy when the target OS is Windows.
  (`scripts/release.sh`)

---

## [v1.18.4] - 2026-08-07

### Fixed

- **install.sh — GNU tar PAX header warnings on Linux during extraction**: Added OS detection so that on Linux, `tar` is called with `--warning=no-unknown-keyword` to suppress `Ignoring unknown extended header keyword` messages produced by PAX headers written by macOS BSD tar. On macOS the call is unchanged. (`install.sh`)
- **scripts/release.sh — PAX extended headers written into release archives on macOS**: Set `COPYFILE_DISABLE=1` before the `tar` invocation so BSD tar does not embed `com.apple.provenance` and other macOS-specific PAX extended headers into archives at packaging time. This prevents downstream GNU tar warnings for Linux users who extract the archive. (`scripts/release.sh`)

---

## [v1.18.3] - 2026-08-07

### Fixed

- **Release archives — macOS xattr PAX headers in tarballs**: Prefixed the `tar` call
  in `scripts/release.sh` with `COPYFILE_DISABLE=1` so BSD tar does not embed
  `com.apple.provenance` PAX extended headers. Without this, GNU tar on Linux/RHEL
  emits one warning per file when extracting a macOS-built release archive.
  (`scripts/release.sh`)
- **install.sh — Gatekeeper SIGKILL (exit 137) after extracting release archive**:
  On macOS 15 Sequoia, `curl` sets `com.apple.provenance` on files it writes,
  including extracted tarball contents. Gatekeeper kills the binary with SIGKILL even
  after an ad-hoc signature was baked at build time. Fixed by clearing all extended
  attributes with `xattr -c` and re-applying an ad-hoc codesign locally in
  `install_binary()`. No Apple Developer account is required; `--sign -` satisfies
  macOS's local signing requirement. (`install.sh`)

---

## [v1.18.2] - 2026-08-07

### Fixed

- **macOS Gatekeeper — binary killed with signal 9 on install**: Darwin binaries are now
  ad-hoc signed with `codesign --sign -` during the build step. Previously, unsigned binaries
  were rejected by Gatekeeper and killed with signal 9 when launched from a `curl | bash`
  pipe. Ad-hoc signing satisfies macOS's code-signing requirement without an Apple Developer
  account. (`scripts/build.sh`)

---

## [v1.18.1] - 2026-08-07

### Fixed

- **Installation scripts — GHE_TOKEN forwarding and SAML redirect bypass**: `install.sh` and
  `install.ps1` now forward `GHE_TOKEN` to all internal `curl` / API calls and use asset API
  URLs to avoid SAML redirect on direct download links. (`install.sh`, `install.ps1`)
- **install.sh — unbound `tmp_dir` variable in EXIT trap**: Fixed a shell bug where the EXIT
  trap referenced `tmp_dir` before it was assigned, causing spurious errors on early exits.
  (`install.sh`)
- **Version prefix double-`v` in binary naming**: Build and install scripts no longer produce
  a double-`v` version prefix in binary names when the caller already includes the `v`.
  (`scripts/build.sh`, `install.sh`)
- **Release packaging — versioned binary discovery**: `scripts/release.sh` now correctly
  finds the versioned binary inside the archive; the plain-named alias binary is also copied
  during packaging. (`scripts/release.sh`)
- **install.sh — HTML redirect detection**: The installer detects HTML redirect pages returned
  instead of binary payloads and emits a clear error with remediation guidance.
  (`install.sh`)
- **INSTALL.md raw URLs**: Replaced `github.ibm.com` raw URLs with `raw.github.ibm.com`
  equivalents in installer script comments and documentation. (`md-docs/INSTALL.md`)

### Changed

- Added 1Password CLI option for `GHE_TOKEN` in the pre-built installer documentation.
  (`md-docs/INSTALL.md`)
- Added installer script docs and fixed broken `md-docs/` path references in the
  documentation index. (`md-docs/INSTALL.md`)

---

## [v1.18.0] - 2026-08-07

### Added

- Automated cross-platform installation script `install.sh` for macOS/Linux.
  (`install.sh`, T6B-01)
- Automated cross-platform installation script `install.ps1` for Windows.
  (`install.ps1`, T6B-02)
- Release orchestration script `scripts/build-release.sh` to compile, package, and generate
  checksums for multi-platform binaries. (`scripts/build-release.sh`, T6B-03)

### Changed

- Performed extensive cross-platform script testing on macOS, Linux, and Windows.
  (`docs/tasks.md`, T6B-04)
- Formally deferred `jira-mcp update` self-update command with documented rationale in
  `docs/decisions.md`. (T6B-05)
- Completed Phase 6 Validation Run and verbatim task snapshot to
  `docs/phases/phase-06/tasks.md`. (`docs/tasks.md`, T6-09)

---

## [v1.17.0] - 2026-08-07

### Added

- `md-docs/INSTALL.md` — build-from-source and binary install instructions. (T6A-02)
- `md-docs/USAGE.md` — configuration reference extracted from README. (T6A-03)
- `docs/TOOLS.md` — complete tool registry and API reference. (T6A-04)
- `md-docs/INTEGRATION.md` — MCP client setup guide for Claude, VS Code, and custom clients.
  (T6A-05)
- `md-docs/ARCHITECTURE.md` — internal design, layer rules, and developer guide. (T6A-06)
- `VERSION` file as single source of truth for all version references; binary `--version`
  flag now reads from `VERSION` via `ldflags` at build time. (T6A-08)
- DEC-015 through DEC-018 added to `docs/decisions.md` for Phases 4–6 architectural choices.
  (T6A-12, G-05)

### Changed

- Condensed `README.md` from 1,360+ lines to ~66 lines; installation, configuration, API
  reference, and architecture content moved to dedicated files in `md-docs/`. (T6A-07)
- Moved `docs/` to `md-docs/` and renamed `operations.md` → `OPERATIONS.md`. (T6A-07)
- Fixed all stale version references in `README.md`, `AGENTS.md`, and
  `cmd/jira-mcp/main.go`. (T6A-01)
- Fixed `constitution.md` import path example — replaced `github.com/your-org/...` with
  correct IBM module prefix. (T6A-09, G-02)
- Updated `spec-index.md` with Phase 4, 5, 6 capability entries and
  `RegisterSavedSearchTools()` conditional guard note. (T6A-10, G-03, G-11)
- Removed contradicted Non-Goals from `requirements.md`; renumbered Functional Goals.
  (T6A-11, G-04, G-10)
- Fixed `plan.md` version history: removed duplicate v1.9.0 tag; marked all Phase 5
  deliverable checkboxes complete. (T6A-13, G-06, G-12)
- Hardened task source anchors — replaced brittle README line-number references with section
  heading anchors in T6A-02 through T6A-07. (T6A-14, G-07)
- Aligned `constitution.md` coverage thresholds to the enforced 80% gate. (T6A-15, G-08)
- Recorded T6B-05 self-update deferral decision in `docs/decisions.md`. (T6A-16, G-09)
- Formally tracked `internal/tools` (~16.6%) and `internal/metrics` (75.5%) coverage debt
  as deferred items. (T6A-17, G-01)

---

## [v1.16.0] - 2026-08-04

### Added

- `jira_search_by_error` tool: accepts raw error messages, exception classes, or stack-trace
  fragments and executes safe phrase-match JQL queries without tokenization; supports optional
  `project` and `component` filters; results ordered by `updated DESC`.
  (`internal/tools/jira_support.go`, T5A-01)
- `jira_find_similar_issues` tool: detects duplicate or related issues by analyzing
  description and comment text similarity using Jaccard token-set overlap; returns results
  grouped by similarity band (high ≥ 0.80 / medium ≥ 0.50 / low ≥ 0.10) with suggested link
  type (`duplicateOf` or `relatesTo`). (`internal/tools/jira_support.go`, T5B-01)
- `jira_error_pattern_report` tool: generates per-error-pattern summaries with issue counts,
  severity trends, and frequency histograms. (`internal/tools/jira_support.go`, T5C-02)
- Six built-in support templates: pre-configured search templates for common error discovery
  workflows (exception class patterns, stack-trace segments, error-context filtering). (T5C-01)
- `component` and `label` group-by options in `jira_generate_report`: allows grouping by
  first component or first label; handler appends fields automatically to JQL.
  (`internal/tools/jira_export.go`, T5B-02)

### Fixed

- `jira_text_search` default search fields expanded from `[summary, description]` to
  `[summary, description, comments]`; stack traces stored in comments now surface in
  relevance scoring by default. (`internal/search/fulltext.go`, T5A-02)
- ADF description extraction: issues with ADF-format descriptions (Jira Cloud default)
  previously scored zero; both scoring path and `SearchResult.Description` now walk the ADF
  node tree to extract plain text. (`internal/search/fulltext.go`, T5A-04)
- Stop-word audit: removed 10 error-context tokens (`at`, `in`, `off`, `up`, `out`, `down`,
  `over`, `under`, `once`, `then`) so queries like `"error at com.example.Foo"` preserve
  context tokens during scoring. (`internal/search/fulltext.go`, T5A-06)

### Changed

- Added verbatim/phrase-match mode to `jira_text_search`: `fuzzyMatch: false` bypasses the
  tokenizer and issues a single `text ~ "exact-phrase"` JQL query.
  (`internal/search/fulltext.go`, T5A-03)
- Enhanced `parse_jira_query` with exception-class pattern detection for smarter error
  parsing; queries with exception names now produce both text and pattern clauses.
  (`internal/ai/query_parser.go`, T5A-05)
- Improved tool descriptions across 50+ tools to emphasize support-engineer use cases and
  error-driven search. (T5C-03)
- Phase 5 validation run and phase snapshot. (`docs/phases/phase-05/`, T5-08)
- Code formatting and cleanup (gofmt fixes).

---

## [v1.15.0] - 2026-07-31

### Added

- `jira_find_similar_issues` tool: given a reference issue key or a free-text error snippet,
  returns candidate issues grouped into similarity bands (high ≥ 0.80 / medium ≥ 0.50 /
  low ≥ 0.10) using Jaccard token-set overlap, with a fallback to `FuzzyMatcher` for seeds
  with fewer than three tokens; each result carries a `similarityScore` and a suggested link
  type. (`internal/tools/jira_support.go`, T5B-01)
- `component` and `label` group-by axes in `jira_generate_report`: `groupBy` now accepts
  `"component"` and `"label"`; handler appends the required fields to JQL automatically.
  (`internal/tools/jira_export.go`, `internal/reports/`, T5B-02)

### Changed

- `docs/tasks.md` — T5B-01 and T5B-02 marked complete in the Phase 5 task index.

---

## [v1.14.0] - 2026-07-29

### Added

- `jira_search_by_error` tool: accepts a raw error message, exception class name, or
  stack-trace fragment and executes a safe quoted-phrase JQL search without tokenising the
  input; supports optional `project` and `component` filters; results ordered by
  `updated DESC`, capped at 100. (`internal/tools/jira_support.go`, T5A-01)
- Verbatim/phrase-match mode in `jira_text_search`: `fuzzyMatch: false` bypasses the
  tokeniser and issues a single `text ~ "exact-phrase"` JQL query, preserving
  fully-qualified class names and hex addresses. (`internal/search/fulltext.go`, T5A-03)
- Exception-class detection in `parse_jira_query`: queries containing exception or error
  class names now produce `text ~ "ClassName"` JQL clauses; mixed queries produce both
  clause types in stable order. (`internal/ai/query_parser.go`, T5A-05)

### Fixed

- `jira_text_search` default search fields expanded from `[summary, description]` to
  `[summary, description, comments]`. (`internal/search/fulltext.go`, T5A-02)
- ADF description extraction: issues with ADF-format descriptions previously scored zero;
  both the scoring path and `SearchResult.Description` now walk the ADF node tree to extract
  plain text. (`internal/search/fulltext.go`, T5A-04)
- Stop-word audit: removed 10 error-context tokens from `buildStopWords()` — `at`, `in`,
  `off`, `up`, `out`, `down`, `over`, `under`, `once`, `then`.
  (`internal/search/fulltext.go`, T5A-06)

---

## [v1.13.0] - 2026-07-30

### Added

- `serverVersion` constant in `cmd/jira-mcp/main.go`; startup log and `mcp.Implementation`
  now share a single source of truth, resolving the `0.6.0`/`0.9.0` mismatch. (T4-01)
- DEC-013 (fan-out concurrency model) and DEC-014 (health-aware routing strategy) backfilled
  in `docs/decisions.md`. (T4-01)

### Fixed

- `Manager.Close(ctx)` now drains in-flight WaitGroup before returning, eliminating goroutine
  leaks on server shutdown. (`internal/multiinstance/manager.go`, T4-07)

### Changed

- `internal/jira` coverage remediated: 47.3% → ≥ 80% with unit tests for HTTP client, typed
  error helpers, retry logic, and pagination iterator. (T4-02)
- `internal/search` coverage remediated: 21.2% → 82.4% with tests for saved-search storage,
  filter evaluation, and subscription logic. (T4-03)
- `internal/config` coverage remediated: 52.6% → 100% with exhaustive tests for all config
  field paths, validation, and environment-variable overrides. (T4-04)
- `internal/secrets` coverage remediated: 21.7% → 82.0% with stub interfaces for AWS, Vault,
  and Azure backends. (T4-05)
- `internal/export` coverage remediated: 59.2% → 91.5% with tests for CSV, JSON, and Excel
  rendering paths. (T4-06)
- `docs/plan.md` updated: Phase 4 marked complete; Phase 5 roadmap entry added
  (`v1.14.0–v1.16.0`).
- `docs/tasks.md` rotated to Phase 5 task index; Phase 4 snapshot preserved in
  `docs/phases/phase-04/`. (T4-08)

---

## [v1.12.0] - 2026-07-15

### Added

- Multi-instance support: a single server process can now manage, query, and report across
  multiple Jira instances, each with its own credentials, cache settings, and tags.
- Cross-instance JQL fan-out: run one JQL query simultaneously against all registered
  instances and receive merged, deduplicated results.
- Health-aware routing: background health probes drive automatic failover and round-robin
  load balancing across healthy instances.
- Instance registry and configuration: typed `InstanceConfig` + `Registry` with `NewRegistry`,
  `Register`, `Get`, `List`, `Remove`; supports per-instance timeout, cache flag, and tags.
  (`internal/multiinstance/registry.go`, T3E-01)
- Per-instance client lifecycle manager: creates, caches, and tears down `jira.Client` per
  registered instance; thread-safe with `sync.RWMutex`.
  (`internal/multiinstance/manager.go`, T3E-02)
- Cross-instance JQL fan-out: concurrent goroutine-per-instance search with context
  cancellation and merged result ordering. (`internal/multiinstance/fanout.go`, T3E-03)
- Instance failover and health-check routing: `HealthChecker` runs background probes, marks
  instances healthy/unhealthy, and gates routing decisions.
  (`internal/multiinstance/health.go`, T3E-04)
- Load-balanced request routing: round-robin `Router` over the healthy-instance subset;
  falls back gracefully when all instances are unhealthy.
  (`internal/multiinstance/router.go`, T3E-05)
- Unified cross-instance reporting: aggregate analytics across all instances — total issues,
  per-instance breakdown, cross-instance status/priority distributions.
  (`internal/multiinstance/reporter.go`, T3E-06)
- Seven new MCP tools: `list_jira_instances`, `get_instance_health`, `cross_instance_search`,
  `route_jira_request`, `add_jira_instance`, `remove_jira_instance`,
  `unified_instance_report`. (`internal/tools/jira_multiinstance.go`, T3E-07)
- Integration tests and end-to-end validation covering registry CRUD, fan-out correctness,
  health-check probe loop, router failover, and report aggregation.
  (`test/integration/multiinstance_test.go`, T3E-08)

### Changed

- `docs/plan.md` updated: Phase 3 Workstream E marked complete; Phase 4 (technical debt)
  added as the next milestone (`v1.13.0`).
- `docs/tasks.md` rotated to Phase 4 task index; WS-E snapshot preserved in
  `docs/phases/phase-03/`.
- `AGENTS.md` non-obvious rules sharpened (stale facts corrected).

---

## [v1.11.0] - 2026-07-09

### Added

- Natural language query parser: `ParseQuery(text string) ParsedQuery` token-based rule
  engine extracts statuses, priorities, assignees, project keys, issue types, labels, date
  ranges, and free-text remainder; `ParsedQuery.ToJQL()` renders all non-empty fields as
  ANDed JQL clauses. (`internal/ai/query_parser.go`, T3D-01)
- Intelligent issue categorisation: `CategorizeIssue` / `CategorizeIssues` apply match rules
  in priority order (`Incident > Bug > Feature > Improvement > Chore > Unknown`) against
  issue type, title, and description; all comparisons case-insensitive.
  (`internal/ai/categorizer.go`, T3D-02)
- Auto-tagging: `TagIssue` collects additive tags from category, priority, and content-signal
  rules; deduplicates against existing labels; caps output at 5 net-new tags.
  (`internal/ai/tagger.go`, T3D-03)
- Comment sentiment analysis: `AnalyseComment` strips Jira markup and HTML then scores
  positive, negative, and urgency signal words; `AnalyseComments` returns a
  `SentimentSummary` with per-sentiment counts and dominant sentiment.
  (`internal/ai/sentiment.go`, T3D-04)
- Priority prediction: `PredictPriority` accumulates integer scores from 12 signals
  (category, dominant sentiment, existing priority, security/performance keywords, comment
  engagement, issue age); maps to `Critical / High / Medium / Low` bands.
  (`internal/ai/predictor.go`, T3D-05)
- Six new MCP tools: `parse_jira_query`, `categorize_jira_issues`, `suggest_issue_labels`,
  `analyse_issue_sentiment`, `predict_issue_priority`, `bulk_ai_triage`.
  (`internal/tools/jira_ai.go`, T3D-06)
- `jira_ai_tool_calls_total{tool}` Prometheus counter for per-tool AI observability.
  (`internal/metrics/metrics.go`, T3D-06)
- End-to-end integration tests covering query parsing, categorisation round-trip, sentiment
  pipeline, priority prediction scoring, and bulk triage sort order.
  (`test/integration/ai_triage_test.go`, T3D-07)

### Changed

- Phase 3 Workstream D complete; artifacts rotated to `docs/phases/phase-03/` snapshot.

---

## [v1.10.0] - 2026-07-03

### Added

- Webhook receiver: `/webhooks/jira` HTTP endpoint (port `9091`) with HMAC-SHA256 signature
  verification, POST-only enforcement, and 1 MB body cap. (`internal/webhook/`)
- Strongly-typed webhook payload structs: `EventType` constants, `WebhookEvent` envelope,
  `IssueEventPayload`, `CommentEventPayload`, `SprintEventPayload`.
  (`internal/webhook/types.go`)
- In-process publish/subscribe `MemoryBus` with `Subscribe`, `Unsubscribe`, `Publish`, and
  graceful `Close`; max-subscriber limit enforced; slow subscribers drop events without
  blocking. (`internal/eventbus/bus.go`)
- `Filter` type with `Matches` method for declarative event routing by event type, project
  key, and issue key. (`internal/eventbus/filter.go`)
- SSE transport: `GET /events/stream` streams newline-delimited JSON events with
  per-connection subscriptions, 15 s keep-alive pings, and configurable max connection
  duration. (`internal/sse/`)
- Three new MCP tools: `subscribe_jira_events`, `unsubscribe_jira_events`,
  `list_jira_subscriptions`. (`internal/tools/jira_realtime.go`)
- Prometheus metrics for the real-time layer: `jira_webhook_events_total`,
  `jira_sse_connections_active`, `jira_eventbus_drops_total`. (`internal/metrics/`)
- End-to-end integration tests covering the full webhook → event bus → SSE pipeline.
  (`test/integration/realtime_test.go`)

### Fixed

- Webhook signature verification now accepts both `sha256=<hex>` and raw hex formats in the
  `X-Hub-Signature-256` header. (`internal/webhook/validate.go`)

### Changed

- Phase 3 Workstream C complete; artifacts rotated to `docs/phases/phase-03/` snapshot.
- Remove stale `AGENTS.md` files for deleted Bob modes. (`.bob/`)
- Prepend release notes into `CHANGELOG.md` automatically during cleanup script execution.
  (`scripts/cleanup.sh`)

---

## [v1.9.2] - 2026-07-02

### Added

- `scripts/cleanup.sh` — post-publish cleanup of `dist/` and `release/`; preserves
  `release-notes/`; supports `--dry-run`.
- `/release/` added to `.gitignore` (archives are build output, not source).

### Changed

- `scripts/release.sh` clean step now targets generated artifacts only (`*.tar.gz`,
  `SHA256SUMS.txt`, `BUILD_CHECKSUMS.txt`, `MANIFEST.txt`) — no longer wipes release notes.
- `release-notes/RELEASE_NOTES.md` is the canonical home for human-authored release notes;
  tracked in git, separate from build output.
- Expanded Release Process in `docs/constitution.md` to 9 steps with exact script names,
  `release-notes/` path, and layout rules.
- Updated `AGENTS.md` build command block with `cleanup.sh` step; generalized example
  version to `v1.X.Y`.

---

## [v1.9.1] - 2026-07-02

### Security

- Bump `github.com/go-jose/go-jose/v4` to `v4.1.4` to fix GO-2026-4945 (JWE decryption
  panic reachable via `internal/secrets/vault.go`).
- Bump `golang.org/x/crypto` to `v0.53.0` — fixes multiple SSH agent vulnerabilities
  (GO-2026-5005/5006/5013–5023/5033).
- Bump `golang.org/x/net` to `v0.56.0` — fixes HTML parser DoS, XSS via duplicate attrs,
  IDNA Punycode privilege escalation (GHSA-5cv4-jp36-h3mw).
- Transitive bumps: `golang.org/x/sys` → `v0.46.0`, `golang.org/x/text` → `v0.38.0`.

### Changed

- Document Phase 3 workstream artifact convention in `docs/plan.md`.
- Prepare Phase 3 / Workstream C (Real-Time Features) task definitions T3C-01–T3C-08 in
  `docs/tasks.md` and `docs/validation.md`.
- Snapshot Workstream A+B tasks, validation, and notes into `docs/phases/phase-03/`.

---

## [v1.9.0] - 2026-07-02

### Added

- Six analytics MCP tools (T3B-05): issue trend analysis, burndown, velocity, anomaly
  detection, configurable metric definitions, Prometheus metrics dashboard report.
- Streaming CSV and JSON export variants with iterator-based pagination for large result
  sets. (T3A-06)
- Iterator-based streaming export for arbitrarily large result sets. (T3A-07)
- Phase 3 performance metrics exposed on Prometheus endpoint.
- JQL search result caching to reduce repeated API calls. (T3A-04)
- golangci-lint gate wired to CI and coverage raised above 80%. (T3B-00a/b/c)
- Bulk operation throughput benchmarks and Phase 3 performance baselines. (T3A-01, T3A-07)

### Fixed

- Cache cleanup goroutine now stops correctly on client shutdown.
- Wrap array tool outputs in objects for MCP schema validation compliance.
- `build-release.sh` argument parsing and help flag.

### Changed

- Replace monolithic `build-release.sh` with `scripts/` folder (`build.sh`, `release.sh`).
- HTTP transport pool defaults tuned; `HTTPConfig.Validate()` added.
- Top allocation hotspots eliminated in fulltext and fuzzy matching. (T3A-03)
- Phase 3 Workstream A+B complete; Workstream B artifacts rotated to snapshot.

---

## [v1.8.1] - 2026-05-12

### Fixed

- Build system fixes and verification.
- Cross-platform build improvements.

---

## [v1.8.0] - 2026-05-10

### Added

- Saved searches with name and description.
- Search templates with parameters.
- Smart filters with dynamic criteria.
- Search subscriptions and notifications.
- Folder organization for searches.
- Usage analytics and metrics.
- Search suggestions and auto-complete.

### Changed

- Enhanced search capabilities with 31 new tools.
- Total tool count: 101 (70 Phase 1 + 31 Phase 2).

---

## [v1.7.0] - 2026-05-01

### Added

- CSV export with customizable columns.
- JSON export (full and minimal formats).
- Excel export with formatting.
- Report generation (summary, timeline, grouping).
- Chart data for visualization.
- Configurable date formats.

---

## [v1.6.0] - 2026-04-20

### Added

- Full-text search across multiple fields.
- Fuzzy matching with typo tolerance.
- Relevance scoring with configurable weights.
- Text highlighting in results.
- Case-sensitive and whole-word matching options.
- Project and issue type filtering.

---

## [v1.5.0] - 2026-04-10

### Added

- Structured filter builder (no JQL required).
- Query builder with operators (equals, contains, in, greater than, etc.).
- Filter templates for common scenarios.
- Logic operators (AND, OR, NOT).
- Grouping and sorting support.
- Statistics and aggregations.

---

## [v1.4.0] - 2026-03-30

### Added

- CLI tool (`jira-cli`) for testing.
- Example configurations and workflows.
- Production deployment guides.
- Complete Phase 1 documentation.

### Changed

- Phase 1 complete: 70 tools (56 Platform + 14 JSM).
- Production-ready status achieved.

---

## [v1.1.0] - 2026-03-20

### Added

- Complete Jira Service Management support (14 tools).
- Request management operations.
- Queue operations.
- Approvals workflow.
- SLA tracking.
- Participant management.

---

## [v1.0.0] - 2026-03-15

### Added

- Production release milestone.
- Comprehensive error handling.
- Full integration test suite.
- Production deployment documentation.

### Changed

- Stabilized API contracts.
- Finalized tool interfaces.

---

## [v0.8.0] - 2026-03-05

### Added

- Secrets management support (AWS Secrets Manager, HashiCorp Vault, Azure Key Vault).
- Request sanitization and injection prevention.
- Integration tests with Docker support.

### Security

- Enhanced credential handling.
- Secure secrets storage integration.

---

## [v0.7.0] - 2026-03-01

### Added

- Response caching with LRU eviction.
- Configurable cache TTLs.
- Cache hit/miss metrics.

### Changed

- Improved response times for repeated queries.
- Reduced API call volume.

---

## [v0.6.0] - 2026-02-25

### Added

- Configuration management (environment variables, YAML files).
- Multi-environment support (dev, staging, production).
- HTTP client with authentication and retry logic.
- Structured logging with correlation IDs.
- Prometheus metrics for observability.
- Base MCP tool scaffold.
