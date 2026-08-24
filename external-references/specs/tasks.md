# Current Tasks — Jira MCP Server

**Phase:** 6 — Documentation Restructure & Build Automation

**Version:** v1.17.0 – v1.18.0

**Status:** 🔧 IN PROGRESS — Phase 5 complete (v1.16.0 released); Phase 6 execution begins 2026-07-30

---

> **Lifecycle notice — GAP-02**
>
> **At Phase 6 close:** This file will be snapshotted verbatim to `docs/phases/phase-06/tasks.md`
> (with all task checkboxes in their final state) before any changes are made to the root file.
>
> **Post-Phase-6 purpose (maintenance mode):** The root `tasks.md` becomes the tracker for
> ad-hoc maintenance work (bug fixes, dependency updates, security patches). Each new maintenance
> item follows the same Task ID scheme (`TM-01`, `TM-02`, …) and must include a Verification
> block. There are no planned phases after Phase 6; if a new phase is scoped, a fresh rotation
> and snapshot procedure applies at that time.

---

## Phase 6 — Documentation Restructure & Build Automation

### Overview

Phase 6 addresses critical documentation and build automation gaps identified during Phase 5 delivery, **plus a suite of cross-cutting specification hygiene tasks** (T6A-09 through T6A-17) that fix technical-debt gaps identified by the Phase 6 gap analysis. These hygiene tasks do not affect the binary or test suite — they are pure documentation changes — and are batched into Workstream A so they land in the same PR as the README restructure.

**Original Phase 6 drivers (unchanged):**
- **README.md is 1,360+ lines**, mixing overview, installation, configuration, API reference, and internal architecture. Users waste time searching for basic setup.
- **Version chaos**: README says v1.8.2, AGENTS.md says v1.13.0, main.go hardcodes v0.9.0, git tags show v1.16.0.
- **Redundant content**: Configuration section duplicates `config.example.yaml`; tool registry duplicates internal docs.
- **No universal install/update scripts**: Users must manually download binaries for updates.

**Newly added Phase 6 drivers (spec hygiene — G-01 through G-11 from gap analysis):**
- `internal/tools` (~16.6%) and `internal/metrics` (75.5%) coverage failures are untracked — need explicit deferral decision or remediation task.
- `constitution.md` import path example hardcodes wrong module prefix (`github.com/your-org/...`).
- `spec-index.md` is 3 phases stale — missing Phases 4, 5, 6 capability entries.
- `requirements.md` Non-Goals contradict shipped features (webhooks, multi-instance).
- `decisions.md` missing DEC-015 through DEC-018 for Phases 4–6 architectural choices.
- `plan.md` version history has duplicate v1.9.0 tag and unchecked Phase 5 deliverable boxes.
- Phase 6 task descriptions use brittle README line-number anchors (T6A-02 through T6A-07).
- `constitution.md` coverage thresholds inconsistent with enforced 80% gate.
- T6B-05 self-update deferral is undocumented; dependency not evaluated.
- `requirements.md` Functional Goals section has an out-of-sequence numbering gap (1,2,3,6,4,5).
- `spec-index.md` SPEC-011 does not flag the `RegisterSavedSearchTools()` conditional availability guard.

Phase 6 will reduce README to ~150 lines, establish single version source of truth, create universal cross-platform install/update scripts, **and close all G-01 through G-11 specification gaps**.

**Workstreams:**
- **A**: Documentation Restructure + Spec Hygiene (v1.17.0) — 17 tasks
- **B**: Install/Update Scripts (v1.18.0) — 5 tasks

### Task Index

| Task ID | Title | Workstream | Status | Gap |
|---------|-------|-----------|--------|-----|
| T6A-01 | Fix Version References in README, AGENTS.md, main.go | A | [x] | — |
| T6A-02 | Create INSTALL.md from README build instructions | A | [x] | — |
| T6A-03 | Create USAGE.md from README configuration section | A | [x] | — |
| T6A-04 | Create docs/TOOLS.md — Tool registry & API reference | A | [x] | — |
| T6A-05 | Create docs/INTEGRATION.md — MCP client setup | A | [x] | — |
| T6A-06 | Create docs/ARCHITECTURE.md — Internal design & dev docs | A | [x] | — |
| T6A-07 | Rewrite README.md — Condensed to ~150 lines | A | [x] | — |
| T6A-08 | Establish Version Source of Truth & CI validation | A | [x] | — |
| T6A-09 | Fix constitution.md import path example (G-02) | A | [x] | G-02 |
| T6A-10 | Update spec-index.md — Phases 4–6 entries + SPEC-011 guard note (G-03, G-11) | A | [x] | G-03, G-11 |
| T6A-11 | Fix requirements.md — Remove contradicted Non-Goals + renumber Goals (G-04, G-10) | A | [x] | G-04, G-10 |
| T6A-12 | Add DEC-015 through DEC-018 to decisions.md (G-05) | A | [x] | G-05 |
| T6A-13 | Fix plan.md — version history deduplication + Phase 5 checkboxes (G-06, G-12) | A | [x] | G-06, G-12 |
| T6A-14 | Harden T6A-02 through T6A-07 source anchors — replace line numbers with section headings (G-07) | A | [x] | G-07 |
| T6A-15 | Align constitution.md coverage thresholds to 80% gate (G-08) | A | [x] | G-08 |
| T6A-16 | Record T6B-05 self-update deferral decision (G-09) | A | [x] | G-09 |
| T6A-17 | Formally track internal/tools and internal/metrics coverage debt (G-01) | A | [x] | G-01 |
| T6B-01 | Create install.sh — Bash script (macOS/Linux) | B | [x] | — |
| T6B-02 | Create install.ps1 — PowerShell script (Windows) | B | [x] | — |
| T6B-03 | Create scripts/build-release.sh — Release automation | B | [x] | — |
| T6B-04 | Cross-platform testing of install scripts | B | [x] | — |
| T6B-05 | (Optional) Add `jira-mcp update` command — Embedded self-update | B | [x] | — |
| T6-09 | Phase 6 Validation Run & Phase Snapshot | - | [x] | — |

---

## Workstream A — Documentation Restructure

### T6A-01 — Fix Version References

**Objective:** Ensure all version references across the codebase point to v1.16.0 (current git tag).

**Acceptance Criteria:**
- First README.md version badge: changed from `1.8.2` to `1.16.0` (search for `**Current Version:**` near top of file)
- Second README.md version badge: changed from `1.11.0` to `1.16.0` (search for second `**Current Version:**` occurrence)
- AGENTS.md version line: changed from `1.13.0` to `1.16.0` (search for `v1.13.0` in AGENTS.md)
- `cmd/jira-mcp/main.go`: `serverVersion` constant removed or replaced — no hardcoded version string
- Binary `--version` output: matches current git tag (`v1.16.0`)
- `grep "Current Version" README.md` and `grep "Version:" AGENTS.md`: all refs output `1.16.0`

**Implementation Steps:**
1. Search README.md for `**Current Version:** 1.8.2` → replace with `**Current Version:** 1.16.0`
2. Search README.md for second `**Current Version:** v1.11.0` → replace with `**Current Version:** v1.16.0`
3. Search AGENTS.md for `v1.13.0` version line → replace with `v1.16.0`
4. In main.go, replace hardcoded `const serverVersion = "0.9.0"` with:
   - Option A: Read from VERSION file (create `VERSION` file with `1.16.0`)
   - Option B: Use `git describe --tags --always` in build process
   - Option C: Import version from `go.mod` or build-time ldflags
5. Test: `go build ./cmd/jira-mcp` succeeds; binary --version shows v1.16.0

**Validation:**
```bash
grep "Current Version" README.md
grep "Version:" AGENTS.md
grep "serverVersion" cmd/jira-mcp/main.go
./bin/jira-mcp --version
```

**Gate:** All version strings consistent across files.

---

### T6A-02 — Create INSTALL.md

**Objective:** Extract build instructions from README.md section "Building from Source" into a dedicated file.

**Source Content:**
- Section "## Building from Source" and subsections from README (build instructions, cross-compilation, troubleshooting)

**Deliverable:** INSTALL.md (~100 lines)

**Structure:**
1. Prerequisites (Go 1.26.1+, Git)
2. Clone repository
3. Build instructions by platform (macOS/Linux, Windows PowerShell, Windows Command Prompt)
4. Cross-compilation guide
5. Build with optimizations
6. Troubleshooting (common build errors)

**Implementation:**
- Extract section "## Building from Source" and subsections from README
- Remove references to configuration (link to USAGE.md instead)
- Add header explaining file purpose
- Simplify generic OS troubleshooting; keep server-specific issues
- Add quick reference table for platforms and architectures

**Validation:**
```bash
# File exists and is readable
test -f INSTALL.md

# Contains key sections
grep -q "Prerequisites" INSTALL.md
grep -q "macOS / Linux" INSTALL.md
grep -q "Windows" INSTALL.md
grep -q "Cross-Compilation" INSTALL.md
```

**Gate:** INSTALL.md created; all build instructions migrated from README; README links to INSTALL.md.

---

### T6A-03 — Create USAGE.md

**Objective:** Extract configuration and running instructions from README.md sections "Configuration", "Environment Variables", and "Advanced Features" into a dedicated file.

**Source Content:**
- Sections "## Configuration", "## Environment Variables", "## Advanced Features", and "## Metrics & Monitoring" from README (configuration, logging, rate limiting, caching, saved searches, metrics)

**Deliverable:** USAGE.md (~300 lines)

**Structure:**
1. Quick start — running the server
2. Configuration priority (env vars > config file > defaults)
3. Required environment variables (3 table)
4. Optional environment variables (env-by-category)
5. Configuration file example (with link to config.example.yaml)
6. Common scenarios (conservative/aggressive rate limiting, caching, metrics)
7. Environment setup (1Password, .env file, direct export)
8. Bob integration (quick reference)

**Implementation:**
- Extract sections "## Configuration", "## Environment Variables", and "## Advanced Features" from README
- Reorganize for logical flow (what you need to know first)
- Replace large inline config examples with "See config.example.yaml"
- Add "Common Scenarios" section for quick copy-paste (from README but condensed)
- Bob/Claude integration moved to docs/INTEGRATION.md (just link here)
- Add header explaining file purpose and link to INSTALL.md

**Validation:**
```bash
# File exists
test -f USAGE.md

# Contains key sections
grep -q "Quick Start" USAGE.md
grep -q "Environment Variables" USAGE.md
grep -q "Configuration File" USAGE.md
grep -q "Common Scenarios" USAGE.md
```

**Gate:** USAGE.md created; all configuration content migrated; README links to USAGE.md.

---

### T6A-04 — Create docs/TOOLS.md

**Objective:** Extract tool registry and API reference from README.md sections "Available Tools" and "API Reference" into a dedicated reference file.

**Source Content:**
- Section "## Available Tools" (tool list and descriptions)
- Section "## API Reference" (detailed API documentation with JSON examples)

**Deliverable:** docs/TOOLS.md (~500 lines)

**Structure:**
1. Tools overview (70 tools across 2 categories)
2. Jira Platform Tools (56 tools)
   - Category grouping (Core, Advanced, Bulk, Project, Sprint, Text Search, Export, Real-Time, AI Triage)
   - For each tool: name, description, input/output schema, example usage
3. Jira Service Management Tools (14 tools)
   - Category grouping (Core, Comments, Participants, SLA, Queues, Types, Approvals)
   - For each tool: name, description, input/output schema, example usage

**Implementation:**
- Consolidate tool entries from README sections "## Available Tools" (names/descriptions) + "## API Reference" (examples)
- Organize by functional category (not just Platform/JSM)
- Use consistent template for each tool entry
- Add table of contents linking to each section
- Add "Quick Reference" section at top with tool counts and categories
- Cross-reference to INTEGRATION.md for how to use tools in Bob/Claude Desktop

**Validation:**
```bash
# File exists
test -f docs/TOOLS.md

# Contains key sections
grep -q "Jira Platform Tools" docs/TOOLS.md
grep -q "Jira Service Management" docs/TOOLS.md

# Tool count
grep -c "^### " docs/TOOLS.md  # Should be ~70
```

**Gate:** docs/TOOLS.md created; all tool documentation migrated; README no longer lists tools.

---

### T6A-05 — Create docs/INTEGRATION.md

**Objective:** Extract MCP client integration instructions from README.md sections "## Bob Integration" and "## Claude Desktop Setup" into a dedicated file.

**Source Content:**
- Sections "## Bob Integration" and "## Claude Desktop Setup" from README

**Deliverable:** docs/INTEGRATION.md (~100 lines)

**Structure:**
1. Overview — What this file covers
2. Bob MCP Configuration
   - Configuration file location and format
   - With 1Password (recommended)
   - Without 1Password (env vars in config)
   - Warning about direct credential storage
3. Claude Desktop Configuration
   - Where config file lives (platform-specific)
   - JSON format example
   - Environment variable setup
4. Generic MCP Client Integration
   - General guidance for other MCP clients
   - Reference to MCP spec

**Implementation:**
- Extract sections "## Bob Integration" and "## Claude Desktop Setup" from README
- Expand with Claude Desktop details (if covered in README; if not, add)
- Add brief "What is MCP?" context for new users
- Link back to USAGE.md for environment variable setup
- Link to docs/TOOLS.md for list of available tools

**Validation:**
```bash
# File exists
test -f docs/INTEGRATION.md

# Contains key sections
grep -q "Bob MCP" docs/INTEGRATION.md
grep -q "Configuration" docs/INTEGRATION.md
```

**Gate:** docs/INTEGRATION.md created; all integration content migrated; README links to this file.

---

### T6A-06 — Create docs/ARCHITECTURE.md

**Objective:** Move internal/developer documentation from README.md section "Internal Architecture & Developer API" to a dedicated architecture file.

**Source Content:**
- Section "## Internal Architecture & Developer API" from README (typed Go API, internal client API)

**Deliverable:** docs/ARCHITECTURE.md (~150 lines)

**Structure:**
1. Overview — When to read this file
2. Typed API (from README section "## Internal Architecture & Developer API")
   - Type-safe structs for Jira entities
   - Custom field support
   - Date/time handling
   - Fluent builder API
   - Typed method examples
3. Code Organization (reference to Implementation Notes section in plan.md)
4. Component Responsibilities (reference to plan.md)
5. Developer Setup
   - Go version requirement
   - Dependencies
   - Running tests
6. Related Documentation
   - Link to AGENTS.md for implementation phases
   - Link to CONTRIBUTING.md if it exists
   - Link to docs/decisions.md

**Implementation:**
- Extract section "## Internal Architecture & Developer API" from README (typed Go API and internal client API)
- Add "Developer Setup" section from plan.md Implementation Notes
- Add "Related Documentation" section linking to AGENTS.md, CONTRIBUTING.md, etc.
- Header explaining this is for library users and contributors, not end users
- Cross-reference to tool implementations in internal/tools/ package

**Validation:**
```bash
# File exists
test -f md-docs/ARCHITECTURE.md

# Contains key sections
grep -q "Typed API" md-docs/ARCHITECTURE.md
grep -q "Code Organization" md-docs/ARCHITECTURE.md
```

**Gate:** md-docs/ARCHITECTURE.md created; typed API section moved from README; README no longer covers internal APIs.

---

### T6A-07 — Rewrite README.md

**Objective:** Condense README.md from 1,360+ lines to ~150 lines, keeping only essential overview, quick start, prerequisites, and documentation index.

**Current README sections to keep (condensed):**
- Title and description header (keep description exactly as-is)
- Section "## Quick Reference" table (keep)
- Section "## Overview" / capabilities (condense to 5-7 bullets)
- Section "## Prerequisites" (condense to 3-4 bullets + links)
- New: Quick Start section (4 steps, ~20 lines)
- New: Documentation Index (links to INSTALL.md, USAGE.md, docs/TOOLS.md, etc.)

**New README.md Structure (~150 lines):**

```markdown
# Jira MCP Server

[1-line description from current README]

## Quick Reference

| Metric | Value |
|--------|-------|
| Current Version | v1.16.0 |
| Status | Production Ready |
| Go Version | 1.26.1+ |
| Tools | 70 (56 Platform + 14 JSM) |
| Test Coverage | 88.1% |

## Key Capabilities

- [5-7 key bullets from current Features section]

## Quick Start

```bash
# 1. Prerequisites: Go 1.26.1, Git, Jira Cloud account, API token
# 2. Clone & build
git clone <repo>
cd jira-mcp
go build -o bin/jira-mcp ./cmd/jira-mcp

# 3. Configure
export JIRA_BASE_URL="https://your-domain.atlassian.net"
export JIRA_USERNAME="your-email@example.com"
export JIRA_API_TOKEN="your-token"

# 4. Run
./bin/jira-mcp stdio
```

## Documentation

- **[Installation Guide](INSTALL.md)** — Build from source, cross-compile, troubleshooting
- **[Usage Guide](USAGE.md)** — Configuration, environment variables, running the server
- **[Tools Reference](docs/TOOLS.md)** — Complete 70-tool API reference with examples
- **[Integration](docs/INTEGRATION.md)** — Bob, Claude Desktop, generic MCP setup
- **[Architecture](docs/ARCHITECTURE.md)** — Internal design, typed API, developer docs
- **[Full Specification](docs/)** — Project roadmap, requirements, and decisions

## Prerequisites

- Go 1.26.1 or higher
- Jira Cloud instance with API access
- API token (generate in Jira account settings)
- MCP-compatible client (Bob, Claude Desktop)

## Support

See [CHANGELOG.md](CHANGELOG.md) for release notes and version history.
```

**Implementation:**
1. Read current README.md
2. Extract/condense sections listed above
3. Remove: all configuration details, entire tool registry, detailed examples, internal API docs, troubleshooting (move to specific docs)
4. Add: quick start, documentation index, links to new files
5. Update version to v1.16.0 (from T6A-01)

**Validation:**
```bash
# New README is short
wc -l README.md  # Should be ~150

# Contains required sections
grep -q "Quick Reference" README.md
grep -q "Key Capabilities" README.md
grep -q "Quick Start" README.md
grep -q "Documentation" README.md

# Links are correct (no 404s)
grep "INSTALL.md" README.md
grep "USAGE.md" README.md
grep "docs/TOOLS.md" README.md
```

**Gate:** README.md reduced to ~150 lines; all removed content migrated to dedicated files; links verified.

---

### T6A-08 — Establish Version Source of Truth & CI Validation

**Objective:** Prevent version mismatches going forward by establishing git tags as authoritative source and adding CI validation.

**Implementation:**
1. Document version management policy in CONTRIBUTING.md or AGENTS.md
   - Git tags are authoritative (e.g., v1.16.0)
   - README, AGENTS.md, and all version references must match current tag
   - main.go derives version from git (not hardcoded)
   - Build process uses `git describe --tags` or VERSION file

2. Create/update VERSION file (optional but recommended)
   - Single file: `VERSION` in repo root with `1.16.0`
   - Read by main.go at build time
   - Updated on each release

3. Add CI validation step (GitHub Actions or similar)
   - Extract version from git tag
   - Check README line 5 matches
   - Check AGENTS.md line 8 matches
   - Fail if mismatch detected
   - Run on every PR

4. Update build process
   - main.go should read VERSION file or use `git describe`
   - Binary --version output matches git tag
   - Test: `./bin/jira-mcp --version` outputs correct version

**Acceptance Criteria:**
- VERSION file exists with v1.16.0 (or git describe approach documented)
- main.go no longer hardcodes version
- CI validation step added (or documented for team)
- Documentation clearly states git tags are authoritative
- Binary --version output matches git tag

**Validation:**
```bash
# VERSION file exists and is readable
test -f VERSION
cat VERSION  # Should show v1.16.0

# main.go does not hardcode version
grep -q "const serverVersion" cmd/jira-mcp/main.go || echo "Not hardcoded ✓"

# Binary shows correct version
./bin/jira-mcp --version  # Should match git tag
```

**Gate:** Version source of truth established; CI validation in place; all references consistent.

---

### T6A-09 — Fix constitution.md Import Path Example

**Gap addressed:** G-02

**Objective:** Replace the placeholder Go module path in `constitution.md`'s import-grouping code example with the real project module path so that agents and contributors following the constitution do not produce build errors.

**Background:**
`docs/constitution.md`, in the "Code Formatting → Imports" section, contains a fenced code block showing the canonical import group pattern. The internal import line reads:
```go
"github.com/your-org/jira-mcp/internal/jira"
```
The actual module path used throughout the codebase and declared in `go.mod` is:
```
github.ibm.com/jfls/jira-mcp-server
```
Any agent or onboarding contributor who copies this example verbatim will generate an import that Go cannot resolve, breaking the build silently only after the file is saved and `go build` is run.

**Files changed:**
- `docs/constitution.md`

**Implementation Steps:**
1. Open `docs/constitution.md` and locate the "Code Formatting" → "Imports" section.
2. Find the fenced Go code block containing the three import groups (standard library, third-party, internal).
3. Replace the internal import line:
   ```go
   // Before
   "github.com/your-org/jira-mcp/internal/jira"
   
   // After
   "github.ibm.com/jfls/jira-mcp-server/internal/jira"
   ```
4. Verify no other placeholder paths (`your-org`, `your-org/jira-mcp`) exist anywhere else in `constitution.md`.
   ```bash
   grep -n "your-org" docs/constitution.md  # Should return 0 matches after fix
   ```
5. Update the constitution's version history section:
   - Add entry: `**v1.1** (2026-07-30): Import path example corrected to real IBM module path (T6A-09)`
6. Run `grep` across all docs to find any other occurrences of the placeholder path:
   ```bash
   grep -rn "github.com/your-org" docs/
   ```

**Validation:**
```bash
# No placeholder path remains in constitution
grep -c "your-org" docs/constitution.md
# Expected: 0

# Real module path present in imports example
grep -q "github.ibm.com/jfls/jira-mcp-server" docs/constitution.md
echo "Path present: $?"
# Expected: 0 (grep success)

# Diff confirms only the intended line changed
git diff docs/constitution.md
```

**Gate:** `grep "your-org" docs/constitution.md` returns 0 matches; real IBM module path is present; constitution version history updated.

---

### T6A-10 — Update spec-index.md (Phases 4–6 Entries + SPEC-011 Guard Note)

**Gap addressed:** G-03, G-11

**Objective:** Bring `docs/spec-index.md` current by adding capability entries for Phases 4, 5, and 6, promoting SPEC-017 to Implemented, updating the Active Execution section, and adding a conditional-availability note to SPEC-011.

**Background:**
`docs/spec-index.md` was last updated at v1.1 (2026-07-09) and still describes Phase 3 Workstream E as the "Active Execution." It has no entries for:
- Phase 4 (SPEC-018): Technical debt / coverage remediation / lint CI
- Phase 5 (SPEC-019): Support engineer experience (error-string search, duplicate detection, support templates)
- Phase 6 (SPEC-020): Documentation restructure and build automation

Additionally, SPEC-011 (Saved searches) is shown as "Maintained" with no indication that `RegisterSavedSearchTools()` is guarded at runtime by `cfg.SearchStorage.Enabled AND storage.NewSearchStorage() success`. Any Phase 7 tooling or contributor reading the index will assume unconditional availability.

**Files changed:**
- `docs/spec-index.md`

**Implementation Steps:**

**Step 1 — Promote SPEC-017 to Implemented:**
In the capability index table, change:
```
| SPEC-017 | Phase 3 multi-instance support | Planned | Phase 3 | ...
```
to:
```
| SPEC-017 | Phase 3 multi-instance support | Implemented | Phase 3 | ...
```
Update the detailed SPEC-017 note: change `Status: Planned` → `Status: Implemented`; update "Current State" from "Active — Workstream E in progress" to "Delivered in Workstream E (v1.12.0). Stable."

**Step 2 — Add SPEC-018 (Phase 4):**
Add to the capability index table:
```
| SPEC-018 | Phase 4 technical debt & platform hardening | Implemented | Phase 4 | plan.md, phases/phase-04/tasks.md |
```
Add detailed entry:
```
## SPEC-018: Phase 4 technical debt & platform hardening
- **Status:** Implemented
- **Summary:** Coverage remediation for internal/jira (85.4%), internal/search (82.4%),
  internal/config (100%), internal/secrets (82%), internal/export (91.5%);
  golangci-lint CI gate; serverVersion constant consistency fix;
  Manager.Close() graceful drain via sync.WaitGroup.
- **Current State:** Delivered in Phase 4 (v1.13.0). Stable.
- **Execution Snapshot:** docs/phases/phase-04/tasks.md, docs/phases/phase-04/validation.md
```

**Step 3 — Add SPEC-019 (Phase 5):**
Add to the capability index table:
```
| SPEC-019 | Phase 5 support engineer experience | Implemented | Phase 5 | plan.md, phases/phase-05/tasks.md |
```
Add detailed entry:
```
## SPEC-019: Phase 5 support engineer experience
- **Status:** Implemented
- **Summary:** jira_search_by_error (quoted-phrase JQL), jira_find_similar_issues
  (Jaccard pairwise similarity), jira_error_pattern_report (frequency histogram),
  6 support-oriented built-in templates, ADF description extraction fix,
  verbatim mode for jira_text_search, default search fields expanded to include
  comments, stop-word audit, exception-class pattern detection in parse_jira_query.
- **Current State:** Delivered in Phase 5 (v1.14.0–v1.16.0). Stable.
- **Execution Snapshot:** docs/phases/phase-05/tasks.md, docs/phases/phase-05/validation.md
- **Known deferred items:** internal/tools coverage ~16.6% (below 80% gate); see T6A-17.
```

**Step 4 — Add SPEC-020 (Phase 6):**
Add to the capability index table:
```
| SPEC-020 | Phase 6 documentation restructure & build automation | In Progress | Phase 6 | plan.md, tasks.md |
```
Add detailed entry:
```
## SPEC-020: Phase 6 documentation restructure & build automation
- **Status:** In Progress
- **Summary:** README.md condensed to ~150 lines; INSTALL.md, USAGE.md, docs/TOOLS.md,
  docs/INTEGRATION.md, docs/ARCHITECTURE.md extracted; single version source of truth
  (VERSION file + CI gate); cross-platform install scripts (install.sh, install.ps1,
  scripts/build-release.sh); spec hygiene tasks closing G-01 through G-11 from gap analysis.
- **Current State:** Active — Phase 6 execution in progress. Version: v1.17.0–v1.18.0.
- **Planning Sources:** plan.md, tasks.md, validation.md
```

**Step 5 — Add SPEC-011 conditional-availability note:**
In the detailed SPEC-011 section, append to "Current State":
```
- **Current State:** Implemented with JSON-backed persistence and operational safeguards.
  ⚠ Conditional availability: `RegisterSavedSearchTools()` is only called when
  `cfg.SearchStorage.Enabled` is true AND `storage.NewSearchStorage()` returns without
  error. Saved-search tools (save_search, list_searches, delete_search, etc.) will be
  absent from the MCP tool list if storage is disabled or initialization fails.
  Do not assume these tools are present at runtime without verifying configuration.
```

**Step 6 — Update traceability map and active execution section:**
Replace the "Active Execution" block to reflect Phase 6:
```
### Active Execution
- Phase 6 (current): tasks.md, validation.md
- Phase 6 planning artifact: plan.md (Phase 6 section)
```
Update version history:
- `**v1.2** (2026-07-30): SPEC-017 promoted to Implemented; SPEC-018–020 added; SPEC-011 conditional guard documented; traceability map updated for Phase 6`

**Validation:**
```bash
# All new SPEC IDs present
grep -c "^| SPEC-0" docs/spec-index.md
# Expected: 20

# SPEC-017 no longer shows Planned
grep "SPEC-017" docs/spec-index.md | grep -v "Planned"

# SPEC-011 carries the warning
grep "SearchStorage.Enabled" docs/spec-index.md

# Version history updated
grep "v1.2" docs/spec-index.md
```

**Gate:** `spec-index.md` has 20 SPEC entries; SPEC-017 is Implemented; SPEC-018/019/020 present; SPEC-011 carries conditional-availability warning; traceability map updated; version history bumped to v1.2.

---

### T6A-11 — Fix requirements.md (Remove Contradicted Non-Goals + Renumber Goals)

**Gap addressed:** G-04, G-10

**Objective:** Remove or update the two Non-Goals in `requirements.md` that contradict shipped features (webhooks and multi-instance), and fix the out-of-sequence numbering in the Functional Goals list.

**Background:**

**Non-Goals contradiction (G-04):**
`docs/requirements.md` still lists as Non-Goals:
> "Real-time Webhooks: No webhook receiver or event streaming (pull-based only)"
> "Multi-tenancy: Single Jira instance per server configuration"

Both were fully delivered:
- Phase 3 Workstream C: webhook receiver (HMAC-SHA256), `internal/eventbus` MemoryBus, SSE `/events/stream`
- Phase 3 Workstream E: multi-instance registry, manager, fan-out, health-check routing, 7 MCP tools

Leaving implemented capabilities in the Non-Goals section actively misleads contributors and future phase planners.

**Goals numbering gap (G-10):**
The Functional Goals list reads: 1, 2, 3, **6**, 4, 5. Goal 6 (Support Engineer Experience) was inserted mid-list with an incorrect sequence number. This creates ambiguous goal identifiers and will break any tooling that parses this list by number.

**Files changed:**
- `docs/requirements.md`

**Implementation Steps:**

**Step 1 — Remove Non-Goals that have been implemented:**
Locate the Non-Goals section. Remove or update these two entries:
- Remove: `2. **Real-time Webhooks**: No webhook receiver or event streaming (pull-based only)`
- Remove: `6. **Multi-tenancy**: Single Jira instance per server configuration`

In their place, renumber the remaining Non-Goals to fill the gaps, and add a "Former Non-Goals (now implemented)" subsection:
```markdown
### Former Non-Goals (now delivered)

The following items were originally out of scope but were subsequently implemented:

- **Real-time webhooks** — Delivered in Phase 3 Workstream C (v1.10.0): webhook receiver
  with HMAC-SHA256 validation, MemoryBus event bus, SSE `/events/stream`, 3 MCP tools.
  See [`docs/phases/phase-03/notes-workstream-c.md`](phases/phase-03/notes-workstream-c.md).

- **Multi-instance support** — Delivered in Phase 3 Workstream E (v1.12.0): instance
  registry, per-instance client lifecycle, cross-instance JQL fan-out, health-aware routing,
  load-balanced router, unified cross-instance reporting, 7 MCP tools.
  See [`docs/phases/phase-03/notes-workstream-e.md`](phases/phase-03/notes-workstream-e.md).
```

**Step 2 — Renumber Functional Goals:**
The current (broken) sequence is: 1, 2, 3, **6**, 4, 5. Renumber to sequential order while preserving the content of each goal. The correct sequence after renumbering:
1. Complete Jira Platform API Coverage (was 1 — unchanged)
2. Full Jira Service Management Support (was 2 — unchanged)
3. Intelligent Search & Query (was 3 — unchanged)
4. **Support Engineer Experience** (was 6 — move to 4, reflecting Phase 5 addition date order)
5. Production-Ready Reliability (was 4 — becomes 5)
6. Enterprise Integration (was 5 — becomes 6)

Update the heading numbers in the Functional Goals section to match. Verify each goal body is unchanged.

**Step 3 — Update version history:**
Add to the requirements.md version history:
```
- **v1.2** (2026-07-30): Non-Goals updated — webhooks and multi-instance moved to
  "Former Non-Goals (now delivered)" (T6A-11); Functional Goals renumbered sequentially (T6A-11)
```

**Validation:**
```bash
# Non-Goals no longer mention webhook or multi-tenancy in disallowed context
grep -i "no webhook\|pull-based only\|single jira instance\|no.*multi" docs/requirements.md
# Expected: 0 matches

# Former Non-Goals section present
grep -q "Former Non-Goals" docs/requirements.md && echo "Present ✓"

# Functional goals numbered sequentially (no orphaned 6 before 4)
grep -n "^\s*[0-9]\." docs/requirements.md | grep -A1 -B1 "6\." | head -20
# Verify 3 → 4 → 5 → 6 sequence

# Version history entry present
grep "v1.2" docs/requirements.md
```

**Gate:** Non-Goals section contains no contradictions with shipped Phase 3 features; "Former Non-Goals (now delivered)" section exists with version and phase references; Functional Goals numbered 1–6 sequentially; version history updated.

---

### T6A-12 — Add DEC-015 through DEC-018 to decisions.md

**Gap addressed:** G-05

**Objective:** Record four undocumented architectural and process decisions from Phases 4–6 in `docs/decisions.md` so the reasoning behind key technical choices is preserved for future maintainers.

**Background:**
`docs/decisions.md` currently ends at DEC-014 (2026-07-01). Four decisions made in Phases 4–6 are unrecorded:
- **DEC-015**: Phase 4 cache TTL policy (uniform TTL was a known anti-pattern; per-type TTLs enforced)
- **DEC-016**: Phase 5 Jaccard similarity choice for `jira_find_similar_issues` (with TF-IDF follow-up)
- **DEC-017**: Phase 5 `resolutiondate` approximation for reopened-issue detection in `jira_error_pattern_report`
- **DEC-018**: Phase 6 version source-of-truth strategy (VERSION file vs. `git describe` vs. ldflags)

Without these entries, any future developer asked "why does the similarity scorer use Jaccard?" or "why did we choose a VERSION file?" must excavate git history rather than reading a concise rationale.

**Files changed:**
- `docs/decisions.md`

**Implementation Steps:**

Add the following four entries to the **Active Decisions** section of `docs/decisions.md`, after DEC-014:

---

**DEC-015: Per-type cache TTL policy (no uniform TTL)**
```markdown
## DEC-015: Per-type cache TTL policy — no uniform TTL

- **Date:** 2026-07-28
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** plan.md, constitution.md, docs/phases/phase-04/notes.md

### Context
During Phase 4 coverage remediation, tests revealed that the cache layer was
using a single TTL value for all entity types. Users, projects, and issues have
very different change frequencies: a user's display name changes rarely; an
issue's status changes frequently during active sprints.

### Decision
Enforce three distinct TTLs in the Jira client:
- Users: 30 minutes (stable identity data)
- Projects: 15 minutes (changes are intentional admin actions)
- Issues: 5 minutes (status, comments, and fields change during daily work)

Flat TTL is explicitly prohibited by AGENTS.md and will fail code review.

### Alternatives Considered
- Single 5-minute TTL for all types — safe but over-invalidates user/project cache,
  increasing API call rate unnecessarily.
- Single 30-minute TTL for all types — efficient but serves stale issue data during
  active sprints; unacceptable for status-sensitive queries.
- No caching — eliminates staleness risk but eliminates all cache performance benefit.

### Consequences
- Reduces unnecessary cache churn for stable entities (users, projects).
- Keeps issue data fresh enough for real-time sprint work.
- Constitution and AGENTS.md rules must explicitly document the three values
  so future contributors do not accidentally unify them.

### Follow-up
Review TTL values if issue-update velocity increases in multi-instance deployments.
```

---

**DEC-016: Jaccard token-set similarity for `jira_find_similar_issues`**
```markdown
## DEC-016: Jaccard token-set similarity for jira_find_similar_issues

- **Date:** 2026-07-29
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** plan.md, docs/phases/phase-05/notes.md

### Context
T5B-01 required a pairwise similarity function to group issues by duplication
likelihood. The function must work on short, noisy technical strings (exception
class names, error codes) without external model dependencies.

### Decision
Use token-set Jaccard similarity computed over the existing FuzzyMatcher's
token vocabulary. Similarity bands: ≥0.7 = high, 0.4–0.69 = medium, <0.4 = low.

### Alternatives Considered
- TF-IDF cosine similarity — better at distinguishing rare from common tokens
  (e.g., "NullPointerException" vs. "at"), but requires corpus-level IDF computation
  across all indexed issues; impractical for on-demand queries at current scale.
- BM25 ranking — designed for document-length normalization; not well-suited to
  the very short error-message strings typical of support triage.
- Edit distance (Levenshtein) — works well for typos but poorly for semantically
  similar exceptions with different names (e.g., NPE vs. NullPointerException).

### Consequences
- Jaccard is fast and stateless; no corpus index required.
- May produce noisy groupings for very short strings where token overlap is
  dominated by common stopwords. Phase 5 notes.md documents this limitation.
- TF-IDF is the preferred upgrade path if precision proves insufficient.

### Follow-up
Monitor similarity grouping quality in production. If Jaccard precision is
reported as insufficient for short error messages, implement TF-IDF with a
per-project IDF cache (Phase 7 candidate).
```

---

**DEC-017: resolutiondate approximation for reopened-issue detection**
```markdown
## DEC-017: resolutiondate-based approximation for reopened-issue counting

- **Date:** 2026-07-29
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** plan.md, docs/phases/phase-05/notes.md

### Context
`jira_error_pattern_report` (T5C-02) needs to distinguish newly created issues
from reopened issues in its frequency histogram. The definitive way to detect
a reopened issue is to fetch its changelog and look for a status transition
back to an open state after a closed/resolved state. At scale (thousands of
issues per report), this requires one extra API call per issue.

### Decision
Approximate reopened detection by checking whether `resolutiondate` is set
(issue was previously resolved) but `status.category.key != "done"` (issue is
currently open again). This approximation requires no additional API calls.

### Alternatives Considered
- Changelog-based detection — accurate but O(n) extra API calls; at 1,000 issues
  per report this adds up to ~1,000 additional HTTP requests, likely hitting rate
  limits and adding 30+ seconds of latency. Unacceptable for interactive triage.
- Separate resolved/reopened issue types — Jira does not expose a native
  "reopened" field; custom fields vary by instance.

### Consequences
- Under-counts reopened issues if an issue was resolved and immediately re-opened
  without the resolutiondate being cleared (some Jira workflow configurations).
- Does not require changelog API access; works on standard issue fields only.
- The approximation is documented in tool output via a "note" field in the report.

### Follow-up
If the approximation is reported as inaccurate by support teams, implement
optional changelog-based detection behind a flag (e.g., `accurateReopenCount: true`).
Accept the latency tradeoff at that point as an explicit opt-in.
```

---

**DEC-018: VERSION file as version source of truth**
```markdown
## DEC-018: VERSION file as single version source of truth

- **Date:** 2026-07-30
- **Status:** Accepted
- **Scope:** Process
- **Related Docs:** plan.md, tasks.md (T6A-08), constitution.md

### Context
Four conflicting version sources existed at Phase 6 start: README (v1.8.2),
AGENTS.md (v1.13.0), main.go hardcoded constant (v0.9.0), git tags (v1.16.0).
This caused confusion during releases and made it impossible for agents to
know which version they were running without reading source code.

### Decision
Introduce a `VERSION` file in the repository root containing the plain-text
current version (e.g., `1.16.0`). The build process reads this file via
`-ldflags "-X main.serverVersion=$(cat VERSION)"`. The CI validation gate
checks that README, AGENTS.md, and the binary `--version` output all match
the VERSION file. Git tags remain the release authority; VERSION is updated
as part of the release checklist.

### Alternatives Considered
- `git describe --tags --always` at build time — works for developer builds but
  produces dirty suffixes (e.g., v1.16.0-3-g4a5b6c) on non-tagged commits,
  making the --version output noisy and hard to parse in CI.
- Version embedded in go.mod — non-standard Go convention; go.mod version is
  for the module, not the binary release version; would require a custom parser.
- Derive version from the latest git tag only — fails for unreleased builds
  where no tag has been cut yet; misleading during development.

### Consequences
- VERSION file is a single, readable source of truth requiring no git context.
- All version references (README, AGENTS.md, binary output) are validated in CI.
- Release checklist must include `echo "1.X.Y" > VERSION && git add VERSION`.

### Follow-up
Add the VERSION update step to constitution.md Release Process checklist (T6A-15 handles this).
```

---

After adding all four entries, update the `decisions.md` version history:
```
- **v1.1** (2026-07-30): DEC-015 through DEC-018 added covering Phase 4–6 decisions (T6A-12)
```

**Validation:**
```bash
# All four new DECs present
for d in DEC-015 DEC-016 DEC-017 DEC-018; do
  grep -q "$d" docs/decisions.md && echo "$d ✓" || echo "$d MISSING"
done

# Status = Accepted for all four
grep -A2 "DEC-01[5-8]:" docs/decisions.md | grep "Status:" | grep -v "Deferred\|Proposed"

# Version history updated
grep "v1.1" docs/decisions.md

# No duplicate DEC IDs
grep "^## DEC-0" docs/decisions.md | sort | uniq -d
# Expected: 0 lines (no duplicates)
```

**Gate:** DEC-015 through DEC-018 present and have Status: Accepted; version history updated; no duplicate DEC IDs.

---

### T6A-13 — Fix plan.md (Version History Deduplication + Phase 5 Checkboxes)

**Gap addressed:** G-06, G-12

**Objective:** Clean up `docs/plan.md` — remove the duplicate `v1.9.0` version history entry, fix the `v1.12.0` release date, add missing v1.13.0–v1.16.0 history rows, and mark all Phase 5 deliverable checkboxes as complete.

**Background:**

**Duplicate v1.9.0 (G-06):**
The version history in `plan.md` lists `v1.9.0` on two consecutive lines — once for Phase 3 Workstream A and once for Phase 3 Workstream B — with a note "(same tag — both workstreams shipped together)." This is confusing: it implies two distinct git tags with the same name, which is invalid. The version history should have one row per tag with a combined description.

**v1.12.0 date is TBD (G-06):**
The v1.12.0 history row still has `(TBD)` as its release date, even though Phase 3 Workstream E completed on 2026-07-27.

**Missing rows v1.13.0–v1.16.0 (G-06):**
The version history table stops at v1.12.0 at the bottom, yet plan.md itself refers to v1.13.0 through v1.16.0 in the phase status table at the top and in phase descriptions.

**Phase 5 unchecked deliverable boxes (G-12):**
Plan.md Phase 5 deliverables (lines beginning with `- [ ]`) still show unchecked boxes despite Phase 5 being marked ✅ Complete in the phase summary table at line 18. Every item in the Phase 5 deliverables lists should be `- [x]`.

**Files changed:**
- `docs/plan.md`

**Implementation Steps:**

**Step 1 — Deduplicate v1.9.0:**
In the Version History section, find the two `v1.9.0` rows:
```
- **v1.9.0** (2026-06-30): Phase 3 Workstream A complete — streaming export, JQL cache, ...
- **v1.9.0** (2026-07-01): Phase 3 Workstream B complete — trend analysis, burndown/velocity, ... *(same tag — both workstreams shipped together)*
```
Replace with a single combined row:
```
- **v1.9.0** (2026-07-01): Phase 3 Workstreams A + B complete — streaming export, JQL cache,
  search allocation −92%, HTTP config validation, 5 Prometheus metrics (Workstream A);
  trend analysis, burndown/velocity, anomaly detection, dashboard generation, 6 analytics
  MCP tools, golangci-lint wired (Workstream B)
```
(Use 2026-07-01 as the date since that is when Workstream B completed and the combined tag was cut.)

**Step 2 — Fix v1.12.0 date:**
Change:
```
- **v1.12.0** (TBD): Phase 3 Workstream E — multi-instance support ...
```
to:
```
- **v1.12.0** (2026-07-27): Phase 3 Workstream E — multi-instance support ...
```

**Step 3 — Add missing version history rows:**
After the v1.12.0 row, add:
```
- **v1.13.0** (2026-07-28): Phase 4 — Technical debt: coverage for internal/jira (85.4%),
  internal/search (82.4%), internal/config (100%), internal/secrets (82%), internal/export (91.5%);
  golangci-lint CI gate; serverVersion constant fix; Manager.Close() graceful drain
- **v1.14.0** (2026-07-29): Phase 5 Workstream A — jira_search_by_error, full-text engine fixes
  (ADF extraction, default fields → comments, verbatim mode, stop-word audit),
  exception-class detection in parse_jira_query
- **v1.15.0** (2026-07-29): Phase 5 Workstream B — jira_find_similar_issues,
  component/label group-by in jira_generate_report
- **v1.16.0** (2026-07-29): Phase 5 Workstream C — 6 support templates in GetBuiltInTemplates(),
  jira_error_pattern_report, tool description improvements for support discoverability
```

**Step 4 — Mark Phase 5 deliverable checkboxes as complete:**
In the Phase 5 section, find all `- [ ]` items and change them to `- [x]`. These are in three subsections: Workstream A (error-string search), Workstream B (duplicate detection), and Workstream C (support templates). All 11 implementation deliverables should be checked.

**Validation:**
```bash
# Only one v1.9.0 row
grep -c "v1.9.0" docs/plan.md
# Expected: 1

# v1.12.0 no longer has TBD
grep "v1.12.0" docs/plan.md | grep -v "TBD"

# v1.13.0 through v1.16.0 present
for v in v1.13.0 v1.14.0 v1.15.0 v1.16.0; do
  grep -q "$v" docs/plan.md && echo "$v ✓" || echo "$v MISSING"
done

# No unchecked boxes in Phase 5 section
# Extract Phase 5 section and check for remaining [ ]
awk '/^## Phase 5/,/^## Phase 6/' docs/plan.md | grep "- \[ \]"
# Expected: 0 lines
```

**Gate:** Exactly one v1.9.0 history entry; v1.12.0 date set to 2026-07-27; v1.13.0–v1.16.0 present in version history; zero `- [ ]` items in the Phase 5 deliverables section.

---

### T6A-14 — Harden Source Anchors in T6A-02 through T6A-07 (Replace Line Numbers with Section Headings)

**Gap addressed:** G-07

**Objective:** Replace every README.md line-number reference used as a content anchor in tasks T6A-02 through T6A-07 with stable section-heading anchors, so that the task descriptions remain correct after T6A-01 and any other prior task modifies the README.

**Background:**
T6A-02 through T6A-07 describe their "Source Content" as specific line number ranges from README.md (e.g., "Lines 168–308", "Lines 804–846", "line 2457"). T6A-01 edits README.md first — it modifies at least two line numbers and updates multiple sections. Every line-number reference in the subsequent tasks will silently shift, potentially causing an agent executing the tasks sequentially to extract content from the wrong section or miss content entirely. Section headings are stable across edits as long as the heading text does not change.

**Files changed:**
- `docs/tasks.md` (this file — the task descriptions for T6A-02 through T6A-07)

**Implementation Steps:**

For each task below, find the "Source Content" or "Implementation" bullet that uses line numbers, and replace the line-number range with the canonical section heading that contains that content. Keep the approximate line count for sizing guidance but remove the literal numbers.

**T6A-02 (INSTALL.md):**
- Replace: `Lines 168-308 from README: Installation, build instructions, cross-compilation, troubleshooting`
- With: `Section "## Building from Source" and subsections from README (build instructions, cross-compilation, troubleshooting)`

**T6A-03 (USAGE.md):**
- Replace: `Lines 309-765 from README: Configuration, environment variables, config file, logging, rate limiting, caching, saved searches, metrics`
- With: `Sections "## Configuration", "## Environment Variables", "## Advanced Configuration", and "## Metrics & Monitoring" from README (approximately 450 lines of configuration content)`

**T6A-04 (TOOLS.md):**
- Replace references to `Lines 65-160` and `Lines 930-1380+`
- With: `Section "## Available Tools" (tool list table) and section "## Tool API Reference" or "## Detailed Tool Documentation" (JSON examples) from README`

**T6A-05 (INTEGRATION.md):**
- Replace: `Lines 804-846 from README: Bob integration, Claude Desktop setup`
- With: `Section "## Bob Integration" and "## Claude Desktop Setup" from README`

**T6A-06 (ARCHITECTURE.md):**
- Replace: `Lines 850-928 from README: Typed API, internal Go client API`
- With: `Section "## Typed Go API" or "## Internal Client API" from README`

**T6A-07 (README rewrite):**
- Replace all line-number references in the "Current README sections to keep" bullet list
- With: section heading descriptions (e.g., `Section "## Quick Reference" table` instead of a line range)
- Replace: `README.md line 2457` in T6A-01 with `the second "Current Version" badge occurrence in README`

**Note:** If the current README does not use these exact section headings, identify the actual headings first:
```bash
grep "^## " README.md  # List all level-2 headings
grep "^### " README.md | head -20  # List top level-3 headings
```
Then substitute the closest matching heading name in the task text.

**Validation:**
```bash
# No README line number anchors remain in T6A-02 through T6A-07 task descriptions
# Scan for README line-number phrases in those tasks
if awk '/### T6A-02/,/### T6A-08/' docs/tasks.md | grep -E 'README(\.md)? line [0-9]+|[Ll]ines [0-9]+-[0-9]+'; then
  echo "unexpected README line anchor found"
  exit 1
fi

# Each task still describes a source section
for task in T6A-02 T6A-03 T6A-04 T6A-05 T6A-06; do
  awk "/### $task/,/### T6A-0[3-9]/" docs/tasks.md | grep -q "Source Content\|Source section\|Section" \
    && echo "$task has source anchor ✓" || echo "$task missing source anchor ✗"
done
```

**Gate:** Zero literal line-number anchors in T6A-02 through T6A-07 source content descriptions; each task retains a section-heading-based content reference; T6A-07 no longer references "line 2457".

---

### T6A-15 — Align constitution.md Coverage Thresholds to 80% Gate

**Gap addressed:** G-08

**Objective:** Update the coverage threshold table in `docs/constitution.md` to replace the inconsistent 60%/70% minimums for `internal/tools/` and `internal/metrics/` with the project-wide 80% gate, and update the Release Process to reference `scripts/build-release.sh`.

**Background:**

**Coverage threshold inconsistency (G-08):**
`docs/constitution.md` currently defines:
- `internal/tools/` — Required: 60%+
- `internal/metrics/` — Required: 70%+

`AGENTS.md` states: "Coverage (must be ≥ 80% for all core modules)". Phase 4 remediated five under-covered packages to ≥ 80% and treated the lower thresholds as defects. The constitution's lower numbers legitimize the current shortfall and will cause confusion when future code review uses them as a pass criterion.

**Release process script (G-13 partial):**
The Release Process in `constitution.md` step 4 references `./scripts/build.sh` and step 5 references `./scripts/release.sh`. Phase 6 introduces `scripts/build-release.sh` as the unified replacement. The constitution should reference both the old scripts (still exist) and the new combined script, with a note that `build-release.sh` is the preferred path for full releases.

**Files changed:**
- `docs/constitution.md`

**Implementation Steps:**

**Step 1 — Update coverage threshold table:**
Locate the "Test Coverage Requirements" section. Find the entries for tool implementations and infrastructure. Change:
```markdown
- **Tool Implementations**: Minimum 60% coverage
  - `internal/tools/` - Required: 60%+
  
- **Infrastructure**: Minimum 70% coverage
  - `internal/metrics/` - Required: 70%+
  - `internal/logging/` - Required: 70%+
```
to:
```markdown
- **Tool Implementations**: Minimum 80% coverage
  - `internal/tools/` - Required: 80%+ (currently ~16.6%; deferred per DEC-015 follow-up —
    see T6A-17 for tracking task)

- **Infrastructure**: Minimum 80% coverage
  - `internal/metrics/` - Required: 80%+ (currently 75.5%; deferred per T6A-17)
  - `internal/logging/` - Required: 80%+
```

The parenthetical notes ensure that the current shortfall is visible without marking the threshold as lower than intended.

**Step 2 — Add note to Per-Type TTL rule:**
The constitution does not currently mention the three-tier cache TTL rule (DEC-015). Add a note in the Architecture Rules → Module Boundaries → `internal/jira/` section:
```markdown
**Cache TTL policy (DEC-015):** The Jira client must use per-type TTLs:
- Users: 30 minutes
- Projects: 15 minutes
- Issues: 5 minutes

Uniform/flat TTL is prohibited. See `docs/decisions.md` DEC-015.
```

**Step 3 — Update Release Process to reference build-release.sh:**
Locate the "Release Process" numbered list. After step 4 ("Build: `./scripts/build.sh <VERSION>`") and step 5 ("Package: `./scripts/release.sh <VERSION>`"), add:
```markdown
> **Preferred path (Phase 6+):** Use `./scripts/build-release.sh <VERSION>` to run steps 4,
> 5, and 6 (tag + push) in a single script. The individual scripts remain available for
> partial workflows (build-only or release-only). See `INSTALL.md` for full release guide.
```

**Step 4 — Update constitution version history:**
Add:
```
- **v1.2** (2026-07-30): Coverage thresholds raised to 80% for tools/ and metrics/ (T6A-15);
  per-type cache TTL rule added (DEC-015); build-release.sh noted in Release Process
```

**Validation:**
```bash
# No 60% threshold remains for tools
grep -n "60%" docs/constitution.md
# Expected: 0 matches

# No 70% threshold remains for metrics
grep -n "70%" docs/constitution.md
# Expected: 0 matches (unless present in a different, legitimate context)

# 80% is the stated minimum for tools and metrics
grep -A2 "internal/tools" docs/constitution.md | grep "80%"
grep -A2 "internal/metrics" docs/constitution.md | grep "80%"

# DEC-015 cache TTL rule present
grep "DEC-015" docs/constitution.md

# Version history updated
grep "v1.2" docs/constitution.md
```

**Gate:** `internal/tools/` and `internal/metrics/` both show 80%+ in the constitution's coverage table (with deferred-status notes); per-type TTL rule references DEC-015; Release Process mentions `build-release.sh`; version history at v1.2.

---

### T6A-16 — Record T6B-05 Self-Update Deferral Decision

**Gap addressed:** G-09

**Objective:** Create a formal deferral record for the T6B-05 `jira-mcp update` command, add a validation gate row to `validation.md`, and evaluate `go-selfupdate` against the Dependency Policy before the decision is locked.

**Background:**
T6B-05 is currently described as "Optional — Phase 6 stretch goal. If not completed, defer to Phase 7." There is no `decisions.md` entry recording why it is optional, no evaluation of the `github.com/creativeprojects/go-selfupdate` dependency against `constitution.md`'s Dependency Policy, and no row in `validation.md`'s exit gate table to confirm the deferral outcome.

Without a decision record, the following questions cannot be answered without reading task prose:
- Why was self-update deferred?
- Was the dependency license reviewed?
- Is there a Phase 7 plan for it?

**Files changed:**
- `docs/decisions.md`
- `docs/validation.md`

**Implementation Steps:**

**Step 1 — Add DEC-019 to decisions.md:**
Add the following entry to the Active Decisions section (or as a Deferred Decisions entry since the implementation is being deferred):

```markdown
## DEC-019: Defer jira-mcp self-update command

- **Date:** 2026-07-30
- **Status:** Deferred
- **Scope:** Product
- **Related Docs:** tasks.md (T6B-05), constitution.md (Dependency Policy)

### Context
Phase 6 considered adding a `jira-mcp update` subcommand that would use the
`go-selfupdate` library to check for newer GHE releases and replace the running
binary. The feature was planned as a stretch goal (T6B-05).

### Decision
Defer to a future phase when scoped. The feature provides real user value but is not
on the critical path for the Phase 6 documentation restructure goals. Adding a new
binary dependency mid-phase increases risk without improving the primary deliverables.

### Dependency evaluation (constitution.md Dependency Policy):
- **Library:** `github.com/creativeprojects/go-selfupdate` v1.x
- **License:** MIT ✅ (permissive, approved category)
- **Maintenance:** Active as of 2026-07 (recent commits, tagged releases) ✅
- **Security:** No known CVEs at evaluation date ✅
- **Need:** Cannot implement safe cross-platform binary replacement with stdlib alone
  (Windows file locking, atomic replace semantics) ✅ justified
- **Verdict:** Dependency is acceptable when the feature is implemented.
  Add to `constitution.md` Allowed Dependencies at that time.

### Alternatives Considered
- Implement in Phase 6 — adds ~200 lines of Go and a new dependency; acceptable
  risk for a stretch goal, but not worth delaying Phase 6 Workstream B completion.
- Ship without checksum verification — security risk; rejected.
- Use a shell/PowerShell wrapper script instead — install.sh/install.ps1 already
  cover this use case; embedded update is a convenience, not a necessity.

### Consequences
- Users who want in-tool updates must re-run install.sh / install.ps1.
- install.sh and install.ps1 (T6B-01/02) already handle the update case (idempotent).
- If a future phase is scoped, T6B-05 can be implemented with the pre-approved dependency
  and this decision as implementation context.

### Follow-up
Defer to next phase when scoped. Use this DEC entry as the requirements source.
At implementation time: add go-selfupdate to constitution.md Allowed Dependencies,
write unit tests for the update path, and add a `--dry-run` flag.
```

**Step 2 — Add deferral gate row to validation.md:**
In the Phase 6 Exit Gates → Install/Update Scripts (Workstream B) table in `validation.md`, add:
```
| T6B-05 self-update deferral recorded | DEC-019 in decisions.md; dependency evaluated and noted | _TBD_ |
```

**Step 3 — Update T6B-05 task body (already in this file):**
In the T6B-05 task block, change the Gate line from:
```
**Gate:** If deferred, note in Phase 6 completion notes; if implemented, all scenarios pass.
```
to:
```
**Gate:** Deferred. DEC-019 recorded in docs/decisions.md with dependency
evaluation and rationale. Deferral confirmed in validation.md exit gate table.
```

**Validation:**
```bash
# DEC-019 present in decisions.md
grep -q "DEC-019" docs/decisions.md && echo "DEC-019 ✓" || echo "DEC-019 MISSING"

# Deferral gate row in validation.md
grep -q "T6B-05.*deferral" docs/validation.md && echo "Gate row ✓" || echo "Gate row MISSING"

# Dependency evaluation present
grep -q "go-selfupdate" docs/decisions.md
grep -q "MIT" docs/decisions.md
```

**Gate:** DEC-019 present in `decisions.md` with Status: Deferred; dependency evaluation (license, maintenance, security) recorded; deferral gate row added to `validation.md`; T6B-05 gate text updated.

---

### T6A-17 — Formally Track internal/tools and internal/metrics Coverage Debt

**Gap addressed:** G-01

**Objective:** Create a formal tracking record for the two known coverage gate failures — `internal/tools` (~16.6%) and `internal/metrics` (75.5%) — so the debt is not silently carried forward without an owner, a rationale, and a remediation plan.

**Background:**
`docs/phases/phase-05/notes.md` explicitly documents both failures and marks them as "Deferred Items for Phase 6+." However:
- Phase 6 `tasks.md` has no task addressing either package
- Phase 6 `validation.md` has no exit gate row tracking either package
- `constitution.md` previously set lower thresholds for both packages (fixed in T6A-15), which was the documentation equivalent of accepting the shortfall
- No `decisions.md` entry records why the debt is deferred or when it must be resolved

This task creates the paper trail without requiring any code change in Phase 6. Actual remediation is deferred to Phase 7 as the sole technical work item.

**Root cause analysis:**

**`internal/tools` (~16.6%):**
Tool registration functions (`RegisterXxxTools()`) require a live `*mcp.Server` and `*jira.Client` context to be called. Unit tests can mock the Jira HTTP layer via `testutil.NewMockServer()` but cannot easily instantiate a full MCP server context in tests. Most tool handler logic is tested indirectly through integration tests. Reaching 80% would require either:
- Factoring out pure business-logic functions from the registration closures (recommended), or
- Adding test infrastructure that creates a minimal MCP server context for unit tests.

**`internal/metrics` (75.5%):**
The metrics package wraps Prometheus counters and histograms. The main untested paths are edge cases in label validation and registry initialization. Getting from 75.5% to 80%+ requires approximately 10–15 new test cases covering label cardinality guards, duplicate metric registration, and prometheus.MustRegister panic recovery.

**Files changed:**
- `docs/decisions.md`
- `docs/validation.md`

**Implementation Steps:**

**Step 1 — Add DEC-020 to decisions.md:**
```markdown
## DEC-020: Defer internal/tools and internal/metrics coverage remediation

- **Date:** 2026-07-30
- **Status:** Deferred
- **Scope:** Testing
- **Related Docs:** constitution.md (coverage gates), docs/phases/phase-05/notes.md,
  docs/phases/phase-04/notes.md

### Context
Two packages remain below the project-wide 80% coverage gate after Phase 5:
- internal/tools: ~16.6% (was ~9.9% before Phase 5 tool additions)
- internal/metrics: 75.5% (was 75.5% after Phase 4 — unchanged)

Both were deferred in Phase 4 and Phase 5 notes due to structural barriers:
- internal/tools requires MCP server context for meaningful tests; refactoring
  the registration closures is a non-trivial but contained change.
- internal/metrics requires ~10–15 targeted test cases for edge paths.

### Decision
Defer remediation to the next phase when scoped. Phase 6 is a pure documentation
phase; adding Go test files mid-phase increases merge complexity without contributing
to Phase 6 goals.

### Remediation plan (next technical phase):
For internal/tools:
1. Extract pure validation and transformation logic from registration closures
   into testable helper functions (e.g., `buildIssueFields()`, `validateSearchParams()`).
2. Add table-driven unit tests for each extracted helper using testutil.MockServer.
3. Target: ≥ 80% coverage; stretch goal: ≥ 85%.

For internal/metrics:
1. Add test cases for: Prometheus registry initialization with duplicate metric names
   (should panic with recover); label cardinality validation; counter increment
   with invalid labels; histogram observation boundary values.
2. Target: ≥ 80% coverage.

### Consequences
- Both packages remain below gate for Phase 6 duration.
- constitution.md now records the 80% target with deferred-status notes (T6A-15),
  so code review is not confused about the intended standard.
- New feature work cannot begin in any future phase until both packages reach ≥ 80%.

### Follow-up
When next phase is scoped: internal/tools coverage to ≥ 80% (assign task ID at that time).
When next phase is scoped: internal/metrics coverage to ≥ 80% (assign task ID at that time).
Both must pass before any new feature tasks in the next phase are unblocked.
```

**Step 2 — Add coverage debt gate rows to validation.md:**
In the Phase 6 Exit Gates → Phase Snapshot & Quality table, add:
```
| internal/tools coverage tracked | DEC-020 in decisions.md; deferred — gate required before next feature work | _TBD_ |
| internal/metrics coverage tracked | DEC-020 in decisions.md; deferred — gate required before next feature work | _TBD_ |
```

**Step 3 — Add carry-forward baseline coverage check to T6-09:**
In the T6-09 validation checklist, expand the coverage section to explicitly verify that the five Phase 4–remediated packages have not regressed:
```bash
# Carry-forward coverage baselines (must not regress below Phase 4 achieved levels)
go test -coverprofile=coverage.out ./internal/...
go tool cover -func=coverage.out | grep "internal/jira/" | awk 'END{print "internal/jira:", $NF}'
go tool cover -func=coverage.out | grep "internal/search/" | awk 'END{print "internal/search:", $NF}'
go tool cover -func=coverage.out | grep "internal/config/" | awk 'END{print "internal/config:", $NF}'
go tool cover -func=coverage.out | grep "internal/secrets/" | awk 'END{print "internal/secrets:", $NF}'
go tool cover -func=coverage.out | grep "internal/export/" | awk 'END{print "internal/export:", $NF}'
# Expected minimums: jira ≥85.4%, search ≥82.4%, config ≥100%, secrets ≥82%, export ≥91.5%
```

**Step 4 — Update decisions.md version history:**
Add to the same version history update from T6A-12:
```
- **v1.1** (2026-07-30): DEC-015 through DEC-020 added covering Phase 4–6 decisions (T6A-12, T6A-16, T6A-17)
```
(Note: this combined update should be done once at the end of T6A-17, merging the T6A-12 history entry.)

**Validation:**
```bash
# DEC-020 present
grep -q "DEC-020" docs/decisions.md && echo "DEC-020 ✓"

# Coverage debt gate rows in validation.md
grep -q "internal/tools coverage tracked" docs/validation.md
grep -q "internal/metrics coverage tracked" docs/validation.md

# Carry-forward check present in T6-09
grep -q "Carry-forward coverage baselines\|carry-forward" docs/tasks.md

# Constitution's deferred-status notes match
grep -A3 "internal/tools" docs/constitution.md | grep -q "16.6%\|deferred\|T6A-17"
```

**Gate:** DEC-020 present in `decisions.md` with Status: Deferred and remediation plan; coverage debt gate rows added to `validation.md`; carry-forward baseline check added to T6-09 validation checklist; constitution references DEC-015 follow-up for cache TTL; decisions.md version history updated.

---

### T6A-18 — ~~Add Phase 7 Stub Section to plan.md~~ (SKIPPED — No Phase 7 planned)

**Status:** ⏭️ SKIPPED

**Reason:** There is no planned Phase 7. The coverage remediation tasks referenced by DEC-020 will be assigned task IDs only when a future phase is scoped. Adding a stub section now would create an unscoped placeholder that could be mistaken for committed work. DEC-020 itself serves as the authoritative deferred record; no additional plan.md stub is needed.

**No changes required.** This task is a no-op; it must appear in the snapshot as SKIPPED to maintain the task index integrity.

---

### T6A-19 — Resolve CHANGELOG.md Reference in constitution.md

**Goal:** Make the PR gate checklist enforceable — either create CHANGELOG.md or remove the reference from constitution.md.

**Links:** Phase 6, constitution.md PR Requirements

**Expected Changes:**
- Option A: Create `CHANGELOG.md` at repo root backfilled from `docs/plan.md` version history
- Option B: Remove the `CHANGELOG.md` line from constitution.md PR checklist and replace with a reference to `release-notes/RELEASE_NOTES.md`

**Steps:**
1. Check if `CHANGELOG.md` exists at repo root: `ls CHANGELOG.md`
2. If it does not exist, create it with backfilled entries from plan.md version history (v0.1.0 through v1.16.0), using Keep a Changelog format
3. If creating the file is out of scope, instead edit `docs/constitution.md` PR checklist to replace `CHANGELOG.md updated` with `release-notes/RELEASE_NOTES.md updated (if user-facing change)`
4. Choose Option A (create file) if feasible; Option B otherwise

**Verification:**
```bash
# Option A:
ls CHANGELOG.md && head -5 CHANGELOG.md
# Option B:
grep "CHANGELOG" docs/constitution.md  # should return 0 lines
grep "release-notes" docs/constitution.md  # should match
```

**Dependencies:** None

---

### T6A-20 — Close Stale Deferred Decisions in decisions.md

**Goal:** Mark DEC-010, DEC-011, and DEC-012 as Superseded where the related capability has been delivered, preventing future re-litigation of resolved scope.

**Links:** Phase 6, DEC-010, DEC-011, DEC-012, T6A-12

**Expected Changes:**
- `docs/decisions.md` — status and follow-up fields updated for DEC-010, DEC-011, DEC-012

**Steps:**
1. Read `docs/decisions.md` to find exact current text for DEC-010, DEC-011, DEC-012
2. DEC-011: Change Status to `Superseded`; update Follow-up to note Phase 3 WS-C delivery
3. DEC-010: Change Status to `Superseded`; update Follow-up to note Phase 3 complete
4. DEC-012: Keep Status as `Deferred` but update Follow-up to reference Phase 3 WS-A performance evidence

**Verification:**
```bash
grep -A3 "DEC-011" docs/decisions.md | grep "Superseded"
grep -A3 "DEC-010" docs/decisions.md | grep "Superseded"
```

**Dependencies:** T6A-12 (DEC-015–020 must be added first, as T6A-20 updates are coordinated with that batch)

---

## Workstream B — Install/Update Scripts

### T6B-01 — Create install.sh (Bash)

**Objective:** Create universal bash script for macOS/Linux binary installation and updates.

**Deliverable:** `install.sh` (~80 lines)

**Features:**
- Detect OS: macOS (darwin) or Linux
- Detect architecture: x86_64 (amd64), arm64 (aarch64)
- Download correct binary from GitHub Enterprise releases
- Extract tar.gz archive
- Verify SHA256 checksum
- Move binary to `~/go/bin/jira-mcp` (create directory if it doesn't exist)
- Add `~/go/bin` to PATH if not already present (via .bashrc, .zshrc, .profile)
- Ensure executable permissions
- Print success message with usage

**Usage:**
```bash
# Install latest release
curl -fsSL https://<ghe-host>/raw/jira-mcp/install.sh | bash

# Upgrade to newer version (same command)
curl -fsSL https://<ghe-host>/raw/jira-mcp/install.sh | bash
```

**Implementation Template:**
```bash
#!/bin/bash
set -e

# 1. Detect OS and arch
OS=$(uname -s)
ARCH=$(uname -m)

# Map to release asset naming (e.g., jira-mcp_linux_amd64.tar.gz)
case "$OS:$ARCH" in
  Darwin:x86_64)  OS_ARCH="darwin_amd64" ;;
  Darwin:arm64)   OS_ARCH="darwin_arm64" ;;
  Linux:x86_64)   OS_ARCH="linux_amd64" ;;
  Linux:aarch64)  OS_ARCH="linux_arm64" ;;
  *) echo "Unsupported OS/arch: $OS/$ARCH"; exit 1 ;;
esac

# 2. Get latest release tag from GHE API
RELEASE_URL="https://<ghe-host>/api/v3/repos/owner/jira-mcp/releases/latest"
TAG=$(curl -s "$RELEASE_URL" | grep '"tag_name"' | head -1 | sed 's/.*"v/v/;s/".*//')

# 3. Download and verify
ASSET="jira-mcp_${OS_ARCH}.tar.gz"
DOWNLOAD_URL="https://<ghe-host>/owner/jira-mcp/releases/download/${TAG}/${ASSET}"

curl -fSL "$DOWNLOAD_URL" -o /tmp/$ASSET
curl -fSL "${DOWNLOAD_URL}.sha256" -o /tmp/$ASSET.sha256

cd /tmp
sha256sum -c $ASSET.sha256

# 4. Create install directory and extract
INSTALL_DIR="$HOME/go/bin"
mkdir -p "$INSTALL_DIR"

tar xzf $ASSET -C "$INSTALL_DIR"
chmod +x "$INSTALL_DIR/jira-mcp"

# 5. Ensure directory is in PATH
if ! echo "$PATH" | grep -q "$INSTALL_DIR"; then
  SHELL_RC=""
  [ -f "$HOME/.bashrc" ] && SHELL_RC="$HOME/.bashrc"
  [ -f "$HOME/.zshrc" ] && SHELL_RC="$HOME/.zshrc"
  [ -f "$HOME/.profile" ] && SHELL_RC="$HOME/.profile"
  
  if [ -n "$SHELL_RC" ]; then
    echo "export PATH=\"$INSTALL_DIR:\$PATH\"" >> "$SHELL_RC"
    echo "⚠ Added $INSTALL_DIR to PATH in $SHELL_RC"
    echo "⚠ Please run: source $SHELL_RC (or restart your shell)"
  fi
fi

echo "✓ jira-mcp $TAG installed to $INSTALL_DIR/jira-mcp"
"$INSTALL_DIR/jira-mcp" --version
```

**Acceptance Criteria:**
- Script detects macOS (darwin) and Linux
- Script detects x86_64 and arm64 architectures
- Downloads correct binary for detected OS/arch
- Verifies SHA256 checksum
- Creates `~/go/bin` directory if it doesn't exist
- Moves binary to `~/go/bin/jira-mcp` with execute permissions
- Adds `~/go/bin` to PATH if not already present (updates shell config)
- Prints success message with installation path
- Handles errors gracefully (e.g., unsupported arch, download failure)

**Testing (checklist):**
- [ ] Test on macOS amd64 (Intel)
- [ ] Test on macOS arm64 (Apple Silicon)
- [ ] Test on Linux amd64
- [ ] Test on Linux arm64 (if available)
- [ ] Test update scenario (run again, replaces existing binary)
- [ ] Verify binary runs after installation (`jira-mcp --version`)

**Gate:** install.sh works on macOS and Linux; downloads, verifies, and installs binary correctly.

---

### T6B-02 — Create install.ps1 (PowerShell)

**Objective:** Create universal PowerShell script for Windows binary installation and updates.

**Deliverable:** `install.ps1` (~100 lines)

**Features:**
- Detect Windows architecture (32-bit, 64-bit, ARM64)
- Download correct .exe from GitHub Enterprise releases
- Verify file integrity (optional checksum)
- Move binary to user's path (e.g., `%USERPROFILE%\AppData\Local\Programs\jira-mcp`)
- Add to PATH if needed
- Print success message with usage

**Usage:**
```powershell
# Install latest release
irm https://<ghe-host>/raw/jira-mcp/install.ps1 | iex

# Upgrade (same command)
irm https://<ghe-host>/raw/jira-mcp/install.ps1 | iex
```

**Implementation Template:**
```powershell
# Detect architecture
$arch = if ([Environment]::Is64BitOperatingSystem) {
  if ((Get-WmiObject Win32_Processor).Description -match "ARM64") { "arm64" } else { "amd64" }
} else {
  "386"
}

# Get latest release from GHE API
$releaseUrl = "https://<ghe-host>/api/v3/repos/owner/jira-mcp/releases/latest"
$release = Invoke-RestMethod -Uri $releaseUrl
$tag = $release.tag_name

# Download binary
$installDir = "$env:USERPROFILE\AppData\Local\Programs\jira-mcp"
if (-not (Test-Path $installDir)) { New-Item -ItemType Directory -Path $installDir -Force }

$assetName = "jira-mcp_windows_${arch}.exe"
$downloadUrl = "https://<ghe-host>/owner/jira-mcp/releases/download/${tag}/${assetName}"
$binaryPath = Join-Path $installDir "jira-mcp.exe"

Invoke-WebRequest -Uri $downloadUrl -OutFile $binaryPath

# Add to PATH if needed
if (-not ($env:PATH -split ';' -contains $installDir)) {
  [Environment]::SetEnvironmentVariable("PATH", "$installDir;$($env:PATH)", "User")
  $env:PATH = "$installDir;$($env:PATH)"
}

Write-Host "✓ jira-mcp $tag installed to $binaryPath"
& $binaryPath --version
```

**Acceptance Criteria:**
- Script detects Windows architecture (32-bit, 64-bit, ARM64)
- Downloads correct .exe for detected architecture
- Moves binary to user's programs directory
- Adds directory to PATH (with user confirmation or silent)
- Prints success message
- Binary is immediately executable
- Handles errors gracefully

**Testing (checklist):**
- [ ] Test on Windows 64-bit (amd64)
- [ ] Test on Windows 32-bit (386) if available
- [ ] Test on Windows ARM64 if available
- [ ] Test update scenario (run again, replaces binary)
- [ ] Verify binary runs after installation (`jira-mcp --version`)
- [ ] Verify PATH is set (can run `jira-mcp` from any directory)

**Gate:** install.ps1 works on Windows; downloads and installs binary correctly; binary is in PATH.

---

### T6B-03 — Create scripts/build-release.sh

**Objective:** Create automated release build script for cross-platform binary generation and packaging.

**Deliverable:** `scripts/build-release.sh` (~150 lines)

**Features:**
- Build binaries for all platforms (Linux amd64/arm64, macOS amd64/arm64, Windows amd64)
- Generate SHA256 checksums
- Package as tar.gz (Linux/macOS) or zip (Windows)
- Create GitHub Enterprise release
- Upload artifacts
- Generate release notes
- Tag repository

**Usage:**
```bash
# Build and release version 1.17.0
./scripts/build-release.sh 1.17.0

# Or with optional GHE token
GHE_TOKEN="your-token" ./scripts/build-release.sh 1.17.0
```

**Implementation Template:**
```bash
#!/bin/bash
set -e

VERSION=${1:-}
if [ -z "$VERSION" ]; then
  echo "Usage: $0 <version>"
  exit 1
fi

# 1. Build cross-platform binaries
PLATFORMS=(
  "linux/amd64"
  "linux/arm64"
  "darwin/amd64"
  "darwin/arm64"
  "windows/amd64"
)

mkdir -p dist

for platform in "${PLATFORMS[@]}"; do
  GOOS=${platform%/*}
  GOARCH=${platform#*/}
  BINARY="jira-mcp"
  [ "$GOOS" = "windows" ] && BINARY="jira-mcp.exe"
  
  echo "Building $platform..."
  GOOS=$GOOS GOARCH=$GOARCH go build -o dist/$BINARY ./cmd/jira-mcp
  
  # Package
  if [ "$GOOS" = "windows" ]; then
    cd dist
    zip jira-mcp_windows_${GOARCH}.zip $BINARY
    rm $BINARY
    cd ..
  else
    mv dist/$BINARY dist/jira-mcp-${GOOS}-${GOARCH}
    tar czf dist/jira-mcp_${GOOS}_${GOARCH}.tar.gz -C dist jira-mcp-${GOOS}-${GOARCH}
    rm dist/jira-mcp-${GOOS}-${GOARCH}
  fi
done

# 2. Generate checksums
cd dist
sha256sum jira-mcp* > SHA256SUMS
cd ..

# 3. Create git tag and release
git tag -a "v$VERSION" -m "Release v$VERSION"
git push origin "v$VERSION"

# 4. Create GHE release (if GHE_TOKEN set)
if [ -n "$GHE_TOKEN" ]; then
  # Upload artifacts to GHE release (requires GHE API call)
  echo "Release v$VERSION created. Upload artifacts from dist/ to GitHub Enterprise."
fi

echo "✓ Release v$VERSION built successfully"
ls -lh dist/
```

**Acceptance Criteria:**
- Script builds all 5 platform/arch combinations
- Generates SHA256 checksums for all binaries
- Packages as .tar.gz (Unix) and .zip (Windows)
- Creates git tag v1.17.0
- Pushes tag to repository
- Outputs ready-to-upload artifacts in `dist/`

**Testing (checklist):**
- [ ] Script builds all platforms successfully
- [ ] Each binary is executable
- [ ] SHA256 checksums match downloads
- [ ] Git tag created
- [ ] Artifacts organized and ready for release

**Gate:** build-release.sh automates cross-platform binary generation; all platforms build successfully.

---

### T6B-04 — Cross-Platform Testing of Install Scripts

**Objective:** Verify install.sh and install.ps1 work correctly on macOS, Linux, and Windows.

**Scenarios to Test:**

#### macOS amd64 (Intel)
```bash
# Simulate: curl -fsSL https://.../install.sh | bash
cd /tmp
curl -fsSL https://<ghe-host>/raw/jira-mcp/install.sh > install.sh
bash install.sh

# Verify
which jira-mcp
jira-mcp --version
```

#### macOS arm64 (Apple Silicon)
```bash
# Same as amd64, but verify arm64 binary downloaded
```

#### Linux amd64
```bash
# In container or VM
bash install.sh
jira-mcp --version
```

#### Linux arm64
```bash
# On ARM hardware or QEMU
bash install.sh
jira-mcp --version
```

#### Windows 64-bit (PowerShell)
```powershell
irm https://<ghe-host>/raw/jira-mcp/install.ps1 | iex
jira-mcp --version
```

**Test Report Template:**
```markdown
# Install Script Testing Report

| Platform | Arch | install.sh | install.ps1 | Binary Works | PATH Set | Notes |
|----------|------|-----------|------------|--------------|----------|-------|
| macOS | amd64 | ✓ | N/A | ✓ | ✓ | |
| macOS | arm64 | ✓ | N/A | ✓ | ✓ | |
| Linux | amd64 | ✓ | N/A | ✓ | ✓ | |
| Linux | arm64 | ✓ | N/A | ✓ | ✓ | |
| Windows | amd64 | N/A | ✓ | ✓ | ✓ | |
```

**Acceptance Criteria:**
- install.sh works on macOS (amd64 and arm64)
- install.sh works on Linux (amd64 and arm64)
- install.ps1 works on Windows (amd64)
- Binary is executable after installation
- Binary is in PATH and callable from any directory
- Update scenario works (script replaces existing binary)

**Gate:** Install scripts tested on all major platforms; all pass.

---

### T6B-05 — (Optional) Add `jira-mcp update` Command

**Objective:** Embed self-update capability directly in the binary for seamless in-tool updates.

**Status:** Optional — Phase 6 stretch goal. If not completed in Phase 6, defer to a future phase when scoped.

**Implementation Approach:**
- Use `github.com/creativeprojects/go-selfupdate` library (supports GitHub Enterprise)
- Add `update` command to CLI: `jira-mcp update`
- Requires GHE token via env var, config file, or 1Password CLI (`op read` / `op run`)
- Automatic OS/arch detection
- Safe executable replacement on all platforms

**Rough Implementation:**
```go
// cmd/jira-mcp/update.go
func update(ctx context.Context) error {
  token := getGitHubToken()
  if token == "" {
    return errors.New("JIRA_MCP_GITHUB_TOKEN not set (checked env, config, and 1Password CLI)")
  }
  
  updater, err := selfupdate.NewUpdater(selfupdate.Config{
    ApiURL:      "https://<ghe-host>/api/v3/",
    Owner:       "org",
    Repo:        "jira-mcp",
    Token:       token,
    BinaryName:  "jira-mcp",
    Version:     serverVersion,
  })
  if err != nil {
    return err
  }
  
  latest, err := updater.GetLatestVersion()
  if err != nil {
    return err
  }
  
  if latest.Version <= serverVersion {
    fmt.Println("Already up to date")
    return nil
  }
  
  if err := updater.Update(ctx); err != nil {
    return err
  }
  
  fmt.Printf("Updated to v%s\n", latest.Version)
  return nil
}
```

**Acceptance Criteria (if implemented):**
- `jira-mcp update` checks for newer release from GHE
- Automatically detects OS/arch
- Downloads correct binary
- Safely replaces running executable (Windows file locking handled)
- Verifies checksum
- Exits with appropriate message

**Gate:** Deferred. DEC-019 recorded in docs/decisions.md with dependency
evaluation and rationale. Deferral confirmed in validation.md exit gate table.

---

### T6-09 — Phase 6 Validation Run & Phase Snapshot

**Objective:** Run all validation gates, record binary pass/fail results with evidence in `docs/validation.md`, then create the phase snapshot.

**Pre-conditions:**
- All tasks T6A-01 through T6A-20 and T6B-01 through T6B-04 are complete.
- `docs/validation.md` Sign-Off Process section has been read and understood.

**Step 1 — Run every gate; record Result + Evidence in docs/validation.md**

Work through each section of `docs/validation.md` in order. For every gate:
1. Run the stated verification command.
2. Record `✅ PASS` or `❌ FAIL` in the `Result` column.
3. Paste the trimmed command output (or a note) in the `Evidence` column.
4. Do not proceed to Step 2 while any gate is `❌ FAIL` — fix the issue first.

**Quick-reference verification commands (T6-09 scope):**

```bash
# --- Workstream A — Documentation Restructure ---

# File existence
test -f INSTALL.md && echo "INSTALL.md: EXISTS"
test -f USAGE.md && echo "USAGE.md: EXISTS"
test -f docs/TOOLS.md && echo "TOOLS.md: EXISTS"
test -f docs/INTEGRATION.md && echo "INTEGRATION.md: EXISTS"
test -f docs/ARCHITECTURE.md && echo "ARCHITECTURE.md: EXISTS"

# Version consistency
grep "Current Version" README.md           # All occurrences → 1.16.0
grep "Version:" AGENTS.md                  # → v1.16.0
grep "serverVersion" cmd/jira-mcp/main.go  # Should return 0 lines (not hardcoded)
cat VERSION                                 # → v1.16.0
./bin/jira-mcp --version                   # → v1.16.0

# README line count
wc -l README.md  # ~150

# Link integrity
grep -rn "\[.*\](.*\.md)" README.md | while read line; do
  file=$(echo "$line" | grep -oP '\(.*\.md\)' | tr -d '()'); \
  test -f "$file" && echo "OK: $file" || echo "BROKEN: $file"
done

# Build quality
go build -o bin/jira-mcp ./cmd/jira-mcp && echo "BUILD: PASS"
go test -race ./... && echo "TESTS: PASS"
golangci-lint run ./... && echo "LINT: PASS"
go vet ./... && echo "VET: PASS"

# Spec document hygiene
grep -c "your-org" docs/constitution.md                  # Expected: 0
grep -c "^| SPEC-0" docs/spec-index.md                  # Expected: 20
grep -c "no webhook\|pull-based only" docs/requirements.md  # Expected: 0
grep -q "DEC-015" docs/decisions.md && echo "DEC-015: PASS"
grep -q "DEC-016" docs/decisions.md && echo "DEC-016: PASS"
grep -q "DEC-017" docs/decisions.md && echo "DEC-017: PASS"
grep -q "DEC-018" docs/decisions.md && echo "DEC-018: PASS"
grep -q "DEC-019" docs/decisions.md && echo "DEC-019: PASS"
grep -q "DEC-020" docs/decisions.md && echo "DEC-020: PASS"
grep -c "v1.9.0" docs/plan.md                             # Expected: 1
awk '/Phase 5/,/Phase 6/' docs/plan.md | grep -c "- \[ \]"  # Expected: 0
awk '/T6A-02/,/T6A-08/' docs/tasks.md | grep -E "lines? [0-9]+"  # Expected: 0
grep -c "60%" docs/constitution.md                        # Expected: 0

# --- Workstream B — Install Scripts ---

# Run install.sh on each available platform; capture output
bash install.sh
which jira-mcp
jira-mcp --version

# Build release script
./scripts/build-release.sh --dry-run 2>/dev/null || echo "(manual review required)"
ls -lh dist/ 2>/dev/null

# --- Phase Snapshot & Quality — Coverage carry-forward ---
go test -coverprofile=coverage.out ./internal/...
go tool cover -func=coverage.out | grep -E "^github.ibm.com/jfls/jira-mcp-server/internal/(jira|search|config|secrets|export)"
# Each package must meet its Phase 4 baseline:
#   internal/jira    ≥ 85.4%
#   internal/search  ≥ 82.4%
#   internal/config  ≥ 100.0%
#   internal/secrets ≥ 82.0%
#   internal/export  ≥ 91.5%
```

**Acceptance Criteria (T6-09):**
- All Phase 6 Exit Gate rows in `docs/validation.md` show `✅ PASS` with evidence.
- No gate row is `⬜ PENDING` or `❌ FAIL` at phase close.
- Merge Readiness Checklist in `docs/validation.md` is fully checked.
- Phase snapshot created and committed (see Step 2).
- `docs/plan.md` Phase 6 status updated to ✅ Complete.

**Step 2 — Create phase snapshot (only after all gates pass)**

```bash
mkdir -p docs/phases/phase-06
cp docs/tasks.md     docs/phases/phase-06/tasks.md
cp docs/validation.md docs/phases/phase-06/validation.md
```

For `docs/phases/phase-06/plan.md`: copy the Phase 6 section (`## Phase 06`) from `docs/plan.md`.

For `docs/phases/phase-06/notes.md`: create from this template:

```markdown
# Phase 6 Notes — Documentation Restructure & Build Automation

**Snapshot date:** YYYY-MM-DD
**Completed by:** [name/initials]

## Deviations from Plan
- [List any tasks that differed from spec; leave blank if none]

## Lessons Learned
- [What went well, what was harder than expected]

## Risks Discovered
- [Risks surfaced during execution not in original plan.md]

## Follow-ups (not blocking Phase 6 close)
- DEC-019: T6B-05 self-update deferred — re-evaluate when next phase is scoped
- DEC-020: internal/tools (~16.6%) and internal/metrics (75.5%) below 80% — new feature work blocked until remediated
```

**Gate:** All `docs/validation.md` gates show `✅ PASS` with evidence; phase snapshot committed; `docs/plan.md` Phase 6 status = ✅ Complete.

---

## Maintenance Tasks (Ongoing)

- Update version in VERSION file on each release
- Run CI validation on every PR (version refs check)
- Test install scripts on major platform updates (macOS, Windows, Linux distributions)
- Monitor GitHub Enterprise API for changes (install script compatibility)

---
