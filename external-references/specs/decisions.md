# Jira MCP Server - Decision Register

This document records durable architectural, process, and scope decisions for the Jira MCP Server project.

It complements [`constitution.md`](docs/constitution.md), [`requirements.md`](docs/requirements.md), [`plan.md`](docs/plan.md), [`tasks.md`](docs/tasks.md), and [`validation.md`](docs/validation.md) by preserving the reasoning behind major choices.

---

## Purpose

Use this file to answer:

- Why was a specific technical approach chosen?
- What alternatives were considered?
- What tradeoffs were accepted?
- Which decisions are still active, superseded, or deferred?

This file is a living decision log for maintenance and future phase planning.

---

## Status Legend

- **Accepted** — Current decision in force
- **Superseded** — Replaced by a newer decision
- **Deferred** — Intentionally postponed
- **Proposed** — Candidate decision, not yet adopted

---

## Decision Template

Use this structure for new entries:

```markdown
## DEC-XXX: Short Title

- **Date:** YYYY-MM-DD
- **Status:** Accepted | Superseded | Deferred | Proposed
- **Scope:** Architecture | Security | Testing | Operations | Product | Process
- **Related Docs:** [`requirements.md`](requirements.md), [`plan.md`](plan.md)

### Context
What problem or constraint led to this decision?

### Decision
What was decided?

### Alternatives Considered
- Option A
- Option B

### Consequences
- Positive outcome
- Negative tradeoff

### Follow-up
What should be revisited later, if anything?
```

---

## Active Decisions

## DEC-001: Use MCP server architecture with Bob-compatible tool interfaces

- **Date:** 2026-01-15
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`requirements.md`](requirements.md), [`plan.md`](plan.md)

### Context
The project needed to expose Jira capabilities to AI agents through a structured, tool-based interface rather than a custom application protocol.

### Decision
Implement the system as an MCP server with Bob-compatible tool definitions and structured input schemas.

### Alternatives Considered
- Build a standalone CLI only
- Build a REST service first and adapt later
- Use ad hoc scripting integrations

### Consequences
- Strong alignment with AI-agent workflows
- Clear tool contracts and validation boundaries
- Requires strict stdout/stderr discipline for MCP protocol correctness

### Follow-up
Continue validating new tools against MCP compatibility and registration patterns.

**Implementation references:** T-01 (README), T-03 (context support), T-06 (structured logging), Phase 2 tool additions (T-23 through T-26), Phase 3 Workstreams A–E, Phase 5 Workstream A (T5A-01, T5C-03).

---

## DEC-002: Keep a layered architecture with downward-only dependencies

- **Date:** 2026-01-15
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`constitution.md`](constitution.md), [`plan.md`](plan.md)

### Context
The codebase needed to remain maintainable as tool count and infrastructure concerns grew.

### Decision
Use the layered structure documented in [`constitution.md`](constitution.md) and [`plan.md`](plan.md): entry points in `cmd/`, tool handlers in `internal/tools/`, Jira client logic in `internal/jira/`, and reusable infrastructure in other `internal/*` packages.

### Alternatives Considered
- Flat package structure
- Tool-specific vertical slices with duplicated infrastructure
- Embedding HTTP logic directly in tool handlers

### Consequences
- Better separation of concerns
- Easier testing and maintenance
- Requires discipline to avoid boundary violations

### Follow-up
Layer compliance verified through Phases 1–5. No boundary violations recorded.

**Implementation references:** T-06 (logging layer), T-07 (retry in jira/ layer), T-08 (rate limiter), T4-02 (`internal/jira` coverage), T4-03 (`internal/search` coverage), T4-04 (`internal/config` coverage), T4-05 (`internal/secrets` coverage), T4-06 (`internal/export` coverage).

---

## DEC-003: Prefer typed Jira client models with controlled dynamic field support

- **Date:** 2026-01-20
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`requirements.md`](requirements.md), [`plan.md`](plan.md), [`docs/phases/phase-01/notes.md`](phases/phase-01/notes.md)

### Context
Jira standard fields benefit from strong typing, but custom fields are dynamic and instance-specific.

### Decision
Use typed structs for standard Jira entities while preserving custom field flexibility through dynamic storage such as `Unknowns`.

### Alternatives Considered
- Fully dynamic `map[string]any` models everywhere
- Fully typed models with no custom field escape hatch

### Consequences
- Better developer ergonomics and safer code for common fields
- Continued compatibility with custom Jira deployments
- Some complexity remains around custom field handling

### Follow-up
Revisit if future features require richer custom field typing or schema discovery.

**Implementation references:** T-09 (custom field support), T-10 (field type handling); dynamic field path maintained across Phases 1–5 without change.

---

## DEC-004: Centralize reliability concerns in the Jira client layer

- **Date:** 2026-01-25
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`constitution.md`](constitution.md), [`plan.md`](plan.md)

### Context
Retry logic, rate limiting, timeouts, and response handling were needed across many tools.

### Decision
Implement retry behavior, rate limiting, timeout handling, and response parsing in the Jira client layer rather than duplicating them in tool handlers.

### Alternatives Considered
- Per-tool retry and rate-limit logic
- Middleware-like wrappers around each tool only

### Consequences
- Consistent behavior across tools
- Lower duplication
- Client layer becomes a critical reliability component that must remain well tested

### Follow-up
Phase 3 Workstream A (v1.9.0) optimised the client layer with JQL search cache (92% allocation reduction). Layer continues to centralise reliability behavior.

**Implementation references:** T-07 (retry logic), T-08 (rate limiter), T4-02 (`internal/jira` coverage), T4-07 (`Manager.Close` graceful drain).

---

## DEC-005: Use structured logging and metrics as first-class operational features

- **Date:** 2026-02-01
- **Status:** Accepted
- **Scope:** Operations
- **Related Docs:** [`constitution.md`](constitution.md), [`validation.md`](validation.md)

### Context
The server is intended for production and CI/CD usage, where observability is required for debugging and operational confidence.

### Decision
Adopt structured logging and Prometheus-compatible metrics as core platform capabilities rather than optional afterthoughts.

### Alternatives Considered
- Minimal plain-text logging only
- External wrappers for metrics instead of native support

### Consequences
- Better production visibility
- Easier troubleshooting and alerting
- Requires ongoing discipline around safe logging and metric maintenance

### Follow-up
Phase 3 Workstream A delivered metrics pipeline (v1.9.0). Phase 4 `internal/metrics` coverage is at 75.5% — tracked as coverage debt (see DEC-020).

**Implementation references:** T-06 (structured logging), T-11 (Prometheus metrics), T4-01 (lint CI gate), T6A-15 (constitution.md coverage threshold alignment).

---

## DEC-006: Support enterprise secrets providers in addition to environment variables

- **Date:** 2026-02-10
- **Status:** Accepted
- **Scope:** Security
- **Related Docs:** [`requirements.md`](requirements.md), [`plan.md`](plan.md), [`constitution.md`](constitution.md)

### Context
Production deployments require stronger credential handling than plain environment variables alone.

### Decision
Support AWS Secrets Manager, HashiCorp Vault, and Azure Key Vault in addition to environment-based configuration.

### Alternatives Considered
- Environment variables only
- Single-provider secrets integration

### Consequences
- Better enterprise deployment support
- More configuration complexity and testing surface
- Stronger alignment with security requirements

### Follow-up
Keep provider support documented and validated as dependencies evolve. Providers tested in T4-05 coverage remediation.

**Implementation references:** T-19 (secrets provider integration), T-20 (Vault provider), T-21 (AWS Secrets Manager), T-22 (Azure Key Vault), T4-05 (`internal/secrets` coverage remediation ≥ 80%).

---

## DEC-007: Use frozen phase snapshots plus living root documents

- **Date:** 2026-03-30
- **Status:** Accepted
- **Scope:** Process
- **Related Docs:** [`docs/phases/README.md`](phases/README.md), [`tasks.md`](tasks.md), [`validation.md`](validation.md)

### Context
The project needed both current operational documents and an auditable history of what each completed phase actually contained.

### Decision
Maintain living root documents for current state and frozen snapshots under [`docs/phases/`](phases/) for completed phases.

### Alternatives Considered
- Keep only current root docs
- Keep only per-phase docs with no living summary
- Use git history alone as the audit trail

### Consequences
- Better traceability across phases
- Easier onboarding and review
- Requires discipline to snapshot and rotate artifacts consistently

### Follow-up
Pattern applied at close of Phases 3, 4, and 5. Phase 6 snapshot (T6-09) will apply it again. See `docs/phases/README.md` for rotation policy.

**Implementation references:** T4-08 (Phase 4 snapshot), T5-08 (Phase 5 snapshot), T6-09 (Phase 6 snapshot — pending), T6A-10 (spec-index.md Phases 4–6 entries).

---

## DEC-008: Use modular search components for advanced search capabilities

- **Date:** 2026-04-01
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`plan.md`](plan.md), [`docs/phases/phase-02/notes.md`](phases/phase-02/notes.md)

### Context
Phase 2 introduced multiple related search capabilities with different behaviors and performance characteristics.

### Decision
Implement advanced search as separate focused modules for full-text search, fuzzy matching, templates, analytics, saved searches, smart filters, and subscriptions.

### Alternatives Considered
- Single monolithic search package file
- Tool-by-tool duplicated search logic

### Consequences
- Better modularity and testability
- Easier future extension
- More moving parts to coordinate

### Follow-up
Phase 3 Workstream A (v1.9.0) introduced JQL search cache without disrupting module boundaries. Modularity preserved. DEC-012 (dedicated indexing) remains deferred.

**Implementation references:** T-23 (advanced search filters), T-24 (full-text search), T-25 (export & reporting), T-26 (saved searches), T4-03 (`internal/search` coverage ≥ 80%).

---

## DEC-009: Use simple persistent JSON storage for saved search features

- **Date:** 2026-04-20
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`plan.md`](plan.md), [`docs/phases/phase-02/notes.md`](phases/phase-02/notes.md)

### Context
Saved searches, templates, folders, and subscriptions required persistence, but current scale did not justify a database dependency.

### Decision
Use JSON-file-backed storage with atomic writes and locking rather than introducing a database.

### Alternatives Considered
- SQLite or embedded database
- External database dependency
- In-memory only storage

### Consequences
- Simpler deployment and backup model
- Lower operational overhead
- Potential future scalability limits at larger volumes

### Follow-up
Phase 3 multi-instance coordination (Workstream D, v1.11.0) did not require a storage model change. JSON-file persistence remains sufficient at current scale.

**Implementation references:** T-26 (saved searches initial persistence), Phase 3 Workstream D multi-instance storage (v1.11.0), T4-03 (`internal/search` coverage).

---

## DEC-010: Keep Phase 3 as explicit planning work before new implementation begins

- **Date:** 2026-06-01
- **Status:** Superseded
- **Scope:** Process
- **Related Docs:** [`plan.md`](plan.md), [`tasks.md`](tasks.md), [`docs/phases/phase-03/plan.md`](phases/phase-03/plan.md)

### Context
The codebase is currently stable and in maintenance mode, with future work grouped under Phase 3 candidates rather than active implementation.

### Decision
Represent Phase 3 as explicit planning documentation first, rather than mixing future ideas directly into active task execution artifacts.

### Alternatives Considered
- Start Phase 3 implementation directly from backlog bullets
- Keep all future planning only inside [`plan.md`](plan.md)

### Consequences
- Clearer separation between roadmap intent and executable phase planning
- Better readiness for future spec-driven work
- Requires maintaining a dedicated next-phase planning artifact

### Follow-up
Superseded — Phase 3 is complete (all workstreams A–E, v1.9.0–v1.12.0). Planning artifact preserved in `docs/phases/phase-03/plan.md`.

**Implementation references:** See `docs/phases/phase-03/` snapshot. Superseded by DEC-013 and DEC-014 (multi-instance architecture decisions introduced in Phase 4 planning).

---

---

## DEC-013: Fan-out concurrency model for multi-instance operations

- **Date:** 2026-07-01
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`plan.md`](plan.md), [`docs/tasks.md`](tasks.md)

### Context
The multi-instance layer needs to dispatch the same operation to several Jira instances simultaneously and collect all results before returning. A naive sequential approach would multiply latency linearly with instance count.

### Decision
Use a one-goroutine-per-instance fan-out with a buffered result channel and partial-failure semantics: each goroutine sends its result (success or typed error) to a shared channel; the aggregator collects all results and returns them together, clearly indicating which instances succeeded and which failed, without aborting on first error.

### Alternatives Considered
- **Sequential dispatch** — simplest implementation; latency scales linearly with instance count; unacceptable for p99 when many instances are active.
- **Fixed worker pool** — bounds goroutine count but introduces a queue delay that is unnecessary when instance count is modest and bounded.

### Consequences
- Fan-out latency equals the slowest single instance rather than the sum of all instances.
- Partial failures are surfaced to callers rather than silently dropped or causing a total abort.
- Goroutine count scales with instance count; acceptable given that instance count is operator-controlled and small.

### Follow-up
If instance counts grow beyond ~20, revisit with a bounded worker pool or context-deadline-based early exit.

**Implementation references:** T4-01 (decisions.md backfill that introduced this entry), Phase 3 Workstream D multi-instance fan-out (v1.11.0).

---

## DEC-014: Health-aware routing strategy for multi-instance dispatch

- **Date:** 2026-07-01
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`plan.md`](plan.md), [`docs/tasks.md`](tasks.md)

### Context
When routing a single-target operation (e.g., a create or update) to one of several available instances, the router must avoid sending traffic to unhealthy instances while distributing load reasonably across healthy ones.

### Decision
Filter the candidate set to healthy instances using `HealthyInstances()` before any routing decision, then select among the survivors using a round-robin cursor. The cursor is an atomic integer incremented on each selection and wrapped modulo the healthy-instance count.

### Alternatives Considered
- **Random selection** — no state required, but statistical clustering is possible under low instance counts; provides no fairness guarantee.
- **Weighted round-robin** — allows capacity-differentiated routing but requires maintaining and updating per-instance weight metadata; not justified at current scale.
- **Sticky-session routing** — ties a caller identity to a specific instance; adds statefulness and complicates failover recovery.

### Consequences
- Unhealthy instances receive zero traffic automatically, improving reliability.
- Round-robin provides predictable, even load distribution across healthy instances.
- If all instances are unhealthy the router returns an error immediately rather than falling back to an unhealthy instance.

### Follow-up
Monitor routing distribution in production metrics; consider weighted round-robin if instance capacities become heterogeneous.

**Implementation references:** T4-01 (decisions.md backfill that introduced this entry), Phase 3 Workstream D health-aware router (v1.11.0).

---

## DEC-015: Per-type cache TTL policy

- **Date:** 2026-07-28
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`constitution.md`](constitution.md), [`plan.md`](plan.md)

### Context
The cache was originally implemented with a flat TTL for all entity types. Different Jira entities have very different update frequencies: user profiles change rarely, project metadata changes occasionally, and issue data changes frequently.

### Decision
Adopt differentiated TTLs by entity type: Users 30 minutes, Projects 15 minutes, Issues 5 minutes.

### Alternatives Considered
- Flat TTL for all types (simpler but wasteful for users, stale for issues)
- No caching (too slow for repeated tool calls)

### Consequences
- Better cache efficiency for high-frequency reads
- Slightly more complex TTL configuration
- Must be documented in constitution.md Module Boundaries section

### Follow-up
Monitor hit rates per entity type in production; adjust TTLs if data suggests different values.

**Implementation references:** T6A-12 (decisions.md DEC-015 entry created as part of Phase 6 spec hygiene — G-05), Phase 5 Workstream A cache TTL work (v1.14.0).

---

## DEC-016: Use Jaccard similarity for duplicate issue detection

- **Date:** 2026-07-29
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`plan.md`](plan.md), [`docs/phases/phase-05/tasks.md`](phases/phase-05/tasks.md)

### Context
`jira_find_similar_issues` (Phase 5 Workstream B) needed a similarity algorithm that works without an external ML service and runs entirely in-process.

### Decision
Use Jaccard similarity over token sets (shared tokens / union of tokens) for measuring issue similarity, leveraging the existing `FuzzyMatcher` infrastructure.

### Alternatives Considered
- TF-IDF cosine similarity — more accurate but requires index maintenance
- Levenshtein edit distance — good for short strings, poor for long issue descriptions
- External embedding model — high accuracy but introduces a network dependency

### Consequences
- Simple, deterministic, no external dependencies
- Less accurate than TF-IDF for long descriptions with repeated common words
- TF-IDF upgrade path is available if accuracy requirements increase

### Follow-up
If similarity recall is insufficient in production, consider a TF-IDF upgrade as a follow-on task.

**Implementation references:** T5B-01 (`jira_find_similar_issues` tool, v1.15.0), T6A-12 (decisions.md DEC-016 entry created as Phase 6 spec hygiene — G-05).

---

## DEC-017: Use resolutiondate field approximation for resolution time metrics

- **Date:** 2026-07-29
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`plan.md`](plan.md), [`docs/phases/phase-05/tasks.md`](phases/phase-05/tasks.md)

### Context
`jira_error_pattern_report` needs resolution timestamps. Jira's `resolutiondate` field is only populated when a resolution is explicitly set; issues resolved by status transition without setting resolution leave `resolutiondate` null.

### Decision
Use `resolutiondate` as the primary resolution timestamp and fall back to `updated` for issues in a resolved status with null `resolutiondate`.

### Alternatives Considered
- Changelog scanning for status transitions — accurate but expensive (extra API call per issue)
- Exclude issues with null resolutiondate — creates systematic under-count

### Consequences
- Simpler and faster; no extra API calls
- Small under-count for issues resolved without explicit resolution field
- Limitation is documented in tool output

### Follow-up
If accuracy requirements increase, add optional changelog scanning as a parameter.

**Implementation references:** T5C-02 (`jira_error_pattern_report` tool, v1.16.0), T6A-12 (decisions.md DEC-017 entry created as Phase 6 spec hygiene — G-05).

---

## DEC-018: Use VERSION file as single version source of truth

- **Date:** 2026-07-30
- **Status:** Accepted
- **Scope:** Process
- **Related Docs:** [`plan.md`](plan.md), [`tasks.md`](tasks.md)

### Context
Four conflicting version sources existed: README.md, AGENTS.md, main.go hardcode, and git tags. Each phase required manual updates to multiple files, causing drift.

### Decision
Create a `VERSION` file at the repo root containing the current version string. The build process reads this file (or uses `git describe`) to inject the version into the binary. CI validates that all version references match the git tag.

### Alternatives Considered
- `git describe` only — accurate but requires git at build time; complicates reproducible builds
- `go.mod` module version — not idiomatic for Go binaries; requires tooling changes
- Keep hardcoded version in main.go — status quo; confirmed source of drift

### Consequences
- Single authoritative source eliminates drift
- Requires CI enforcement to prevent regression
- Build process must be updated to read VERSION file

### Follow-up
CI enforcement: T6A-08 (establish VERSION file + CI validation step). Manual fixes: T6A-01 (fix existing version refs in README, AGENTS.md, main.go).

**Implementation references:** T6A-01 (fix version references — Phase 6), T6A-08 (VERSION file + CI gate — Phase 6), T6A-12 (decisions.md DEC-018 entry created as Phase 6 spec hygiene — G-05).

---

## Deferred Decisions

## DEC-011: Add webhook-based real-time updates

- **Date:** 2026-03-30
- **Status:** Superseded
- **Scope:** Product
- **Related Docs:** [`requirements.md`](requirements.md), [`plan.md`](plan.md), [`docs/phases/phase-01/notes.md`](phases/phase-01/notes.md)

### Context
Real-time updates were considered valuable but were outside the implemented scope of the current production-ready system.

### Decision
Defer webhook receiver and event-streaming capabilities to a future phase.

### Alternatives Considered
- Implement webhook support in Phase 1
- Implement partial webhook support only for subscriptions

### Consequences
- Simpler current architecture
- Poll-based workflows remain necessary
- Real-time features remain a Phase 3 candidate

### Follow-up
Superseded — Phase 3 Workstream C (v1.10.0) delivered webhook receiver, MemoryBus, and SSE stream. See SPEC-015.

**Implementation references:** Phase 3 Workstream C (v1.10.0) — `internal/webhook/`, `internal/events/`, SSE endpoint in `cmd/jira-mcp/main.go`; SPEC-015 in `docs/spec-index.md`.

---

## DEC-012: Introduce dedicated search indexing beyond Jira-native search

- **Date:** 2026-05-12
- **Status:** Deferred
- **Scope:** Architecture
- **Related Docs:** [`plan.md`](plan.md), [`docs/phases/phase-02/notes.md`](phases/phase-02/notes.md)

### Context
Advanced search performance is currently acceptable, but future scale may justify a dedicated index.

### Decision
Defer dedicated indexing until performance evidence shows Jira-native search and current caching are insufficient.

### Alternatives Considered
- Build a dedicated index during Phase 2
- Add a partial index only for saved searches

### Consequences
- Lower current complexity
- Fewer synchronization concerns
- Potential future performance ceiling

### Follow-up
Phase 3 Workstream A (v1.9.0) delivered JQL search cache and reduced search allocation by 92%. Performance evidence now exists. Dedicated indexing remains deferred — re-evaluate if search volume grows materially beyond current usage patterns.

**Implementation references:** Phase 3 Workstream A search cache (v1.9.0); T4-03 (`internal/search` coverage ≥ 80%); no further indexing work planned.

---

## DEC-019: Defer `jira-mcp update` self-update command (T6B-05)

- **Date:** 2026-07-30
- **Status:** Deferred
- **Scope:** Product
- **Related Docs:** [`plan.md`](plan.md), [`tasks.md`](tasks.md)

### Context
T6B-05 proposed embedding a `jira-mcp update` command using the `go-selfupdate` library for seamless binary self-updates. A dependency evaluation was conducted before adopting this library.

### Decision
Defer T6B-05. The `go-selfupdate` library evaluation showed: MIT license (compatible), actively maintained, no known CVEs at evaluation date (2026-07-30). However, cross-platform binary replacement (especially Windows in-use binary) introduces non-trivial edge cases. The install scripts (T6B-01, T6B-02) cover the update scenario sufficiently for Phase 6. Self-update is deferred to Phase 7.

### Alternatives Considered
- Implement in Phase 6 using go-selfupdate — risk: Windows binary-in-use replacement complexity
- Implement in Phase 6 with manual download logic — risk: duplicates install script maintenance
- Defer entirely — chosen; install scripts are sufficient for near-term needs

### Consequences
- Users update by re-running install.sh or install.ps1 — slightly more friction than self-update
- No new dependency added in Phase 6
- Self-update can be adopted in a future maintenance cycle once Windows binary-replacement edge cases are resolved

### Follow-up
Deferred — no planned phase for self-update. Re-evaluate when Windows binary-replacement edge cases are better understood via install script telemetry (T6B-01, T6B-02). See "Decisions Not Yet Implemented" section below.

**Implementation references:** T6B-01 (install.sh — Phase 6), T6B-02 (install.ps1 — Phase 6), T6A-16 (deferral decision record — Phase 6 spec hygiene G-09). T6B-05 marked optional/deferred.

---

## DEC-020: Defer internal/tools and internal/metrics coverage remediation to maintenance backlog

- **Date:** 2026-07-30
- **Status:** Deferred — maintenance backlog (no planned phase)
- **Scope:** Testing
- **Related Docs:** [`constitution.md`](constitution.md), [`validation.md`](validation.md), [`tasks.md`](tasks.md)

### Context
Phase 4 cleared coverage gates for 5 packages. Two packages remain below 80%: `internal/tools` (~16.6%) and `internal/metrics` (75.5%).

Phase 6 is the final planned phase. No Phase 7 is currently planned. Coverage remediation is deferred to the **maintenance backlog** rather than a numbered phase.

### Decision
Defer coverage remediation for both packages to the maintenance backlog. No future planned feature work targeting `internal/tools` or `internal/metrics` may begin until both packages reach 80% coverage. This gate applies regardless of which future phase or maintenance cycle introduces the feature.

**Blocking gate:** Any future unplanned feature work touching `internal/tools` or `internal/metrics` is blocked until:
1. `internal/tools` reaches ≥ 80% statement coverage.
2. `internal/metrics` reaches ≥ 80% statement coverage.

**Root causes:**
- `internal/tools`: MCP server context barrier — tool handlers require a live `mcp.Server` context that is expensive to mock; the extract-helpers pattern is the remediation path.
- `internal/metrics`: Edge-case metric paths (error counters, histogram buckets) are untested; 10–15 targeted test cases will close the gap.

**Mitigation strategies (to be executed before any future feature work in these packages):**
- `internal/tools`: Extract pure business-logic helpers out of tool handlers into separately testable functions; test those helpers in isolation without a live `mcp.Server`.
- `internal/metrics`: Add 10–15 targeted test cases covering error counter increments, histogram bucket boundaries, and label cardinality edge cases.

### Alternatives Considered
- Remediate in Phase 6 — would delay documentation and install-script deliverables by 1–2 weeks
- Lower the threshold for these two packages permanently — rejected; undermines the 80% gate

### Consequences
- Coverage debt is formally tracked and blocked from accumulating further
- Future feature work in `internal/tools` and `internal/metrics` is explicitly gated on clearing 80% coverage — enforced at PR review and CI
- No phase number is attached; the gate applies perpetually until resolved
- Deferred notes retained in constitution.md coverage table

### Follow-up (maintenance backlog, no phase assignment)
- **tools-coverage**: Extract pure business-logic helpers from tool handlers and test them independently (previously T7-01).
- **metrics-coverage**: Add 10–15 targeted test cases covering error paths in `internal/metrics` (previously T7-02).

**Implementation references:** T4-02 through T4-06 (Phase 4 coverage remediation for other packages), T6A-17 (formal coverage debt tracking — Phase 6 spec hygiene G-01), T6A-15 (constitution.md coverage threshold alignment).

---

## Decisions Not Yet Implemented

This section tracks accepted or deferred decisions where implementation has not yet been completed. It serves as a forward-looking backlog for future maintenance phases.

---

### DEC-019: `jira-mcp update` self-update command — Implementation pending

- **Status:** Deferred
- **Blocking gate:** None (install scripts T6B-01/T6B-02 cover the update path for Phase 6)
- **Re-evaluate when:** Install script telemetry reveals Windows binary-replacement failures, or user demand justifies the added complexity.
- **Prerequisites before implementation:**
  1. T6B-01 and T6B-02 must be complete and tested cross-platform.
  2. Evaluate Windows in-use binary replacement behavior from install script results.
  3. Confirm `go-selfupdate` MIT license remains valid at implementation date.
- **Estimated effort:** 2–3 days (implementation + cross-platform test matrix).
- **Decision record:** [DEC-019](#dec-019-defer-jira-mcp-update-self-update-command-t6b-05)

---

### DEC-020: `internal/tools` and `internal/metrics` coverage debt — Remediation pending

- **Status:** Deferred (coverage gate blocking new features in these packages)
- **Packages affected:**
  - `internal/tools` — ~16.6% coverage. Root cause: MCP server context barrier; tool handlers require a live `mcp.Server` context that is expensive to mock.
  - `internal/metrics` — 75.5% coverage. Root cause: edge-case metric paths (error counters, histogram buckets) are untested.
- **Blocking gate:** No new feature work in `internal/tools` or `internal/metrics` until both packages reach ≥ 80% coverage. This gate is enforced in [`constitution.md`](constitution.md).
- **Remediation path:**
  - `internal/tools`: Extract pure business-logic helpers from tool handlers and test them independently (extract-helpers pattern). Estimated 10–15 new test cases.
  - `internal/metrics`: Add 10–15 targeted test cases covering error counters and histogram bucket edge paths.
- **Estimated effort:** 3–5 days total across both packages.
- **No phase assigned.** Remediation is a maintenance obligation — address before any new feature work touches these packages.
- **Decision record:** [DEC-020](#dec-020-defer-internaltools-and-internalmetrics-coverage-remediation-to-maintenance-backlog)
- **Related tasks:** T6A-17 (formal coverage debt tracking), T6A-15 (constitution.md coverage threshold alignment).

---

## How to Maintain This File

Add a new decision when any of the following occurs:

- A new architectural pattern is adopted
- A major tradeoff is accepted
- A planned capability is explicitly deferred
- A process rule is introduced for future phases
- A previous decision is replaced or narrowed

When a decision changes:
- Keep the original entry
- Mark it **Superseded**
- Add a new entry referencing the replacement

---

## Version History

- **v1.0** (2026-06-01): Initial decision register added for maintenance-phase spec traceability
- **v1.1** (2026-07-30): Added DEC-015 (cache TTL policy), DEC-016 (Jaccard similarity), DEC-017 (resolutiondate approximation), DEC-018 (VERSION file SoT), DEC-019 (T6B-05 self-update deferral), DEC-020 (coverage debt deferral); marked DEC-010 and DEC-011 Superseded; updated DEC-012 Follow-up with Phase 3 evidence
- **v1.2** (2026-07-30): Updated DEC-020 — removed Phase 7 references (no Phase 7 currently planned); reframed deferral as maintenance backlog; added perpetual blocking gate and explicit mitigation strategies for tools and metrics packages
- **v1.3** (2026-08-07): v1.17.0 delivery — DEC-018 implemented (VERSION file created, T6A-08 complete); DEC-015 carry-forward confirmed stable; all decisions DEC-015 through DEC-018 verified as implemented in v1.17.0 release artifacts
- **v1.4** (2026-08-07): v1.18.0 delivery — Phase 6 Workstream B complete; DEC-019 (self-update) remains deferred; DEC-020 (coverage debt) remains deferred to maintenance backlog; no new decisions required for install/build script delivery
- **v1.5** (2026-08-07): v1.18.1 patch delivery — installer script fixes (GHE_TOKEN, SAML redirect, tmp_dir, binary naming, HTML redirect, raw URL corrections); no new decisions required; DEC-019 and DEC-020 remain deferred; all prior decisions stable
- **v1.6** (2026-08-07): v1.18.2 patch delivery — macOS Gatekeeper fix (ad-hoc code signing for Darwin binaries); no new decisions required; DEC-019 and DEC-020 remain deferred; all prior decisions stable
- **v1.7** (2026-08-07): v1.18.3 patch delivery — tarball PAX header suppression (scripts/release.sh `COPYFILE_DISABLE=1`) and codesign refresh in install.sh (xattr -c + local ad-hoc signing); no new decisions required; DEC-019 and DEC-020 remain deferred; all prior decisions stable
- **v1.8** (2026-08-08): v1.18.4 patch delivery — cross-platform archive compatibility (scripts/release.sh `COPYFILE_DISABLE=1` PAX header suppression, install.sh OS-aware GNU tar `--warning=no-unknown-keyword` on Linux); no new decisions required; DEC-019 and DEC-020 remain deferred; all prior decisions stable
- **v1.9** (2026-08-13): v1.18.5 patch delivery — Windows installer fix (scripts/release.sh `.exe` extension appended to plain-name binary copy for Windows targets); no new decisions required; DEC-019 and DEC-020 remain deferred; all prior decisions stable
