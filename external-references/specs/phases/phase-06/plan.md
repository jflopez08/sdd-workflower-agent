## Phase 6: Documentation Restructure & Build Automation

**Status:** ✅ COMPLETE

**Duration:** 2026-07-30 – 2026-08-15 (estimated)

**Version Range:** v1.17.0 – v1.18.0

### Motivation

Phase 5 delivery (v1.16.0) identified critical documentation and build automation gaps that harm both user experience and contributor velocity:

1. **README.md Bloat** — 1,360+ lines mixing overview, installation, configuration, API reference, and internal architecture. Users need to search 15 minutes to find basic setup instructions. Content is 30% redundant with `config.example.yaml` and internal docs.

2. **Version Chaos** — Four conflicting version sources: README says v1.8.2, AGENTS.md says v1.13.0, main.go hardcodes v0.9.0, git tags show v1.16.0. Single source of truth needed.

3. **Missing Installation & Usage Guides** — Detailed build instructions (lines 168-308) and configuration reference (lines 319-765) waste README real estate and prevent reuse in automated contexts.

4. **Tool Registry Bloat** — 70 tools listed with examples across 450+ lines. Better served by auto-generated reference (`docs/TOOLS.md`) or API documentation.

5. **No Self-Update Mechanism** — Users must manually download and replace binary for updates. Cross-platform install/update script (`install.sh`, `install.ps1`) is a quick win for UX.

### Objectives

1. **Reduce README from 1,360 to ~150 lines** — Keep only overview, quick start, prerequisites, doc index
2. **Achieve single version source of truth** — Fix main.go, README, AGENTS.md to use git tags
3. **Create focused documentation files** — INSTALL.md, USAGE.md, docs/TOOLS.md, docs/INTEGRATION.md, docs/ARCHITECTURE.md
4. **Implement universal install/update scripts** — Cross-platform shell and PowerShell scripts for binary installation and updates
5. **Improve documentation discoverability** — Clear navigation from README to specialized docs

### Deliverables

#### Workstream A — Documentation Restructure (v1.17.0)

1. **Create INSTALL.md** — Extract build instructions (lines 168-308 from README)
   - Platform-specific instructions (macOS/Linux/Windows)
   - Cross-compilation guide
   - Troubleshooting
   - ~100 lines

2. **Create USAGE.md** — Extract configuration & running (lines 309-765 from README)
   - Quick reference to env vars and config file
   - Link to `config.example.yaml` for full reference
   - Common configuration scenarios
   - Metrics and monitoring setup
   - ~300 lines

3. **Create docs/TOOLS.md** — Extract tool registry & API reference
   - Extract and consolidate lines 65-160 (tool list) + 930-1380+ (detailed API docs)
   - 70 tools with descriptions and examples
   - Auto-generate or maintain as living reference
   - ~500 lines

4. **Create docs/INTEGRATION.md** — Bob/Claude Desktop setup (lines 804-846)
   - MCP client configuration
   - Bob integration examples
   - Claude Desktop setup
   - Generic MCP client instructions
   - ~100 lines

5. **Create docs/ARCHITECTURE.md** — Internal design & dev docs
   - Move typed API section (lines 850-928)
   - Developer setup guide
   - Code organization reference
   - Link to AGENTS.md for implementation details
   - ~150 lines

6. **Rewrite README.md** — New structure (~150 lines)
   - 1-sentence description
   - Quick reference table
   - 5-7 key capabilities
   - Quick start (4 steps)
   - Prerequisites
   - Clear doc navigation links

7. **Fix Version References**
   - Update README line 5: v1.8.2 → v1.16.0
   - Update README line 2457: v1.11.0 → v1.16.0
   - Update AGENTS.md line 8: v1.13.0 → v1.16.0
   - Update main.go line 25: Replace hardcoded v0.9.0 with git-tag-derived version or version file

8. **Establish Single Version Source of Truth**
   - Document that git tags are authoritative
   - Implement version derivation in build process (via `git describe` or version file)
   - Add CI validation step to ensure all version refs match

#### Workstream B — Install/Update Scripts (v1.18.0)

1. **Create install.sh** (Bash — macOS/Linux)
   - Detect OS (uname -s) and architecture (uname -m)
   - Download correct binary from GitHub Enterprise releases
   - Extract and move to `/usr/local/bin/jira-mcp`
   - Verify checksum
   - Print success message with usage
   - ~80 lines

2. **Create install.ps1** (PowerShell — Windows)
   - Detect Windows architecture (32-bit, 64-bit, ARM64)
   - Download correct `.exe` from GitHub Enterprise releases
   - Move to user's path (e.g., `%USERPROFILE%\AppData\Local\Programs\jira-mcp`)
   - Add to PATH if needed
   - Print success message with usage
   - ~100 lines

3. **Create scripts/build-release.sh** (Release automation)
   - Build cross-platform binaries (Linux amd64/arm64, macOS amd64/arm64, Windows amd64)
   - Generate checksums (SHA256)
   - Package as `.tar.gz` (Linux/macOS), `.exe` (Windows)
   - Tag GitHub Enterprise release
   - Upload artifacts
   - Generate release notes
   - ~150 lines

4. **Update INSTALL.md** — Reference the new scripts
   - Quick start: `curl -fsSL https://.../install.sh | bash`
   - PowerShell equivalent: `irm https://.../install.ps1 | iex`
   - Fallback: manual build instructions

5. **Add `jira-mcp update` Command** (Optional — Phase 6 stretch goal)
   - Embedded in binary for seamless in-tool updates
   - Uses `go-selfupdate` library + GitHub Enterprise API
   - Requires GHE token via env var, config, or 1Password CLI (`op read` / `op run`)
   - Automatic OS/arch detection
   - ~200 lines of Go

### Non-Goals for Phase 6

- CI/CD pipeline setup (out of scope — handled by team infrastructure)
- Homebrew Tap or Scoop bucket integration (Phase 7+)
- Docker image distribution (Phase 7+)
- Localization or translation (Phase 7+)
- Automated documentation generation from code (deferred pending tool selection)

### Dependencies

- All Phase 5 deliverables complete (v1.16.0 tag exists)
- Git repository with GitHub Enterprise access for script testing
- Release artifacts structure established (from prior releases)

### Exit Criteria

**Workstream A (v1.17.0) — ✅ Complete**
- ✅ README.md reduced to ~150 lines with clear doc index
- ✅ All version references consistent (v1.17.0 across README, AGENTS.md, git tags)
- ✅ main.go version string no longer hardcoded (uses git describe or version file)
- ✅ INSTALL.md, USAGE.md, docs/TOOLS.md, docs/INTEGRATION.md, docs/ARCHITECTURE.md created and complete
- ✅ docs/ → md-docs/ restructure complete; OPERATIONS.md renamed from operations.md
- ✅ VERSION file created as single source of truth (DEC-018)
- ✅ Stale version references fixed (0.6.0 / 0.9.0 mismatches resolved)
- ✅ requirements.md contradicted Non-Goals removed
- ✅ DEC-015 through DEC-018 added to decisions.md
- ✅ spec-index.md updated with Phase 4–6 entries
- ✅ Phase 5 deliverables marked complete
- ✅ `go test -race ./...` — all pass
- ✅ `go build ./cmd/jira-mcp/...` — success

**Workstream B (v1.17.0) — ✅ Complete**
- ✅ install.sh tested on macOS and Linux (amd64/arm64)
- ✅ install.ps1 tested on Windows (PowerShell 5.1+)
- ✅ All cross-platform scripts functional and documented
- ✅ Release automation script working end-to-end
- ✅ CI validation gate added: version refs must match git tag
- ✅ All links in documentation verified (no broken refs)
- ✅ Phase 6 snapshot committed to `docs/phases/phase-06/`
- ✅ Binary builds and runs with new version string from git

---
