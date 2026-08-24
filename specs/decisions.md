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

---

## DEC-005: pyyaml validation uses a temporary virtual environment

- **Date:** Phase 1 (amended during active development)
- **Status:** Accepted
- **Scope:** Process / Architecture
- **Related Docs:** [`constitution.md §3.3`](constitution.md), [`validation.md`](validation.md),
  [`tasks.md`](tasks.md)

### Context

Several validation and verification commands throughout `tasks.md` and `validation.md` call
`python3 -c "import yaml; yaml.safe_load(...)"` to check YAML frontmatter correctness after
patching. `pyyaml` is not part of the Python standard library and is not installed by default
on macOS (via system Python) or most Linux distributions. Running these commands bare would
fail with `ModuleNotFoundError: No module named 'yaml'` unless the developer happened to
have pyyaml globally installed.

The `scripts/sync-skill-versions.sh` script itself does **not** import `yaml` (it uses pure
regex on the raw text — see DEC-003), so the script has no problem. The issue is specific to
human/agent-run validation commands.

### Decision

All verification commands that `import yaml` must use a temporary virtual environment,
created and cleaned up inline:

```bash
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR"
"$VENV_DIR/bin/pip" install --quiet pyyaml
"$VENV_DIR/bin/python3" -c "import yaml; ..."
rm -rf "$VENV_DIR"
```

This pattern is self-contained, requires no global install, leaves no residue, and works
identically on macOS and Linux.

### Alternatives Considered

- **Require global `pip install pyyaml`** — Rejected; adds a required setup step not tracked
  in the constitution and breaks on developer machines with externally-managed Python (PEP 668
  on modern macOS/Debian).
- **Use `ruamel.yaml`** — Rejected; same problem, less ubiquitous, not meaningful here.
- **Parse YAML with pure Python regex / string splitting** — Rejected for validation use; the
  whole point of the validation command is to confirm the YAML is structurally valid, which
  requires an actual YAML parser. Pure regex is appropriate for the sync script (which only
  substitutes a known key-value line) but not for a correctness check.
- **Rely on developer's existing environment** — Rejected; non-deterministic across machines.

### Consequences

- Every `import yaml` verification command in `tasks.md` and `validation.md` uses the venv
  pattern.
- The `sync-skill-versions.sh` script remains venv-free (no `import yaml` in scripts).
- Constitution §3.3 codifies this rule for all future additions.

---

## DEC-006: Phase 1 closes with a v1.1.0 tag release

- **Date:** Phase 1 (amended during active development)
- **Status:** Accepted
- **Scope:** Process
- **Related Docs:** [`tasks.md T1-22`](tasks.md), [`plan.md §Phase 1 Exit Criteria`](plan.md),
  [`constitution.md §8`](constitution.md)

### Context

Phase 1 delivers metadata completeness enforcement and version synchronization automation
(T1-01 through T1-21). Without actually cutting a tagged release at the end of the phase,
the primary deliverable of Phase 1 — `metadata.version` values in SKILL.md matching the
repository version — remains unverified against a real release event. Additionally, the
`sync-skill-versions.sh` script is only exercised in isolation during T1-16; a real release
end-to-end test is needed.

### Decision

Phase 1 concludes with task T1-22: bump `VERSION` to `1.1.0`, run
`scripts/sync-skill-versions.sh`, commit, tag `v1.1.0`, and publish a GitHub release. This
makes all SKILL.md `metadata.version` fields read `"1.1.0"` and proves the full release
pipeline works with the new sync step integrated.

The tag release (T1-22) is the final gate item in the Phase 1 Completion Gate.

### Alternatives Considered

- **Defer the actual tag to Phase 2** — Rejected; Phase 1's primary deliverable is
  version synchronization, which is not complete until at least one real release has used the
  sync script.
- **Require a Phase 1 tag during Phase 2 pre-work** — Rejected; awkward sequencing and
  conflates phases.

### Consequences

- `VERSION` at Phase 1 close = `1.1.0`.
- All SKILL.md files: `metadata.version: "1.1.0"`.
- Git tag `v1.1.0` exists on `main`.
- Phase 2 begins from a clean `1.1.0` baseline.
