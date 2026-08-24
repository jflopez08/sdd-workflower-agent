# SDD Workflow Skills — Decision Register

This document records durable architectural, process, and scope decisions for the
`sdd-workflow` repository.

It complements [`constitution.md`](constitution.md), [`requirements.md`](requirements.md),
[`plan.md`](plan.md), and [`tasks.md`](tasks.md) by preserving the reasoning behind major choices.

---

## Purpose

Use this file to answer:

- Why was a specific technical approach chosen?
- What alternatives were considered?
- What tradeoffs were accepted?
- Which decisions are still active, superseded, or deferred?

---

## Status Legend

- **Accepted** — Current decision in force
- **Superseded** — Replaced by a newer decision
- **Deferred** — Intentionally postponed
- **Proposed** — Candidate decision, not yet adopted

---

## DEC-001: Version string format in SKILL.md metadata

- **Date:** Phase 1 baseline
- **Status:** Accepted
- **Scope:** Process
- **Related Docs:** [`requirements.md`](requirements.md), [`constitution.md`](constitution.md)

### Context

The `persona-creator` reference skill uses `version: "1.1"` (two-part, short form).
The repository `VERSION` file uses `1.0.0` (three-part semver). These formats are not
directly interchangeable and could cause confusion when the sync script reads one and
writes to the other.

### Decision

Use three-part semver (`"1.0.0"`) for `metadata.version` in all SKILL.md files. The
`sync-skill-versions.sh` script writes the value verbatim from the `VERSION` file, which
already uses three-part semver.

Existing skills at `"1.0"` will be updated to `"1.0.0"` as part of the first live run
of the sync script.

### Alternatives Considered

- **Keep `"1.0"` short form** — Rejected because it diverges from the VERSION file and
  would require the script to transform the version string.
- **Use the VERSION file as-is per skill** — Accepted (this is the decision).

### Consequences

- All SKILL.md files will show `version: "1.0.0"` after Phase 1 Workstream B completes.
- Future `persona-creator` installs may show a different format if that skill uses short form.
  This is acceptable — the format is per-repository.

---

## DEC-002: Version sync script trigger mechanism

- **Date:** Phase 1 baseline
- **Status:** Accepted
- **Scope:** Process
- **Related Docs:** [`plan.md`](plan.md), [`tasks.md`](tasks.md)

### Context

The version sync script needs to run reliably on every release. Options considered:
a) Git pre-tag hook (runs before tag is created)
b) Git post-tag hook (runs after tag is created)
c) Called explicitly by the `release-publish` skill workflow
d) Called by a CI/CD GitHub Actions workflow (Phase 2)

### Decision

For Phase 1: call `sync-skill-versions.sh` explicitly from within the `release-publish`
skill workflow, immediately after the VERSION file is written and before the git tag is
pushed.

For Phase 2: wire it into GitHub Actions as well (belt-and-suspenders).

### Alternatives Considered

- **Git pre-tag hook** — Rejected for Phase 1; hooks require local installation and are
  not automatically applied to new clones.
- **Git post-tag hook** — Same objection as pre-tag.
- **GitHub Actions only** — Too complex for Phase 1; requires CI setup before basic
  local release workflow is proven.

### Consequences

- Release engineers must use the `release-publish` skill (not manual `git tag`) to ensure
  the sync runs.
- Phase 2 will add CI enforcement so that a manually created tag also triggers the sync.

---

## DEC-003: `python3` for in-place YAML patching over `sed`

- **Date:** Phase 1 baseline
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`plan.md`](plan.md) §Implementation Notes, [`constitution.md`](constitution.md) §1.2

### Context

The version sync script needs to modify the `version:` line inside YAML frontmatter.
`sed -i` is the simplest approach but behaves differently on macOS (`sed -i ''`) vs.
GNU/Linux (`sed -i`). This causes portability issues in a mixed-OS development environment.

### Decision

Use `python3` (standard library only) for the in-place frontmatter patch. Python is
available on all target platforms and provides portable in-place file modification
without the macOS/Linux `sed -i` flag difference.

### Alternatives Considered

- **`sed -i ''` with Linux fallback** — Rejected; fragile and requires OS detection logic.
- **`awk`** — Possible but less readable; `python3` is clearer for YAML boundary detection.
- **`perl -i -pe`** — Available on most systems but adds another dependency requirement.

### Consequences

- `python3` is a hard dependency for `sync-skill-versions.sh`.
- The script uses only `import re, sys, os` — no pip packages required.

---

## DEC-004: SDD specs live in `specs/` (not `docs/`)

- **Date:** Phase 1 baseline
- **Status:** Accepted
- **Scope:** Architecture
- **Related Docs:** [`sdd-docs/SKILL.md`](../sdd-docs/SKILL.md)

### Context

The `sdd-docs` skill defines a canonical folder layout where SDD specification documents
live in `specs/` and user-facing reference documentation lives in `docs/`. The reference
project (`jira-mcp`) used `docs/` for both SDD specs and reference docs before the
sdd-docs standard was established.

### Decision

This repository follows the canonical `sdd-docs` layout: SDD documents go in `specs/`.
If user-facing documentation is added in the future, it goes in `docs/`.

### Consequences

- `specs/` is the authoritative location for requirements, plan, tasks, validation,
  constitution, decisions, risk register, and spec index.
- No SDD documents appear in the repository root or in `docs/`.
