#!/usr/bin/env bash
#
# Build script for jira-mcp
# Builds cross-platform binaries for jira-mcp and jira-cli with version embedding
#
# Usage:
#   ./scripts/build.sh [version]
#
# Example:
#   ./scripts/build.sh v1.8.2
#   ./scripts/build.sh  # Uses git tag or "dev"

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

# Build configuration
BUILD_DIR="${PROJECT_ROOT}/dist"
MODULE="github.ibm.com/jfls/jira-mcp-server"
BINARIES=("jira-mcp" "jira-cli")

# Version information
VERSION="${1:-}"
if [ -z "${VERSION}" ]; then
    if git describe --tags --exact-match 2>/dev/null; then
        VERSION=$(git describe --tags --exact-match)
    else
        VERSION="dev"
    fi
fi

COMMIT=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")
BUILD_DATE=$(date -u '+%Y-%m-%d_%H:%M:%S')

# Build platforms
PLATFORMS=(
    "linux/amd64"
    "darwin/amd64"
    "darwin/arm64"
    "windows/amd64"
)

# ldflags for version embedding — strip leading 'v' so main.go's "v%s" format is correct
LDFLAGS="-s -w -X main.serverVersion=${VERSION#v}"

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

# Clean build directory
clean_build_dir() {
    log_info "Cleaning build directory..."
    rm -rf "${BUILD_DIR}"
    mkdir -p "${BUILD_DIR}"
}

# Build one binary for one platform
build_binary() {
    local binary=$1
    local os=$2
    local arch=$3

    local output_name="${binary}-${VERSION}-${os}-${arch}"
    if [ "${os}" = "windows" ]; then
        output_name="${output_name}.exe"
    fi

    local output_path="${BUILD_DIR}/${output_name}"

    log_info "Building ${binary} for ${os}/${arch}..."

    GOOS="${os}" GOARCH="${arch}" CGO_ENABLED=0 go build \
        -ldflags "${LDFLAGS}" \
        -o "${output_path}" \
        "${PROJECT_ROOT}/cmd/${binary}"

    # Ad-hoc sign darwin binaries so macOS Gatekeeper does not reject them
    # when run outside a user session (e.g. curl|bash install). This does not
    # require an Apple Developer account; it simply satisfies the code-signing
    # requirement that macOS enforces on arm64 (Apple Silicon) binaries.
    if [[ "${os}" == "darwin" ]] && command -v codesign >/dev/null 2>&1; then
        codesign --force --sign - "${output_path}"
        log_info "Ad-hoc signed ${output_name}"
    fi

    local size
    size=$(du -h "${output_path}" | cut -f1)
    log_success "Built ${output_name} (${size})"
}

# Generate checksums
generate_checksums() {
    log_info "Generating checksums..."

    cd "${BUILD_DIR}"

    if command -v shasum >/dev/null 2>&1; then
        shasum -a 256 jira-mcp-* jira-cli-* > checksums.txt
    elif command -v sha256sum >/dev/null 2>&1; then
        sha256sum jira-mcp-* jira-cli-* > checksums.txt
    else
        log_warn "Neither shasum nor sha256sum found, skipping checksums"
        cd "${PROJECT_ROOT}"
        return 0
    fi

    log_success "Generated checksums.txt"
    cd "${PROJECT_ROOT}"
}

# Print build summary
print_summary() {
    log_info "Build Summary:"
    echo "  Version:    ${VERSION}"
    echo "  Commit:     ${COMMIT}"
    echo "  Build Date: ${BUILD_DATE}"
    echo "  Output Dir: ${BUILD_DIR}"
    echo ""
    echo "Built binaries:"
    ls -lh "${BUILD_DIR}" | grep -v "^total" | grep -v "checksums.txt" || true
}

# Main build process
main() {
    log_info "Starting build process..."
    log_info "Version: ${VERSION}"
    log_info "Commit:  ${COMMIT}"
    log_info "Build Date: ${BUILD_DATE}"
    echo ""

    cd "${PROJECT_ROOT}"

    clean_build_dir

    local failed=0
    for platform in "${PLATFORMS[@]}"; do
        local os
        local arch
        os=$(echo "${platform}" | cut -d'/' -f1)
        arch=$(echo "${platform}" | cut -d'/' -f2)
        for binary in "${BINARIES[@]}"; do
            if ! build_binary "${binary}" "${os}" "${arch}"; then
                ((failed++)) || true
            fi
        done
    done

    echo ""

    generate_checksums

    echo ""
    print_summary

    if [ "${failed}" -gt 0 ]; then
        log_error "${failed} build(s) failed"
        exit 1
    fi

    log_success "Build completed successfully!"
}

main "$@"

# Made with Bob
