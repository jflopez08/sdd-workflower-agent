# SDD Workflow Skills — Specification Index

This folder contains the normative specifications for the SDD Workflow skill set.
Each spec defines a convention or standard that all skills in this workspace must follow.

---

## Specs in This Folder

| File | What It Governs |
|------|----------------|
| [`skill-metadata-standard.md`](skill-metadata-standard.md) | Required frontmatter fields, types, and version policy for every SKILL.md |
| [`specs-folder-conventions.md`](specs-folder-conventions.md) | Structure and content rules for the `specs/` folder in any SDD project |
| [`docs-folder-conventions.md`](docs-folder-conventions.md) | Structure and content rules for the `docs/` folder in any SDD project |
| [`root-files-conventions.md`](root-files-conventions.md) | Standards for README.md, CONTRIBUTING.md, VERSION, and CHANGELOG.md |
| [`release-scripts-conventions.md`](release-scripts-conventions.md) | Standards for build.sh, release.sh, build-release.sh, cleanup.sh, install.sh, install.ps1 |

---

## How These Specs Relate to the Skills

The SDD skills (`sdd-docs`, `rotate-phase-sdd`, `status-sdd`, `task-*`, `release-*`) read
these specs at bootstrap time to understand the expected project layout. A project that follows
all specs in this folder will work seamlessly with every skill in this workspace.

---

## Version

This spec index tracks the same version as the workspace. When a new git tag is created,
the `metadata.version` field in every `SKILL.md` is updated to match.
