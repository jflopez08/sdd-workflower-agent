# Phase 6 Notes — Documentation Restructure & Build Automation

**Snapshot date:** 2026-08-07
**Completed by:** JL

## Deviations from Plan

- **Documentation files placed in `md-docs/` instead of root/docs/**  
  T6A-02 through T6A-06 created files in `md-docs/` (a non-standard directory), while the
  task spec, T6-09 validation commands, and all validation gate checks expected:
  - `INSTALL.md` at repo root
  - `USAGE.md` at repo root  
  - `docs/TOOLS.md`, `docs/INTEGRATION.md`, `docs/ARCHITECTURE.md` in docs/

  T6-09 resolved this by copying files to canonical locations and updating README.md links.
  The `md-docs/` directory is retained (contains `OPERATIONS.md` which is not replicated
  in docs/) and README.md continues to link to `md-docs/OPERATIONS.md`.

- **SPEC-020 status "In Progress" at phase close**  
  SPEC-020 records Phase 6 as "In Progress" in spec-index.md. This was correct at time of
  writing the entry (during Phase 6) and is acceptable as a historical snapshot.

- **T6B-05 (self-update command) deferred**  
  Originally an optional Phase 6 stretch goal. Fully deferred with DEC-019 documenting the
  dependency evaluation (go-selfupdate, MIT license, no CVEs) and rationale for deferral.

- **v1.17.0 delivered all Phase 6 work (single version)**  
  The original plan projected v1.17.0 for Workstream A and v1.18.0 for Workstream B.
  All work was delivered in v1.17.0.

## Lessons Learned

- **Validation gates must specify exact file paths up front.**  
  The mismatch between `md-docs/` and the expected `INSTALL.md`/`docs/TOOLS.md` paths
  required remediation at the T6-09 validation stage. Gate commands like `test -f INSTALL.md`
  serve as an unambiguous spec — future tasks should read their own gate commands first.

- **Phase snapshot timing matters.**  
  Snapshotting tasks.md after marking T6-09 complete means the snapshot itself includes the
  T6-09 completion marker — which is the correct behaviour (the snapshot should capture the
  final state).

- **Gap analysis (G-01 through G-12) was highly effective.**  
  The spec hygiene tasks (T6A-09 through T6A-17) found and fixed real technical debt in
  constitution.md, spec-index.md, decisions.md, requirements.md, and plan.md. Running a
  structured gap analysis before phase execution is worth the overhead.

- **Coverage baselines are stable after Phase 4 remediation.**  
  All five Phase 4 carry-forward packages held or exceeded their baselines at Phase 6 close:
  internal/jira 85.4%, internal/search 84.5%, internal/config 100%, internal/secrets 82.0%,
  internal/export 91.5%. The coverage discipline from Phase 4 is holding.

## Risks Discovered

- **`internal/tools` coverage barrier is architectural, not just test-gap.**  
  The ~16.6% coverage in internal/tools is not laziness — it requires extracting
  business-logic helpers from handler functions before unit testing is practical. This is
  a medium-effort refactor, not a quick test-add. DEC-020 documents this correctly.

- **No live Linux or Windows host for install script end-to-end testing.**  
  install.sh Linux and install.ps1 Windows testing relied on static code review and
  cross-compiled binary verification rather than live end-to-end execution. The live
  macOS arm64 test confirmed the core install flow works, but platform-specific edge
  cases on Linux/Windows may surface in production.

## Follow-ups (not blocking Phase 6 close)

- **DEC-019:** T6B-05 self-update deferred — re-evaluate when next phase is scoped. The
  dependency (go-selfupdate) was evaluated as acceptable (MIT, active, no CVEs); the
  deferral was a scope decision, not a quality concern.
- **DEC-020:** `internal/tools` (~16.6%) and `internal/metrics` (75.5%) below 80% — new
  feature work blocked until remediated. Remediation path documented in DEC-020.
- **SPEC-020 status:** Update SPEC-020 in spec-index.md to "Implemented" once Phase 6 is
  fully merged and tagged.
- **md-docs/ directory:** Consider archiving or removing `md-docs/` in a future maintenance
  task once all consumers are confirmed to use the canonical paths.
