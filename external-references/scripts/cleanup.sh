#!/usr/bin/env bash
#
# Post-release cleanup script for jira-mcp
# 1. Prepends release-notes/RELEASE_NOTES.md into CHANGELOG.md
# 2. Removes build artifacts (dist/ and release/)
#
# Usage:
#   ./scripts/cleanup.sh [--dry-run]
#
# Run ONLY after the GitHub release has been published successfully.
# release-notes/RELEASE_NOTES.md is intentionally preserved — it is
# human-authored content tracked in git.
#
# Example:
#   ./scripts/cleanup.sh
#   ./scripts/cleanup.sh --dry-run   # preview without modifying anything

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

BUILD_DIR="${PROJECT_ROOT}/dist"
RELEASE_DIR="${PROJECT_ROOT}/release"
NOTES_FILE="${PROJECT_ROOT}/release-notes/RELEASE_NOTES.md"
CHANGELOG="${PROJECT_ROOT}/CHANGELOG.md"

DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=true
fi

log_info()    { echo -e "${BLUE}[INFO]${NC} $*"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_dry()     { echo -e "${YELLOW}[DRY-RUN]${NC} $*"; }

remove_dir() {
    local target="$1"
    if [ ! -d "${target}" ]; then
        log_warn "${target} does not exist, skipping"
        return
    fi
    if "${DRY_RUN}"; then
        log_dry "would remove: ${target}/"
    else
        rm -rf "${target}"
        log_success "Removed ${target}/"
    fi
}

# Prepend release-notes/RELEASE_NOTES.md into CHANGELOG.md after the
# file header (everything before the first "## [" version entry).
prepend_changelog() {
    if [ ! -f "${NOTES_FILE}" ]; then
        log_warn "${NOTES_FILE} not found — skipping changelog update"
        return
    fi
    if [ ! -f "${CHANGELOG}" ]; then
        log_warn "${CHANGELOG} not found — skipping changelog update"
        return
    fi

    # Find the line number of the first "## [" version heading
    local insert_line
    insert_line=$(grep -n "^## \[" "${CHANGELOG}" | head -1 | cut -d: -f1)

    if [ -z "${insert_line}" ]; then
        log_warn "No existing version entry found in ${CHANGELOG} — appending at end"
        insert_line=$(wc -l < "${CHANGELOG}")
        insert_line=$((insert_line + 1))
    fi

    if "${DRY_RUN}"; then
        log_dry "would prepend ${NOTES_FILE} into ${CHANGELOG} before line ${insert_line}"
        return
    fi

    # Build the new CHANGELOG: header block + blank line + notes + blank line + existing entries
    local header_lines=$((insert_line - 1))
    local tmp
    tmp=$(mktemp)

    head -n "${header_lines}" "${CHANGELOG}"  >  "${tmp}"
    echo ""                                   >> "${tmp}"
    cat "${NOTES_FILE}"                       >> "${tmp}"
    echo ""                                   >> "${tmp}"
    tail -n +"${insert_line}" "${CHANGELOG}"  >> "${tmp}"

    mv "${tmp}" "${CHANGELOG}"
    log_success "Prepended release notes into ${CHANGELOG}"
}

main() {
    log_info "Post-release cleanup"
    if "${DRY_RUN}"; then
        log_warn "Dry-run mode — no files will be modified or deleted"
    fi
    echo ""

    prepend_changelog

    remove_dir "${BUILD_DIR}"
    remove_dir "${RELEASE_DIR}"

    echo ""
    if "${DRY_RUN}"; then
        log_info "Dry run complete. Re-run without --dry-run to apply."
    else
        log_success "Cleanup complete. dist/ and release/ removed."
        log_info "release-notes/RELEASE_NOTES.md preserved; CHANGELOG.md updated."
    fi
}

main "$@"

# Made with Bob
