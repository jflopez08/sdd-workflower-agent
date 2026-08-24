# Risk Register — Jira MCP Server

**Version:** v1.6 (2026-08-13)
**Scope:** All phases — retrospective mitigations recorded; Phase 6 Workstream A complete; Workstream B complete (v1.18.5).
**Review cycle (maintenance):** Quarterly, or after any production incident.

> Cross-reference: [`plan.md` — Risks & Tradeoffs](plan.md#risks--tradeoffs) is the source
> of the technical risk inventory. This register adds tracking state, task linkage, and
> validation gates for each risk.

---

## Status Legend

| Status | Meaning |
|--------|---------|
| 🟢 Mitigated | Control is in place and verified |
| 🟡 Monitored | Control exists but requires ongoing observation |
| 🔵 Accepted | Risk acknowledged; no active mitigation planned |
| 🔴 Open | No mitigation in place; action required |
| ⏸ Deferred | Mitigation planned for future work |

---

## Severity & Probability Scale

| Rating | Severity | Probability |
|--------|----------|-------------|
| H | High — user-visible failure or data loss | High — likely within 90 days |
| M | Medium — degraded experience, recoverable | Medium — possible within 90 days |
| L | Low — minor operational friction | Low — unlikely within 90 days |

---

## Risk Index

| ID | Title | Severity | Probability | Status | Mitigating Task(s) | Validation Gate |
|----|-------|----------|-------------|--------|--------------------|-----------------|
| [R-01](#r-01-jira-api-rate-limits) | Jira API rate limits | H | M | 🟢 Mitigated | T4-07 (rate limiter wired) | [V-R01](#validation-gate-v-r01) |
| [R-02](#r-02-large-response-memory-exhaustion) | Large response memory exhaustion | H | L | 🟢 Mitigated | Phase 1 (10 MB cap) | [V-R02](#validation-gate-v-r02) |
| [R-03](#r-03-cache-staleness) | Cache staleness | M | M | 🟡 Monitored | DEC-015 (per-type TTLs) | [V-R03](#validation-gate-v-r03) |
| [R-04](#r-04-dependency-vulnerabilities) | Dependency vulnerabilities | H | M | 🟡 Monitored | constitution.md §Dependency Policy | [V-R04](#validation-gate-v-r04) |
| [R-05](#r-05-jira-api-breaking-changes) | Jira API breaking changes | H | L | 🟡 Monitored | Phase 1 (integration tests) | [V-R05](#validation-gate-v-r05) |
| [R-06](#r-06-api-token--secrets-rotation) | API token / secrets rotation | M | M | 🟢 Mitigated | DEC-006 (secrets managers) | [V-R06](#validation-gate-v-r06) |
| [R-07](#r-07-performance-degradation-from-slow-jira) | Performance degradation from slow Jira | M | M | 🟡 Monitored | Phase 1 (timeouts + cache) | [V-R07](#validation-gate-v-r07) |
| [R-08](#r-08-retry-exhaustion--cascading-failures) | Retry exhaustion / cascading failures | H | L | 🟢 Mitigated | T4-07 (Manager.Close drain) | [V-R08](#validation-gate-v-r08) |
| [R-09](#r-09-coverage-debt-in-internaltoolsmetrics) | Coverage debt in internal/tools & metrics | M | H | ⏸ Deferred | DEC-020 / T6A-17 | [V-R09](#validation-gate-v-r09) |
| [R-10](#r-10-version-inconsistency-across-artifacts) | Version inconsistency across artifacts | M | H | 🟢 Mitigated | T6A-01, T6A-08, DEC-018 | [V-R10](#validation-gate-v-r10) |
| [R-11](#r-11-fan-out-goroutine-leak-on-shutdown) | Fan-out goroutine leak on shutdown | H | L | 🟢 Mitigated | T4-07 (WaitGroup drain) | [V-R11](#validation-gate-v-r11) |
| [R-12](#r-12-multi-instance-partial-failure-propagation) | Multi-instance partial failure propagation | M | M | 🟢 Mitigated | DEC-013, DEC-014 | [V-R12](#validation-gate-v-r12) |

---

## Detailed Risk Entries

---

### R-01: Jira API Rate Limits

**Source:** [`plan.md` — Technical Risks #1](plan.md#technical-risks)
**Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated

**Description:**
Exceeding Jira's rate limits returns HTTP 429 errors. Under sustained load (e.g., bulk
operations, multi-instance fan-out) this could stall all tool calls for the duration of
the backoff window.

**Mitigation:**
- Token bucket rate limiter implemented in Phase 1 (centralized in `internal/jira` client layer — DEC-004).
- 429 errors treated as retryable with exponential backoff (up to 30 s, max 3 retries).
- Configurable limits via `JIRA_RATE_LIMIT_*` environment variables.

**Task reference:** DEC-004 (centralized reliability); Phase 1 reliability hardening.

**Phase close status:**
- Phase 1–4: ✅ Mitigated — rate limiter active and tested.
- Phase 5–6: ✅ Carry-forward — no changes to rate limiting; coverage maintained.

#### Validation Gate V-R01

| Check | Command | Expected |
|-------|---------|----------|
| Rate limiter unit tests pass | `go test ./internal/jira/... -run TestRateLimit` | All pass |
| 429 handling returns retryable error | `go test ./internal/jira/... -run TestRetry` | Pass |

---

### R-02: Large Response Memory Exhaustion

**Source:** [`plan.md` — Technical Risks #2](plan.md#technical-risks)
**Severity:** H | **Probability:** L | **Status:** 🟢 Mitigated

**Description:**
Jira responses (e.g., issues with large descriptions, bulk search results) can exceed
available memory if returned without a size cap.

**Mitigation:**
- 10 MB response size limit enforced at the HTTP client layer (Phase 1).
- Pagination used for all list operations; consumers receive bounded chunks.
- Bulk operations report partial results rather than buffering everything.

**Task reference:** Phase 1 deliverables (HTTP client hard cap); [`plan.md` §Partial Failures](plan.md#partial-failures).

**Phase close status:**
- Phase 1–6: ✅ Mitigated — limit in place; no OOM incidents observed.

#### Validation Gate V-R02

| Check | Command | Expected |
|-------|---------|----------|
| Response size cap enforced | `go test ./internal/jira/... -run TestResponseSizeLimit` | Pass; > 10 MB body truncated |
| Pagination returns bounded results | Integration test with large project | ≤ configured page size per call |

---

### R-03: Cache Staleness

**Source:** [`plan.md` — Technical Risks #3](plan.md#technical-risks)
**Severity:** M | **Probability:** M | **Status:** 🟡 Monitored

**Description:**
Cached data (users, projects, issues) becomes outdated between TTL expiry cycles. Agents
acting on stale data may attempt to assign issues to deleted users or reference archived
projects.

**Mitigation:**
- Per-type TTL policy defined in DEC-015: Users 30 min, Projects 15 min, Issues 5 min.
- Cache invalidation triggered on write operations (update/delete).
- Configurable TTLs via `JIRA_CACHE_TTL_*` environment variables.

**Task reference:** [DEC-015](decisions.md#dec-015-per-type-cache-ttl-policy); [constitution.md §Module Boundaries TTL rules](constitution.md).

**Phase close status:**
- Phase 6: 🟡 Monitored — TTL policy locked (DEC-015); no incidents. Monitoring required in maintenance phase.

**Maintenance review trigger:** Incidents of stale-user or stale-project assignment errors.

#### Validation Gate V-R03

| Check | Command | Expected |
|-------|---------|----------|
| Per-type TTL configuration | `grep "DEC-015" docs/constitution.md` | DEC-015 rule present with 30m/15m/5m |
| Cache invalidation on write | `go test ./internal/jira/... -run TestCacheInvalidation` | Pass |
| Configurable TTLs | `go test ./internal/config/... -run TestCacheTTL` | Pass |

---

### R-04: Dependency Vulnerabilities

**Source:** [`plan.md` — Technical Risks #4](plan.md#technical-risks)
**Severity:** H | **Probability:** M | **Status:** 🟡 Monitored

**Description:**
Third-party libraries (MCP SDK, HTTP client, JSON libraries) may develop known CVEs.
Running an unpatched dependency in a credential-handling server is high impact.

**Mitigation:**
- Dependency policy in [constitution.md §Dependency Policy](constitution.md): only well-maintained, MIT/Apache-2 licensed libraries.
- `go mod tidy` run each release cycle.
- `govulncheck ./...` recommended before each release.
- DEC-019 evaluated the `self-update` dependency (blang/semver + inconshreveable/go-update) for CVEs before deferral.

**Task reference:** constitution.md §Dependency Policy; [DEC-019](decisions.md#dec-019-defer-jira-mcp-update-self-update-command-t6b-05).

**Phase close status:**
- Phase 6: 🟡 Monitored — no known CVEs in current dependency set (evaluated at DEC-019).

**Maintenance review trigger:** Quarterly `govulncheck ./...` run; any new Go security advisory.

#### Validation Gate V-R04

| Check | Command | Expected |
|-------|---------|----------|
| No known CVEs | `govulncheck ./...` | 0 vulnerabilities |
| Dependencies are tidy | `go mod tidy && git diff go.sum` | No uncommitted changes |
| Dependency policy respected | `grep "Dependency Policy" docs/constitution.md` | Policy section present |

---

### R-05: Jira API Breaking Changes

**Source:** [`plan.md` — Operational Risks #1](plan.md#operational-risks)
**Severity:** H | **Probability:** L | **Status:** 🟡 Monitored

**Description:**
Atlassian may deprecate or break API endpoints used by this server (e.g., field schema
changes, removed REST endpoints). This would cause tool call failures without a code change.

**Mitigation:**
- Typed client models (DEC-003) make API contract changes visible at compile time.
- Integration tests cover all 70 tools; a failing test signals an API change.
- Jira API version pinned in HTTP client base URL.

**Task reference:** [DEC-003](decisions.md#dec-003-prefer-typed-jira-client-models-with-controlled-dynamic-field-support); Phase 1 integration test suite.

**Phase close status:**
- Phase 1–6: 🟡 Monitored — no breaking API changes observed. Monitoring required.

**Maintenance review trigger:** Any `go test ./...` failure on the Jira integration suite; Atlassian REST API deprecation notices.

#### Validation Gate V-R05

| Check | Command | Expected |
|-------|---------|----------|
| Integration tests pass against live Jira | `go test -tags integration ./...` | All pass |
| No untyped dynamic field access in critical paths | `golangci-lint run ./...` | 0 issues |

---

### R-06: API Token / Secrets Rotation

**Source:** [`plan.md` — Operational Risks #2](plan.md#operational-risks)
**Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated

**Description:**
Jira API tokens expire or get rotated by administrators. A server configured with a
hard-coded or stale token will silently fail all authenticated calls (HTTP 401).

**Mitigation:**
- `internal/secrets` supports HashiCorp Vault, AWS Secrets Manager, and 1Password for
  dynamic secret retrieval (DEC-006).
- 401 responses are classified as non-retryable; clear error message surfaced to agent.
- [constitution.md §Security Rules](constitution.md) forbids committing credentials.

**Task reference:** [DEC-006](decisions.md#dec-006-support-enterprise-secrets-providers-in-addition-to-environment-variables); Phase 1 secrets layer; `internal/secrets` (≥ 82.0% coverage — Phase 4 baseline).

**Phase close status:**
- Phase 4–6: ✅ Mitigated — secrets layer tested at ≥ 82.0% coverage; carry-forward gate active in validation.md.

#### Validation Gate V-R06

| Check | Command | Expected |
|-------|---------|----------|
| Secrets coverage carry-forward | `go test -cover ./internal/secrets/...` | ≥ 82.0% |
| 401 non-retryable | `go test ./internal/jira/... -run TestAuthFailure` | Error returned immediately, no retry |
| No secrets in logs | `grep -r "JIRA_API_TOKEN" logs/` | 0 matches |

---

### R-07: Performance Degradation from Slow Jira

**Source:** [`plan.md` — Operational Risks #3](plan.md#operational-risks)
**Severity:** M | **Probability:** M | **Status:** 🟡 Monitored

**Description:**
When the upstream Jira instance is slow (e.g., overloaded, network latency), tool calls
will block until the 30 s timeout fires. Under concurrent agent load this degrades the
entire MCP session.

**Mitigation:**
- 30 s default request timeout, configurable via `JIRA_REQUEST_TIMEOUT`.
- Context cancellation propagated through all operations (graceful agent abort).
- Caching reduces Jira round-trips for frequently accessed data.
- Phase 3 Workstream A (performance optimization) reduced API call frequency.

**Task reference:** Phase 1 timeout handling; Phase 3 Workstream A (v1.9.0); [`plan.md` §Timeout Handling](plan.md#timeout-handling).

**Phase close status:**
- Phase 3–6: 🟡 Monitored — timeout and caching in place. No SLA defined for maintenance phase (see GAP-05).

**Maintenance review trigger:** P95 tool call latency > 10 s; user-reported timeouts.

#### Validation Gate V-R07

| Check | Command | Expected |
|-------|---------|----------|
| Timeout config respected | `go test ./internal/jira/... -run TestRequestTimeout` | Pass |
| Context cancellation propagated | `go test ./internal/jira/... -run TestContextCancel` | Pass |

---

### R-08: Retry Exhaustion / Cascading Failures

**Source:** [`plan.md` — Failure Modes & Resilience](plan.md#failure-modes--resilience); Phase 4 T4-07
**Severity:** H | **Probability:** L | **Status:** 🟢 Mitigated

**Description:**
Under sustained 5xx or network errors, the retry strategy (3 retries, exponential backoff
to 30 s) could hold goroutines open indefinitely if `Manager.Close()` does not drain
in-flight requests. This risks goroutine leaks and stalled shutdowns.

**Mitigation:**
- T4-07 (Phase 4): `Manager.Close(ctx context.Context) error` waits for all in-flight
  `FanOut` goroutines via `sync.WaitGroup` before releasing the client map.
- Retry cap: max 3 retries; MaxBackoff 30 s — goroutines are bounded by timeout.
- Non-retryable errors (4xx) exit immediately.

**Task reference:** T4-07 (Phase 4 Reliability Hardening); DEC-004 (centralized reliability); [`plan.md` §Retry Strategy](plan.md#retry-strategy).

**Phase close status:**
- Phase 4: ✅ Mitigated — `Manager.Close()` drain verified; Phase 4 exit criteria met.
- Phase 5–6: ✅ Carry-forward — no multi-instance changes that affect drain logic.

#### Validation Gate V-R08

| Check | Command | Expected |
|-------|---------|----------|
| Manager.Close drains in-flight goroutines | `go test ./internal/jira/... -run TestManagerCloseDrain` | Pass; no goroutine leak |
| Retry bounded at MaxRetries=3 | `go test ./internal/jira/... -run TestRetryExhaustion` | Returns error after 3 attempts |
| Non-retryable 4xx exits immediately | `go test ./internal/jira/... -run TestNonRetryable` | 0 retries on 400/401/403 |

---

### R-09: Coverage Debt in internal/tools & internal/metrics

**Source:** DEC-020; T6A-17; Phase 5 exit notes
**Severity:** M | **Probability:** H | **Status:** ⏸ Deferred

**Description:**
`internal/tools` is at ~16.6% coverage (gate: 80%); `internal/metrics` is at ~75.5%
(gate: 80%). The gap in `internal/tools` is structural: MCP server context is required
to exercise tool registration paths, making unit tests difficult without significant
refactoring (extract-helpers approach needed).

Shipping new Phase 6 features with this gap risks regressions going undetected in the
most-called layer of the server.

**Mitigation (deferred):**
- DEC-020 formally accepts the debt with a remediation plan: extract-helpers for
  `internal/tools`; 10–15 targeted edge-case tests for `internal/metrics`.
- New feature work (future phases) is **blocked** until both packages reach ≥ 80%.
- Carry-forward baselines for the five Phase 4 packages remain active (see validation.md).

**Task reference:** [DEC-020](decisions.md#dec-020-defer-internaltoolsand-internalmetrics-coverage-remediation-to-phase-7); T6A-17; [validation.md §Phase Snapshot & Quality](validation.md#phase-snapshot--quality).

**Phase close status:**
- Phase 6: ⏸ Deferred — debt formally recorded, gate set, future-phase blocker documented.

**Maintenance review trigger:** Before any new tool registration or metrics code is merged.

#### Validation Gate V-R09

| Check | Command | Expected |
|-------|---------|----------|
| DEC-020 present in decisions.md | `grep -q "DEC-020" docs/decisions.md` | 0 exit code |
| tools/ coverage tracked | `go test -cover ./internal/tools/...` | Reported (target ≥ 80% before new features) |
| metrics/ coverage tracked | `go test -cover ./internal/metrics/...` | ≥ 80% before new features |
| Carry-forward baselines hold | `go test -cover ./internal/jira/... ./internal/search/... ./internal/config/... ./internal/secrets/... ./internal/export/...` | Each ≥ Phase 4 baseline |

---

### R-10: Version Inconsistency Across Artifacts

**Source:** GAP-03/GAP-04 (gap analysis); T6A-01, T6A-08
**Severity:** M | **Probability:** H | **Status:** 🔴 Open → being resolved in Phase 6

**Description:**
Version strings are maintained independently in `README.md`, `AGENTS.md`, `main.go`, and
git tags. Drift between them causes incorrect `--version` output, misleading documentation,
and failed CI version-validation gates.

At Phase 6 start: README showed v1.8.2; actual release was v1.16.0.

**Mitigation (Phase 6):**
- T6A-01: Update all stale version refs to v1.16.0.
- T6A-08: Create a `VERSION` file as single source of truth (DEC-018); build process reads
  `VERSION` or `git describe`; CI gate checks consistency before merge.

**Task reference:** T6A-01; T6A-08; [DEC-018](decisions.md#dec-018-use-version-file-as-single-version-source-of-truth); [validation.md §T6A-01](validation.md#t6a-01-acceptance-criteria--fix-version-references).

**Phase close status:**
- Phase 6 Workstream A (v1.17.0): 🟢 Mitigated — T6A-01 (version refs fixed) and T6A-08 (VERSION file created, DEC-018) delivered. Inconsistency resolved; VERSION is now the single source of truth.

#### Validation Gate V-R10

| Check | Command | Expected |
|-------|---------|----------|
| VERSION file exists and correct | `cat VERSION` | `1.18.5` (or current release) |
| Binary version matches tag | `./jira-mcp --version` | Matches `git describe --tags` |
| All docs refs consistent | `grep -rn "1\\.8\\.2\|0\\.6\\.0\|0\\.9\\.0" README.md AGENTS.md` | 0 matches |
| CI version gate | CI lint step | Passes with 0 errors |

---

### R-11: Fan-Out Goroutine Leak on Shutdown

**Source:** Phase 4 T4-07; DEC-013
**Severity:** H | **Probability:** L | **Status:** 🟢 Mitigated

**Description:**
The multi-instance fan-out model (DEC-013) dispatches concurrent goroutines across Jira
instances. Without an explicit drain on shutdown, goroutines writing to closed channels
would panic or leak, leaving the process in an undefined state.

**Mitigation:**
- T4-07 (Phase 4): `Manager.Close(ctx)` uses a `sync.WaitGroup` to wait for all
  in-flight `FanOut` goroutines to complete before releasing the client map.
- The context deadline provides an upper bound on the drain wait.

**Task reference:** T4-07; [DEC-013](decisions.md#dec-013-fan-out-concurrency-model-for-multi-instance-operations); [DEC-014](decisions.md#dec-014-health-aware-routing-strategy-for-multi-instance-dispatch).

**Phase close status:**
- Phase 4: ✅ Mitigated and verified as Phase 4 exit criterion.
- Phase 5–6: ✅ Stable — no changes to fan-out or shutdown path.

#### Validation Gate V-R11

| Check | Command | Expected |
|-------|---------|----------|
| No goroutine leak on Close | `go test -race ./internal/jira/... -run TestManagerClose` | Pass; 0 race conditions |
| WaitGroup drain under context deadline | `go test ./internal/jira/... -run TestManagerCloseDrainTimeout` | Returns before deadline exceeded |

---

### R-12: Multi-Instance Partial Failure Propagation

**Source:** DEC-013; DEC-014; [`plan.md` §Partial Failures](plan.md#partial-failures)
**Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated

**Description:**
In multi-instance deployments, a single unhealthy Jira instance could cause all fan-out
operations to fail if partial failures are not properly isolated and reported.

**Mitigation:**
- DEC-014: Health-aware routing skips instances that fail health checks; requests routed
  only to healthy instances.
- Bulk and fan-out operations continue on individual instance failures and return
  aggregated results with per-instance error details.
- [`plan.md` §Partial Failures](plan.md#partial-failures): pagination resumes from last
  successful page; search returns partial results with error indication.

**Task reference:** [DEC-013](decisions.md#dec-013-fan-out-concurrency-model-for-multi-instance-operations); [DEC-014](decisions.md#dec-014-health-aware-routing-strategy-for-multi-instance-dispatch); Phase 3 Workstream E (v1.12.0).

**Phase close status:**
- Phase 3: ✅ Mitigated — fan-out and health routing shipped in v1.12.0.
- Phase 4–6: ✅ Stable — no regressions; carry-forward coverage baselines maintained.

#### Validation Gate V-R12

| Check | Command | Expected |
|-------|---------|----------|
| Unhealthy instance skipped | `go test ./internal/jira/... -run TestHealthAwareRouting` | Pass; failed instance excluded |
| Partial failure returns partial results | `go test ./internal/jira/... -run TestFanOutPartialFailure` | Returns results from healthy instances with error map |

---

## Phase Close Procedure

At the close of each phase, update every active risk entry:

1. Change **Status** to one of: 🟢 Mitigated / 🟡 Monitored / 🔵 Accepted / ⏸ Deferred.
2. Add a dated **Phase close status** note under the risk entry.
3. Snapshot this file to `docs/phases/phase-XX/risk-register.md` along with `tasks.md`
   and `validation.md`.
4. Carry forward any 🔴 Open or ⏸ Deferred risks as explicit tasks in the next phase's
   `tasks.md`.

---

## Maintenance Phase Review Cycle

**Cadence:** Quarterly (every 90 days from last phase close).

**Checklist:**

- [ ] Run all validation gates in this register; record results.
- [ ] Run `govulncheck ./...` — escalate any new CVEs immediately (R-04).
- [ ] Review Atlassian REST API deprecation notices (R-05).
- [ ] Check P95 tool call latency in production logs (R-07).
- [ ] Verify `internal/tools` and `internal/metrics` coverage debt status (R-09).
- [ ] Confirm no new version inconsistency has crept in (R-10).
- [ ] Update **Status** fields; bump version history below.

---

## Version History

| Version | Date | Summary |
|---------|------|---------|
| v1.0 | 2026-07-30 | Initial register created during Phase 6 gap remediation; all risks sourced from plan.md Risks & Tradeoffs and Phase 4–6 retrospective notes |
| v1.1 | 2026-08-07 | R-10 status updated to 🟢 Mitigated — VERSION file created (DEC-018), stale version refs fixed (T6A-01/T6A-08, v1.17.0); validation gate commands updated to reflect VERSION content |
| v1.2 | 2026-08-07 | Scope updated — Phase 6 Workstream B complete (v1.18.0): install.sh, install.ps1, scripts/build-release.sh released; all R-04/R-10 carry-forward gates hold at v1.18.0 |
| v1.3 | 2026-08-07 | R-10 validation gate updated — expected VERSION value updated to `1.18.1`; scope header updated to v1.18.1; patch release installer fixes carry-forward: all R-04/R-10 gates hold at v1.18.1 |
| v1.4 | 2026-08-07 | R-10 validation gate updated — expected VERSION value updated to `1.18.2`; scope header updated to v1.18.2; macOS Gatekeeper patch (ad-hoc signing in `scripts/build.sh`) carry-forward: all R-04/R-10 gates hold at v1.18.2 |
| v1.5 | 2026-08-07 | R-10 validation gate updated — expected VERSION value updated to `1.18.3`; scope header updated to v1.18.3; tarball PAX header suppression and codesign refresh patch (scripts/release.sh, install.sh) carry-forward: all R-04/R-10 gates hold at v1.18.3 |
| v1.6 | 2026-08-08 | R-10 validation gate updated — expected VERSION value updated to `1.18.4`; scope header updated to v1.18.4; cross-platform archive compatibility patch (scripts/release.sh COPYFILE_DISABLE=1, install.sh OS-aware GNU tar warning suppression) carry-forward: all R-04/R-10 gates hold at v1.18.4 |
| v1.7 | 2026-08-13 | R-10 validation gate updated — expected VERSION value updated to `1.18.5`; scope header updated to v1.18.5; Windows installer fix (scripts/release.sh `.exe` extension for Windows binary copy) carry-forward: all R-04/R-10 gates hold at v1.18.5 |

