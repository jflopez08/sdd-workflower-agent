# Current Tasks — Jira MCP Server

**Current Phase:** Phase 5 — Support Engineer Experience
**Last Update:** 2026-07-28
**Status:** 📋 Ready to execute

> **Note:** Phase 4 (Technical Debt & Platform Hardening, v1.13.0) is complete. Root artifacts rotated.
> Phase 4 snapshot: [docs/phases/phase-04/](phases/phase-04/)
>
> Phase 4 tasks are archived at [phases/phase-04/tasks.md](phases/phase-04/tasks.md).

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
| T5A-01 | New tool: `jira_search_by_error` | ✅ Complete | — |
| T5A-02 | Fix `jira_text_search` default search fields (add `comments`) | ✅ Complete | — |
| T5A-03 | Add verbatim/phrase-match mode to `jira_text_search` | ✅ Complete | T5A-02 |
| T5A-04 | Fix ADF description extraction in `fulltext.go` | ✅ Complete | — |
| T5A-05 | Enrich `parse_jira_query` with exception-class pattern detection | ✅ Complete | — |
| T5A-06 | Stop-word list audit — remove error-context tokens | ✅ Complete | T5A-02 |
| T5B-01 | New tool: `jira_find_similar_issues` | ✅ Complete | T5A-01, T5A-04 |
| T5B-02 | Add `component` and `label` group-by to `jira_generate_report` | ✅ Complete | — |
| T5C-01 | Add 6 support-oriented built-in templates | ✅ Done | — |
| T5C-02 | New tool: `jira_error_pattern_report` | ✅ Complete | T5A-01 |
| T5C-03 | Improve tool descriptions for support discoverability | ✅ Complete | T5A-01, T5A-03 |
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
- `cmd/jira-mcp/main.go` — call `tools.RegisterSupportTools(server, client, logger)`

> **Note:** `SearchIssue` defined here is the shared result type for all support tools in
> this package — do not redefine in later tasks.

**Design:**

```go
type SearchIssue struct {
    Key     string `json:"key"`
    Summary string `json:"summary"`
    Status  string `json:"status"`
    Priority string `json:"priority"`
    Project string `json:"project"`
    Created string `json:"created"`
    Updated string `json:"updated"`
}

type SearchByErrorInput struct {
    ErrorMessage       string `json:"errorMessage,omitempty"`
    ExceptionClass     string `json:"exceptionClass,omitempty"`
    StackTraceFragment string `json:"stackTraceFragment,omitempty"`
    Project            string `json:"project,omitempty"`
    Component          string `json:"component,omitempty"`
    MaxResults         int    `json:"maxResults,omitempty"`
}

type SearchByErrorOutput struct {
    Issues  []SearchIssue `json:"issues"`
    Total   int           `json:"total"`
    JQL     string        `json:"jql"`
}
```

- At least one of `errorMessage`, `exceptionClass`, `stackTraceFragment` must be non-empty;
  return a `validation.ValidationError` if all three are empty.
- For each non-empty input field, build one `text ~ "phrase"` JQL clause:
  1. Trim and validate the raw string with `security.SanitizeUserInput` — if blocked
     (returns `""` and a non-nil event), return an error.
  2. Escape any literal `"` characters in the sanitised string as `\"` before embedding.
  3. Wrap in double quotes: `text ~ "escaped-phrase"`.
- Combine multiple clauses with ` OR `; wrap the group in parentheses when more than one.
- If `project` is non-empty, apply `security.SanitizeProjectKey`; AND-append
  `project = "KEY"` to the JQL.
- If `component` is non-empty, apply `security.SanitizeUserInput` — no typed sanitizer
  exists for component names; `SanitizeUserInput` is intentional and compliant here; AND-append
  `component = "sanitisedValue"` where `sanitisedValue` is the result of sanitisation,
  embedded in double quotes exactly as: `component = "sanitisedValue"`. The sanitised value
  must be double-quoted in the JQL string — do not omit the surrounding quotes.
- Append `ORDER BY updated DESC`.
- Default `maxResults` to 50 when ≤ 0; cap at 100.
- Return fields: `key`, `summary`, `status`, `priority`, `project`, `created`, `updated`.
  Use `c.SearchJQL(ctx, jql, maxResults, "", fields)`.
  Extract issues from the response with `resp["issues"].([]any)` — same pattern as
  `jira_export.go:304`.

**Steps:**
1. Create `internal/tools/jira_support.go`:
   - Package `tools`; define `RegisterSupportTools(server *mcp.Server, c *jira.Client, logger *logging.Logger)`.
2. Define `SearchByErrorInput` and `SearchByErrorOutput` (plus `SearchIssue`) with
   `json` + `jsonschema` tags. Add a one-line Go doc-comment to each exported type
   and to `RegisterSupportTools`.
3. Implement `buildSearchByErrorJQL(in SearchByErrorInput) (string, error)`:
   - Validate at least one input present.
   - Sanitise each non-empty field with `security.SanitizeUserInput`; escape inner `"`.
   - Assemble clauses; apply project/component filters; append ORDER BY.
4. In the tool handler:
   - Validate that at least one of `errorMessage`, `exceptionClass`,
     `stackTraceFragment` is non-empty; if all three are empty, return a
     `validation.ValidationError` before calling `buildSearchByErrorJQL`.
   - Apply defaults and cap **before** calling `ValidateMaxResults`: if `maxResults ≤ 0`
     set it to 50; then `if maxResults > 100 { maxResults = 100 }`. After clamping,
     call `validation.ValidateMaxResults("maxResults", maxResults)` as a safety net
     (it will not error given a value in [1, 100]).
   - Call `buildSearchByErrorJQL`; return error on validation failure.
   - Call `c.SearchJQL(ctx, jql, maxResults, "", fields)`.
   - Follow `logger.WithOperation("jira_search_by_error").Info(...)` pattern.
5. Register `mcp.AddTool(server, ...)` inside `RegisterSupportTools`.
6. Add call `tools.RegisterSupportTools(server, client, logger)` in
   `cmd/jira-mcp/main.go` after the existing tool registrations.
7. Write table-driven tests in `internal/tools/jira_support_test.go`
   using `testutil.NewMockServer()`:
   - Single `errorMessage` input → correct JQL clause.
   - `exceptionClass` input → correct JQL clause.
   - Multiple inputs → OR-combined clauses.
   - `project` filter → AND-appended correctly.
   - `component` filter → AND-appended correctly.
   - All inputs empty → validation error returned.
   - Malicious input (SQL injection pattern) → `SanitizeUserInput` blocks it; error returned.
   - Inner double-quote in input → escaped in JQL (`TestSearchByErrorQuoteEscape`): assert
     the **full JQL clause** matches exactly `text ~ "escaped-value"` with a single backslash
     before each inner quote — do not assert only that the output contains `\"`, as that
     would allow a double-escape bug (`\\\"`) to pass silently. Use a Go raw-string literal
     for the expected value to eliminate interpreter ambiguity:
     `assert.Equal(t, "text ~ \"has \\\"inner\\\" quote\"", jql)` is equivalent but
     error-prone; prefer the backtick form:
     ```go
     assert.Equal(t, `text ~ "has \"inner\" quote"`, jql)
     ```
   - Malicious `project` value (e.g. `PROJ"`) → `SanitizeProjectKey` blocks or strips
     the quote; resulting JQL contains no unbalanced quotes.
   - `maxResults` omitted → defaults to 50.

**Verification:**
```bash
go test -v -run TestSearchByError ./internal/tools/...
go test -race ./internal/tools/...
go build ./cmd/jira-mcp/...
go vet ./internal/tools/...
```
Expected: all tests pass; binary builds cleanly; race detector clean.

---

### T5A-02 — Fix `jira_text_search` default search fields

**Goal:** Change the default search fields from `[summary, description]` to
`[summary, description, comments]` so that stack traces stored in comments are included
in relevance scoring by default.

**Phase:** 5 / Workstream A
**Target version:** v1.14.0
**Dependencies:** None

**Expected changes:**
- `internal/search/fulltext.go` — `getSearchableFields()`: update default return slice
- `internal/tools/jira_text_search.go` — update tool description string to reflect new default

> **Note:** The JQL sent to Jira via `buildJQLQuery` currently uses per-token
> `(summary ~ "…" OR description ~ "…")` clauses — it does **not** use `text ~` globally.
> This means the Jira-side retrieval does **not** automatically include comment content in
> the candidate set. This change only affects the in-memory scoring pass once candidates are
> fetched. A future task (T5A-03) upgrades the JQL clause to `text ~` which does cover
> comments server-side. No change to `buildJQLQuery` is required for this task.

**Steps:**
1. In `getSearchableFields()` (`internal/search/fulltext.go` line 472), change the default
   return from `[]SearchableField{FieldSummary, FieldDescription}` to
   `[]SearchableField{FieldSummary, FieldDescription, FieldComments}`.
2. Update the `jira_text_search` tool description in `internal/tools/jira_text_search.go`
   to state that summary, description, **and comments** are searched by default.
3. Add a new test function `TestDefaultSearchFields` in `internal/search/fulltext_test.go`
   with two table cases:
   - No `fields` specified → `SearchedIn` includes `"comments"`.
   - `fields: [FieldSummary]` specified explicitly → `SearchedIn` does **not** include
     `"comments"` (the explicit override behaviour must not be broken by the default change).
4. Add a third test case to `TestDefaultSearchFields`: issue with empty description but
   a comment containing the query token → the issue appears in results and `SearchedIn`
   includes `"comments"`. This covers the primary user-facing fix (stack traces stored
   in comments surface as matches) and is required by `validation.md` acceptance criterion 3.

**Verification:**
```bash
go test -v -run TestDefaultSearchFields ./internal/search/...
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
- `internal/search/fulltext.go` — `FullTextSearchRequest`: add `VerbatimMode bool` field;
  update `buildJQLQuery()` and `Search()` to use it
- `internal/tools/jira_text_search.go` — set `VerbatimMode = !in.FuzzyMatch` when building
  `FullTextSearchRequest`

**Design:**
- `VerbatimMode bool` is the flag on `FullTextSearchRequest`. The `TextSearchInput.FuzzyMatch`
  (already present) drives it: `VerbatimMode = !in.FuzzyMatch`.
  **Confirmed:** `FuzzyMatch bool` already exists at line 24 of `jira_text_search.go`.
  No struct change needed.
- When `VerbatimMode == true`:
  - Skip `tokenize()` entirely.
  - Escape literal `"` chars in `req.Query` as `\"`.
  - Emit a **single** JQL text clause: `text ~ "escaped-query"`.
  - Project, issue type, and status filters are still appended normally.
- When `VerbatimMode == false` (default): existing token-by-token behaviour is unchanged.
- An empty query (`strings.TrimSpace(req.Query) == ""`) must still return an error
  regardless of `VerbatimMode`. **Note:** the existing guard at lines 98–100 already fires
  before any mode check, so this works without adding new code — do **not** add a duplicate
  empty-query guard inside the VerbatimMode branch.

**Steps:**
1. Add `VerbatimMode bool` to `FullTextSearchRequest` in `internal/search/fulltext.go`.
2. In `Search()`, guard the `tokenize` call and the `len(tokens) == 0` check together
   inside a `!req.VerbatimMode` branch. The restructured block must look like:

   ```go
   var tokens []string
   if !req.VerbatimMode {
       tokens = e.tokenize(req.Query, req.CaseSensitive)
       if len(tokens) == 0 {
           return nil, fmt.Errorf("no valid search terms found")
       }
   }
   ```

   In verbatim mode, scoring must use a different strategy: pass `req` (with
   `VerbatimMode == true`) into `scoreResults` → `scoreIssue` → `calculateFieldScore`
   (or equivalent). Inside `calculateFieldScore`, the verbatim branch **must execute
   before the token loop** — when `tokens` is nil (verbatim mode skips tokenisation),
   the `for _, queryToken := range tokens` loop body never runs, so any verbatim
   check placed inside the loop will silently score zero for every issue even when the
   phrase is present. The required structure for `calculateFieldScore` is:

   ```go
   func (e *FullTextEngine) calculateFieldScore(fieldText string, tokens []string, req FullTextSearchRequest) float64 {
       if !req.CaseSensitive {
           fieldText = strings.ToLower(fieldText)
       }
       if req.VerbatimMode {
           query := req.Query
           if !req.CaseSensitive { query = strings.ToLower(query) }
           if strings.Contains(fieldText, query) {
               return 1.0
           }
           return 0.0
       }
       // ... existing token loop ...
   }
   ```

   > **Critical:** The `VerbatimMode` flag **must be propagated** from `Search()` down into
   > `scoreIssue` / `calculateFieldScore`. Thread it by passing `req.VerbatimMode` as a
   > `bool` parameter to `scoreIssue` and `calculateFieldScore` — do **not** use a closure
   > or package-level state (either would introduce data races under the race detector).
   > Placing the verbatim scoring only at the `Search()` call site without threading the
   > flag into the scoring helpers means the token loop still runs — and will score zero
   > for queries containing only stop words (e.g. `query: "the"`) after T5A-06 removes
   > tokens from the stop-word list.
   >
   > **Silent-failure guard:** In verbatim mode `tokens` is `nil`. The token loop
   > `for _, queryToken := range tokens` iterates zero times, so any scoring logic
   > placed inside (or after) the loop will never fire. The verbatim branch in
   > `calculateFieldScore` must appear **before** the token loop, not inside it.

3. In `buildJQLQuery()`, add a `VerbatimMode` branch at the top:
   - Escape inner `"` in `req.Query` as `\"`.
   - Build `text ~ "escaped-query"` as the sole text clause — must start with `text ~`
     (not `summary ~` or `description ~`).
   - Append project/issue-type/status filters and `ORDER BY updated DESC` as usual.
4. In `jira_text_search.go` handler, set `searchReq.VerbatimMode = !in.FuzzyMatch`.
5. Add table-driven tests in `internal/search/fulltext_test.go` or
   `internal/search/fulltext_search_test.go`:
   - `fuzzyMatch: false` with `"java.lang.NullPointerException"` → single
     `text ~ "java.lang.NullPointerException"` clause; JQL must start with `text ~`
     (assert it does **not** start with `summary ~` or `description ~`).
   - `fuzzyMatch: false` with input containing `"` chars → inner quotes escaped.
   - `fuzzyMatch: true` → multiple token clauses as before (regression guard).
   - `fuzzyMatch: false` with empty query → error returned. Assert that the error message
     is **identical** to the non-verbatim empty-query error (i.e. the existing guard at
     lines 98–100 fires, not a new error added inside the verbatim branch). This prevents
     an implementer from inadvertently adding a duplicate guard that changes the error
     string, which would break callers that match on the error text.
   - **Verbatim multi-word phrase — silent-failure guard:** call `Search()` with
     `VerbatimMode: true` (i.e. `fuzzyMatch: false`) and a multi-word query such as
     `"java.lang.NullPointerException in thread"`. Provide one mock issue whose
     description contains that exact phrase. Assert `len(results) > 0`. This test
     specifically guards against the empty-tokens-silent-failure bug where the token
     loop runs zero iterations and every issue scores zero even when the phrase is present.
   - **Verbatim case-insensitive:** `fuzzyMatch: false`, `caseSensitive: false`, query
     `"OutOfMemoryError"`, issue description `"outofmemoryerror in heap"` → result returned
     (confirms the `strings.ToLower` path fires before the token loop).
   - **Fuzzy fallback only in token mode:** verbatim mode with a query shorter than 3 tokens
     must NOT invoke `FuzzyMatcher.CalculateSimilarity` — this fallback applies only when
     `VerbatimMode == false`. Add a comment in the implementation: `// fuzzy fallback only in token mode`.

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
fails on a `map[string]any` ADF tree. Fix both extraction sites so ADF content is
converted to a plain-text string before scoring.

**Phase:** 5 / Workstream A
**Target version:** v1.14.0
**Dependencies:** None

**Expected changes:**
- `internal/search/fulltext.go` — `extractFieldText()` `FieldDescription` and `FieldAll`
  cases; `ExtractADFText()` helper (verify it is already exported before adding — see Step 1)

**Design:**
```go
// ExtractADFText recursively walks an ADF node tree and concatenates text leaf nodes.
// Exported so package tools can call search.ExtractADFText from jira_support.go.
func ExtractADFText(node map[string]any) string
```
- If `fields["description"].(string)` succeeds → return as-is (legacy plain text).
- Else if `fields["description"]` is a `map[string]any` → call `ExtractADFText(node)`.
- `ExtractADFText` walks the `content` array recursively:
  - For nodes where `type == "text"`, append the `text` field value.
  - For all other nodes, recurse into their `content` array.
  - A nil or empty `content` array terminates recursion cleanly.
- The `FieldAll` case in `extractFieldText()` uses the same string-then-ADF fallback
  for the description component (it currently uses a plain `.(string)` assert there too).
  In the `FieldAll` case, both the `.(string)` branch and the `.(map[string]any)` ADF
  branch must write their result to the **same** `allText` builder — do not add a separate
  `if` block that returns early, as that would short-circuit the remaining fields
  (comments, attachments) being written to the builder.
- `extractCommentsText()` already does `.(string)` on comment body — leave unchanged
  (Jira Cloud comment bodies are returned as plain text in the `comment.comments[].body`
  field even when the UI uses ADF).

**Steps:**
1. **Verify first:** Check whether `ExtractADFText(node map[string]any) string` is already
   exported in `internal/search/fulltext.go`. If it exists and is exported, skip to Step 2.
   If it does not exist, add it. Do **not** create a duplicate declaration.
2. Update the `FieldDescription` case in `extractFieldText()`:
   - Try `.(string)` first; if ok, return it.
   - Try `.(map[string]any)` next; if ok, return `ExtractADFText(node)`.
3. Update the `FieldAll` case in `extractFieldText()`:
   - Apply the same string-then-ADF fallback for the `description` component; both branches
     must write to the same `allText` builder (not return early).
4. Fix the `description` assignment in `scoreIssue` (the call site that populates
   `SearchResult.Description`). This is a separate fix from Steps 2–3, which fix
   scoring. Currently `scoreIssue` reads:
   ```go
   description, _ := fields["description"].(string)
   result := &SearchResult{ ..., Description: description, ... }
   ```
   After Steps 2–3 fix `extractFieldText`, ADF issues will score > 0 and appear in
   results — but `SearchResult.Description` will be an empty string for those issues
   because the bare `.(string)` assertion silently fails on a `map[string]any` ADF tree.
   Fix the assignment to use the same string-or-ADF fallback:
   ```go
   var description string
   if s, ok := fields["description"].(string); ok {
       description = s
   } else if node, ok := fields["description"].(map[string]any); ok {
       description = ExtractADFText(node)
   }
   result := &SearchResult{ ..., Description: description, ... }
   ```
5. Write table-driven tests in `internal/search/fulltext_test.go`:
   - ADF description with known exception class → non-zero score returned (`FieldDescription`
     path).
   - **ADF description via `FieldAll` path → non-zero score returned** (this is a separate
     code path and needs its own test case; do not rely on the `FieldDescription` case to
     cover it).
   - Plain-text description → existing behaviour preserved.
   - Nested ADF content (paragraphs inside a doc) → all text nodes concatenated.
   - Empty ADF doc (`content: []`) → returns `""` without panic.
   - Nil description field → returns `""` without panic.
   - **ADF description → `SearchResult.Description` is non-empty:** construct an issue
     with an ADF description containing plain text, run a search that returns it, and
     assert that `result.Description != ""`. This guards the Step 4 fix and ensures
     that the scoring fix (Steps 2–3) and the result-population fix (Step 4) are both
     tested independently.

**Verification:**
```bash
go test -v -run TestADFExtraction ./internal/search/...
go test -race ./internal/search/...
go vet ./internal/search/...
```
Expected: ADF description containing a search token contributes a non-zero field score;
no panics on edge-case inputs.

---

### T5A-05 — Enrich `parse_jira_query` with exception-class pattern detection

**Goal:** Add a pre-processing pass to `ParseQuery` so that queries containing exception
or error class names (e.g. `NullPointerException`, `OutOfMemoryError`) produce a
`text ~ "ClassName"` JQL clause rather than being discarded as unrecognised tokens.

**Phase:** 5 / Workstream A
**Target version:** v1.14.0
**Dependencies:** None

**Expected changes:**
- `internal/ai/query_parser.go` — `detectExceptionClasses()` helper; pre-processing step
  in `ParseQuery`; `ParsedQuery` data model change to support multiple text clauses

**Design:**
- Regex: `\b[A-Z][a-zA-Z0-9]*(?:Exception|Error|Fault|Panic)\b`
- `ParsedQuery` currently holds a single `TextQuery string`. To support OR-combined
  `text ~` clauses for multiple exception classes while preserving the existing
  `TextQuery` field, add:
  ```go
  ExceptionClasses []string // detected exception/error class names
  ```
- Update `ToJQL()` to emit `text ~ "ClassName"` clauses (OR-combined in parentheses)
  for each entry in `ExceptionClasses`, ANDed with other clauses. The `ExceptionClasses`
  block must appear **after** the `TextQuery` clause and **before** the trailing
  `ORDER BY` in the final JQL string (i.e. appended in the clause loop after status,
  priority, assignee, project, text). Keeping a fixed ordering prevents non-deterministic
  JQL output that breaks snapshot-based tests.
- `detectExceptionClasses(query string) (classes []string, remaining string)`:
  - Find all matches of the exception regex.
  - **Deduplicate** the match list before returning it — if the same class name appears
    more than once in the input (e.g. `"NullPointerException caused NullPointerException"`),
    `ExceptionClasses` must contain it only once; `ToJQL()` must not emit duplicate
    `text ~ "ClassName"` clauses.
  - Return the deduplicated list and the query with those matches removed (so the main
    parser does not re-interpret them as status/priority tokens).
- In `ParseQuery`, call `detectExceptionClasses` **before** temporal and token extraction;
  store matches in `result.Parsed.ExceptionClasses`; use the returned `remaining` for
  the rest of the parse pipeline.

**Steps:**
1. Add `ExceptionClasses []string` to `ParsedQuery` in `internal/ai/query_parser.go`.
2. Add `detectExceptionClasses(query string) ([]string, string)` to `query_parser.go`.
   Deduplicate matches using a `map[string]struct{}` seen-set before appending to the
   returned slice.
3. Update `ToJQL()` to emit OR-combined `text ~ "..."` clauses for `ExceptionClasses`
   appended after the `TextQuery` clause (AND-appended with the rest of the JQL, before
   `ORDER BY`).
4. In `ParseQuery`, insert the `detectExceptionClasses` call at the top of the function,
   before the temporal extraction block. Assign returned classes to
   `result.Parsed.ExceptionClasses` and reassign `remaining`.
5. Write table-driven tests in `internal/ai/query_parser_test.go`:
   - Query with `NullPointerException` → `ExceptionClasses` contains it;
     `ToJQL()` includes `text ~ "NullPointerException"`.
   - Query with `OutOfMemoryError` and `StackOverflowError` → both in `ExceptionClasses`;
     `ToJQL()` emits two OR-combined `text ~` clauses.
   - Duplicate class: `"NullPointerException caused NullPointerException"` →
     `ExceptionClasses` contains exactly one entry; `ToJQL()` emits exactly one
     `text ~ "NullPointerException"` clause.
   - Mixed: both `ExceptionClasses` and `TextQuery` non-empty (e.g.
     `"NullPointerException connection refused"`) → both a `text ~ "NullPointerException"`
     block and the `TextQuery` clause are present in the output JQL; neither gates on
     the absence of the other. Assert the **full JQL string** matches a specific expected
     value (or regex) that places the `TextQuery` clause **before** the `ExceptionClasses`
     block, which must appear **before** `ORDER BY` — this enforces the fixed ordering
     contract and prevents non-deterministic output from breaking snapshot-based tests.
   - Plain keyword query (`"connection refused"`) → `ExceptionClasses` empty; normal parse.
   - Mixed: `"NullPointerException in project SUPPORT"` → class detected, project extracted,
     remainder does not re-parse the class name.
   - Class is removed from `TextQuery` / remaining text (regression guard against
     double-interpretation).

**Verification:**
```bash
go test -v -run TestParseQueryExceptionDetection ./internal/ai/...
go test -race ./internal/ai/...
go vet ./internal/ai/...
```
Expected: exception-class tokens produce `text ~` clauses; plain tokens unaffected; `ToJQL`
output is valid JQL.

---

### T5A-06 — Stop-word list audit ✅

**Goal:** Remove tokens from `buildStopWords()` that are semantically significant in
technical error contexts. The current stop-word list in `internal/search/fulltext.go`
includes `"at"` and `"in"` as well as `"off"`, `"up"`, and other tokens that may appear
in package paths, stack-trace frames, or error descriptions.

**Phase:** 5 / Workstream A
**Target version:** v1.14.0
**Dependencies:** T5A-02

**Expected changes:**
- `internal/search/fulltext.go` — `buildStopWords()`: remove the specific tokens listed below

**Tokens to remove** (all currently present in the list; verified against the code):
`"at"`, `"in"`, `"off"`, `"up"`, `"out"`, `"down"`, `"over"`, `"under"`, `"once"`, `"then"`

**Rationale per token:**
- `"at"` — stack-trace frame marker (`at com.example.Foo.bar`)
- `"in"` — error context (`error in module`, `in progress` already consumed earlier)
- `"off"`, `"up"`, `"out"`, `"down"` — directional words that appear in exception messages
- `"over"`, `"under"`, `"once"`, `"then"` — sequencing words found in error descriptions

**Tokens that must stay** (genuinely non-informative): `"a"`, `"an"`, `"the"`, `"is"`,
`"be"`, `"was"`, `"will"`, `"with"`, `"would"`, `"could"`, `"should"`, `"can"`, `"may"`,
`"might"`, `"must"`, `"shall"`, `"this"`, `"these"`, `"those"`, `"they"`, `"them"`,
`"their"`, `"there"`, `"where"`, `"when"`, `"what"`, `"who"`, `"why"`, `"how"`,
`"which"`, `"while"`, `"during"`, `"before"`, `"after"`, `"above"`, `"below"`, `"that"`,
`"and"`, `"are"`, `"as"`, `"by"`, `"for"`, `"from"`, `"has"`, `"he"`, `"its"`, `"of"`,
`"on"`, `"to"`, `"further"`, `"again"`.

> **Note on `"again"`:** `"again"` is currently in the stop-word list but is intentionally
> **kept** — it does not appear in typical error strings and removing it would not help
> support search. Do not remove it. It belongs in the "must stay" list above.

> **Note on `"io"` and `"db"`:** Neither `"io"` nor `"db"` is currently in `buildStopWords()`
> (verified against the code). They survive tokenisation via the dot-split tokeniser, not
> because they were ever stop-words. The `validation.md` acceptance criterion
> `"'io' preserved — tokenise 'java.io.IOException' → tokens include io"` tests the
> tokeniser path only — no stop-word removal for these tokens is needed or intended.

**Steps:**
1. In `buildStopWords()`, remove the tokens listed in **Tokens to remove** above.
2. Add a regression test in `internal/search/fulltext_test.go` with the following
   **separate, isolated** test inputs (do not share input strings across assertions that
   test different concerns):
   - (a) **Stop-word removal:** Tokenising `"error at com.example.Foo"` must include `"at"` —
     this asserts that `"at"` was correctly removed from the stop-word list. Use an input
     that does not contain `"io"` or `"db"` to keep this assertion independent of the
     dot-split behaviour.
   - (b) **Dot-split tokeniser** (separate test input, unrelated to stop-word change):
     Tokenising `"io.db.connect"` (no leading error word, no stop-word overlap) must include
     both `"io"` and `"db"` — this is a pure regression guard for `tokenSplitRegex`
     splitting on `.`. Because `"io"` and `"db"` are **not** stop-words, this assertion
     is independent of the stop-word changes in Step 1.
   - Tokenising `"the issue is a bug"` must strip `"the"`, `"is"`, `"a"`.
   - Tokenising `"connection refused in module"` must preserve `"in"`.
3. Confirm the existing `TestTokenize` suite (if present) still passes.

**Verification:**
```bash
go test -v -run TestTokenize ./internal/search/...
go test -v -run TestStopWords ./internal/search/...
go test -race ./internal/search/...
```
Expected: error-context tokens survive tokenisation; common stop-words still removed.

---

### T5B-01 — New tool: `jira_find_similar_issues`

**Goal:** Given a reference issue key or a free-text error snippet, return other Jira issues
grouped by similarity band, helping support engineers quickly identify duplicates or
related reports.

**Phase:** 5 / Workstream B
**Target version:** v1.15.0
**Dependencies:** T5A-01 (uses `buildSearchByErrorJQL` logic), T5A-04 (ADF fix for accurate
description scoring)

**Expected changes:**
- `internal/tools/jira_support.go` — add `registerFindSimilarIssuesTool` called from
  `RegisterSupportTools`

**Design:**

```go
type FindSimilarIssuesInput struct {
    IssueKey     string `json:"issueKey,omitempty"`
    ErrorSnippet string `json:"errorSnippet,omitempty"`
    Project      string `json:"project,omitempty"`
    MaxResults   int    `json:"maxResults,omitempty"`
}

type SimilarIssueGroup struct {
    Band            string        `json:"band"`            // "high" | "medium" | "low"
    Issues          []SearchIssue `json:"issues"`
    SuggestedLink   string        `json:"suggestedLink"`   // "duplicateOf" | "relatesTo"
    SimilarityScore float64       `json:"similarityScore"` // average Jaccard score of issues in this band
}

type FindSimilarIssuesOutput struct {
    Groups []SimilarIssueGroup `json:"groups"`
    Seed   string              `json:"seed"` // seed issue key or "(snippet)"
}
```

- At least one of `issueKey` or `errorSnippet` must be non-empty; return a
  `validation.ValidationError` at the handler level if both are absent.
- If `issueKey` provided: validate with `validation.ValidateIssueKey`; fetch the issue
  via `c.SearchJQL(ctx, "key = \"KEY\"", 1, "", ["summary","description"])` to get the
  seed text (summary + description, with ADF description handled via `search.ExtractADFText`
  — verify this function is exported and present before calling it; see T5A-04 Step 1).
- If `errorSnippet` provided: use it directly as seed text. **Truncate the seed text**
  before passing it as `ErrorMessage` to `buildSearchByErrorJQL`: take the first
  newline-delimited line; if that first line exceeds 255 characters, truncate at 255.
  Passing a full multi-paragraph description as a quoted JQL phrase will return zero Jira
  results; the first line (capped at 255 chars) is sufficient to identify matching candidates.
- Build candidate issues via the same JQL builder used in T5A-01
  (`buildSearchByErrorJQL`); pass the (truncated) seed text as `ErrorMessage`.
  Note: `buildSearchByErrorJQL` is a package-level function in the same
  `internal/tools/jira_support.go` file — it is directly accessible from
  `registerFindSimilarIssuesTool` without any import or export change.
- Score each candidate against the seed using **tokenised set overlap (Jaccard similarity)**
  rather than full-string Levenshtein. Full-string `CalculateSimilarity` saturates when seed
  and candidate lengths differ significantly (e.g. full description vs summary-only), causing
  most results to score near zero. Use the following approach:
  1. Build the **candidate text** from Jira fields as `summary + "\n" + description` only.
     Do **not** include comments, attachments, or any other fields in this task. This keeps
     similarity scoring aligned with the seed-issue fetch in the `issueKey` path and limits
     the scope of the first implementation.
  2. Extract token sets for seed and candidate using `engine.Tokenize(text, false)` where
     `engine` is a `*search.FullTextEngine` obtained via
     `search.NewFullTextEngine(nil, search.NewFuzzyMatcher(search.FuzzyMatchConfig{}))`.
     Use the exported `Tokenize` method (verify it is present in
     `internal/search/fulltext.go` before using it);
     do **not** call the unexported `tokenize` method.
  3. Compute Jaccard similarity: `|intersection| / |union|`. **Guard against
     division-by-zero:** if `|union| == 0` (both token sets are empty — e.g. all tokens
     were stop words), return score `0.0` without dividing.
  4. Fall back to `search.NewFuzzyMatcher(search.FuzzyMatchConfig{TypoTolerance: 2}).CalculateSimilarity`
     only for very short inputs (fewer than 3 tokens).
  Instantiate the `FuzzyMatcher` and `FullTextEngine` locally inside
  `registerFindSimilarIssuesTool` (do not depend on the package-level var in
  `jira_text_search.go`).
- Group into bands: high ≥ 0.8, medium ≥ 0.5, low ≥ 0.1; exclude score < 0.1.
- Exclude the seed issue itself from results (compare by key).
- `SuggestedLink`: `"duplicateOf"` for high band; `"relatesTo"` for medium and low.
- Default `maxResults` to 20 when ≤ 0; cap at 50.

> **Note on exported `Tokenize`:** `search.(*FullTextEngine).Tokenize` is already exported
> in `internal/search/fulltext.go` (verified). It delegates to the unexported `tokenize`
> method; behaviour is identical. **If for any reason it is missing when you check,** add
> the exported wrapper before proceeding:
> ```go
> // Tokenize exposes the internal tokenise pipeline for external callers.
> func (e *FullTextEngine) Tokenize(text string, caseSensitive bool) []string {
>     return e.tokenize(text, caseSensitive)
> }
> ```
> Do not call the unexported `tokenize` method from outside the package.

**Steps:**
1. Add `registerFindSimilarIssuesTool(server, c, logger)` function in `jira_support.go`;
   call it from `RegisterSupportTools`.
2. Define `FindSimilarIssuesInput`, `FindSimilarIssuesOutput`, `SimilarIssueGroup` structs
   (reuse `SearchIssue` from T5A-01).
3. Implement seed extraction:
   - At the top of the handler, validate that at least one of `issueKey` or
     `errorSnippet` is non-empty; return a `validation.ValidationError` if both
     are absent.
   - If `issueKey`: validate with `validation.ValidateIssueKey`, fetch via
     `c.SearchJQL`, extract summary + description (call `search.ExtractADFText(node)` for
     ADF descriptions — uses the exported helper added in T5A-04 Step 1). Compose the
     seed text as `summary + "\n" + description`. **Then truncate before passing to
     `buildSearchByErrorJQL`:** take the substring up to and including the first `"\n"`
     (i.e. the summary line), and if that substring exceeds 255 characters, truncate at
     255. This is identical to the `errorSnippet` truncation applied in the Design section
     above. A full multi-paragraph description passed as a quoted JQL phrase will return
     zero Jira results; the first line capped at 255 chars is sufficient to identify
     matching candidates. Apply the truncation with:
     ```go
     // truncate: first newline or 255 chars, whichever comes first
     seedText := summary + "\n" + description
     if idx := strings.Index(seedText, "\n"); idx >= 0 {
         seedText = seedText[:idx]
     }
     if len(seedText) > 255 {
         seedText = seedText[:255]
     }
     ```
   - If `errorSnippet`: use directly (the Design section already specifies truncation
     for this path — apply the same truncation logic shown above).
4. Build candidate set: reuse `buildSearchByErrorJQL` with seed text as `ErrorMessage`.
5. Instantiate `search.FuzzyMatcher` locally; score each candidate; group into bands;
   exclude seed.
- If `issueKey` is provided and `c.SearchJQL` returns 0 issues (typo, wrong project, etc.),
  the handler must return a clear `"issue not found"` error. Do not proceed to call
  `buildSearchByErrorJQL` with an empty seed — that would surface a confusing
  `"at least one field required"` JQL validation error to the caller.

6. Write table-driven tests in `internal/tools/jira_support_test.go` using mock HTTP:
   - Two issues with overlapping exception class → seed excluded; other in "high" band.
   - Seed issue absent from results (key exclusion).
   - `errorSnippet` path → candidates returned in bands.
   - **Candidate-text composition regression:** similarity scoring uses `summary + "\n" + description`
     only. Construct a candidate whose comments contain strong overlap with the seed but whose
     summary/description do not; assert it does **not** score into any returned band. This guards
     the task boundary and prevents later accidental expansion to comments/attachments without an
     explicit task.
   - Neither `issueKey` nor `errorSnippet` provided → validation error.
   - `issueKey` not found (SearchJQL returns 0 issues) → handler returns a clear
     `"issue not found"` error, not a JQL validation error.
   - High-band issue → `SuggestedLink == "duplicateOf"`.
   - Medium-band issue → `SuggestedLink == "relatesTo"`.
   - **Jaccard boundary:** two issues whose token sets share exactly 4 out of 5 tokens
     (Jaccard = 4/5 = 0.80) → "high" band; two issues whose sets share exactly 4 out of
     6 tokens (Jaccard ≈ 0.667 < 0.80, ≥ 0.50) → "medium" band. This guards against
     threshold drift during future refactors.
   - **`issueKey` seed truncation — JQL phrase length guard:** construct a mock issue
     whose description is 300 characters long (all ASCII, no newlines). Assert that
     the JQL phrase passed to the mock server contains a `text ~` clause whose quoted
     string does not exceed 255 characters. This guards against untruncated long
     descriptions producing zero results from Jira's JQL limit.

**Verification:**
```bash
go test -v -run TestFindSimilarIssues ./internal/tools/...
go test -race ./internal/tools/...
go vet ./internal/tools/...
```
Expected: groups correctly partitioned; seed excluded; race detector clean.

---

### T5B-02 — Add `component` and `label` group-by to `jira_generate_report` ✅

**Goal:** Support engineers group errors by component and label. Add these two group-by
options to `jira_generate_report`.

**Phase:** 5 / Workstream B
**Target version:** v1.15.0
**Dependencies:** None

**Expected changes:**
- `internal/reports/generator.go` — `extractGroupKey()`: add `"component"` and `"label"` cases
- `internal/validation/validators.go` — `ValidateSearchGroupBy()`: add `"component"` and
  `"label"` to allowed values
- `internal/tools/jira_export.go` — `GenerateReport` handler: add `"component"` and
  `"label"` to `fields` slice in the `SearchJQL` call so the data is available for grouping

**Design for `extractGroupKey` additions:**
```go
case "component":
    // components is []any of {"name":"..."} objects; take the first, fallback "none"
    if components, ok := fields["components"].([]any); ok && len(components) > 0 {
        if comp, ok := components[0].(map[string]any); ok {
            if name, ok := comp["name"].(string); ok && name != "" {
                return name
            }
        }
    }
    return "none"
case "label":
    // labels is []any of strings; take the first, fallback "unlabelled"
    if labels, ok := fields["labels"].([]any); ok && len(labels) > 0 {
        if label, ok := labels[0].(string); ok && label != "" {
            return label
        }
    }
    return "unlabelled"
```

> **Step ordering is mandatory:** Steps must be executed in the order listed. In particular,
> Step 2 (validator update) must be applied before Step 3 (handler gate). If Step 3 is
> written first, calling `ValidateSearchGroupBy("groupBy", "component")` will return a
> validation error — the new values are not yet in the allowed list — and the tool will be
> broken during development. Complete Step 2, run `go test ./internal/validation/...` to
> confirm it passes, then proceed to Step 3 and then Step 4.

**Steps:**
1. In `extractGroupKey()` (`internal/reports/generator.go`), add `"component"` and
   `"label"` cases as shown above.
2. In `ValidateSearchGroupBy()` (`internal/validation/validators.go`), add `"component"`
   and `"label"` to the `allowedValues` slice.
3. In the `jira_generate_report` handler in `internal/tools/jira_export.go`, add a
   `validation.ValidateSearchGroupBy` call for `in.GroupBy` when it is non-empty.
   **Note:** `jira_generate_report` currently has no `groupBy` validation gate — an
   invalid value silently falls through to `extractGroupKey`'s `default` case. This step
   is required in addition to updating the validator.
   **Insertion point:** place this `ValidateSearchGroupBy` call **after** the `validTypes`
   map check (which validates `reportType`) and **before** the `in.MaxResults` defaulting
   block. This ordering ensures that an invalid `reportType` is rejected first (giving the
   caller a clearer error), and that a valid `reportType` with an invalid `groupBy` is
   caught before any defaulting or downstream work begins. Insert immediately after the
   `validTypes` block with the comment `// validate groupBy if provided`.
4. In the `jira_generate_report` handler in `internal/tools/jira_export.go`, **always**
   add `"components"` and `"labels"` to the `fields` slice passed to `c.SearchJQL` — do
   not conditionally append them only when `groupBy` matches. Always-appending is simpler,
   avoids conditional logic that can silently miss the field, and has negligible overhead.
   **Known limitation:** For multi-component / multi-label issues (e.g.
   `labels: ["payments", "auth"]`), `extractGroupKey` currently takes only the **first**
   value and falls back to `"none"` / `"unlabelled"` for the rest. An issue with multiple
   labels will only appear under its first label and is invisible in other groups. This is
   an intentional first-value-only design choice. Document it in the tool description so
   users are not surprised.
5. Write table-driven tests in `internal/reports/generator_test.go` (or existing test file):
   - Issue with `components: [{"name":"auth"}]` and `groupBy: "component"` → grouped under
     `"auth"`.
   - Issue with no components and `groupBy: "component"` → grouped under `"none"`.
   - Issue with `labels: ["payments"]` and `groupBy: "label"` → grouped under `"payments"`.
   - Issue with no labels and `groupBy: "label"` → grouped under `"unlabelled"`.
   - `ValidateSearchGroupBy("groupBy", "component")` → no error.
   - `ValidateSearchGroupBy("groupBy", "label")` → no error.
   - `ValidateSearchGroupBy("groupBy", "invalid")` → validation error.
   - Invalid `groupBy` value (e.g. `"freeform"`) passed to the `jira_generate_report`
     tool handler → validation error returned (guards the new Step 3 gate).
     **Note:** Use a value that is genuinely invalid (not `"assignee"`, which is a
     currently-accepted `groupBy` value and would not trigger a validation error).
6. Write a mock-HTTP test in `internal/tools/jira_export_test.go` that calls the
   `jira_generate_report` handler with `groupBy: "component"` and asserts the mock server
   receives a request with `fields` containing **all required fields**: `"components"`,
   `"labels"`, `"summary"`, `"status"`, `"priority"`, `"assignee"`, `"project"`,
   `"created"`, `"updated"`. This guards against any prior field being accidentally
   dropped and against Step 4 being missed.
   **Test assertion approach:** Parse the `fields` query parameter from the mock request
   URL into a `map[string]bool` set, then assert each required key is present using set
   membership (`assert.True(t, fieldsSet["components"])`). Do **not** decode `fields` as
   a slice and check for a specific order — the handler builds `fields` as a
   `[]string` literal and future reordering of that literal would silently pass a
   slice-order-sensitive assertion. A set-based assertion catches any missing key
   regardless of order.

**Verification:**
```bash
go test -v -run TestGroupBy ./internal/reports/...
go test -v -run TestGroupBy ./internal/validation/...
go test -v -run TestGenerateReportGroupByComponent ./internal/tools/...
go test -race ./internal/reports/... ./internal/validation/... ./internal/tools/...
go vet ./internal/reports/... ./internal/tools/...
```
Expected: `component` and `label` group-by produce correct groupings; unset field falls
back gracefully; validator accepts new values; handler passes `"components"` in fields.

---

### T5C-01 — Add 6 support-oriented built-in templates ✅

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
   Each entry must have:
   - `Category: "support"`
   - `Shared: true`
   - `Owner: "system"` (confirmed present as field `Owner string` on `CreateTemplateInput`
     in `internal/search/templates.go:36`)

   > **Owner field backfill — mandatory:**
   > The 10 existing built-in templates in `GetBuiltInTemplates()` currently have `Owner`
   > as its zero value (`""`). The new 6 templates must set `Owner: "system"`. To keep
   > the slice consistent — and to prevent callers that iterate `GetBuiltInTemplates()`
   > and check `Owner != ""` from silently skipping the 10 existing entries — **backfill
   > `Owner: "system"` to all 10 existing entries. This backfill is mandatory, not
   > optional.** The "either approach" of leaving the asymmetry with a comment is no
   > longer acceptable; the asymmetry would propagate tech debt to every future caller.
   - `Parameters`: one entry per `{{placeholder}}` in the template, with correct `Type`
     (`"string"` or `"number"` for `{{days}}`), `Required: true`, and a clear `Description`.
   - The `{{days}}` parameter must include `DefaultValue: "30"` to match the existing
     `"Recently Updated Issues"` template pattern (which uses `DefaultValue: "7"`).
     Without a `DefaultValue`, MCP clients that auto-render template forms show a required
     number field with no hint.
2. Add unit tests in `internal/search/templates_test.go`:
   - Obtain a `*TemplateManager` instance before calling `GetBuiltInTemplates()`.
     `GetBuiltInTemplates()` is a **method on `*TemplateManager`**, not a standalone
     function — a test calling `GetBuiltInTemplates()` without a receiver will not compile.
     Use: `m := search.NewTemplateManager(nil, nil); templates := m.GetBuiltInTemplates()`.
   - `len(templates) == 16` — must be checked explicitly to catch a name collision where a
     new template silently overwrites an existing one (a name-only check would not catch this).
   - The slice contains all 6 new entries by name.
   - Every new entry has `Category == "support"`, `Shared == true`, and `Owner == "system"`.
   - Every entry in the returned slice (all 16) has `Owner == "system"` — this asserts the
     mandatory backfill of the 10 existing entries was applied.
   - Template syntax is valid: calling `validateTemplate` on each entry returns `nil`.
   - The `{{days}}` parameter in the `"Customer-Reported Issues (Last N Days)"` template
     has `Type == "number"` **AND** `DefaultValue == "30"` — assert both fields, not just
     the type, because `validateTemplate` may not check `DefaultValue` and a typo would
     silently pass the `validateTemplate` assertion.
   - The names of pre-existing templates (e.g. `"Recently Updated Issues"`) are still
     present in the returned slice — assert at least the names of the original 10 templates
     so that an accidental deletion during this task is caught even if the total count
     remains 16 by coincidence.

**Note:** The existing built-in count is **10** entries (verified in code). After this
task the count will be **16**. The validation.md gate `"Count = 14 (8 existing + 6 new)"`
is stale and must be corrected in T5-08.

**Verification:**
```bash
go test -v -run TestBuiltInTemplates ./internal/search/...
go vet ./internal/search/...
```
Expected: 6 new templates present; category `"support"` set on all; template syntax valid.

---

### T5C-02 — New tool: `jira_error_pattern_report` ✅

**Goal:** Provide a frequency histogram and open/resolved split for a specific error
pattern, answering "how often does this error occur and is it getting worse?".

**Phase:** 5 / Workstream C
**Target version:** v1.16.0
**Dependencies:** T5A-01 (`jira_search_by_error` establishes the candidate-set pattern)

**Expected changes:**
- `internal/reports/error_pattern.go` — new file; `ComputeErrorPatternReport`
- `internal/tools/jira_support.go` — add `registerErrorPatternReportTool` to
  `RegisterSupportTools`
- `internal/reports/generator.go` — **read-only**; confirm `ComputeTrend` signature and
  `TrendBucket` struct before implementing `error_pattern.go`. Do not modify unless the
  call-site must adapt to a different signature.

**Design:**

```go
type ErrorPatternReportInput struct {
    JQL         string `json:"jql"`
    Granularity string `json:"granularity"` // "daily" | "weekly" | "monthly"
    StartDate   string `json:"startDate,omitempty"` // YYYY-MM-DD
    EndDate     string `json:"endDate,omitempty"`   // YYYY-MM-DD
}

type ErrorPeriodBucket struct {
    Period   string `json:"period"`
    NewCount int    `json:"newCount"`
}

type ErrorPatternReportOutput struct {
    Histogram        []ErrorPeriodBucket `json:"histogram"`
    FirstSeen        string              `json:"firstSeen"`        // RFC3339
    LastSeen         string              `json:"lastSeen"`         // RFC3339
    TotalCount       int                 `json:"totalCount"`
    OpenCount        int                 `json:"openCount"`
    ResolvedCount    int                 `json:"resolvedCount"`
    AffectedVersions []string            `json:"affectedVersions,omitempty"`
}
```

**Scope note:** Reopened-count tracking requires changelog API access
(`GET /issue/{key}/changelog`) which is not currently in `jira.Client`. This feature
is **deferred**. `ErrorPeriodBucket` carries only `NewCount`; a `ReopenedCount` field
may be added in a future task when changelog support is added.

- `ComputeErrorPatternReport` builds on `reports.ComputeTrend` for the histogram buckets:
  call `ComputeTrend(issues, granularity, timeRange)` and map `TrendBucket.Created` →
  `ErrorPeriodBucket.NewCount`.
- Compute `TotalCount = len(issues)` **before** passing to `ComputeTrend`. Compute
  `OpenCount` by iterating the raw slice directly. Do **not** derive `TotalCount` or
  `OpenCount` from `TrendReport.TotalCreated` — `ComputeTrend` filters issues outside the
  effective date range, so `TotalCreated` may be smaller than `len(issues)` when a date
  range is supplied.
- `OpenCount` = number of issues in the raw slice whose `resolutiondate` field is absent,
  JSON null, or an empty string. In Jira Cloud, an unresolved issue returns
  `"resolutiondate": null` (JSON null), which deserialises to Go `nil` — **not** an empty
  string. A bare `fields["resolutiondate"].(string) == ""` assertion will **panic** on a JSON
  null because the type assertion to `string` fails on `nil`. Use the comma-ok pattern:
  ```go
  v, ok := fields["resolutiondate"].(string)
  isOpen := !ok || v == ""
  ```
  where `!ok` covers both the `nil` and the entirely-missing-key cases.
- `ResolvedCount` = `TotalCount - OpenCount`.
- `FirstSeen` / `LastSeen` extracted from the min/max `created` dates across all issues.
- `AffectedVersions` aggregated from `versions[].name` (Jira "Affects Version" field — what
  broke) only. Do not include `fixVersions` here; `fixVersions` tracks where the issue was
  fixed, not which version is experiencing the error. For support triage, `versions` is the
  correct signal. The field `AffectedVersions` is deduplicated and sorted.
- Granularity is validated via `validation.ValidateEnum("granularity", value, []string{"daily","weekly","monthly"})`.
- `StartDate` / `EndDate` are parsed as `YYYY-MM-DD` and passed as `*reports.TimeRange`.
  Parse with `time.Parse("2006-01-02", s)` — this yields midnight UTC. This is acceptable
  because `ComputeTrend` groups issues into buckets by ISO date label (e.g. `"2026-07-01"`),
  not by sub-day boundaries; bucket boundaries are string-based, so UTC midnight is the
  correct and consistent choice. Do not use `time.ParseInLocation` with a local timezone.
  Invalid date format must return a `validation.ValidationError`.
- The tool's `SearchJQL` call must request:
  `["summary","status","created","resolutiondate","versions"]`.
  (`fixVersions` is intentionally excluded — `AffectedVersions` is sourced from `versions`
  only; see the Design note above.)

**Steps:**
0. Verify `ComputeTrend` signature in `internal/reports/generator.go` matches the design
   call `ComputeTrend(issues, granularity, timeRange)`. If the actual signature differs
   (e.g. takes a `ReportRequest` struct), map `granularity` → the corresponding struct field
   and construct a `TimeRange{Start: startDate, End: endDate}`; adjust the call site in
   `error_pattern.go` accordingly. **Do not add a new `ComputeTrend` overload** — adapt
   the call site only.
1. Create `internal/reports/error_pattern.go`:
   - Define `ErrorPeriodBucket` and `ErrorPatternReportOutput`. Add a one-line Go
     doc-comment to each exported type and to `ComputeErrorPatternReport`.
   - Verify that `internal/reports/` already has a package-level doc-comment (it likely
     does in `generator.go`); do not add a duplicate.
   - Implement `ComputeErrorPatternReport(issues []map[string]any, granularity string, timeRange *TimeRange) (*ErrorPatternReportOutput, error)`.
   - When building the histogram from `ComputeTrend`, iterate `TrendReport.Buckets` and
     map each `TrendBucket` to an `ErrorPeriodBucket`. The full mapping call site must
     look like:
     ```go
     report, err := ComputeTrend(issues, granularity, timeRange)
     if err != nil {
         return nil, err
     }
     for _, b := range report.Buckets {
         out.Histogram = append(out.Histogram, ErrorPeriodBucket{
             Period:   b.Period,
             NewCount: b.Created,
         })
     }
     ```
     Do not derive `Histogram` from any other field in `TrendReport` (e.g. `TotalCreated`
     is a scalar and cannot produce per-period buckets). `TrendBucket.Created` is the
     count of issues created in each period — this is the correct `NewCount` for the
     histogram. `TrendBucket.Period` is the label (e.g. `"2026-07-01"`) and maps directly
     to `ErrorPeriodBucket.Period`.
2. Add `registerErrorPatternReportTool` in `internal/tools/jira_support.go`:
   - Validate `jql` (non-empty), `granularity` (enum), `startDate`/`endDate` (date format,
     optional).
   - After parsing both dates (when both are provided), validate that `endDate` is not
     before `startDate`: `if endDate.Before(startDate) { return validation.ValidationError }`.
   - Sanitise `jql` with `security.SanitizeJQL`; return error if blocked.
   - Call `c.SearchJQL` for candidate issues.
   - Call `ComputeErrorPatternReport`.
   - Log with `logger.WithOperation("jira_error_pattern_report")`.
3. Write table-driven tests:
   - In `internal/reports/error_pattern_test.go`:
      - 5 issues over 3 daily buckets → 3 non-empty `histogram` entries.
        Also assert that `histogram[i].Period` exactly matches the corresponding
        `TrendBucket.Period` label from the underlying `ComputeTrend` call — e.g.
        `"2026-07-01"`, `"2026-07-02"`, `"2026-07-03"`. This guards against the
        `TrendBucket.Created → ErrorPeriodBucket.NewCount` mapping accidentally
        transposing fields (e.g. using `b.Resolved` or `b.NetOpen` instead of
        `b.Created`) and against a future rename of `TrendBucket.Period`.
      - 4 issues over 2 weekly buckets → 2 non-empty entries.
     - `firstSeen` / `lastSeen` match earliest and latest `created` dates.
     - 3 open + 2 resolved → `OpenCount == 3`, `ResolvedCount == 2`.
     - **Date-range filtering regression:** construct issues where the raw input slice has 5 issues
       but the supplied `TimeRange` includes only 3 of them; assert `Histogram` reflects only the
       3 in-range issues while `TotalCount` remains 5 and `OpenCount` / `ResolvedCount` are still
       computed from the full raw slice. This locks in the design contract described above.
     - Issues with `versions` set → `AffectedVersions` populated and deduplicated;
       `fixVersions` present but ignored (assert `fixVersions` data does not appear
       in `AffectedVersions`).
     - `AffectedVersions` sort order — **discrete test case required:** construct issues
       whose `versions` produce an unsorted slice (e.g. input versions `["v2.0", "v1.0",
       "v1.5"]`) and assert the returned `AffectedVersions` is `["v1.0", "v1.5", "v2.0"]`.
       This test must be separate from the deduplication test so that an implementer who
       deduplicates without sorting will fail only this case, making the gap obvious.
     - 0 issues → zero counts; no panic.
     - Invalid granularity `"hourly"` → error.
   - In `internal/tools/jira_support_test.go`:
     - Tool returns `ErrorPatternReportOutput` for a valid mocked request.
     - Invalid granularity → validation error from tool handler.
     - Invalid date format for `startDate` → validation error.
     - `startDate: "2026-08-01", endDate: "2026-07-01"` (end before start) → validation
       error returned before any JQL call is made.

**Verification:**
```bash
go test -v -run TestErrorPatternReport ./internal/reports/...
go test -v -run TestErrorPatternReport ./internal/tools/...
go test -race ./internal/reports/... ./internal/tools/...
go vet ./internal/reports/... ./internal/tools/...
```
Expected: histogram correct; counts accurate; invalid inputs rejected.

---

### T5C-03 — Improve tool descriptions for support discoverability ✅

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
1. Update the `jira_text_search` description to mention:
   - Searching by error message, exception class names, and stack-trace fragments.
   - That `fuzzyMatch: false` activates exact phrase mode (verbatim match).
   - That summary, description, **and comments** are searched by default (T5A-02).
2. Update the `jira_advanced_search` description to include a one-line example:
   `filters: [{field: "text", operator: "~", value: "NullPointerException"}]`
   and note the `~` operator performs a Jira full-text contains search.
3. No logic changes — description strings only.

**Verification:**
```bash
go build ./cmd/jira-mcp/...
go vet ./internal/tools/...
```
Expected: binary builds; description strings in the compiled tool registry reflect the
updated text.

---

### T5-08 — Phase 5 Validation Run & Phase Snapshot ✅

**Goal:** Confirm all Phase 5 exit criteria are met, record final test results, and
snapshot Phase 5 artifacts to `docs/phases/phase-05/`.

**Phase:** 5
**Dependencies:** T5A-01 through T5C-03

**Steps:**
1. Run full test suite: `go test -race ./...` — must pass with 0 failures.
2. Run coverage:
   ```bash
   go test -coverprofile=coverage.out ./internal/...
   go tool cover -func=coverage.out | grep -E 'internal/(jira|search|config|secrets|export|tools|reports|ai)/'
   ```
   Verify:
   - All Phase 4 carry-forward packages still ≥ 80%:
     `internal/jira`, `internal/search`, `internal/config`, `internal/secrets`,
     `internal/export`.
   - New Phase 5 packages also ≥ 80%:
     `internal/tools` (covering `jira_support.go`),
     `internal/reports` (covering `error_pattern.go`),
     `internal/ai` (covering `query_parser.go` changes).
   - Within `internal/search`, verify that the **new sub-functions** added in Phase 5
     are individually covered: `ExtractADFText` and the verbatim branch in `buildJQLQuery`.
     New uncovered branches can lower the package aggregate below 80% even if each function
     has a test — verify the package total, not just individual function presence.
3. Run `golangci-lint run ./...` — 0 issues.
4. Run `go vet ./...` — 0 warnings.
5. Run `go build ./cmd/jira-mcp/...` — binary must build cleanly.
6. Verify all 11 implementation deliverables are complete: T5A-01 through T5A-06, T5B-01,
   T5B-02, T5C-01 through T5C-03. (T5-08 itself is the snapshot task and is not in this
   count — the 11 tasks are the pre-snapshot implementation deliverables only.)
7. Open `docs/validation.md`, `docs/phases/phase-05/validation.md`, and the `T5C-01` task
   body above. Verify that all three locations read `Count = 16 (10 existing + 6 new)`.
   If any still reads the stale value `"Count = 14 (8 existing + 6 new)"`, update it now.
   **This check is unconditional** — read all three locations and confirm the value
   regardless of whether a pre-correction was previously applied.
   > **Ordering constraint:** Step 7 **must be completed before Step 8**. Step 8 overwrites
   > `docs/phases/phase-05/validation.md` from the root `docs/validation.md`. If Step 8
   > runs first, the stale `Count = 14` value is propagated into the snapshot instead of
   > being corrected.
8. Snapshot the final executed versions into `docs/phases/phase-05/`: overwrite `tasks.md`
   and `validation.md`. If the directory does not exist yet (e.g. the pre-execution commit
   was not made), create it first with `mkdir -p docs/phases/phase-05/`. This step is
   idempotent whether or not the directory already exists. **Run only after Step 7 is
   complete** (see ordering constraint above).
9. Update `docs/phases/phase-05/notes.md` with Lessons Learned and follow-ups (including
   the deferred `ReopenedCount` changelog feature from T5C-02). Do not copy unchanged files.
10. Update `docs/plan.md` Phase 5 status to ✅ Complete; add v1.14.0 – v1.16.0 to
    version history.
11. Update `docs/phases/README.md` Phase Status table. Follow the same row format as the
    Phase 4 entry (columns: Phase, Status, Version range, Completion date).
    Verify the row was written correctly:
    ```bash
    grep "Phase 5" docs/phases/README.md
    ```
    Confirm the output line contains: Status = ✅ Complete, version range `v1.14.0 – v1.16.0`,
    and a completion date filled in (not blank). Compare the format against the Phase 4 row
    to ensure column alignment matches.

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
