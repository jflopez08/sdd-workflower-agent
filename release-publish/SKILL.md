---
name: release-publish
description: >-
  Use when the user wants to cut a release, tag and publish binaries, run the release pipeline,
  or push a version tag. Trigger for phrases like "cut the release", "tag and publish", "run the
  release pipeline for v1.9.0", "publish the release", "/release-publish v1.9.0", or "push the
  release tag". Also use after /release-prepare has produced release-notes/RELEASE_NOTES.md.
metadata:
  argument-hint: "[version, e.g. v1.9.0]"
  author: Product Excellence Office
  version: "1.1.0"
  display_name: Release Publish
  short_description: Executes the full release pipeline — git tag, build, package, GitHub release, and changelog update — using build-release.sh when available.
  iconName: deploy
  example_prompts:
    - "/release-publish v1.9.0"
    - "Cut the release for v2.0.0"
    - "Tag and publish the release binaries"
    - "Run the release pipeline for v1.9.0"
    - "Publish the release to GitHub"
---

# Release Publish

Execute the full mechanical release pipeline: git tag → build → package → GitHub release → cleanup.

**Prerequisite:** `release-notes/RELEASE_NOTES.md` must exist (produced by `release-prepare`).
If it does not exist, stop and tell the user to run `/release-prepare` first.

> **Directory convention:** `release-notes/` = human-authored notes (git-tracked).
> `release/` = generated archives (gitignored, created by `scripts/release.sh`).

---

## Step 0 — Detect Release Scripts and Version Infrastructure

Check which scripts and files are present:

```bash
ls scripts/build.sh scripts/release.sh scripts/build-release.sh scripts/cleanup.sh scripts/ci-test.sh 2>/dev/null
cat VERSION 2>/dev/null || echo "VERSION file absent"
```

**Decision point — preferred pipeline:**
- If `scripts/build-release.sh` is present → use it as the **single orchestrating command**
  (Steps 1–6 are handled by the script). Jump to the `build-release.sh` path below.
- Otherwise → execute each step manually using the individual scripts.

---

## Path A — `scripts/build-release.sh` Present (Preferred)

`build-release.sh` runs the complete pipeline in one command:
1. Preflight checks (clean tree, tag absent, `VERSION` matches)
2. Build cross-platform binaries (`scripts/build.sh`)
3. Package archives and checksums (`scripts/release.sh`)
4. Create annotated git tag
5. Push tag to origin
6. Create GitHub release with `release-notes/RELEASE_NOTES.md`

### Step A1 — Determine the Version

If the user supplied a version argument (e.g. `/release-publish v1.9.0`), use it directly.
Otherwise ask with `ask_followup_question`.

Validate the format matches `^v[0-9]+\.[0-9]+\.[0-9]+$`.

### Step A2 — Confirmation Gate

Present a summary before running:

```
Ready to release:
  Version:       <VERSION>
  Script:        scripts/build-release.sh
  Release notes: release-notes/RELEASE_NOTES.md
  Current HEAD:  <git rev-parse --short HEAD>

This will build binaries, create a git tag, push to GitHub, and publish a release. Proceed?
```

Use `ask_followup_question`. Do not continue without explicit confirmation.

### Step A3 — Run the Pipeline

```bash
DRY_RUN=false ./scripts/build-release.sh <VERSION_WITHOUT_V>
```

The script accepts the version without the `v` prefix (e.g. `1.9.0` not `v1.9.0`).

Set `GH_HOST` if needed for GitHub Enterprise:
```bash
GH_HOST=github.yourcompany.com ./scripts/build-release.sh <VERSION_WITHOUT_V>
```

If the script exits non-zero at any step, report the full output and stop.

### Step A4 — Post-Release Cleanup

`build-release.sh` does NOT run `scripts/cleanup.sh` automatically. Run it after the GitHub
release is confirmed:

```bash
./scripts/cleanup.sh
```

This prepends `release-notes/RELEASE_NOTES.md` into `CHANGELOG.md` (see CHANGELOG format below)
and removes `dist/` and `release/`. The `release-notes/RELEASE_NOTES.md` file is preserved.

### Step A5 — Report Completion

```
✅ Release <VERSION> published via build-release.sh

  Tag:       <VERSION>
  Binaries:  dist/ (removed by cleanup)
  Archives:  release/ (removed by cleanup)
  Notes:     release-notes/RELEASE_NOTES.md (preserved)
  Changelog: CHANGELOG.md updated
```

---

## Path B — Manual Steps (No build-release.sh)

If `scripts/build-release.sh` is absent, execute each step individually.

### Step B1 — Determine the Version

Same as Step A1.

### Step B2 — Preflight Checks (Parallel Execution)

Spawn three subagents simultaneously:

**Subagent 1 — Working tree check:**
```
Run: git status --short
Expected: Empty output (clean working tree)
```

**Subagent 2 — Tag existence check:**
```
Run: git tag --list "<VERSION>"
Expected: Empty output (tag does not exist)
```

**Subagent 3 — Test suite:**
```
If scripts/ci-test.sh exists: Run ./scripts/ci-test.sh all
Otherwise: Run go test ./... 2>&1 | tail -20
Expected: All tests pass
```

Collect results. If any fail, stop and report the reason.

### Step B3 — Confirmation Gate

Present a summary. Use `ask_followup_question`. Do not continue without confirmation.

### Step B4 — Create and Push the Git Tag

```bash
git tag -a <VERSION> -m "Release <VERSION>"
git push origin <VERSION>
```

### Step B5 — Build Binaries

```bash
./scripts/build.sh <VERSION>
```
**Fallback (no build.sh):** Build manually per the project language. For Go:
```bash
mkdir -p dist
go build -ldflags "-X main.serverVersion=${VERSION#v}" -o dist/<binary>-<VERSION>-$(go env GOOS)-$(go env GOARCH) ./cmd/<binary>
```

For non-binary projects (docs, Python, Node.js), adapt accordingly.
See `specs/release-scripts-conventions.md` for language-specific guidance.

### Step B6 — Package Release Archives

```bash
./scripts/release.sh <VERSION>
```
**Fallback:** Create archives manually and generate `SHA256SUMS.txt`.

### Step B7 — Create the GitHub Release

```bash
GH_HOST=<github-host> gh release create <VERSION> \
  --title "Release <VERSION>" \
  --notes-file release-notes/RELEASE_NOTES.md \
  release/*.tar.gz release/*.zip release/SHA256SUMS.txt
```

If `gh` is not available, print the manual steps and stop.

### Step B8 — Post-Release Cleanup

```bash
./scripts/cleanup.sh
```

**Fallback (no cleanup.sh):** Manually prepend release notes into `CHANGELOG.md` and
`rm -rf dist/ release/`.

---

## CHANGELOG.md Format

The `scripts/cleanup.sh` script prepends `release-notes/RELEASE_NOTES.md` into `CHANGELOG.md`
at the position immediately before the first existing `## [` version heading.

`CHANGELOG.md` follows Keep a Changelog format with this exact structure:

```markdown
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [v<NEW_VERSION>] - <YYYY-MM-DD>
<content from release-notes/RELEASE_NOTES.md>

---

## [v<PREVIOUS>] - <DATE>
...
```

The `release-notes/RELEASE_NOTES.md` file must use the same format for the prepend to
produce a valid changelog. If `cleanup.sh` is absent, replicate this insertion manually.

---

## VERSION File Update

Before tagging, ensure `VERSION` is updated to match the release:

```bash
echo "<VERSION_WITHOUT_V>" > VERSION
# e.g. echo "1.9.0" > VERSION
```

Then update `README.md`'s `| **Current Version** |` row to `v<VERSION>`.

Commit both before tagging:
```bash
git add VERSION README.md
git commit -m "chore(release): bump version to v<VERSION>"
```

### Step — Sync skill versions

Run the sync script to update `metadata.version` in all SKILL.md files:

```bash
./scripts/sync-skill-versions.sh
```

Then stage and include in the release commit:

```bash
git add '*/SKILL.md'
git commit --amend --no-edit
```

`build-release.sh` validates `VERSION` matches the requested version and warns (with a
confirmation prompt) if they differ.

---

## Install Script Awareness

After publishing, the `install.sh` and `install.ps1` scripts in the project root will allow
end-users to install the new release. They work by:
1. Fetching the latest release tag from the GitHub API (or using `$VERSION`/`$env:VERSION`).
2. Downloading the platform-appropriate archive from the release assets.
3. Verifying the SHA-256 checksum against `SHA256SUMS.txt`.
4. Extracting and installing the binary.

Ensure the release archives are named correctly:
- Linux/macOS: `<binary>-<version>-<os>-<arch>.tar.gz`
- Windows: `<binary>-<version>-windows-<arch>.zip`
- Checksums: `SHA256SUMS.txt`

See `specs/release-scripts-conventions.md` for the full installer contract.
