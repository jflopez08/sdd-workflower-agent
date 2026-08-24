# Root Files Conventions

**Applies to:** Every project that uses the SDD Workflow skills.

The following files must live at the **project root** (not inside `docs/` or `specs/`).
They are the first things a contributor or tool will look for when exploring a repository.

This convention was derived from the root file structure used in the `jira-mcp` reference project.

---

## Required Root Files

| File | Purpose |
|------|---------|
| `README.md` | First-contact project overview — quick start, capability summary, documentation links |
| `CONTRIBUTING.md` | Version management policy, contributor workflow, development setup |
| `VERSION` | Single authoritative source of truth for the current version number |
| `CHANGELOG.md` | Complete release history in Keep a Changelog format |

---

## `README.md` — Project Overview

The README is the project's front door. It must be concise (target: 150 lines or fewer) and
link out to `docs/` for detailed information. Do not embed exhaustive configuration tables
or API references in the README — those belong in `docs/USAGE.md` and `docs/TOOLS.md`.

### Required Sections

```markdown
# <Project Name>

<One paragraph describing what the project does and for whom.>

## Quick Reference

| Metric | Value |
|--------|-------|
| **Current Version** | v<VERSION> |
| **Status** | <Production Ready / Beta / Alpha> |
| **<Runtime> Version** | <minimum version> |

## Key Capabilities

- **<Capability 1>** — one-sentence description
- **<Capability 2>** — one-sentence description

## Quick Start

```bash
# 1. Prerequisites
# 2. Build / install
# 3. Configure
# 4. Run
```

## Documentation

| Guide | Description |
|-------|-------------|
| [Installation Guide](docs/INSTALL.md) | ... |
| [Usage Guide](docs/USAGE.md) | ... |
| [Full Specification](specs/) | ... |

## Prerequisites

- ...

## Support

See [CHANGELOG.md](CHANGELOG.md) for release notes.
```

### Rules

- The `| **Current Version** |` row must match the value in `VERSION` exactly (with `v` prefix).
- CI should validate that `README.md` and `VERSION` stay in sync on every push.
- Do not embed implementation decisions or design rationale in README — link to `specs/`.

---

## `CONTRIBUTING.md` — Contributor Guide

Documents the version management policy and the contributor workflow. Every project must have
this file because it defines how releases are cut and how CI validates consistency.

### Required Sections

```markdown
# Contributing to <Project>

## Version Management Policy

### Source of Truth

The `VERSION` file in the repository root is the single authoritative version source.

**Format:** `MAJOR.MINOR.PATCH` without a `v` prefix — e.g., `1.3.0`.

### Where Versions Appear

| Location | Format | How it gets its value |
|----------|--------|----------------------|
| `VERSION` | `1.3.0` | **Authoritative — edited manually on release** |
| `README.md` | `v1.3.0` | Updated manually; CI validates match |

### Release Checklist

When cutting a new release:

1. Update `VERSION` with the new version (no `v` prefix).
2. Update `README.md` `| **Current Version** |` to `v<VERSION>`.
3. Commit: `chore(release): bump version to v<VERSION>`.
4. Tag: `git tag -a v<VERSION> -m "Release v<VERSION>"`.
5. Push the tag: `git push origin v<VERSION>`.
6. Run `./scripts/build-release.sh <VERSION>`.

## Development Workflow

### Build
### Test
### Lint
### Code Style
```

### Rules

- The `VERSION` format in `CONTRIBUTING.md` must match the format described in the spec.
- The release checklist must reference `./scripts/build-release.sh` as the canonical release command.

---

## `VERSION` — Single Source of Truth

The `VERSION` file contains exactly one line: the current project version in `MAJOR.MINOR.PATCH`
format **without** a `v` prefix.

```
1.3.0
```

### Rules

- No `v` prefix. No trailing newline beyond the version string.
- The git tag for the same version is `v` + this value (e.g. tag `v1.3.0` for `VERSION` = `1.3.0`).
- All other version references (README, binary `--version` output, build ldflags) derive from this file.
- Before tagging, CI validates that `VERSION` matches the version in `README.md` (and any other
  files that embed a version string, such as `AGENTS.md` or generated manifests).

### Reading `VERSION` in Scripts

```bash
# Bash
VERSION=$(cat VERSION | tr -d '[:space:]')

# Make
VERSION := $(shell cat VERSION)
```

---

## `CHANGELOG.md` — Release History

Tracks all notable changes in Keep a Changelog format (`https://keepachangelog.com/en/1.0.0/`).

### Required Header

```markdown
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [v1.3.0] - 2026-09-01

### Added
- ...

### Changed
- ...

### Fixed
- ...

### Security
- ...
```

### Entry Structure

Each release entry follows this template:

```markdown
## [v<VERSION>] - <YYYY-MM-DD>

### Added
- <new capability> (`<file or package>`)

### Changed
- <behaviour change or improvement> (`<file or package>`)

### Fixed
- <bug fix description> (`<file or package>`)

### Security
- <dependency bump or vulnerability fix>

---
```

### Rules

- Only include sections that have entries — omit empty `### Security` if no security changes.
- Version headings use the full `v` prefix: `## [v1.3.0]`.
- Date format is ISO 8601: `YYYY-MM-DD`.
- Each bullet is one line. Do not pad with boilerplate or marketing language.
- **The `---` separator after each version block is required.** It marks the boundary between
  releases for tooling (including `scripts/cleanup.sh`) that prepends new entries.

### How the Changelog Is Updated

The `scripts/cleanup.sh` script (see `release-scripts-conventions.md`) automatically prepends
`release-notes/RELEASE_NOTES.md` into `CHANGELOG.md` after a successful release. The
`release-notes/RELEASE_NOTES.md` file must use the same format as a single `CHANGELOG.md` entry
so the prepend operation produces a valid changelog.

### Human-Authored vs Machine-Maintained

- `CHANGELOG.md` — machine-maintained (prepended by `cleanup.sh`) but human-auditable.
- `release-notes/RELEASE_NOTES.md` — human-authored before each release by the `release-prepare`
  skill. This file is the source of truth for the new release entry.

---

## CI Validation Requirements

For projects with CI (GitHub Actions or equivalent), add a validation step that checks:

1. `VERSION` file exists and has the correct format (`MAJOR.MINOR.PATCH`).
2. The `| **Current Version** |` row in `README.md` matches `v$(cat VERSION)`.
3. Any other files that embed the version string (e.g. `AGENTS.md`, manifests) match `VERSION`.

This prevents the most common release mistake: updating `VERSION` but forgetting `README.md`.

Example step (GitHub Actions):

```yaml
- name: Validate version consistency
  run: |
    FILE_VER=$(cat VERSION | tr -d '[:space:]')
    README_VER=$(grep 'Current Version' README.md | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+' | head -1)
    if [ "v${FILE_VER}" != "${README_VER}" ]; then
      echo "VERSION (${FILE_VER}) does not match README.md (${README_VER})"
      exit 1
    fi
```
