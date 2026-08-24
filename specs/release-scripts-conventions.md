# Release Scripts Conventions

**Applies to:** Every project that uses the SDD Workflow release skills.

This spec defines the standard release script set — their responsibilities, interfaces,
expected behavior, and portability requirements. The templates are derived from the scripts used
in the `jira-mcp` reference project and are intended to work with compiled binaries (Go, Rust),
interpreted runtimes (Python, Node.js), and documentation-only releases.

---

## Script Set Overview

| Script | Location | Purpose |
|--------|----------|---------|
| `scripts/build.sh` | Project root | Compile cross-platform binaries; embed version string |
| `scripts/release.sh` | Project root | Package archives from `dist/`; generate checksums and manifest |
| `scripts/build-release.sh` | Project root | Orchestrate the full pipeline: build → package → tag → push → GitHub release |
| `scripts/cleanup.sh` | Project root | Post-release: prepend release notes into CHANGELOG.md; remove `dist/` and `release/` |
| `install.sh` | Project root | End-user installer for macOS and Linux |
| `install.ps1` | Project root | End-user installer for Windows (PowerShell) |

Optional CI scripts:

| Script | Location | Purpose |
|--------|----------|---------|
| `scripts/ci-build.sh` | Project root | CI-optimized build (used by GitHub Actions) |
| `scripts/ci-test.sh` | Project root | CI-optimized test runner; called by `release-publish` in preflight |

---

## `scripts/build.sh` — Build Script

Produces cross-platform binaries in `dist/`.

### Interface

```bash
./scripts/build.sh [version]
# version: optional, e.g. "v1.3.0" or "1.3.0". Defaults to git tag or "dev".
```

### Responsibilities

1. Resolve the version (argument → git tag → `VERSION` file → `"dev"`).
2. Clean `dist/` and recreate it.
3. For each target platform (linux/amd64, darwin/amd64, darwin/arm64, windows/amd64):
   - Compile the binary with the version embedded via build flags (e.g. Go `-ldflags`, Rust `--features`, Python `__version__`).
   - Output binary to `dist/<binary>-<version>-<os>-<arch>[.exe]`.
4. Generate `dist/checksums.txt` (SHA-256 of all binaries).
5. Print a build summary.

### For Non-Compiled Languages (Python, Node.js)

The "build" step for interpreted languages typically means packaging (wheel, npm pack, etc.) or
producing a self-contained archive. Adapt `build.sh` to:
- Install dependencies into a local directory.
- Bundle the application into a distributable format.
- Output the bundle to `dist/` with the same naming convention.

For documentation-only releases:
- Create a `dist/` containing the built docs (e.g. `mkdocs build`, `sphinx-build`).
- No binary needed; adapt `release.sh` to package the docs directory instead.

### Version Embedding Pattern

The key goal is that `<binary> --version` returns the correct version. Common patterns:

| Language | Pattern |
|----------|---------|
| Go | `-ldflags "-X main.serverVersion=${VERSION}"` |
| Rust | Set `CARGO_PKG_VERSION` or use a build script |
| Python | Write version to `__version__` in a generated `_version.py` |
| Node.js | Inject via `npm version` or a prebuild script |
| Docs only | Embed version in `mkdocs.yml` or `conf.py` |

### Platform Portability

- Use `set -euo pipefail` at the top.
- Use `COPYFILE_DISABLE=1` before any `tar` invocation on macOS to suppress PAX headers.
- On macOS darwin builds, run `codesign --force --sign -` (ad-hoc signing) on binaries to
  prevent Gatekeeper from rejecting them when run from a `curl | bash` pipe.

---

## `scripts/release.sh` — Release Packaging Script

Packages binaries from `dist/` into release archives.

### Interface

```bash
./scripts/release.sh [version]
# version: optional. Must be called AFTER build.sh produces dist/.
```

### Responsibilities

1. Validate that `dist/` exists and contains binaries.
2. Clean generated artifacts from `release/` (archives, checksums, manifest) but preserve
   `release-notes/RELEASE_NOTES.md` and any other human-authored files.
3. For each binary in `dist/`:
   - Create a temporary directory with the binary, README.md, LICENSE, and `config.example.yaml` (if present).
   - For Windows targets: produce a `.zip` archive (required by `install.ps1`).
   - For all other targets: produce a `.tar.gz` archive.
   - Archive name format: `<binary>-<version>-<os>-<arch>.tar.gz` or `.zip`.
4. Generate `release/SHA256SUMS.txt` for all archives.
5. Copy `dist/checksums.txt` → `release/BUILD_CHECKSUMS.txt`.
6. Generate `release/MANIFEST.txt` listing archives with sizes and checksums.
7. Print a release summary with instructions for running `build-release.sh` or manual `gh` command.

### Archive Structure

Inside each archive the directory structure must be:
```
<binary-name>/
├── <binary-name>-<version>-<os>-<arch>[.exe]  # versioned binary name
├── <binary-name>[.exe]                          # plain name alias (for installers)
├── README.md
└── LICENSE
```

The plain-name alias allows `install.sh` and `install.ps1` to locate the binary without
knowing the exact version string embedded in the filename.

---

## `scripts/build-release.sh` — Full Pipeline Orchestrator

The canonical single command for cutting a release. Intended for human use (not CI).

### Interface

```bash
./scripts/build-release.sh <version>
# version: required bare number or v-prefix, e.g. "1.3.0" or "v1.3.0"
# DRY_RUN=true ./scripts/build-release.sh <version>  # skip tag/push/release
```

### Pipeline Steps (in order)

| Step | Script / Action | Output |
|------|----------------|--------|
| Preflight | Validates go/git in PATH, clean working tree, tag absent, `VERSION` matches | Pass/fail |
| Build | `./scripts/build.sh <version>` | `dist/` binaries |
| Package | `./scripts/release.sh <version>` | `release/` archives |
| Tag | `git tag -a v<version> -m "Release v<version>"` | Annotated tag |
| Push tag | `git push origin v<version>` | Tag on remote |
| GitHub release | `gh release create v<version> --title "Release v<version>" --notes-file release-notes/RELEASE_NOTES.md <archives>` | GitHub/GHE release |

### Preflight Checks

Before touching git, `build-release.sh` must:
1. Confirm required tools are in PATH (`go`, `git`, etc.).
2. Confirm the working tree has no uncommitted changes to tracked files.
3. Confirm the tag does not already exist.
4. Read `VERSION` and warn if it does not match the requested version.

### GitHub CLI Configuration

For GitHub Enterprise Server, set `GH_HOST` to the enterprise hostname:
```bash
GH_HOST=github.yourcompany.com ./scripts/build-release.sh 1.3.0
```

The script reads `GHE_TOKEN` from the environment and exports it as `GITHUB_TOKEN` for `gh`.

### DRY_RUN Mode

Setting `DRY_RUN=true` skips the tag creation, push, and GitHub release steps. Useful for
testing the build and packaging steps without publishing.

---

## `scripts/cleanup.sh` — Post-Release Cleanup

Runs after the GitHub release has been published successfully.

### Interface

```bash
./scripts/cleanup.sh [--dry-run]
```

### Responsibilities

1. **Prepend release notes into CHANGELOG.md.** Reads `release-notes/RELEASE_NOTES.md` and
   inserts it into `CHANGELOG.md` after the file header, before the first `## [` version entry.
   This keeps the changelog accurate without manual copy-paste.
2. Remove `dist/` (build artifacts).
3. Remove `release/` (generated archives and checksums).
4. **Preserve** `release-notes/RELEASE_NOTES.md` — this is human-authored and git-tracked.

### CHANGELOG.md Insertion Rule

The insertion point is the line immediately **before** the first existing `## [` heading.
The result looks like:

```
<file header>
<blank line>
<new release notes content>
<blank line>
## [previous version] - ...
```

If no existing `## [` heading is found (e.g. empty changelog), append at the end.

---

## `install.sh` — macOS / Linux Installer

An end-user script for installing the binary from a GitHub release.

### Interface

```bash
# Install latest
curl -fsSL -H "Authorization: token $TOKEN" https://<host>/<org>/<repo>/main/install.sh | bash

# Install specific version
VERSION=v1.3.0 bash install.sh
```

### Required Environment Variables

| Variable | Default | Purpose |
|----------|---------|---------|
| `VERSION` | latest | Release version to install |
| `INSTALL_DIR` | `~/go/bin` (or `~/.local/bin`) | Install destination |
| `GHE_HOST` | `github.ibm.com` (or `github.com`) | GitHub host |
| `REPO` | `<org>/<repo>` | Repository path |
| `TOKEN` or `GHE_TOKEN` | — | Personal access token for private repos |

### Responsibilities

1. Detect OS and architecture (`uname -s`, `uname -m`) and map to platform string.
2. Resolve the version to install (argument → API latest).
3. Download the archive using the GitHub API asset endpoint (not the direct `browser_download_url`,
   which breaks under SAML SSO on GitHub Enterprise).
4. Verify the SHA-256 checksum against `SHA256SUMS.txt`.
5. Extract the binary and install it to `INSTALL_DIR`.
6. On macOS: clear extended attributes (`xattr -c`) and apply an ad-hoc code signature
   (`codesign --force --sign -`) to prevent Gatekeeper from blocking the binary.
7. Add `INSTALL_DIR` to the shell rc file if it is not already on `PATH`.

### Checksum Verification

Always verify the downloaded archive before extraction. Supported tools: `shasum -a 256`,
`sha256sum`. Emit a clear warning if neither is available.

### HTML Redirect Detection

After downloading, check whether the archive or checksum file contains `<!DOCTYPE html>`.
If so, the download was redirected to an authentication wall. Emit a clear error and abort.

---

## `install.ps1` — Windows Installer

The PowerShell equivalent of `install.sh` for Windows.

### Interface

```powershell
# Pipe from URL
$env:GHE_TOKEN = "ghp_..."; irm https://<host>/<org>/<repo>/main/install.ps1 | iex

# Specific version
$env:VERSION = "v1.3.0"; irm .../install.ps1 | iex
```

### Required Environment Variables

| Variable | Default | Purpose |
|----------|---------|---------|
| `$env:VERSION` | latest | Release version to install |
| `$env:INSTALL_DIR` | `%LOCALAPPDATA%\Programs\<binary>` | Install destination |
| `$env:GHE_HOST` | `github.ibm.com` | GitHub host |
| `$env:REPO` | `<org>/<repo>` | Repository path |
| `$env:GHE_TOKEN` | — | Personal access token |

### Responsibilities (mirrors `install.sh`)

1. Detect Windows architecture (amd64 / arm64) via `Win32_Processor`.
2. Resolve version via GitHub API.
3. Download `.zip` archive using asset API URL (not `browser_download_url`).
4. Verify SHA-256 checksum.
5. Detect HTML redirect pages and emit a clear error.
6. Extract binary and copy to `INSTALL_DIR`.
7. Add `INSTALL_DIR` to the user PATH via `[Environment]::SetEnvironmentVariable`.

### Archive Format

Windows releases must be packaged as `.zip` (not `.tar.gz`). `install.ps1` uses
`Expand-Archive` which only supports ZIP. `build.sh` and `release.sh` must produce `.zip`
for Windows targets.

---

## Directory Conventions

| Directory | Contents | Gitignored? |
|-----------|----------|-------------|
| `dist/` | Raw compiled binaries | ✅ Yes |
| `release/` | Archives, checksums, manifest | ✅ Yes |
| `release-notes/` | `RELEASE_NOTES.md` (human-authored) | ❌ No — tracked in git |

The `release-notes/` directory is tracked in git because `RELEASE_NOTES.md` is human-authored
content used to populate the GitHub release description and the CHANGELOG entry.

---

## Portability Notes for Non-Go Projects

The script templates are written for Go projects but can be adapted:

| Language | `build.sh` change | `release.sh` change |
|----------|------------------|---------------------|
| Rust | `cargo build --release` + `cross` for cross-compilation | Same archive structure |
| Python | `pip install` + `pyinstaller` or `shiv` | Package wheel or executable |
| Node.js | `npm run build` + `pkg` for single executable | Package tarball |
| Docs only | `mkdocs build` or `sphinx-build` → `dist/site/` | Archive the built site |
| No binaries | Omit `build.sh`; `release.sh` archives source + docs | Skip binary steps |

For documentation-only releases (e.g. spec document packages), `release-publish` and
`release-run` skills will skip the build step if `scripts/build.sh` is absent and there
are no binaries to package.
