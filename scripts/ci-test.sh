#!/usr/bin/env bash
#
# ci-test.sh — CI test runner for the sdd-workflower-agent skill repository
#
# Exercises all automated checks available in the repository:
#   - SKILL.md metadata validation (via ci-validate.sh)
#   - Shell script syntax checking (via bash -n)
#
# Usage:
#   ./scripts/ci-test.sh [test-type]
#
# Test types:
#   validate — run ci-validate.sh metadata checks only
#   syntax   — run bash -n on every .sh file under scripts/
#   all      — run validate then syntax (default)
#
# Exit codes:
#   0   All selected checks pass
#   1   One or more checks fail

set -euo pipefail

# ─── Directories ─────────────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# ─── Test type ───────────────────────────────────────────────────────────────
TEST_TYPE="${1:-all}"

# ─── Colours ─────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# ─── Helpers ─────────────────────────────────────────────────────────────────
log_info()    { echo -e "${BLUE}[INFO]${NC}    $*"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC}    $*"; }
log_error()   { echo -e "${RED}[ERROR]${NC}   $*" >&2; }

# ─── Validate ────────────────────────────────────────────────────────────────
run_validate() {
    log_info "Running SKILL.md metadata validation..."
    echo ""

    if "${SCRIPT_DIR}/ci-validate.sh"; then
        log_success "Metadata validation passed."
    else
        log_error "Metadata validation failed."
        exit 1
    fi
}

# ─── Syntax ──────────────────────────────────────────────────────────────────
run_syntax() {
    log_info "Running shell script syntax checks..."
    echo ""

    local failed=0

    for f in "${SCRIPT_DIR}"/*.sh; do
        set +e
        bash -n "${f}" 2>/dev/null
        local rc=$?
        set -e

        if [ "${rc}" -eq 0 ]; then
            echo -e "${GREEN}OK:   ${f#"${PROJECT_ROOT}/"}${NC}"
        else
            echo -e "${RED}FAIL: ${f#"${PROJECT_ROOT}/"}${NC}"
            ((failed++)) || true
        fi
    done

    echo ""

    if [ "${failed}" -gt 0 ]; then
        log_error "${failed} script(s) failed syntax check."
        exit 1
    fi

    log_success "All scripts passed syntax check."
}

# ─── Main ────────────────────────────────────────────────────────────────────
main() {
    log_info "ci-test.sh — sdd-workflower-agent CI test runner"
    log_info "Test type: ${TEST_TYPE}"
    echo ""

    case "${TEST_TYPE}" in
        validate)
            run_validate
            ;;
        syntax)
            run_syntax
            ;;
        all)
            run_validate
            echo ""
            run_syntax
            ;;
        *)
            log_error "Unknown test type: ${TEST_TYPE}"
            echo "Valid types: validate, syntax, all" >&2
            exit 1
            ;;
    esac
}

main "$@"

# Made with Bob
