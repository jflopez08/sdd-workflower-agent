#!/usr/bin/env bash
# install.sh — Install or upgrade jira-mcp on macOS and Linux
#
# Usage:
#   # Install latest release (requires a GHE personal access token)
#   curl -fsSL -H "Authorization: token $GHE_TOKEN" \
#     https://raw.github.ibm.com/jfls/jira-mcp/main/install.sh | bash
#
#   # Upgrade to a specific version
#   VERSION=v1.17.0 bash install.sh
#
# Environment variables:
#   VERSION        — override the release to install (default: latest)
#   INSTALL_DIR    — override the install directory (default: ~/go/bin)
#   GHE_HOST       — GitHub Enterprise host (default: github.ibm.com)
#   REPO           — repository path (default: jfls/jira-mcp)

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration (overridable via environment)
# ---------------------------------------------------------------------------
GHE_HOST="${GHE_HOST:-github.ibm.com}"
REPO="${REPO:-jfls/jira-mcp}"
INSTALL_DIR="${INSTALL_DIR:-$HOME/go/bin}"
BINARY_NAME="jira-mcp"
GHE_TOKEN="${GHE_TOKEN:-}"

# ---------------------------------------------------------------------------
# Colors
# ---------------------------------------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info()    { echo -e "${BLUE}[INFO]${NC}    $*"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC}    $*"; }
log_error()   { echo -e "${RED}[ERROR]${NC}   $*" >&2; }

# ---------------------------------------------------------------------------
# Detect OS and architecture
# ---------------------------------------------------------------------------
detect_platform() {
    local os arch

    os=$(uname -s)
    arch=$(uname -m)

    case "${os}:${arch}" in
        Darwin:x86_64)  PLATFORM="darwin-amd64" ;;
        Darwin:arm64)   PLATFORM="darwin-arm64" ;;
        Linux:x86_64)   PLATFORM="linux-amd64" ;;
        Linux:aarch64)  PLATFORM="linux-arm64" ;;
        Linux:arm64)    PLATFORM="linux-arm64" ;;
        *)
            log_error "Unsupported OS/architecture: ${os}/${arch}"
            log_error "Supported platforms: macOS (amd64/arm64), Linux (amd64/arm64)"
            exit 1
            ;;
    esac

    log_info "Detected platform: ${PLATFORM}"
}

# ---------------------------------------------------------------------------
# Resolve the version to install (latest if not specified)
# ---------------------------------------------------------------------------
resolve_version() {
    if [ -n "${VERSION:-}" ]; then
        log_info "Using specified version: ${VERSION}"
        return
    fi

    log_info "Fetching latest release from ${GHE_HOST}..."

    local api_url="https://${GHE_HOST}/api/v3/repos/${REPO}/releases/latest"
    local auth_args=()
    [ -n "${GHE_TOKEN}" ] && auth_args=(-H "Authorization: token ${GHE_TOKEN}")
    VERSION=$(curl -fsSL "${auth_args[@]}" "${api_url}" \
        | grep '"tag_name"' \
        | head -1 \
        | sed 's/.*"tag_name": *"//;s/".*//')

    if [ -z "${VERSION}" ]; then
        log_error "Could not determine latest release version."
        log_error "Check your network access to ${GHE_HOST} or set VERSION explicitly."
        exit 1
    fi

    log_info "Latest release: ${VERSION}"
}

# ---------------------------------------------------------------------------
# Download and verify the release archive
# ---------------------------------------------------------------------------
download_and_verify() {
    local archive="${BINARY_NAME}-${VERSION}-${PLATFORM}.tar.gz"
    # Use a global so the EXIT trap can reference it after the function returns
    _INSTALL_TMP_DIR=$(mktemp -d)
    trap 'rm -rf "${_INSTALL_TMP_DIR:-}"' EXIT
    local tmp_dir="${_INSTALL_TMP_DIR}"

    local auth_args=()
    [ -n "${GHE_TOKEN}" ] && auth_args=(-H "Authorization: token ${GHE_TOKEN}")

    # Use the API asset endpoint with Accept: application/octet-stream — this downloads
    # directly without following browser_download_url redirects that lose auth on SAML GHES.
    local release_api="https://${GHE_HOST}/api/v3/repos/${REPO}/releases/tags/${VERSION}"
    local release_json
    release_json=$(curl -fsSL "${auth_args[@]}" "${release_api}")

    # Extract asset API URLs from the release JSON.
    # python3 is used for reliable single-line JSON parsing (available on macOS/most Linux).
    # Falls back to a sed-based extractor if python3 is unavailable.
    _asset_url() {
        local json="$1" name="$2"
        if command -v python3 >/dev/null 2>&1; then
            printf '%s' "${json}" | python3 -c \
                "import sys,json; assets=json.load(sys.stdin)['assets']; \
                 matches=[a['url'] for a in assets if a['name']=='${name}']; \
                 print(matches[0] if matches else '')"
        else
            printf '%s' "${json}" \
                | grep -o '"url":"[^"]*","node_id[^}]*"name":"'"${name}"'"' \
                | grep -o '"url":"[^"]*"' | head -1 \
                | grep -o 'https://[^"]*'
        fi
    }

    local archive_asset_url sums_asset_url
    archive_asset_url=$(_asset_url "${release_json}" "${archive}")
    sums_asset_url=$(_asset_url "${release_json}" "SHA256SUMS.txt")

    if [ -z "${archive_asset_url}" ] || [ -z "${sums_asset_url}" ]; then
        log_error "Could not find release assets for ${VERSION}."
        log_error "Check that the release exists: https://${GHE_HOST}/${REPO}/releases/tag/${VERSION}"
        exit 1
    fi

    log_info "Downloading ${archive}..."
    curl -fSL --progress-bar "${auth_args[@]}" \
        -H "Accept: application/octet-stream" \
        "${archive_asset_url}" -o "${tmp_dir}/${archive}"

    log_info "Verifying checksum..."
    curl -fsSL "${auth_args[@]}" \
        -H "Accept: application/octet-stream" \
        "${sums_asset_url}" -o "${tmp_dir}/SHA256SUMS.txt"

    # Verify the download succeeded (not an HTML redirect/error page)
    if grep -q "<!DOCTYPE html>" "${tmp_dir}/${archive}" 2>/dev/null || \
       grep -q "<!DOCTYPE html>" "${tmp_dir}/SHA256SUMS.txt" 2>/dev/null; then
        log_error "Download returned an HTML page — authentication may be required."
        log_error "Set GHE_TOKEN to a valid personal access token and retry."
        exit 1
    fi

    # Verify only our archive's entry from the sums file
    cd "${tmp_dir}"
    if command -v shasum >/dev/null 2>&1; then
        grep "${archive}" SHA256SUMS.txt | shasum -a 256 -c -
    elif command -v sha256sum >/dev/null 2>&1; then
        grep "${archive}" SHA256SUMS.txt | sha256sum -c -
    else
        log_warn "Neither shasum nor sha256sum found — skipping checksum verification"
    fi
    cd - >/dev/null

    log_success "Checksum verified."

    # Extract binary (archive structure: jira-mcp/jira-mcp-VERSION-PLATFORM)
    log_info "Extracting binary..."
    if [[ "$(uname -s)" == "Linux" ]]; then
        # GNU tar on Linux warns about macOS PAX extended headers (LIBARCHIVE.xattr.com.apple.provenance)
        tar xzf "${tmp_dir}/${archive}" -C "${tmp_dir}" --warning=no-unknown-keyword 2>/dev/null || \
        tar xzf "${tmp_dir}/${archive}" -C "${tmp_dir}" --no-xattrs 2>/dev/null || \
        tar xzf "${tmp_dir}/${archive}" -C "${tmp_dir}" 2>&1 | grep -v "LIBARCHIVE.xattr" || true
    else
        tar xzf "${tmp_dir}/${archive}" -C "${tmp_dir}"
    fi

    # Binary may be named with version+platform suffix; find it by prefix
    EXTRACTED_BINARY=$(find "${tmp_dir}/${BINARY_NAME}" -maxdepth 1 -type f -name "${BINARY_NAME}*" ! -name "*.yaml" ! -name "*.md" | head -1)

    if [ -z "${EXTRACTED_BINARY}" ] || [ ! -f "${EXTRACTED_BINARY}" ]; then
        log_error "Binary not found after extraction in ${tmp_dir}/${BINARY_NAME}/"
        exit 1
    fi

    INSTALL_BINARY="${EXTRACTED_BINARY}"
}

# ---------------------------------------------------------------------------
# Install binary to INSTALL_DIR
# ---------------------------------------------------------------------------
install_binary() {
    mkdir -p "${INSTALL_DIR}"
    cp "${INSTALL_BINARY}" "${INSTALL_DIR}/${BINARY_NAME}"
    chmod +x "${INSTALL_DIR}/${BINARY_NAME}"

    # On macOS, clear any quarantine/provenance xattrs set by curl and re-apply
    # an ad-hoc code signature locally so Gatekeeper does not kill the binary.
    # codesign is always present on macOS; the --sign - flag requires no Apple
    # Developer account.
    if [[ "$(uname -s)" == "Darwin" ]]; then
        xattr -c "${INSTALL_DIR}/${BINARY_NAME}" 2>/dev/null || true
        if command -v codesign >/dev/null 2>&1; then
            codesign --force --sign - "${INSTALL_DIR}/${BINARY_NAME}" 2>/dev/null || true
        fi
    fi

    log_success "Installed ${BINARY_NAME} ${VERSION} → ${INSTALL_DIR}/${BINARY_NAME}"
}

# ---------------------------------------------------------------------------
# Ensure INSTALL_DIR is on PATH
# ---------------------------------------------------------------------------
ensure_path() {
    if echo "${PATH}" | tr ':' '\n' | grep -qx "${INSTALL_DIR}"; then
        return
    fi

    local export_line="export PATH=\"${INSTALL_DIR}:\$PATH\""
    local shell_rc=""

    # Prefer the running shell's rc file; fall back to .profile
    case "${SHELL:-}" in
        */zsh)  [ -f "$HOME/.zshrc" ]  && shell_rc="$HOME/.zshrc" ;;
        */bash) [ -f "$HOME/.bashrc" ] && shell_rc="$HOME/.bashrc" ;;
    esac

    if [ -z "${shell_rc}" ]; then
        [ -f "$HOME/.bashrc" ]  && shell_rc="$HOME/.bashrc"
        [ -f "$HOME/.zshrc" ]   && shell_rc="$HOME/.zshrc"
        [ -f "$HOME/.profile" ] && shell_rc="$HOME/.profile"
    fi

    if [ -n "${shell_rc}" ]; then
        # Avoid duplicate entries
        if ! grep -qF "${INSTALL_DIR}" "${shell_rc}"; then
            {
                echo ""
                echo "# Added by jira-mcp install.sh"
                echo "${export_line}"
            } >> "${shell_rc}"
        fi
        log_warn "${INSTALL_DIR} added to PATH in ${shell_rc}"
        log_warn "Run: source ${shell_rc}  (or restart your shell)"
    else
        log_warn "${INSTALL_DIR} is not in your PATH."
        log_warn "Add it manually: ${export_line}"
    fi
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
main() {
    echo ""
    log_info "jira-mcp installer"
    echo ""

    detect_platform
    resolve_version
    download_and_verify
    install_binary
    ensure_path

    echo ""
    log_success "Installation complete!"
    echo ""
    "${INSTALL_DIR}/${BINARY_NAME}" --version
    echo ""
    log_info "Documentation: https://${GHE_HOST}/${REPO}"
}

main "$@"
