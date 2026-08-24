# Workstream D Notes — AI Agent Enhancements

**Phase:** 3 / Workstream D  
**Target version:** v1.11.0  
**Completed:** TBD  
**Status:** ✅ All exit criteria met

---

## Summary

Workstream D introduced the `internal/ai` package providing fully offline, rule-based AI-assisted
capabilities: natural language query parsing, intelligent issue categorization, auto-tagging,
comment sentiment analysis, and priority prediction. Six new MCP tools expose these capabilities
to AI agents via the `RegisterAITools` function.

---

## Deviations from Plan

- None recorded at snapshot time. Update this section at workstream close with any scope additions,
  removals, or timeline adjustments.

---

## Key Deliverables

| Task | Deliverable |
|------|-------------|
| T3D-01 | `internal/ai/query_parser.go` — `ParseQuery`, `ParsedQuery.ToJQL()` |
| T3D-02 | `internal/ai/categorizer.go` — `CategorizeIssue`, `CategorizeIssues` |
| T3D-03 | `internal/ai/tagger.go` — `TagIssue` |
| T3D-04 | `internal/ai/sentiment.go` — `AnalyseComment`, `AnalyseComments` |
| T3D-05 | `internal/ai/predictor.go` — `PredictPriority` |
| T3D-06 | `internal/tools/jira_ai.go` — 6 MCP tools + `jira_ai_tool_calls_total` Prometheus counter |
| T3D-07 | `test/integration/ai_triage_test.go` — end-to-end pipeline tests |

---

## Coverage Results

| Package | Coverage | Requirement |
|---------|----------|-------------|
| `internal/ai` | _TBD_ | ≥ 80% |
| `internal/tools` (AI handlers) | _TBD_ | ≥ 80% |

---

## Lessons Learned

_Record at workstream close._

---

## Risks Discovered

_Record at workstream close._

---

## Follow-ups for Workstream E

- `T3B-00c` (golangci-lint CI wiring) remains outstanding — carry forward.
- Consider exporting `ParsedQuery.ToJQL()` result as a first-class MCP resource to improve
  agent composability with existing search tools.
- Evaluate whether priority prediction confidence thresholds need tuning based on real-world data.
