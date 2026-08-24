# Jira MCP Server - Specification Index

This document is the top-level index of implemented and planned capability areas for the Jira MCP Server.

It is not a replacement for detailed requirements or phase plans. Instead, it provides a durable map between:

- project goals in [`requirements.md`](requirements.md)
- roadmap direction in [`plan.md`](plan.md)
- current execution state in [`tasks.md`](tasks.md)
- validation expectations in [`validation.md`](validation.md)
- historical execution snapshots in [`docs/phases/`](phases/)

---

## Purpose

Use this file to quickly answer:

- What capability areas exist today?
- Which phase introduced them?
- Are they implemented, maintained, or only planned?
- Which documents define and validate them?

This file is especially useful now that the project has completed multiple phases and is in maintenance / Phase 6 complete (v1.18.2).

---

## Status Legend

- **Implemented** — Delivered and part of the current codebase
- **Maintained** — Implemented and currently in operational maintenance
- **Planned** — Identified for future phase work
- **Deferred** — Explicitly postponed pending future prioritization

---

## Capability Index

| ID | Capability Area | Status | Introduced In | Primary Docs |
|----|-----------------|--------|---------------|--------------|
| SPEC-001 | MCP server foundation and tool registration | Maintained | Phase 1 | [`requirements.md`](requirements.md), [`plan.md`](plan.md), [`validation.md`](validation.md) |
| SPEC-002 | Jira Platform operations | Maintained | Phase 1 | [`requirements.md`](requirements.md), [`plan.md`](plan.md), [`docs/phases/phase-01/tasks.md`](phases/phase-01/tasks.md) |
| SPEC-003 | Jira Service Management operations | Maintained | Phase 1 | [`requirements.md`](requirements.md), [`plan.md`](plan.md), [`docs/phases/phase-01/tasks.md`](phases/phase-01/tasks.md) |
| SPEC-004 | Reliability: retries, rate limiting, timeouts | Maintained | Phase 1 | [`constitution.md`](constitution.md), [`plan.md`](plan.md), [`validation.md`](validation.md) |
| SPEC-005 | Observability: structured logging, metrics, health checks | Maintained | Phase 1 | [`constitution.md`](constitution.md), [`plan.md`](plan.md), [`validation.md`](validation.md) |
| SPEC-006 | Configuration and secrets management | Maintained | Phase 1 | [`requirements.md`](requirements.md), [`plan.md`](plan.md), [`docs/phases/phase-01/validation.md`](phases/phase-01/validation.md) |
| SPEC-007 | Caching and performance safeguards | Maintained | Phase 1 | [`plan.md`](plan.md), [`validation.md`](validation.md), [`docs/phases/phase-01/notes.md`](phases/phase-01/notes.md) |
| SPEC-008 | Advanced structured search and query building | Maintained | Phase 2 | [`requirements.md`](requirements.md), [`plan.md`](plan.md), [`docs/phases/phase-02/tasks.md`](phases/phase-02/tasks.md) |
| SPEC-009 | Full-text and fuzzy search | Maintained | Phase 2 | [`requirements.md`](requirements.md), [`plan.md`](plan.md), [`docs/phases/phase-02/validation.md`](phases/phase-02/validation.md) |
| SPEC-010 | Export and reporting | Maintained | Phase 2 | [`requirements.md`](requirements.md), [`plan.md`](plan.md), [`docs/phases/phase-02/tasks.md`](phases/phase-02/tasks.md) |
| SPEC-011 | Saved searches, templates, folders, and subscriptions | Maintained | Phase 2 | [`requirements.md`](requirements.md), [`plan.md`](plan.md), [`docs/phases/phase-02/tasks.md`](phases/phase-02/tasks.md) |
| SPEC-012 | Search analytics and suggestions | Maintained | Phase 2 | [`requirements.md`](requirements.md), [`plan.md`](plan.md), [`docs/phases/phase-02/notes.md`](phases/phase-02/notes.md) |
| SPEC-013 | Phase 3 performance optimization | Implemented | Phase 3 | [`plan.md`](plan.md), [`docs/phases/phase-03/plan.md`](phases/phase-03/plan.md), [`docs/phases/phase-03/tasks-workstream-a.md`](phases/phase-03/tasks-workstream-a.md) |
| SPEC-014 | Phase 3 advanced analytics | Implemented | Phase 3 | [`plan.md`](plan.md), [`docs/phases/phase-03/plan.md`](phases/phase-03/plan.md), [`docs/phases/phase-03/tasks-workstream-b.md`](phases/phase-03/tasks-workstream-b.md) |
| SPEC-015 | Phase 3 real-time features and webhooks | Implemented | Phase 3 | [`plan.md`](plan.md), [`docs/phases/phase-03/plan.md`](phases/phase-03/plan.md), [`docs/phases/phase-03/tasks-workstream-c.md`](phases/phase-03/tasks-workstream-c.md) |
| SPEC-016 | Phase 3 AI-assisted enhancements | Implemented | Phase 3 | [`plan.md`](plan.md), [`docs/phases/phase-03/plan.md`](phases/phase-03/plan.md), [`docs/phases/phase-03/tasks-workstream-d.md`](phases/phase-03/tasks-workstream-d.md) |
| SPEC-017 | Phase 3 multi-instance support | Implemented | Phase 3 | [`plan.md`](plan.md), [`docs/phases/phase-03/plan.md`](phases/phase-03/plan.md), [`docs/phases/phase-03/tasks-workstream-e.md`](phases/phase-03/tasks-workstream-e.md) |
| SPEC-018 | Phase 4 technical debt & coverage remediation | Implemented | Phase 4 | [`plan.md`](plan.md), [`docs/phases/phase-04/tasks.md`](phases/phase-04/tasks.md) |
| SPEC-019 | Phase 5 support engineer experience | Implemented | Phase 5 | [`plan.md`](plan.md), [`docs/phases/phase-05/tasks.md`](phases/phase-05/tasks.md) |
| SPEC-020 | Phase 6 documentation restructure & build automation | Implemented (WS-A) | Phase 6 | [`plan.md`](plan.md), [`tasks.md`](tasks.md), [`validation.md`](validation.md) |
| SPEC-021 | Phase 6 install/update scripts & release automation | Implemented | Phase 6 | [`plan.md`](plan.md), [`tasks.md`](tasks.md), [`validation.md`](validation.md) |

---

## Detailed Capability Notes

## SPEC-001: MCP server foundation and tool registration

- **Status:** Maintained
- **Summary:** Core MCP server behavior, tool registration, protocol-safe execution model, and Bob compatibility.
- **Current State:** Implemented and production-ready.
- **Validation Sources:** [`validation.md`](validation.md), [`docs/phases/phase-01/validation.md`](phases/phase-01/validation.md)

---

## SPEC-002: Jira Platform operations

- **Status:** Maintained
- **Summary:** Core Jira issue, project, user, comment, watcher, transition, sprint, and notification operations.
- **Current State:** Implemented as part of the stable production surface.
- **Validation Sources:** [`validation.md`](validation.md), [`docs/phases/phase-01/validation.md`](phases/phase-01/validation.md)

---

## SPEC-003: Jira Service Management operations

- **Status:** Maintained
- **Summary:** Customer request, queue, approval, participant, comment, and SLA operations.
- **Current State:** Implemented and maintained.
- **Validation Sources:** [`validation.md`](validation.md), [`docs/phases/phase-01/validation.md`](phases/phase-01/validation.md)

---

## SPEC-004: Reliability: retries, rate limiting, timeouts

- **Status:** Maintained
- **Summary:** Shared client-layer resilience behavior for transient failures and operational stability.
- **Current State:** Implemented and part of the production baseline.
- **Validation Sources:** [`validation.md`](validation.md), [`constitution.md`](constitution.md)

---

## SPEC-005: Observability: structured logging, metrics, health checks

- **Status:** Maintained
- **Summary:** Operational visibility through logs, metrics, and health endpoints.
- **Current State:** Implemented and required for production usage.
- **Validation Sources:** [`validation.md`](validation.md), [`docs/phases/phase-01/validation.md`](phases/phase-01/validation.md)

---

## SPEC-006: Configuration and secrets management

- **Status:** Maintained
- **Summary:** Configuration loading, validation, and secure credential sourcing.
- **Current State:** Implemented with environment and secrets-provider support.
- **Validation Sources:** [`validation.md`](validation.md), [`docs/phases/phase-01/validation.md`](phases/phase-01/validation.md)

---

## SPEC-007: Caching and performance safeguards

- **Status:** Maintained
- **Summary:** LRU caching, response-size limits, and operational safeguards for stable performance.
- **Current State:** Implemented and monitored.
- **Validation Sources:** [`validation.md`](validation.md), [`docs/phases/phase-01/notes.md`](phases/phase-01/notes.md)

---

## SPEC-008: Advanced structured search and query building

- **Status:** Maintained
- **Summary:** Structured filters, query builder support, grouping, sorting, and search templates.
- **Current State:** Implemented and stable.
- **Validation Sources:** [`validation.md`](validation.md), [`docs/phases/phase-02/validation.md`](phases/phase-02/validation.md)

---

## SPEC-009: Full-text and fuzzy search

- **Status:** Maintained
- **Summary:** Search across issue text with typo tolerance, relevance scoring, and highlighting support.
- **Current State:** Implemented and validated.
- **Validation Sources:** [`validation.md`](validation.md), [`docs/phases/phase-02/validation.md`](phases/phase-02/validation.md)

---

## SPEC-010: Export and reporting

- **Status:** Maintained
- **Summary:** CSV, JSON, and Excel-compatible export plus analytical report generation.
- **Current State:** Implemented and maintained.
- **Validation Sources:** [`validation.md`](validation.md), [`docs/phases/phase-02/validation.md`](phases/phase-02/validation.md)

---

## SPEC-011: Saved searches, templates, folders, and subscriptions

- **Status:** Maintained
- **Summary:** Persistent search reuse and organization features.
- **Current State:** Implemented with JSON-backed persistence and operational safeguards.
- **⚠️ Conditional Availability:** These tools are only registered when `cfg.SearchStorage.Enabled` is `true` AND `storage.NewSearchStorage()` succeeds. In deployments where storage is disabled, saved-search tools will be absent from the tool list at runtime.
- **Validation Sources:** [`validation.md`](validation.md), [`docs/phases/phase-02/validation.md`](phases/phase-02/validation.md)

---

## SPEC-012: Search analytics and suggestions

- **Status:** Maintained
- **Summary:** Search metrics, usage insights, and suggestion support for better discoverability.
- **Current State:** Implemented and available.
- **Validation Sources:** [`docs/phases/phase-02/notes.md`](phases/phase-02/notes.md), [`validation.md`](validation.md)

---

## SPEC-013: Phase 3 performance optimization

- **Status:** Implemented
- **Summary:** Streaming export, JQL search cache, full-text search allocation −92%, HTTP transport validation, 5 new Prometheus metric families.
- **Current State:** Delivered in Workstream A (v1.9.0). Stable.
- **Execution Snapshot:** [`docs/phases/phase-03/tasks-workstream-a.md`](phases/phase-03/tasks-workstream-a.md)

---

## SPEC-014: Phase 3 advanced analytics

- **Status:** Implemented
- **Summary:** Trend analysis, burndown/velocity, custom metrics, dashboard generation, anomaly detection, 6 analytics MCP tools, 3 Prometheus metric families.
- **Current State:** Delivered in Workstream B (v1.9.0). Stable.
- **Execution Snapshot:** [`docs/phases/phase-03/tasks-workstream-b.md`](phases/phase-03/tasks-workstream-b.md)

---

## SPEC-015: Phase 3 real-time features and webhooks

- **Status:** Implemented
- **Summary:** Webhook receiver with HMAC-SHA256 validation, MemoryBus pub/sub event bus, SSE `/events/stream`, 3 MCP tools, 3 Prometheus metric families.
- **Current State:** Delivered in Workstream C (v1.10.0). Stable.
- **Execution Snapshot:** [`docs/phases/phase-03/tasks-workstream-c.md`](phases/phase-03/tasks-workstream-c.md)

---

## SPEC-016: Phase 3 AI-assisted enhancements

- **Status:** Implemented
- **Summary:** Rule-based `internal/ai` package: NL query parsing, issue categorization, auto-tagging, comment sentiment analysis, priority prediction, 6 MCP tools, Prometheus `jira_ai_tool_calls_total` counter.
- **Current State:** Delivered in Workstream D (v1.11.0). Stable.
- **Execution Snapshot:** [`docs/phases/phase-03/tasks-workstream-d.md`](phases/phase-03/tasks-workstream-d.md)

---

## SPEC-017: Phase 3 multi-instance support

- **Status:** Implemented
- **Summary:** Instance registry, per-instance client lifecycle, cross-instance JQL fan-out, health-check routing, load-balanced router, unified cross-instance reporting, 7 MCP tools.
- **Current State:** Delivered in Workstream E (v1.12.0). Stable.
- **Execution Snapshot:** [`docs/phases/phase-03/tasks-workstream-e.md`](phases/phase-03/tasks-workstream-e.md)
- **Planning Sources:** [`plan.md`](plan.md), [`docs/phases/phase-03/plan.md`](phases/phase-03/plan.md)

---

## SPEC-018: Phase 4 technical debt & coverage remediation

- **Status:** Implemented
- **Summary:** Coverage gates for 5 under-covered packages; golangci-lint CI gate; version string fix; Manager.Close() graceful drain.
- **Current State:** Delivered in Phase 4 (v1.13.0). Stable.
- **Execution Snapshot:** [`docs/phases/phase-04/tasks.md`](phases/phase-04/tasks.md)

---

## SPEC-019: Phase 5 support engineer experience

- **Status:** Implemented
- **Summary:** jira_search_by_error, ADF fix, verbatim mode, default fields fix, stop-word audit, jira_find_similar_issues, component/label group-by, 6 support templates, jira_error_pattern_report.
- **Current State:** Delivered in Phase 5 (v1.14.0–v1.16.0). Stable. Note: internal/tools coverage deferred to Phase 7 (DEC-020).
- **Execution Snapshot:** [`docs/phases/phase-05/tasks.md`](phases/phase-05/tasks.md)

---

## SPEC-020: Phase 6 documentation restructure & build automation

- **Status:** Implemented (Workstream A)
- **Summary:** README condensed to ~150 lines, INSTALL.md, USAGE.md, TOOLS.md, INTEGRATION.md, ARCHITECTURE.md, OPERATIONS.md; docs/ → md-docs/ restructure; VERSION file as single version source of truth (DEC-018); stale version refs fixed; requirements.md Non-Goals corrected; DEC-015–DEC-018 added; spec-index Phase 4–6 entries added.
- **Current State:** Workstream A delivered in v1.17.0 (2026-08-07). Stable. Workstream B (install scripts) pending.
- **Execution Snapshot:** [`tasks.md`](tasks.md), [`validation.md`](validation.md)

---

## SPEC-021: Phase 6 install/update scripts & release automation

- **Status:** Implemented
- **Summary:** install.sh (macOS/Linux), install.ps1 (Windows), scripts/build-release.sh cross-platform release automation, CI version gate.
- **Current State:** Delivered in Workstream B (v1.18.0, 2026-08-07). Patch v1.18.1 (2026-08-07) fixes installer scripts (GHE_TOKEN, SAML redirect, tmp_dir, binary naming, HTML redirect detection, raw URL corrections). Patch v1.18.2 (2026-08-07) fixes macOS Gatekeeper binary rejection (ad-hoc code signing in scripts/build.sh). Stable. Phase 6 fully complete.
- **Execution Snapshot:** [`tasks.md`](tasks.md), [`validation.md`](validation.md)

---

## Traceability Map

### Living Governance and Scope
- Rules and standards: [`constitution.md`](constitution.md)
- Product and operational scope: [`requirements.md`](requirements.md)
- Multi-phase roadmap: [`plan.md`](plan.md)
- Current execution state: [`tasks.md`](tasks.md)
- Current validation state: [`validation.md`](validation.md)
- Durable decision history: [`docs/decisions.md`](decisions.md)

### Historical Execution
- Snapshot policy and phase history: [`docs/phases/README.md`](phases/README.md)
- Phase 1 snapshot: [`docs/phases/phase-01/`](phases/phase-01/)
- Phase 2 snapshot: [`docs/phases/phase-02/`](phases/phase-02/)
- Phase 3 Workstream A snapshot: [`docs/phases/phase-03/tasks-workstream-a.md`](phases/phase-03/tasks-workstream-a.md)
- Phase 3 Workstream B snapshot: [`docs/phases/phase-03/tasks-workstream-b.md`](phases/phase-03/tasks-workstream-b.md)
- Phase 3 Workstream C snapshot: [`docs/phases/phase-03/tasks-workstream-c.md`](phases/phase-03/tasks-workstream-c.md)
- Phase 3 Workstream D snapshot: [`docs/phases/phase-03/tasks-workstream-d.md`](phases/phase-03/tasks-workstream-d.md)
- Phase 3 Workstream E snapshot: [`docs/phases/phase-03/tasks-workstream-e.md`](phases/phase-03/tasks-workstream-e.md)

### Active Execution
- Phase 6 Workstream A (complete, v1.17.0): [`tasks.md`](tasks.md), [`validation.md`](validation.md)
- Phase 6 Workstream B (complete, v1.18.2): [`tasks.md`](tasks.md), [`validation.md`](validation.md)
- Phase 6 planning artifact: [`docs/plan.md`](plan.md) — Phase 6 section (fully complete)

---

## Maintenance Rules

Update this file when:

- a new capability area is implemented
- a planned capability becomes active work
- a capability is deprecated, deferred, or superseded
- a new phase introduces a distinct functional area
- traceability links change materially

This file should remain concise and index-oriented. Detailed design and execution belong in the linked documents.

---

## Version History

- **v1.0** (2026-06-01): Initial specification index added for maintenance-phase traceability
- **v1.1** (2026-07-09): SPEC-013–016 promoted to Implemented; SPEC-017 marked active (Workstream E); traceability links updated
- **v1.2** (2026-07-30): SPEC-017 promoted to Implemented; SPEC-018–020 added for Phases 4–6; Active Execution updated to Phase 6; SPEC-011 conditional-availability guard added
- **v1.3** (2026-08-07): SPEC-020 promoted to Implemented (Workstream A, v1.17.0); SPEC-021 added for Workstream B (install scripts, v1.18.0); purpose note updated to reflect Phase 6 partial completion; Active Execution updated
- **v1.4** (2026-08-07): SPEC-021 promoted to Implemented (Workstream B, v1.18.0); purpose note updated to reflect Phase 6 fully complete; Active Execution updated to show both workstreams complete
- **v1.5** (2026-08-07): Patch v1.18.1 — SPEC-021 current state updated with installer patch notes; Active Execution updated to v1.18.1; purpose note updated with version reference
- **v1.6** (2026-08-07): Patch v1.18.2 — SPEC-021 current state updated with macOS Gatekeeper fix notes; Active Execution updated to v1.18.2; purpose note updated with version reference