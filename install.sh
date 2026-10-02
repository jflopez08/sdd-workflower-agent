#!/usr/bin/env bash
# install.sh — Install or upgrade sdd-workflower-agent skills and agents on macOS and Linux
#
# Usage:
#   # Install latest release (token required for SAML-protected GHE)
#   export GH_TOKEN=$(op read "op://Tools/GHES-PAT/credential")
#   curl -fsSL -H "Authorization: token $GH_TOKEN" \
#     https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.sh | bash
#
#   # Install a specific version
#   VERSION=v1.20.0 bash install.sh
#
# Environment variables (export before piping to bash):
#   GH_TOKEN     — personal access token for SAML-protected GHE (required)
#   VERSION      — override the release to install (default: latest)
#   SKILLS_DIR   — override skills install directory (default: ~/.bob/skills)
#   AGENTS_DIR   — override agents install directory (default: ~/.bob/agents)
#   GH_HOST      — GitHub host (default: github.ibm.com)
#   REPO         — repository path (default: jfls/sdd-workflower-agent)

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration (overridable via environment)
# ---------------------------------------------------------------------------
GH_HOST="${GH_HOST:-github.ibm.com}"
REPO="${REPO:-jfls/sdd-workflower-agent}"
SKILLS_DIR="${SKILLS_DIR:-${HOME}/.bob/skills}"
AGENTS_DIR="${AGENTS_DIR:-${HOME}/.bob/agents}"
RULES_DIR="${RULES_DIR:-${HOME}/.bob/rules-sdd-workflower}"
VERSION="${VERSION:-}"
GH_TOKEN="${GH_TOKEN:-}"

# ---------------------------------------------------------------------------
# Skills to install (authoritative list from constitution §7.5)
# ---------------------------------------------------------------------------
SKILL_DIRS=(
    "git-workflows"
    "go-qa"
    "python-qa"
    "quick-commit"
    "release-prepare"
    "release-publish"
    "sdd-rotate-phase"
    "rust-qa"
    "sdd-docs"
    "sdd-populate-tasks"
    "sdd-plan-next-phase"
    "sdd-validate"
    "sdd-status"
    "task-commit"
    "task-implement"
    "task-merge"
    "task-verify"
)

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
# Resolve the version to install (latest if not specified)
# ---------------------------------------------------------------------------
resolve_version() {
    if [ -n "${VERSION}" ]; then
        # Normalise: ensure the tag has a leading v
        [[ "${VERSION}" == v* ]] || VERSION="v${VERSION}"
        log_info "Using specified version: ${VERSION}"
        return
    fi

    log_info "Fetching latest release from ${GH_HOST}..."

    local api_url="https://${GH_HOST}/api/v3/repos/${REPO}/releases/latest"
    # Fall back to public GitHub API endpoint format for github.com
    if [ "${GH_HOST}" = "github.com" ]; then
        api_url="https://api.${GH_HOST}/repos/${REPO}/releases/latest"
    fi

    local auth_args=()
    [ -n "${GH_TOKEN}" ] && auth_args=(-H "Authorization: token ${GH_TOKEN}")

    local tag=""
    if command -v python3 >/dev/null 2>&1; then
        tag=$(curl -fsSL "${auth_args[@]}" "${api_url}" 2>/dev/null \
            | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tag_name',''))" \
            2>/dev/null || true)
    else
        tag=$(curl -fsSL "${auth_args[@]}" "${api_url}" 2>/dev/null \
            | grep '"tag_name"' | head -1 \
            | sed 's/.*"tag_name": *"//;s/".*//' || true)
    fi

    if [ -z "${tag}" ]; then
        log_error "Could not determine latest release version."
        log_error "Check your network access to ${GH_HOST} or set VERSION explicitly."
        exit 1
    fi

    VERSION="${tag}"
    log_info "Latest release: ${VERSION}"
}

# ---------------------------------------------------------------------------
# Clone or download the repository at the requested tag into a temp directory
# ---------------------------------------------------------------------------
clone_repo() {
    _INSTALL_TMP_DIR=$(mktemp -d)
    trap 'rm -rf "${_INSTALL_TMP_DIR:-}"' EXIT

    local auth_args=()
    [ -n "${GH_TOKEN}" ] && auth_args=(-H "Authorization: token ${GH_TOKEN}")

    # Embed token in clone URL if provided (avoids interactive prompt)
    local clone_url="https://${GH_HOST}/${REPO}.git"
    if [ -n "${GH_TOKEN}" ]; then
        clone_url="https://x-token:${GH_TOKEN}@${GH_HOST}/${REPO}.git"
    fi

    if command -v git >/dev/null 2>&1; then
        log_info "Cloning ${REPO} at ${VERSION}..."
        if git clone --quiet --depth 1 --branch "${VERSION}" "${clone_url}" "${_INSTALL_TMP_DIR}/repo" 2>/dev/null; then
            REPO_DIR="${_INSTALL_TMP_DIR}/repo"
            log_success "Cloned successfully."
            return
        fi
        log_warn "git clone failed — falling back to tarball download."
    else
        log_warn "git not found in PATH — using tarball download."
    fi

    # Fallback: download source tarball from GitHub
    local tarball_url="https://${GH_HOST}/${REPO}/archive/refs/tags/${VERSION}.tar.gz"
    if [ "${GH_HOST}" != "github.com" ]; then
        tarball_url="https://${GH_HOST}/${REPO}/archive/${VERSION}.tar.gz"
    fi

    log_info "Downloading source tarball from ${tarball_url}..."
    if ! curl -fsSL "${auth_args[@]}" "${tarball_url}" | tar xz -C "${_INSTALL_TMP_DIR}" 2>/dev/null; then
        log_error "Failed to download source tarball."
        log_error "Check your network access and that ${VERSION} exists as a release."
        [ -z "${GH_TOKEN}" ] && log_error "This host may require authentication — try setting GH_TOKEN."
        exit 2
    fi

    # GitHub tarballs extract to <repo>-<version-without-v>/
    local extracted
    extracted=$(find "${_INSTALL_TMP_DIR}" -maxdepth 1 -type d ! -path "${_INSTALL_TMP_DIR}" | head -1)
    if [ -z "${extracted}" ] || [ ! -d "${extracted}" ]; then
        log_error "Could not locate extracted repository directory."
        exit 2
    fi

    REPO_DIR="${extracted}"
    log_success "Downloaded and extracted tarball."
}

# ---------------------------------------------------------------------------
# Check if ~/.bob/ exists; warn if not (DEC-009)
# ---------------------------------------------------------------------------
check_bob_installation() {
    if [ ! -d "${HOME}/.bob" ]; then
        log_warn "~/.bob/ does not exist — Bob AI may not be installed."
        log_warn "Skills and agents will be installed and available once Bob is set up."
    fi
}

# ---------------------------------------------------------------------------
# Install all skill directories
# ---------------------------------------------------------------------------
install_skills() {
    log_info "Installing skills to ${SKILLS_DIR}..."
    mkdir -p "${SKILLS_DIR}"

    local installed=0
    local skipped=0

    for skill in "${SKILL_DIRS[@]}"; do
        local src="${REPO_DIR}/skills/${skill}"
        local dst="${SKILLS_DIR}/${skill}"

        if [ ! -d "${src}" ]; then
            log_warn "  Skill directory not found in release: ${skill} (skipped)"
            ((skipped++)) || true
            continue
        fi

        # Remove destination and copy fresh (idempotent overwrite)
        rm -rf "${dst}"
        cp -r "${src}" "${dst}"
        log_info "  Installed: ${skill} → ${dst}"
        ((installed++)) || true
    done

    log_success "Skills installed: ${installed} installed, ${skipped} skipped."
}

# ---------------------------------------------------------------------------
# Install agent persona files
# ---------------------------------------------------------------------------
install_agents() {
    local agents_src="${REPO_DIR}/agent_personas"

    if [ ! -d "${agents_src}" ]; then
        log_info "No agent_personas/ directory found in release — skipping agent install."
        return
    fi

    local agent_files=()
    while IFS= read -r -d '' f; do
        agent_files+=("${f}")
    done < <(find "${agents_src}" -maxdepth 1 -type f -print0 2>/dev/null || true)

    if [ "${#agent_files[@]}" -eq 0 ]; then
        log_info "agent_personas/ directory is empty — no agents to install."
        return
    fi

    log_info "Installing ${#agent_files[@]} agent file(s) to ${AGENTS_DIR}..."
    mkdir -p "${AGENTS_DIR}"

    for agent_file in "${agent_files[@]}"; do
        local fname
        fname=$(basename "${agent_file}")
        cp "${agent_file}" "${AGENTS_DIR}/${fname}"
        log_info "  Installed agent: ${fname} → ${AGENTS_DIR}/${fname}"
    done

    log_success "Agents installed: ${#agent_files[@]} file(s)."
}

# ---------------------------------------------------------------------------
# Install rule files to ~/.bob/rules-sdd-workflower/
# ---------------------------------------------------------------------------
install_rules() {
    local rules_src="${REPO_DIR}/rules"

    if [ ! -d "${rules_src}" ]; then
        log_info "No rules/ directory found in release — skipping rules install."
        return
    fi

    local rule_files=()
    while IFS= read -r -d '' f; do
        rule_files+=("${f}")
    done < <(find "${rules_src}" -maxdepth 1 -type f -name "*.md" -print0 2>/dev/null || true)

    if [ "${#rule_files[@]}" -eq 0 ]; then
        log_info "rules/ directory is empty — no rules to install."
        return
    fi

    log_info "Installing ${#rule_files[@]} rule file(s) to ${RULES_DIR}..."
    mkdir -p "${RULES_DIR}"

    for rule_file in "${rule_files[@]}"; do
        local fname
        fname=$(basename "${rule_file}")
        cp "${rule_file}" "${RULES_DIR}/${fname}"
        log_info "  Installed rule: ${fname} → ${RULES_DIR}/${fname}"
    done

    log_success "Rules installed: ${#rule_files[@]} file(s)."
}

# ---------------------------------------------------------------------------
# Print installation summary
# ---------------------------------------------------------------------------
print_summary() {
    echo ""
    log_success "Installation complete!"
    echo ""
    echo "  Version:    ${VERSION}"
    echo "  Skills dir: ${SKILLS_DIR}"
    echo "  Agents dir: ${AGENTS_DIR}"
    echo "  Rules dir:  ${RULES_DIR}"
    echo ""
    echo "Installed skills:"
    for skill in "${SKILL_DIRS[@]}"; do
        if [ -d "${SKILLS_DIR}/${skill}" ]; then
            printf "  ✓ %s\n" "${skill}"
        fi
    done
    echo ""
    log_info "Documentation: https://${GH_HOST}/${REPO}"
    echo ""
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
main() {
    echo ""
    log_info "sdd-workflower agent for Bob — installer"
    echo ""

    resolve_version
    clone_repo
    check_bob_installation
    install_skills
    install_agents
    install_rules
    print_summary
}

main "$@"
