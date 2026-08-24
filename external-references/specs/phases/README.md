# Phase Snapshots — Jira MCP Server

Phase execution history. Each phase dir = frozen snapshot at phase close.

---

## Rotation Policy (Canonical Reference)

This section is the authoritative source of truth for which documents are
rotated, which are snapshotted, and when each operation occurs.

### Rotation Matrix

| File | Rotate at phase close? | Snapshot into phases/? | Notes |
|------|----------------------|----------------------|-------|
| `requirements.md` | ❌ No | Optional at major baselines | Stable across phases; only update if scope changes |
| `plan.md` | ❌ No | ✅ Yes (executed phase section) | Living multi-phase roadmap; update phase status row, never delete history |
| `tasks.md` | ✅ Yes | ✅ Yes | Replace with blank skeleton for next phase after snapshot |
| `validation.md` | ✅ Yes | ✅ Yes | Replace with blank skeleton for next phase after snapshot |
| `constitution.md` | ❌ No | Rare (audits / major policy rewrites) | Living governance doc |
| `decisions.md` | ❌ No | ❌ No | Append-only log; never rotated or snapshotted |
| `spec-index.md` | ❌ No | ❌ No | Index auto-updates as docs change; not phase-scoped |

### What "Rotate" Means

**Rotate** = after the snapshot is committed, **replace** the root file with a
fresh skeleton scoped to the next phase. The frozen snapshot in
`phases/phase-XX/` becomes the permanent record of what was executed.

Do **not** clear-and-rebuild `plan.md`. Instead, mark the completed phase as
`✅ Complete` in the Phase Summary table and leave the phase section intact.

### What "Snapshot" Means

**Snapshot** = copy the root file into `phases/phase-XX/` **before** rotating.
The copy is then **immutable** — never modify a snapshot after it is committed.

---

## End-of-Phase Procedure (Step-by-Step)

Follow these steps in order at every phase boundary.

### Step 1 — Verify Exit Criteria

Confirm every item in the current `validation.md` phase exit checklist is
checked. Do not proceed until all gates pass.

### Step 2 — Create the Phase Folder

```bash
mkdir docs/phases/phase-XX   # replace XX with zero-padded phase number
```

### Step 3 — Snapshot Executed Artifacts

```bash
# From repo root
cp docs/plan.md          docs/phases/phase-XX/plan.md
cp docs/tasks.md         docs/phases/phase-XX/tasks.md
cp docs/validation.md    docs/phases/phase-XX/validation.md
```

For multi-workstream phases, also copy workstream-specific files:

```bash
cp docs/tasks-workstream-A.md   docs/phases/phase-XX/tasks-workstream-a.md
cp docs/validation-workstream-A.md  docs/phases/phase-XX/validation-workstream-a.md
# ...repeat for each workstream
```

### Step 4 — Write the Phase Notes

Create `docs/phases/phase-XX/notes.md` using the template in the
[Notes Template](#notes-template) section below.

### Step 5 — Rotate Root Files

Replace root `tasks.md` and `validation.md` with the phase skeleton
(see [Phase Skeleton Template](#phase-skeleton-template) below):

```bash
# Overwrite with fresh skeleton — snapshot already committed in Step 3
> docs/tasks.md       # truncate, then paste skeleton
> docs/validation.md  # truncate, then paste skeleton
```

### Step 6 — Update plan.md Phase Status

In `docs/plan.md`, update the Phase Summary table row for the completed phase:

```markdown
| Phase X | ✅ Complete | <objectives> | <version range> |
```

### Step 7 — Update This File

1. Add the new phase row to the [Phase Status](#phase-status) table below.
2. Update the Snapshot Structure diagram to include the new `phase-XX/` folder.
3. Add a Phase Summary entry at the bottom of the [Phase Summaries](#phase-summaries) section.

### Step 8 — Commit

Commit all changes in a single atomic commit with the message:

```
docs: close phase XX snapshot and rotate tasks/validation
```

---

## Snapshot Structure

```
phases/
├── phase-01/          # Core Functionality & Production Readiness (v0.1.0-v1.4.0)
│   ├── plan.md        # Phase 1 plan snapshot
│   ├── tasks.md       # Phase 1 tasks snapshot
│   ├── validation.md  # Phase 1 validation snapshot
│   └── notes.md       # Lessons learned, deviations
├── phase-02/          # Advanced Search & Query Improvements (v1.5.0-v1.8.0)
│   ├── plan.md        # Phase 2 plan snapshot
│   ├── tasks.md       # Phase 2 tasks snapshot
│   ├── validation.md  # Phase 2 validation snapshot
│   └── notes.md       # Lessons learned, deviations
├── phase-03/          # Performance & Advanced Features (v1.9.0-v1.12.0)
│   ├── plan.md
│   ├── tasks.md       # + tasks-workstream-{a-e}.md
│   ├── validation.md  # + validation-workstream-{a-e}.md
│   ├── notes.md       # + notes-workstream-{a-e}.md
│   └── baselines.md   # carry-forward coverage baselines
├── phase-04/          # Technical Debt & Platform Hardening (v1.13.0)
│   ├── plan.md
│   ├── tasks.md
│   ├── validation.md
│   └── notes.md
├── phase-05/          # Support Engineer Experience (v1.14.0-v1.16.0)
│   ├── plan.md
│   ├── tasks.md
│   ├── validation.md
│   └── notes.md
└── phase-06/          # Documentation Restructure & Build Automation (v1.17.0-v1.18.0)
    ├── plan.md        # ⏳ Created at phase close
    ├── tasks.md       # ⏳ Created at phase close
    ├── validation.md  # ⏳ Created at phase close
    └── notes.md       # ⏳ Created at phase close
```

> **Note:** `phase-06/` entries marked ⏳ do not exist yet. They will be
> created when Phase 6 closes per the procedure above. Do not create them
> prematurely.

---

## Root vs Snapshot Files

**Root files** (living docs — work from these):

| File | Kind | Rotate? |
|------|------|---------|
| `requirements.md` | Stable scope contract | ❌ |
| `plan.md` | Multi-phase roadmap | ❌ (update in-place) |
| `tasks.md` | Current phase tasks | ✅ (replace at phase close) |
| `validation.md` | Current phase validation | ✅ (replace at phase close) |
| `constitution.md` | Ground rules | ❌ |
| `decisions.md` | Architecture decision log | ❌ (append-only) |
| `spec-index.md` | Doc index | ❌ |

**Snapshot files** (frozen — never modify):

- `phases/phase-XX/*` — immutable after the phase-close commit
- If a correction is needed, add a note in the relevant `notes.md` of the
  **next** phase; never edit the frozen snapshot

---

## Phase Status

| Phase | Version | Status | Snapshot Date |
|-------|---------|--------|---------------|
| Phase 1 | v0.1.0–v1.4.0 | ✅ COMPLETE | 2026-03-30 |
| Phase 2 | v1.5.0–v1.8.0 | ✅ COMPLETE | 2026-05-12 |
| Phase 3 | v1.9.0–v1.12.0 | ✅ COMPLETE | 2026-07-27 (all workstreams A–E) |
| Phase 4 | v1.13.0 | ✅ COMPLETE | 2026-07-28 |
| Phase 5 | v1.14.0–v1.16.0 | ✅ COMPLETE | 2026-07-29 |
| Phase 6 | v1.17.0–v1.18.0 | 🔧 IN PROGRESS | — |

> **To add a new phase row:** Copy the last row, increment the phase number,
> set status to `🔧 IN PROGRESS`, and leave Snapshot Date as `—`. Update to
> `✅ COMPLETE` and fill in the date when the phase closes.

---

## Phase Skeleton Template

Use this as the starting content for root `tasks.md` and `validation.md`
after rotating at phase close. Replace all `<placeholders>`.

### tasks.md skeleton

```markdown
# Tasks — Phase <N>: <Phase Title>

_Phase links: [Plan](../plan.md) | [Validation](../validation.md) | [Requirements](../requirements.md)_

## Workstream <A|B|…>: <Workstream Title> (<version>)

### T<N><WS>-01 — <Task title>

**Goal:** <One sentence>
**Phase:** Phase <N> | **Req:** <REQ-ID if applicable> | **Val:** <VAL-ID if applicable>
**Files:** `<path/to/file.go>`

**Steps:**
1. …

**Verification:**
```bash
# command and expected output
```

**Dependencies:** None | T<N><WS>-0X
```

### validation.md skeleton

```markdown
# Validation — Phase <N>: <Phase Title>

_Phase links: [Plan](../plan.md) | [Tasks](../tasks.md) | [Requirements](../requirements.md)_

## Phase Exit Checklist

- [ ] All tasks marked complete in tasks.md
- [ ] `go build ./...` passes
- [ ] `go test -race ./...` passes
- [ ] `golangci-lint run ./...` — 0 issues
- [ ] Coverage gates met (see constitution.md)
- [ ] All docs updated
- [ ] Snapshot committed to phases/phase-<N>/

## Workstream <A|B|…> Validation

### VAL-<N><WS>-01 — <Validation description>

**Requirement:** <REQ-ID or plain statement>
**Test type:** Unit | Integration | E2E | Manual
**Command:** `<command>`
**Expected:** <expected outcome>
**Pass/Fail criteria:** <objective criterion>
```

---

## Notes Template

Each `phases/phase-XX/notes.md` should include:

```markdown
# Phase X Notes

## Completion Date
YYYY-MM-DD

## Deviations from Plan
- What changed and why
- Scope additions/removals
- Timeline adjustments

## Lessons Learned
- What went well
- What could improve
- Technical insights

## Risks Discovered
- New risks identified
- Mitigation strategies

## Follow-ups / Deferred Items
- Technical debt to address in future work
- Features to revisit
- Dependencies to update
- Coverage debt carried forward (reference DEC-020 if applicable)
```

---

## Multi-Workstream Phases

For phases with multiple workstreams (e.g., Phase 3, Phase 6):

- **Snapshot only at full phase close** (all workstreams complete).
- Each workstream's tasks and validation may be in separate files
  (e.g., `tasks-workstream-a.md`); snapshot all of them.
- Workstream-specific notes go in `notes-workstream-<letter>.md`; a
  top-level `notes.md` summarises the whole phase.
- The snapshot procedure (Steps 1–8 above) is otherwise identical.

---

## Immutability Rules

1. **Never edit a snapshot after the phase-close commit is merged.**
2. If an error is found in a snapshot, document the correction in the
   **next** phase's `notes.md` under a "Corrections to Prior Snapshot" heading.
3. CI or pre-commit hooks should treat `phases/phase-XX/` directories of
   completed phases as read-only (enforce via branch protection / CODEOWNERS
   if available).
4. The only permissible change to a closed phase folder is adding a new
   supplementary file (e.g., a post-mortem); existing files must not change.

---

## Audit Trail

Snapshots provide:

- **Traceability:** What was planned vs executed
- **Accountability:** Decisions and changes documented
- **Learning:** Patterns across phases
- **Compliance:** Historical record for reviews

---

## Phase Summaries

### Phase 6: Documentation Restructure & Build Automation 🔧
**Status:** 🔧 IN PROGRESS
**Version:** v1.17.0–v1.18.0

**Scope:**
- Workstream A (v1.17.0): README condensed, INSTALL.md, USAGE.md,
  docs/TOOLS.md, docs/INTEGRATION.md, docs/ARCHITECTURE.md, version source
  of truth, spec hygiene (T6A-09–T6A-17)
- Workstream B (v1.18.0): install.sh (macOS/Linux), install.ps1 (Windows),
  scripts/build-release.sh, cross-platform testing

### Phase 5: Support Engineer Experience ✅
**Status:** ✅ COMPLETE — phase-close snapshot committed
**Version:** v1.14.0–v1.16.0
**Snapshot Date:** 2026-07-29

**Scope:**
- Workstream A (v1.14.0): `jira_search_by_error`, ADF fix, verbatim mode,
  default fields fix, stop-word audit, exception-class detection
- Workstream B (v1.15.0): `jira_find_similar_issues`, component/label group-by
- Workstream C (v1.16.0): 6 support templates, `jira_error_pattern_report`,
  tool description improvements

### Phase 4: Technical Debt & Platform Hardening ✅
**Status:** ✅ COMPLETE
**Version:** v1.13.0
**Snapshot Date:** 2026-07-28

**Key Achievements:**
- Coverage gates cleared: `internal/jira` 85.4%, `internal/search` 82.4%,
  `internal/config` 100.0%, `internal/secrets` 82.0%, `internal/export` 91.5%
- `serverVersion` constant in `main.go` — consistent across startup log and
  `mcp.Implementation`
- `golangci-lint` wired to CI; 0 issues at phase close
- DEC-013 (fan-out concurrency model) and DEC-014 (health-aware routing) added
  to `decisions.md`
- `Manager.Close(ctx)` graceful drain with `sync.WaitGroup` implemented in
  `internal/multiinstance`

**Exit Criteria Met:**
- ✅ All 5 under-covered packages ≥ 80%
- ✅ `go test -race ./...` — all pass
- ✅ `golangci-lint run ./...` — 0 issues
- ✅ `go build ./cmd/jira-mcp/...` — success
- ✅ Phase 4 snapshot committed to `docs/phases/phase-04/`

### Phase 3: Performance & Advanced Features ✅
**Status:** Complete — Workstreams A ✅ B ✅ C ✅ D ✅ E ✅
**Version:** v1.9.0–v1.12.0
**Snapshot Date:** 2026-07-27

**Key Achievements:**
- 5 workstreams across performance, analytics, real-time, AI, and multi-instance
- `internal/multiinstance` package: registry, manager, fan-out, health-check,
  router, unified reporting
- 7 new multi-instance MCP tools; `internal/multiinstance` coverage 95.1%
- All carry-forward baselines green

### Phase 2: Advanced Search & Query Improvements ✅
**Duration:** 2026-04-01 to 2026-05-12
**Version:** v1.5.0–v1.8.0

**Key Achievements:**
- 31 new tools (total: 101 tools)
- Advanced search filters with structured query builder
- Full-text search with fuzzy matching and typo tolerance
- Export capabilities (CSV, JSON, Excel)
- Saved searches with templates and parameters
- Smart filters with dynamic criteria
- Search subscriptions and notifications
- Usage analytics and search suggestions

**Exit Criteria Met:**
- ✅ All 4 search enhancements implemented
- ✅ Query builder supports 10+ operators
- ✅ Full-text search with fuzzy matching working
- ✅ Export to 3 formats functional
- ✅ Saved searches and smart filters operational
- ✅ Comprehensive tests for all features

### Phase 1: Core Functionality & Production Readiness ✅
**Duration:** 2026-01-15 to 2026-03-30
**Version:** v0.1.0–v1.4.0

**Key Achievements:**
- 70 tools implemented (56 Jira Platform + 14 JSM)
- Comprehensive error handling with 7 error types
- Rate limiting and retry logic with exponential backoff
- Response caching with LRU eviction
- Secrets management (AWS, Vault, Azure)
- 88.1% test coverage for core modules
- Production deployment successful

**Exit Criteria Met:**
- ✅ All 70 tools implemented and tested
- ✅ >80% test coverage achieved (88.1%)
- ✅ Complete documentation with examples
- ✅ Integration tests passing
- ✅ Zero critical bugs
