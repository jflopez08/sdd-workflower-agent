#!/usr/bin/env bash
#
# Release packaging script for jira-mcp
# Creates release archives from dist/ binaries and generates a release manifest
#
# Usage:
#   ./scripts/release.sh [version]
#
# Run ./scripts/build.sh first to produce the binaries in dist/.
#
# Example:
#   ./scripts/release.sh v1.8.2
#   ./scripts/release.sh  # Uses git tag or "dev"

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# Configuration
BUILD_DIR="${PROJECT_ROOT}/dist"
RELEASE_DIR="${PROJECT_ROOT}/release"

# Version information
VERSION="${1:-}"
if [ -z "${VERSION}" ]; then
    if git describe --tags --exact-match 2>/dev/null; then
        VERSION=$(git describe --tags --exact-match)
    else
        VERSION="dev"
    fi
fi

# Functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $*"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $*"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $*"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $*"
}

# Ensure binaries exist in dist/
check_build_dir() {
    if [ ! -d "${BUILD_DIR}" ]; then
        log_error "Build directory not found: ${BUILD_DIR}"
        log_info "Run ./scripts/build.sh first"
        exit 1
    fi

    local binary_count
    binary_count=$(find "${BUILD_DIR}" -maxdepth 1 -type f ! -name "*.txt" ! -name "*.sha256" | wc -l | tr -d ' ')
    if [ "${binary_count}" -eq 0 ]; then
        log_error "No binaries found in ${BUILD_DIR}"
        log_info "Run ./scripts/build.sh first"
        exit 1
    fi
}

# Clean only generated artifacts from release/ — preserves RELEASE_NOTES.md
# and any other human-authored files that live in the same directory.
clean_release_dir() {
    log_info "Cleaning release directory (archives and checksums only)..."
    mkdir -p "${RELEASE_DIR}"
    rm -f "${RELEASE_DIR}"/*.tar.gz \
          "${RELEASE_DIR}"/*.zip \
          "${RELEASE_DIR}"/SHA256SUMS.txt \
          "${RELEASE_DIR}"/BUILD_CHECKSUMS.txt \
          "${RELEASE_DIR}"/MANIFEST.txt
}

# Create a release archive for one binary.
# Windows targets produce a .zip (required by install.ps1); all others produce .tar.gz.
create_archive() {
    local binary_path=$1
    local binary_name
    binary_name=$(basename "${binary_path}")

    # Determine the tool name from the binary (jira-mcp or jira-cli)
    local tool_name
    tool_name=$(echo "${binary_name}" | grep -oE '^jira-(mcp|cli)')

    # Strip "{tool_name}-{version}-" prefix to get os-arch[.exe]
    # Input format: {tool_name}-{version}-{os}-{arch}[.exe]
    local suffix
    suffix=$(echo "${binary_name}" | sed -E "s/^${tool_name}-${VERSION}-//")
    local os
    os=$(echo "${suffix}" | cut -d'-' -f1)
    local arch
    arch=$(echo "${suffix}" | cut -d'-' -f2 | sed 's/\.exe$//')

    local archive_name="${tool_name}-${VERSION}-${os}-${arch}"

    log_info "Creating archive for ${tool_name} ${os}/${arch}..."

    local temp_dir
    temp_dir=$(mktemp -d)
    local package_dir="${temp_dir}/${tool_name}"
    mkdir -p "${package_dir}"

    # Copy binary with both its versioned name and a plain name so install scripts
    # can locate it regardless of naming convention.
    cp "${binary_path}" "${package_dir}/"
    local plain_name="${tool_name}"
    [ "${os}" = "windows" ] && plain_name="${tool_name}.exe"
    cp "${binary_path}" "${package_dir}/${plain_name}"
    [ -f "${PROJECT_ROOT}/README.md" ]          && cp "${PROJECT_ROOT}/README.md" "${package_dir}/"
    [ -f "${PROJECT_ROOT}/LICENSE" ]             && cp "${PROJECT_ROOT}/LICENSE" "${package_dir}/"
    [ -f "${PROJECT_ROOT}/config.example.yaml" ] && cp "${PROJECT_ROOT}/config.example.yaml" "${package_dir}/"

    local archive_path
    if [ "${os}" = "windows" ]; then
        # install.ps1 expects a .zip archive
        archive_path="${RELEASE_DIR}/${archive_name}.zip"
        (cd "${temp_dir}" && zip -r "${archive_path}" "${tool_name}") 2>/dev/null
    else
        archive_path="${RELEASE_DIR}/${archive_name}.tar.gz"
        COPYFILE_DISABLE=1 COPY_EXTENDED_ATTRIBUTES=DISABLE tar --no-xattrs -czf "${archive_path}" -C "${temp_dir}" "${tool_name}" 2>/dev/null || \
        COPYFILE_DISABLE=1 tar -czf "${archive_path}" -C "${temp_dir}" "${tool_name}"
    fi
    rm -rf "${temp_dir}"

    if [ -f "${archive_path}" ]; then
        local size
        size=$(du -h "${archive_path}" | cut -f1)
        log_success "Created $(basename "${archive_path}") (${size})"
        return 0
    else
        log_error "Failed to create archive for ${tool_name} ${os}/${arch}"
        return 1
    fi
}

# Generate SHA256SUMS.txt for all release archives (.tar.gz and .zip)
generate_release_checksums() {
    log_info "Generating release checksums..."

    cd "${RELEASE_DIR}"

    # Collect all archive files (tar.gz and zip)
    local archives=()
    for f in *.tar.gz *.zip; do
        [ -f "${f}" ] && archives+=("${f}")
    done

    if [ ${#archives[@]} -eq 0 ]; then
        log_warn "No archives found to checksum"
        cd "${PROJECT_ROOT}"
        return 0
    fi

    if command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "${archives[@]}" > SHA256SUMS.txt
    elif command -v sha256sum >/dev/null 2>&1; then
        sha256sum "${archives[@]}" > SHA256SUMS.txt
    else
        log_warn "Neither shasum nor sha256sum found, skipping checksums"
        cd "${PROJECT_ROOT}"
        return 0
    fi

    log_success "Generated SHA256SUMS.txt"
    cd "${PROJECT_ROOT}"
}

# Copy build-level checksums into release/
copy_build_checksums() {
    if [ -f "${BUILD_DIR}/checksums.txt" ]; then
        log_info "Copying build checksums..."
        cp "${BUILD_DIR}/checksums.txt" "${RELEASE_DIR}/BUILD_CHECKSUMS.txt"
        log_success "Copied BUILD_CHECKSUMS.txt"
    fi
}

# Generate MANIFEST.txt
generate_manifest() {
    log_info "Generating release manifest..."

    local manifest_path="${RELEASE_DIR}/MANIFEST.txt"

    cat > "${manifest_path}" << EOF
Jira MCP Server
Release: ${VERSION}
Build Date: $(date -u '+%Y-%m-%d %H:%M:%S UTC')
Commit: $(git rev-parse --short HEAD 2>/dev/null || echo "unknown")

Archives:
EOF

    cd "${RELEASE_DIR}"
    for archive in *.tar.gz *.zip; do
        if [ -f "${archive}" ]; then
            local size
            size=$(du -h "${archive}" | cut -f1)
            local checksum=""
            if command -v shasum >/dev/null 2>&1; then
                checksum=$(shasum -a 256 "${archive}" | cut -d' ' -f1)
            elif command -v sha256sum >/dev/null 2>&1; then
                checksum=$(sha256sum "${archive}" | cut -d' ' -f1)
            fi
            echo "  ${archive} (${size})" >> "${manifest_path}"
            if [ -n "${checksum}" ]; then
                echo "    SHA256: ${checksum}" >> "${manifest_path}"
            fi
        fi
    done
    cd "${PROJECT_ROOT}"

    log_success "Generated MANIFEST.txt"
}

# Print release summary
print_summary() {
    log_info "Release Summary:"
    echo "  Version:     ${VERSION}"
    echo "  Release Dir: ${RELEASE_DIR}"
    echo ""
    echo "Release artifacts:"
    ls -lh "${RELEASE_DIR}" | grep -v "^total" || true
    echo ""
    log_info "Release manifest:"
    cat "${RELEASE_DIR}/MANIFEST.txt"
    echo ""
    log_info "To create a GitHub release, run:"
    echo "  git tag -a ${VERSION} -m \"Release ${VERSION}\""
    echo "  git push origin ${VERSION}"
    echo "  GH_HOST=github.ibm.com gh release create ${VERSION} \\"
    echo "    --title \"Release ${VERSION}\" \\"
    echo "    --notes-file release-notes/RELEASE_NOTES.md \\"
    echo "    release/*.tar.gz release/*.zip release/SHA256SUMS.txt"
    echo ""
    log_info "After publishing, run ./scripts/cleanup.sh to remove build artifacts:"
    echo "  ./scripts/cleanup.sh"
}

# Main release process
main() {
    log_info "Starting release packaging..."
    log_info "Version: ${VERSION}"
    echo ""

    cd "${PROJECT_ROOT}"

    check_build_dir
    clean_release_dir

    local failed=0
    for binary in "${BUILD_DIR}"/jira-*; do
        if [ -f "${binary}" ] && [[ "${binary}" != *.txt ]] && [[ "${binary}" != *.sha256 ]]; then
            if ! create_archive "${binary}"; then
                ((failed++)) || true
            fi
        fi
    done

    echo ""

    generate_release_checksums
    copy_build_checksums
    generate_manifest

    echo ""
    print_summary

    if [ "${failed}" -gt 0 ]; then
        log_error "${failed} archive(s) failed to create"
        exit 1
    fi

    log_success "Release packaging completed successfully!"
    log_info "Release artifacts are in: ${RELEASE_DIR}"
}

main "$@"

# Made with Bob
