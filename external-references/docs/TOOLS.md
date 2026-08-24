# Jira MCP Server — Tool Reference

This document is the authoritative reference for every tool exposed by the Jira MCP Server.
For setup and configuration see [INSTALL.md](INSTALL.md). For client integration (Bob, Claude Desktop, etc.) see [INTEGRATION.md](INTEGRATION.md).

---

## Quick Reference

| Category | Tool count |
|---|---|
| **Jira Platform — Core** | 11 |
| **Jira Platform — Bulk** | 2 |
| **Jira Platform — Project & Sprint** | 4 |
| **Jira Platform — Search** | 5 |
| **Jira Platform — Analytics** | 6 |
| **Jira Platform — Export & Reports** | 4 |
| **Jira Platform — Text Search** | 3 |
| **Jira Platform — Saved Searches** | 23 |
| **Jira Platform — AI Triage** | 6 |
| **Jira Platform — Real-Time Events** | 3 |
| **Jira Platform — Support** | 3 |
| **Jira Service Management** | 14 |
| **Total** | **84** |

> **Note:** Saved Search tools (`jira_save_search`, `jira_list_saved_searches`, etc.) are only registered when `JIRA_SEARCH_STORAGE_ENABLED=true` and storage initializes successfully.

---

## Table of Contents

- [Jira Platform Tools](#jira-platform-tools)
  - [Core](#core)
  - [Bulk Operations](#bulk-operations)
  - [Project & Sprint](#project--sprint)
  - [Search](#search)
  - [Analytics](#analytics)
  - [Export & Reports](#export--reports)
  - [Text Search](#text-search)
  - [Saved Searches](#saved-searches) *(conditional)*
  - [AI Triage](#ai-triage)
  - [Real-Time Events](#real-time-events)
  - [Support Engineer Tools](#support-engineer-tools)
- [Jira Service Management Tools](#jira-service-management-tools)
  - [Core](#jsm-core)
  - [Comments](#jsm-comments)
  - [Participants](#jsm-participants)
  - [SLA](#jsm-sla)
  - [Queues](#jsm-queues)
  - [Request Types](#jsm-request-types)
  - [Approvals](#jsm-approvals)

---

## Jira Platform Tools

### Core

#### `jira_get_me`

Get information about the authenticated Jira user.

**Input:** None

**Output:**
```json
{
  "raw": {
    "accountId": "...",
    "displayName": "Jane Doe",
    "emailAddress": "jane@example.com",
    "active": true
  }
}
```

**Example:** `"Who am I in Jira?"`

---

#### `jira_get_issue`

Get a Jira issue by key. Supports optional field selection and expand directives.

**Input:**
- `issueKey` (string, required): Issue key e.g. `DEMO-123`
- `fields` (array, optional): Fields to return e.g. `["summary","status","assignee"]`
- `expand` (array, optional): Additional data to expand e.g. `["changelog","renderedFields"]`

**Output:**
```json
{
  "raw": {
    "key": "DEMO-123",
    "fields": {
      "summary": "Fix login bug",
      "status": { "name": "In Progress" },
      "assignee": { "displayName": "Jane Doe" }
    }
  }
}
```

**Examples:**
- `"Get details for issue DEMO-123"`
- `"Show me DEMO-456 with changelog"`

---

#### `jira_create_issue`

Create a new Jira issue.

**Input:**
- `fields` (object, required): Issue fields including `project`, `issuetype`, `summary`, `description`, and any custom fields

**Output:**
```json
{
  "raw": {
    "id": "10123",
    "key": "DEMO-124",
    "self": "https://..."
  }
}
```

**Example:** `"Create a bug in project DEMO with summary 'Login fails on mobile'"`

---

#### `jira_update_issue`

Update fields on an existing issue.

**Input:**
- `issueKey` (string, required): Issue key e.g. `DEMO-123`
- `fields` (object, required): Fields to update

**Output:** `{ "ok": true }`

**Examples:**
- `"Update DEMO-123 priority to High"`
- `"Change the assignee of DEMO-456 to jane@example.com"`

---

#### `jira_add_comment`

Add a comment to an issue. The body must be in Atlassian Document Format (ADF).

**Input:**
- `issueKey` (string, required): Issue key
- `body` (object, required): Comment body in ADF format

**ADF example:**
```json
{
  "type": "doc",
  "version": 1,
  "content": [
    {
      "type": "paragraph",
      "content": [{ "type": "text", "text": "Fixed in build 42." }]
    }
  ]
}
```

**Output:**
```json
{ "raw": { "id": "10234", "created": "...", "author": {...} } }
```

**Example:** `"Add a comment to DEMO-123 saying 'Fixed in latest build'"`

---

#### `jira_transition_issue`

Move an issue to a different status using a transition ID.

**Input:**
- `issueKey` (string, required): Issue key
- `transitionId` (string, required): Transition ID (use `jira_get_transitions` to find valid IDs)

**Output:** `{ "ok": true }`

**Examples:**
- `"Move DEMO-123 to In Progress"`
- `"Close issue DEMO-456"`

---

#### `jira_get_transitions`

List the workflow transitions available for an issue.

**Input:**
- `issueKey` (string, required): Issue key

**Output:** `{ "raw": { "transitions": [...] } }`

**Example:** `"What transitions are available for DEMO-123?"`

---

#### `jira_get_comments`

Get comments for an issue with pagination and ordering support.

**Input:**
- `issueKey` (string, required): Issue key
- `orderBy` (string, optional): `created`, `-created`, `+created`
- `startAt` (integer, optional): Starting index (default 0)
- `maxResults` (integer, optional): Max results (1–100)

**Output:** `{ "raw": { "comments": [...], "total": 5 } }`

**Example:** `"Show the last 10 comments on DEMO-789"`

---

#### `jira_get_attachments`

Get the list of attachments on an issue.

**Input:**
- `issueKey` (string, required): Issue key

**Output:** `{ "raw": { "fields": { "attachment": [...] } } }`

---

#### `jira_add_attachment`

Upload a file attachment to an issue. Content must be base64-encoded.

**Input:**
- `issueKey` (string, required): Issue key
- `filename` (string, required): Filename for the attachment
- `content` (string, required): Base64-encoded file content

**Output:** `{ "raw": [...] }`

---

#### `jira_send_notification`

Send an email notification about an issue to specified users or groups.

**Input:**
- `issueKey` (string, required): Issue key
- `payload` (object, required): Notification payload with `subject`, `textBody`/`htmlBody`, and `to` recipients

**Output:** `{ "ok": true }`

**Example:** `"Notify jane@example.com about DEMO-123"`

---

#### `jira_get_watchers`

Get the list of users watching an issue.

**Input:**
- `issueKey` (string, required): Issue key

**Output:** `{ "raw": { "watchers": [...], "watchCount": 3 } }`

---

#### `jira_add_watcher`

Add a user as a watcher on an issue.

**Input:**
- `issueKey` (string, required): Issue key
- `accountId` (string, required): Atlassian account ID of the user to add

**Output:** `{ "ok": true }`

---

#### `jira_remove_watcher`

Remove a user from watching an issue.

**Input:**
- `issueKey` (string, required): Issue key
- `accountId` (string, required): Atlassian account ID of the user to remove

**Output:** `{ "ok": true }`

---

#### `jira_get_changelog`

Get the field-change history for an issue with pagination.

**Input:**
- `issueKey` (string, required): Issue key
- `startAt` (integer, optional): Starting index
- `maxResults` (integer, optional): Max results per page

**Output:** `{ "raw": { "values": [...], "total": 42 } }`

**Example:** `"Show the change history for DEMO-123"`

---

### Bulk Operations

#### `jira_bulk_create_issues`

Create multiple issues in a single API call.

**Input:**
- `issues` (array, required): Array of issue field objects (same shape as `jira_create_issue.fields`)

**Output:** `{ "raw": { "issues": [...], "errors": [...] } }`

---

#### `jira_bulk_update_issues`

Update multiple issues in a single request.

**Input:**
- `updates` (array, required): Array of objects each with `issueIdOrKey` and `fields`

**Output:** `{ "raw": { ... } }`

---

### Project & Sprint

#### `jira_list_projects`

List all projects accessible to the authenticated user.

**Input:**
- `recent` (integer, optional): Return only this many most-recently-accessed projects
- `maxResults` (integer, optional): Maximum number of results

**Output:** `{ "projects": [{ "key": "DEMO", "name": "Demo Project", ... }] }`

**Example:** `"List all my Jira projects"`

---

#### `jira_get_project`

Get full details for a specific project.

**Input:**
- `projectKey` (string, required): Project key e.g. `DEMO`
- `expand` (array, optional): Additional data e.g. `["description","lead","issueTypes"]`

**Output:** `{ "raw": { "key": "DEMO", "name": "...", ... } }`

---

#### `jira_get_sprints`

List sprints for an agile board.

**Input:**
- `boardId` (integer, required): Board ID
- `state` (string, optional): Sprint state — `active`, `closed`, `future`
- `startAt` (integer, optional): Pagination offset
- `maxResults` (integer, optional): Max results

**Output:** `{ "raw": { "values": [...] } }`

**Example:** `"Show active sprints on board 42"`

---

#### `jira_get_sprint_issues`

Get all issues in a specific sprint.

**Input:**
- `sprintId` (integer, required): Sprint ID
- `startAt` (integer, optional): Pagination offset
- `maxResults` (integer, optional): Max results
- `fields` (array, optional): Fields to include

**Output:** `{ "raw": { "issues": [...] } }`

---

### Search

#### `jira_search_users`

Search for Jira users by name or email. Useful to find `accountId` values for assignments.

**Input:**
- `query` (string, required): Search string (email, name, etc.)
- `max` (integer, optional): Maximum results (1–50, default 10)

**Output:** `{ "users": [{ "accountId": "...", "displayName": "Jane Doe", "emailAddress": "jane@example.com" }] }`

**Example:** `"Find users with email containing 'jane'"`

---

#### `jira_validate_jql`

Validate a JQL expression without executing it.

**Input:**
- `jql` (string, required): JQL query to validate
- `validation` (string, optional): Validation mode — `strict`, `warn`, or `none`

**Output:** `{ "raw": { "queries": [...], "errors": [...] } }`

**Example:** `"Validate this JQL: project = DEMO AND status = Open"`

---

#### `jira_search`

Search for issues using JQL with cursor-based pagination.

**Input:**
- `jql` (string, required): JQL query
- `maxResults` (integer, optional): Results per page (default 50, max 1000)
- `nextPageToken` (string, optional): Cursor for the next page
- `fields` (array, optional): Fields to include (default: `summary`, `status`, `priority`, `assignee`, `project`, `created`, `updated`)

**Output:**
```json
{
  "total": 42,
  "nextPageToken": "...",
  "issues": [
    {
      "key": "DEMO-123",
      "summary": "Fix login bug",
      "status": "In Progress",
      "priority": "High",
      "assignee": "Jane Doe",
      "created": "2024-01-15T10:30:00.000Z",
      "updated": "2024-01-16T14:20:00.000Z"
    }
  ]
}
```

**Examples:**
- `"Search for all open bugs in project DEMO"`
- `"Show issues assigned to me that are in progress"`

---

#### `jira_build_query`

Build JQL from structured filters and sort definitions without writing JQL manually.

**Input:**
- `filters` (array, required): Structured filters with `field`, `operator`, and `value`/`values`
- `logic` (string, optional): Join logic — `AND` or `OR`
- `sort` (array, optional): Sort definitions with `field` and `direction`

**Output:**
```json
{
  "jql": "project = DEMO AND status in (Open, 'In Progress') ORDER BY priority DESC",
  "normalizedLogic": "AND",
  "suggestions": ["consider adding ORDER BY for stable result ordering"]
}
```

**Example:** `"Build a query for open DEMO issues assigned to me sorted by priority"`

---

#### `jira_advanced_search`

Full-featured search with templates, grouping, statistics, and in-memory favorites.

**Input:**
- `filters` (array, optional): Structured filters
- `logic` (string, optional): `AND` or `OR`
- `template` (string, optional): Built-in template — `my_issues`, `recent_updates`, `overdue`, `unassigned`
- `templateParams` (object, optional): Parameters consumed by the template
- `fields` (array, optional): Fields to include
- `maxResults` (integer, optional): Results per page
- `nextPageToken` (string, optional): Pagination cursor
- `groupBy` (string, optional): `project`, `assignee`, `status`, or `priority`
- `sort` (array, optional): Sort definitions appended as `ORDER BY`
- `includeStats` (boolean, optional): Include per-status/priority/assignee counts
- `resultFormat` (string, optional): `compact`, `detailed`, or `custom`
- `favoriteName` (string, optional): Name to assign when saving a favorite
- `saveFavorite` (boolean, optional): Save as in-memory favorite
- `useFavorite` (string, optional): Reuse a previously saved in-memory favorite
- `saveToHistory` (boolean, optional): Track the query in in-memory history
- `disableCache` (boolean, optional): Reserved for future use

**Output:**
```json
{
  "jql": "assignee = currentUser() AND status != Done ORDER BY updated DESC",
  "total": 12,
  "issues": [...],
  "groups": { "In Progress": [...] },
  "stats": { "returnedCount": 12, "statusCounts": { "In Progress": 8 } }
}
```

**Examples:**
- `"Find overdue high-priority issues grouped by assignee"`
- `"Search my recently updated issues using the recent_updates template"`

---

### Analytics

#### `jira_get_trend_report`

Compute issue creation, resolution, and net-open trends over a time window.

**Input:**
- `jql` (string, required): JQL query to select issues
- `granularity` (string, required): `daily`, `weekly`, or `monthly`
- `start_date` (string, optional): Start date `YYYY-MM-DD`
- `end_date` (string, optional): End date `YYYY-MM-DD`

**Output:** Time-series buckets with created/resolved/net-open counts per period.

---

#### `jira_get_burndown`

Compute sprint burndown data from a JQL-selected issue set.

**Input:**
- `jql` (string, required): JQL query for sprint issues
- `start_date` (string, required): Sprint start date `YYYY-MM-DD`
- `end_date` (string, required): Sprint end date `YYYY-MM-DD`

**Output:** Day-by-day remaining story points or issue counts.

---

#### `jira_get_velocity`

Compute sprint velocity from multiple sprints, each defined by a label and a JQL query.

**Input:**
- `sprints` (array, required): Array of `{ label, jql }` sprint specs

**Output:** Per-sprint story point totals and average velocity.

---

#### `jira_compute_metrics`

Compute configurable custom metrics (count, sum, avg, p50/p95/p99) over a JQL-selected issue set.

**Input:**
- `jql` (string, required): JQL query to select issues
- `metrics` (array, required): Array of `MetricDefinition` objects specifying `name`, `type`, and `field`

**Output:** `{ "results": [{ "name": "...", "value": ... }] }`

---

#### `jira_detect_anomalies`

Detect anomalous periods in issue volume using Z-score over a rolling window.

**Input:**
- `jql` (string, required): JQL query to select issues
- `granularity` (string, required): `daily`, `weekly`, or `monthly`
- `window_size` (integer, optional): Rolling window size (≥ 2, default 7)
- `threshold` (float, optional): Z-score threshold (> 0, default 2.0)

**Output:** Periods flagged as anomalous with their Z-scores.

---

#### `jira_detect_outlier_issues`

Detect outlier issues by a numeric field value using IQR-based detection.

**Input:**
- `jql` (string, required): JQL query to select issues
- `field` (string, required): Dot-path field to analyse e.g. `fields.customfield_10016`

**Output:** Issues outside the IQR fence with their field values.

---

### Export & Reports

#### `jira_export_search`

Export Jira search results to CSV, JSON, or Excel format.

**Input:**
- `jql` (string, required): JQL query
- `format` (string, required): `csv`, `json`, or `excel`
- `columns` (array, optional): Columns to include (CSV/Excel only)
- `maxResults` (integer, optional): Maximum issues to export (default 1000)
- `prettyPrint` (boolean, optional): Pretty-print JSON output
- `minimalOutput` (boolean, optional): Minimal JSON export
- `includeHeader` (boolean, optional): Include header row in CSV/Excel (default true)
- `dateFormat` (string, optional): Timestamp format (default `2006-01-02 15:04:05`)

**Output:**
```json
{
  "format": "csv",
  "issueCount": 42,
  "fileSize": 8192,
  "data": "<base64-encoded content>",
  "filename": "jira_export.csv",
  "contentType": "text/csv"
}
```

> **Streaming:** Exports with `maxResults ≥ 500` (CSV/JSON) use a streaming iterator to avoid loading all issues into memory.

---

#### `jira_generate_report`

Generate an analytical report from a JQL result set.

**Input:**
- `jql` (string, required): JQL query
- `reportType` (string, required): `summary`, `timeline`, `assignee`, `status`, `priority`, `project`, or `custom`
- `title` (string, optional): Report title
- `description` (string, optional): Report description
- `groupBy` (string, optional): Group results by a field
- `includeCharts` (boolean, optional): Include chart data
- `maxResults` (integer, optional): Max issues (default 1000)

**Output:** `{ "report": { ... } }`

---

#### `jira_bulk_update_search`

Find issues by JQL and apply a field update to all of them.

**Input:**
- `jql` (string, required): JQL query to find issues
- `fields` (object, required): Fields to update
- `maxResults` (integer, optional): Max issues to update (default 100)
- `dryRun` (boolean, optional): Preview changes without applying them

**Output:**
```json
{
  "totalFound": 15,
  "updatedCount": 14,
  "failedCount": 1,
  "updatedIssues": ["DEMO-1", "DEMO-2"],
  "failedIssues": ["DEMO-7"],
  "dryRun": false
}
```

---

#### `jira_bulk_transition_search`

Find issues by JQL and transition all of them to a new status.

**Input:**
- `jql` (string, required): JQL query to find issues
- `transitionId` (string, required): Transition ID to apply
- `maxResults` (integer, optional): Max issues to transition (default 100)
- `dryRun` (boolean, optional): Preview changes without applying them

**Output:** Same shape as `jira_bulk_update_search`.

---

### Text Search

#### `jira_text_search`

Full-text search across issue fields with fuzzy matching and relevance scoring.

Searches `summary`, `description`, and `comments` by default. Useful for finding issues by error message, exception class name, or stack-trace fragment.

**Input:**
- `query` (string, required): Search query
- `fields` (array, optional): Fields to search in
- `maxResults` (integer, optional): Max results (0–1000)
- `minScore` (float, optional): Minimum relevance score (0–1)
- `highlightMatch` (boolean, optional): Highlight matched text
- `caseSensitive` (boolean, optional): Case-sensitive matching
- `wholeWord` (boolean, optional): Whole-word matching only
- `fuzzyMatch` (boolean, optional): Enable fuzzy/typo-tolerant matching (set `false` for exact/verbatim mode)
- `project` (string, optional): Restrict to a project key
- `issueType` (string, optional): Restrict to an issue type
- `status` (string, optional): Restrict to a status

**Output:**
```json
{
  "results": [
    { "key": "DEMO-99", "score": 0.91, "matches": { "summary": ["NullPointerException"] } }
  ],
  "totalMatches": 3,
  "query": "NullPointerException",
  "searchedIn": ["summary", "description", "comments"],
  "processedIn": "42ms"
}
```

**Examples:**
- `"Find issues mentioning 'OutOfMemoryError'"`
- `"Search for connection refused in descriptions"`

---

#### `jira_search_suggestions`

Get intelligent search suggestions: auto-complete, typo corrections, related searches, and popular searches.

**Input:**
- `query` (string, required): Partial search query
- `maxResults` (integer, optional): Max suggestions
- `types` (array, optional): Suggestion types — `autocomplete`, `did_you_mean`, `related`, `popular`

**Output:** `{ "suggestions": [{ "text": "...", "type": "..." }], "query": "..." }`

---

#### `jira_search_metrics`

Get analytics about search patterns and performance: success rates, average duration, top queries, common failures, and peak times.

**Input:** None

**Output:** `{ "metrics": { "totalSearches": 150, "successRate": 0.97, ... } }`

---

### Saved Searches

> **Conditional:** These tools are only registered when `JIRA_SEARCH_STORAGE_ENABLED=true` and the storage backend initializes successfully.

#### `jira_save_search`

Save a named search query for later reuse. Supports folders, tags, and sharing.

#### `jira_list_saved_searches`

List all saved searches with optional filtering by owner, folder, and tags.

#### `jira_get_saved_search`

Retrieve a saved search by ID.

#### `jira_update_saved_search`

Update the name, query, or metadata of a saved search.

#### `jira_delete_saved_search`

Delete a saved search by ID.

#### `jira_execute_saved_search`

Execute a saved search and return matching issues.

#### `jira_create_search_folder`

Create a folder to organize saved searches.

#### `jira_list_search_folders`

List all search folders.

#### `jira_delete_search_folder`

Delete a search folder.

#### `jira_create_smart_filter`

Create a smart filter with dynamic field resolution.

#### `jira_list_smart_filters`

List all smart filters.

#### `jira_get_smart_filter`

Retrieve a smart filter by ID.

#### `jira_update_smart_filter`

Update a smart filter.

#### `jira_delete_smart_filter`

Delete a smart filter.

#### `jira_execute_smart_filter`

Execute a smart filter and return matching issues.

#### `jira_create_search_template`

Create a reusable search template.

#### `jira_list_search_templates`

List all search templates.

#### `jira_get_search_template`

Retrieve a search template by ID.

#### `jira_apply_search_template`

Apply a template with provided parameters to produce a JQL query.

#### `jira_update_search_template`

Update a search template.

#### `jira_delete_search_template`

Delete a search template.

#### `jira_list_builtin_templates`

List the built-in search templates: `my_issues`, `recent_updates`, `overdue`, `unassigned`.

#### `jira_create_search_subscription`

Subscribe to periodic execution of a saved search with notification on new results.

#### `jira_list_search_subscriptions`

List all search subscriptions.

#### `jira_get_search_subscription`

Retrieve a search subscription by ID.

#### `jira_update_search_subscription`

Update a search subscription (schedule, query, etc.).

#### `jira_delete_search_subscription`

Delete a search subscription.

#### `jira_enable_search_subscription`

Enable a previously disabled search subscription.

#### `jira_disable_search_subscription`

Disable a search subscription without deleting it.

---

### AI Triage

#### `parse_jira_query`

Parse a natural language query into structured JQL and return the query + issue count.

**Input:**
- `query` (string, required): Natural language query e.g. `"open bugs assigned to me"`

**Output:** `{ "jql": "...", "parsed": {...}, "issue_count": 7 }`

---

#### `categorize_jira_issues`

Fetch issues matching a JQL query and classify each one into a category (Bug, Feature, Task, etc.).

**Input:**
- `jql` (string, required): JQL query
- `max_results` (integer, optional): Max issues (default 50, max 200)

**Output:** `{ "total": 5, "categories": { "Bug": 3, "Feature": 2 }, "issues": [...] }`

---

#### `suggest_issue_labels`

Suggest labels for a Jira issue based on its content and detected category.

**Input:**
- `issue_key` (string, required): Issue key e.g. `DEMO-123`

**Output:** `{ "issue_key": "DEMO-123", "existing_labels": [...], "suggested_labels": [...], "category": "Bug" }`

---

#### `analyse_issue_sentiment`

Analyse the sentiment of all comments on a Jira issue.

**Input:**
- `issue_key` (string, required): Issue key

**Output:** `{ "dominant": "negative", "urgent_count": 2, "negative_count": 3, "positive_count": 1, "neutral_count": 4, "comments": [...] }`

---

#### `predict_issue_priority`

Predict the priority of a Jira issue using category, comment sentiment, and content signals.

**Input:**
- `issue_key` (string, required): Issue key

**Output:** `{ "issue_key": "...", "current_priority": "Medium", "predicted_priority": "High", "score": 0.84, "confidence": "high", "signals": [...] }`

---

#### `bulk_ai_triage`

Fetch issues matching a JQL query and run categorization plus priority prediction on all of them.

**Input:**
- `jql` (string, required): JQL query
- `max_results` (integer, optional): Max issues (default 25, max 100)

**Output:** Array of triage results per issue.

---

### Real-Time Events

#### `subscribe_jira_events`

Subscribe to live Jira events on the in-process event bus.

**Input:**
- `subscriber_id` (string, required): Unique identifier for this subscriber
- `event_types` (array, optional): Event types to subscribe to — empty means all
- `project_keys` (array, optional): Project keys to filter — empty means all
- `issue_keys` (array, optional): Issue keys to filter — empty means all

**Output:** `{ "subscriber_id": "...", "status": "subscribed", "filter": {...} }`

---

#### `unsubscribe_jira_events`

Remove a live Jira event subscription.

**Input:**
- `subscriber_id` (string, required): Subscriber identifier to remove

**Output:** `{ "subscriber_id": "...", "status": "unsubscribed" }`

---

#### `list_jira_subscriptions`

List all active event subscriptions on the in-process event bus.

**Input:** None

**Output:** `{ "subscriptions": [...] }`

---

### Support Engineer Tools

#### `jira_search_by_error`

Search Jira issues by raw error message, exception class name, or stack-trace fragment. Each non-empty input is matched as an exact quoted phrase (`text ~ "..."`). Multiple inputs are OR-combined.

**Input:**
- `errorMessage` (string, optional): Raw error message text
- `exceptionClass` (string, optional): Exception class name e.g. `NullPointerException`
- `stackTraceFragment` (string, optional): Fragment from a stack trace
- `project` (string, optional): Restrict to a project key
- `component` (string, optional): Restrict to a component name
- `maxResults` (integer, optional): Max results (1–100, default 50)

**Output:** `{ "issues": [...], "total": 5, "jql": "text ~ \"NullPointerException\" OR ..." }`

---

#### `jira_find_similar_issues`

Find issues similar to a reference issue or a free-text error snippet using Jaccard similarity.

**Input:**
- `issueKey` (string, optional): Reference issue key (seeds similarity from its summary + description)
- `errorSnippet` (string, optional): Free-text error snippet (used when no issue key provided)
- `project` (string, optional): Restrict candidates to this project
- `maxResults` (integer, optional): Max similar issues (1–50, default 20)

**Output:** Issues grouped into `high`, `medium`, and `low` similarity bands with a suggested link type.

---

#### `jira_error_pattern_report`

Analyse a set of issues and produce a frequency histogram of error patterns over time.

**Input:**
- `jql` (string, required): JQL selecting candidate error issues
- `granularity` (string, required): `daily`, `weekly`, or `monthly`
- `startDate` (string, optional): Histogram start date `YYYY-MM-DD`
- `endDate` (string, optional): Histogram end date `YYYY-MM-DD`

**Output:** Histogram of error occurrences bucketed by granularity.

---

## Jira Service Management Tools

### JSM Core

#### `jsm_get_requests`

List all customer requests visible to the authenticated user.

**Input:** None

**Output:** `{ "raw": { "values": [...], "size": 10, "start": 0 } }`

**Example:** `"Show me all my service desk requests"`

---

#### `jsm_get_request`

Get full details for a specific customer request.

**Input:**
- `issueIdOrKey` (string, required): Issue ID or key e.g. `SD-123`

**Output:**
```json
{
  "raw": {
    "issueKey": "SD-123",
    "requestTypeId": "...",
    "serviceDeskId": "...",
    "createdDate": { ... }
  }
}
```

---

#### `jsm_create_request`

Create a new customer request in a service desk.

**Input:**
- `payload` (object, required): Request payload with `serviceDeskId`, `requestTypeId`, and `requestFieldValues`

**Output:** `{ "raw": { "issueKey": "SD-124", "requestTypeId": "..." } }`

**Example:** `"Create a new IT support request for password reset"`

---

### JSM Comments

#### `jsm_get_request_comments`

Get comments on a JSM request with public/internal filtering and pagination.

**Input:**
- `issueIdOrKey` (string, required): Issue ID or key
- `public` (boolean, optional): Filter for public comments
- `internal` (boolean, optional): Filter for internal comments
- `startAt` (integer, optional): Pagination offset
- `maxResults` (integer, optional): Max results (default 50)

**Output:** `{ "raw": { "values": [...] } }`

---

#### `jsm_add_request_comment`

Add a comment to a JSM request.

**Input:**
- `issueIdOrKey` (string, required): Issue ID or key
- `body` (string, required): Comment text
- `public` (boolean, required): `true` for customer-visible, `false` for internal only

**Output:** `{ "raw": { "id": "...", "body": "...", "public": true } }`

---

### JSM Participants

#### `jsm_get_request_participants`

Get participants on a JSM request.

**Input:**
- `issueIdOrKey` (string, required): Issue ID or key
- `startAt` (integer, optional): Pagination offset
- `maxResults` (integer, optional): Max results (default 50)

**Output:** `{ "raw": { "values": [...] } }`

---

#### `jsm_add_request_participants`

Add participants to a JSM request.

**Input:**
- `issueIdOrKey` (string, required): Issue ID or key
- `accountIds` (array, required): Atlassian account IDs to add

**Output:** `{ "raw": { ... } }`

---

### JSM SLA

#### `jsm_get_request_sla`

Get SLA information for a JSM request.

**Input:**
- `issueIdOrKey` (string, required): Issue ID or key
- `startAt` (integer, optional): Pagination offset
- `maxResults` (integer, optional): Max results (default 50)

**Output:** `{ "raw": { "values": [{ "name": "Time to first response", "completedCycles": [...] }] } }`

---

### JSM Queues

#### `jsm_get_queues`

Get all queues for a service desk, optionally including issue counts.

**Input:**
- `serviceDeskId` (string, required): Service desk ID
- `includeCount` (boolean, optional): Include issue count per queue
- `startAt` (integer, optional): Pagination offset
- `maxResults` (integer, optional): Max results (default 50)

**Output:** `{ "raw": { "values": [{ "id": "...", "name": "...", "issueCount": 5 }] } }`

---

#### `jsm_get_queue_issues`

Get issues from a specific service desk queue.

**Input:**
- `serviceDeskId` (string, required): Service desk ID
- `queueId` (string, required): Queue ID
- `startAt` (integer, optional): Pagination offset
- `maxResults` (integer, optional): Max results (default 50)

**Output:** `{ "raw": { "values": [...] } }`

---

### JSM Request Types

#### `jsm_get_request_types`

Get the available request types for a service desk.

**Input:**
- `serviceDeskId` (string, required): Service desk ID
- `startAt` (integer, optional): Pagination offset
- `maxResults` (integer, optional): Max results (default 50)

**Output:** `{ "raw": { "values": [{ "id": "...", "name": "IT Support", "description": "..." }] } }`

---

### JSM Approvals

#### `jsm_get_request_approvals`

Get pending and completed approvals for a JSM request.

**Input:**
- `issueIdOrKey` (string, required): Issue ID or key
- `startAt` (integer, optional): Pagination offset
- `maxResults` (integer, optional): Max results (default 50)

**Output:** `{ "raw": { "values": [{ "id": "...", "name": "...", "approvers": [...] }] } }`

---

#### `jsm_approve_request`

Approve a pending JSM request approval.

**Input:**
- `issueIdOrKey` (string, required): Issue ID or key
- `approvalId` (string, required): Approval ID

**Output:** `{ "raw": { ... } }`

---

#### `jsm_decline_request`

Decline a pending JSM request approval.

**Input:**
- `issueIdOrKey` (string, required): Issue ID or key
- `approvalId` (string, required): Approval ID

**Output:** `{ "raw": { ... } }`

---

## See Also

- [INSTALL.md](INSTALL.md) — Installation and build instructions
- [USAGE.md](USAGE.md) — Configuration reference and environment variables
- [INTEGRATION.md](INTEGRATION.md) — Connecting to Bob, Claude Desktop, and other MCP clients
- [ARCHITECTURE.md](ARCHITECTURE.md) — Internal architecture and layer rules
