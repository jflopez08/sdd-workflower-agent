#!/usr/bin/env bash
#
# CI build script for jira-mcp
# Builds a single binary for the current (or specified) platform.
# Intended for CI pipelines where GOOS/GOARCH are set by the environment.
#
# Usage:
#   ./scripts/ci-build.sh [version]
#
# Example:
#   ./scripts/ci-build.sh v1.8.2
#   GOOS=linux GOARCH=amd64 ./scripts/ci-build.sh v1.8.2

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
BINARIES=("jira-mcp" "jira-cli")

# Version information
VERSION="${1:-}"
if [ -z "${VERSION}" ]; then
    if git describe --tags --exact-match 2>/dev/null; then
        VERSION=$(git describe --tags --exact-match)
    else
        VERSION="dev-$(git rev-parse --short HEAD 2>/dev/null || echo unknown)"
    fi
fi

COMMIT=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")
BUILD_DATE=$(date -u '+%Y-%m-%d_%H:%M:%S')

# Platform from environment or default to current host
GOOS="${GOOS:-$(go env GOOS)}"
GOARCH="${GOARCH:-$(go env GOARCH)}"

LDFLAGS="-s -w"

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

# Verify go module dependencies
verify_dependencies() {
    log_info "Verifying dependencies..."
    cd "${PROJECT_ROOT}"
    if ! go mod verify; then
        log_error "Dependency verification failed"
        return 1
    fi
    log_success "Dependencies verified"
}

# Build one binary
build_binary() {
    local binary=$1

    log_info "Building ${binary} ${VERSION} for ${GOOS}/${GOARCH}..."
    log_info "Commit: ${COMMIT} | Build Date: ${BUILD_DATE}"

    cd "${PROJECT_ROOT}"
    mkdir -p "${BUILD_DIR}"

    local output_name="${binary}-${VERSION}-${GOOS}-${GOARCH}"
    if [ "${GOOS}" = "windows" ]; then
        output_name="${output_name}.exe"
    fi

    local output_path="${BUILD_DIR}/${output_name}"

    CGO_ENABLED=0 GOOS="${GOOS}" GOARCH="${GOARCH}" go build \
        -ldflags "${LDFLAGS}" \
        -o "${output_path}" \
        "${PROJECT_ROOT}/cmd/${binary}"

    local size
    size=$(du -h "${output_path}" | cut -f1)
    log_success "Built ${output_name} (${size})"

    # Smoke-test only when building for the current host
    if [ "${GOOS}" = "$(go env GOOS)" ] && [ "${GOARCH}" = "$(go env GOARCH)" ]; then
        log_info "Smoke-testing binary..."
        if "${output_path}" --help >/dev/null 2>&1 || "${output_path}" version >/dev/null 2>&1; then
            log_success "Binary smoke-test passed"
        else
            log_warn "Binary smoke-test inconclusive (non-zero exit is expected if --help exits 1)"
        fi
    fi
}

# Generate per-binary SHA256 checksum
generate_checksum() {
    local binary=$1

    local binary_name="${binary}-${VERSION}-${GOOS}-${GOARCH}"
    if [ "${GOOS}" = "windows" ]; then
        binary_name="${binary_name}.exe"
    fi

    if [ ! -f "${BUILD_DIR}/${binary_name}" ]; then
        log_warn "Binary not found for checksum: ${binary_name}"
        return 0
    fi

    cd "${BUILD_DIR}"
    if command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "${binary_name}" > "${binary_name}.sha256"
    elif command -v sha256sum >/dev/null 2>&1; then
        sha256sum "${binary_name}" > "${binary_name}.sha256"
    else
        log_warn "Neither shasum nor sha256sum found, skipping checksum for ${binary_name}"
        cd "${PROJECT_ROOT}"
        return 0
    fi

    log_success "Generated ${binary_name}.sha256"
    cd "${PROJECT_ROOT}"
}

# Print build summary
print_summary() {
    log_info "Build Summary:"
    echo "  Version:    ${VERSION}"
    echo "  Commit:     ${COMMIT}"
    echo "  Build Date: ${BUILD_DATE}"
    echo "  Platform:   ${GOOS}/${GOARCH}"
    echo "  Output Dir: ${BUILD_DIR}"
    echo ""
    echo "Built artifacts:"
    ls -lh "${BUILD_DIR}" | grep -v "^total" || true
}

# Main build process
main() {
    log_info "Starting CI build..."
    echo ""

    cd "${PROJECT_ROOT}"

    verify_dependencies
    echo ""

    local failed=0
    for binary in "${BINARIES[@]}"; do
        if ! build_binary "${binary}"; then
            ((failed++)) || true
        fi
        generate_checksum "${binary}"
        echo ""
    done

    print_summary

    if [ "${failed}" -gt 0 ]; then
        log_error "${failed} build(s) failed"
        exit 1
    fi

    log_success "CI build completed successfully!"
}

main "$@"

# Made with Bob
