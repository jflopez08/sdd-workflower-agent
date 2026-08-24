#!/usr/bin/env bash
#
# build-release.sh — Full release pipeline orchestrator for jira-mcp
#
# Runs in order:
#   1. build.sh      — cross-platform binaries → dist/
#   2. release.sh    — archives + checksums + manifest → release/
#   3. git tag       — annotated tag v<VERSION>
#   4. git push tag  — push tag to origin
#   5. gh release    — create GitHub Enterprise release and upload artifacts
#
# Prerequisites:
#   - Go toolchain in PATH
#   - git with origin remote configured
#   - gh CLI authenticated against GHE (GH_HOST=github.ibm.com)
#     OR GHE_TOKEN set (falls back to printing the gh command)
#
# Usage:
#   ./scripts/build-release.sh <version>
#
# Examples:
#   ./scripts/build-release.sh 1.17.0
#   GHE_TOKEN="ghp_..." ./scripts/build-release.sh 1.17.0
#   DRY_RUN=true ./scripts/build-release.sh 1.17.0   # skip tag/push/release

set -euo pipefail

# ─── Colours ────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# ─── Directories ────────────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
BUILD_DIR="${PROJECT_ROOT}/dist"
RELEASE_DIR="${PROJECT_ROOT}/release"

# ─── Arguments ───────────────────────────────────────────────────────────────
VERSION="${1:-}"
if [ -z "${VERSION}" ]; then
    echo -e "${RED}[ERROR]${NC} Version argument is required."
    echo "Usage: $0 <version>"
    echo "Example: $0 1.17.0"
    exit 1
fi

# Strip leading 'v' if provided so we normalise to bare number internally;
# the tag will always be created as "v$VERSION".
VERSION="${VERSION#v}"
TAG="v${VERSION}"

# Optional: skip tag/push/release (useful for testing the build + package steps)
DRY_RUN="${DRY_RUN:-false}"

# ─── Helpers ─────────────────────────────────────────────────────────────────
log_info()    { echo -e "${BLUE}[INFO]${NC} $*"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $*"; }
log_step()    { echo ""; echo -e "${BLUE}══════════════════════════════════════════${NC}"; echo -e "${BLUE} $*${NC}"; echo -e "${BLUE}══════════════════════════════════════════${NC}"; }

die() {
    log_error "$*"
    exit 1
}

# ─── Preflight checks ────────────────────────────────────────────────────────
preflight() {
    log_step "Preflight checks"

    command -v go  >/dev/null 2>&1 || die "go not found in PATH"
    command -v git >/dev/null 2>&1 || die "git not found in PATH"

    # Confirm we are on a clean-ish working tree (untracked files are allowed,
    # but staged or modified tracked files are not — they would sneak into the tag).
    local dirty
    dirty=$(git -C "${PROJECT_ROOT}" status --porcelain | grep -E '^[MADRCU]' || true)
    if [ -n "${dirty}" ]; then
        die "Working tree has uncommitted changes. Commit or stash before releasing."
    fi

    # Ensure the tag does not already exist
    if git -C "${PROJECT_ROOT}" rev-parse "${TAG}" >/dev/null 2>&1; then
        die "Tag ${TAG} already exists. Delete it first if you want to re-release."
    fi

    # Confirm VERSION file matches the requested version (AGENTS.md: source of truth)
    local file_version
    file_version=$(cat "${PROJECT_ROOT}/VERSION" 2>/dev/null | tr -d '[:space:]' || echo "")
    if [ -n "${file_version}" ] && [ "${file_version}" != "${VERSION}" ]; then
        log_warn "VERSION file contains '${file_version}' but you are releasing '${VERSION}'."
        log_warn "Update VERSION before tagging to keep the source of truth in sync."
        read -r -p "Continue anyway? [y/N] " _confirm
        [[ "${_confirm}" =~ ^[Yy]$ ]] || die "Aborted."
    fi

    log_success "Preflight passed"
}

# ─── Step 1: Build ───────────────────────────────────────────────────────────
run_build() {
    log_step "Step 1 / 5 — Build cross-platform binaries"
    "${SCRIPT_DIR}/build.sh" "${VERSION}"
    log_success "build.sh finished — binaries in dist/"
}

# ─── Step 2: Package ─────────────────────────────────────────────────────────
run_package() {
    log_step "Step 2 / 5 — Package archives and generate checksums"
    "${SCRIPT_DIR}/release.sh" "${VERSION}"
    log_success "release.sh finished — archives in release/"
}

# ─── Step 3: Tag ─────────────────────────────────────────────────────────────
create_tag() {
    log_step "Step 3 / 5 — Create annotated git tag ${TAG}"

    if "${DRY_RUN}"; then
        log_warn "[DRY_RUN] would run: git tag -a '${TAG}' -m 'Release ${TAG}'"
        return
    fi

    git -C "${PROJECT_ROOT}" tag -a "${TAG}" -m "Release ${TAG}"
    log_success "Created tag ${TAG}"
}

# ─── Step 4: Push tag ────────────────────────────────────────────────────────
push_tag() {
    log_step "Step 4 / 5 — Push tag ${TAG} to origin"

    if "${DRY_RUN}"; then
        log_warn "[DRY_RUN] would run: git push origin '${TAG}'"
        return
    fi

    git -C "${PROJECT_ROOT}" push origin "${TAG}"
    log_success "Pushed tag ${TAG} to origin"
}

# ─── Step 5: GitHub Enterprise release ───────────────────────────────────────
create_gh_release() {
    log_step "Step 5 / 5 — Create GitHub Enterprise release"

    # Determine notes file
    local notes_file="${PROJECT_ROOT}/release-notes/RELEASE_NOTES.md"
    local notes_flag=()
    if [ -f "${notes_file}" ]; then
        notes_flag=(--notes-file "${notes_file}")
    else
        log_warn "No release-notes/RELEASE_NOTES.md found — release will have no notes"
        notes_flag=(--notes "")
    fi

    # Collect artifacts
    local artifacts=()
    for f in "${RELEASE_DIR}"/*.tar.gz \
              "${RELEASE_DIR}"/SHA256SUMS.txt \
              "${RELEASE_DIR}"/BUILD_CHECKSUMS.txt; do
        [ -f "${f}" ] && artifacts+=("${f}")
    done

    if [ "${#artifacts[@]}" -eq 0 ]; then
        die "No release artifacts found in ${RELEASE_DIR}. Did release.sh succeed?"
    fi

    local gh_cmd=(
        gh release create "${TAG}"
        --title "Release ${TAG}"
        "${notes_flag[@]}"
        "${artifacts[@]}"
    )

    # The gh CLI reads GH_HOST from the environment to target GitHub Enterprise.
    # Set GHE_TOKEN → GITHUB_TOKEN so gh picks it up if the user used our env var name.
    if [ -n "${GHE_TOKEN:-}" ]; then
        export GITHUB_TOKEN="${GHE_TOKEN}"
    fi

    if "${DRY_RUN}"; then
        log_warn "[DRY_RUN] would run:"
        log_warn "  GH_HOST=github.ibm.com ${gh_cmd[*]}"
        return
    fi

    if ! command -v gh >/dev/null 2>&1; then
        log_warn "gh CLI not found. To publish the release manually, run:"
        echo ""
        echo "  GH_HOST=github.ibm.com gh release create ${TAG} \\"
        echo "    --title 'Release ${TAG}' \\"
        if [ -f "${notes_file}" ]; then
            echo "    --notes-file release-notes/RELEASE_NOTES.md \\"
        fi
        for art in "${artifacts[@]}"; do
            echo "    '${art}' \\"
        done
        echo ""
        return
    fi

    GH_HOST=github.ibm.com "${gh_cmd[@]}"
    log_success "GitHub Enterprise release ${TAG} created"
}

# ─── Summary ─────────────────────────────────────────────────────────────────
print_summary() {
    echo ""
    log_step "Release ${TAG} complete"

    echo "  Tag:         ${TAG}"
    echo "  Build dir:   ${BUILD_DIR}"
    echo "  Release dir: ${RELEASE_DIR}"
    echo ""

    if [ -d "${RELEASE_DIR}" ]; then
        echo "Release artifacts:"
        ls -lh "${RELEASE_DIR}" | grep -v "^total" || true
        echo ""
    fi

    echo "Next steps:"
    echo "  1. Verify the release on GitHub Enterprise."
    echo "  2. Run ./scripts/cleanup.sh to remove dist/ and release/ and update CHANGELOG.md."
}

# ─── Main ────────────────────────────────────────────────────────────────────
main() {
    log_info "build-release.sh — release pipeline for jira-mcp"
    log_info "Version: ${TAG}"
    if "${DRY_RUN}"; then
        log_warn "DRY_RUN=true — tag/push/release steps will be skipped"
    fi
    echo ""

    cd "${PROJECT_ROOT}"

    preflight
    run_build
    run_package
    create_tag
    push_tag
    create_gh_release
    print_summary
}

main "$@"

# Made with Bob
