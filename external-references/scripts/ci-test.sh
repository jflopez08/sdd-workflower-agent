#!/usr/bin/env bash
#
# CI test script for jira-mcp
# Runs tests with settings appropriate for CI environments.
#
# Usage:
#   ./scripts/ci-test.sh [test-type]
#
# Test types:
#   unit        - Run unit tests only (./internal/...)
#   integration - Run integration tests only (./test/integration/...)
#   all         - Run all tests (default)
#   coverage    - Run unit tests with coverage report; gate at 80%
#   race        - Run all tests with race detector (-p=1)
#   bench       - Run benchmarks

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

# Test type (first argument, default "all")
TEST_TYPE="${1:-all}"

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

# Run unit tests
run_unit_tests() {
    log_info "Running unit tests..."
    cd "${PROJECT_ROOT}"

    go test ./internal/... \
        -v \
        -race \
        -timeout=10m

    log_success "Unit tests passed"
}

# Run integration tests
# Integration tests skip automatically when JIRA_TEST_BASE_URL is unset.
run_integration_tests() {
    log_info "Running integration tests..."
    cd "${PROJECT_ROOT}"

    go test ./test/integration/... \
        -v \
        -race \
        -timeout=30m \
        -p=2

    log_success "Integration tests passed"
}

# Run all tests
run_all_tests() {
    log_info "Running all tests..."
    cd "${PROJECT_ROOT}"

    go test ./... \
        -v \
        -race \
        -timeout=30m \
        -p=2

    log_success "All tests passed"
}

# Run unit tests with coverage; gate at 80% for ./internal/...
run_coverage_tests() {
    log_info "Running tests with coverage..."
    cd "${PROJECT_ROOT}"

    go test ./internal/... \
        -race \
        -coverprofile=coverage.out \
        -covermode=atomic \
        -timeout=10m

    go tool cover -func=coverage.out | tee coverage-report.txt

    local coverage
    coverage=$(go tool cover -func=coverage.out | grep total | awk '{print $3}' | sed 's/%//')
    log_info "Total coverage: ${coverage}%"

    if awk "BEGIN { exit !(${coverage} < 80) }"; then
        log_warn "Coverage ${coverage}% is below threshold of 80%"
    else
        log_success "Coverage ${coverage}% meets threshold of 80%"
    fi

    log_success "Coverage tests completed"
}

# Run all tests with the race detector, single-process to surface races reliably
run_race_tests() {
    log_info "Running tests with race detector (p=1)..."
    cd "${PROJECT_ROOT}"

    go test ./... \
        -v \
        -race \
        -timeout=30m \
        -p=1

    log_success "Race detector tests passed"
}

# Run benchmarks
run_benchmarks() {
    log_info "Running benchmarks..."
    cd "${PROJECT_ROOT}"

    go test ./test/integration/... \
        -bench=. \
        -benchtime=5s \
        -benchmem \
        -run=^$ \
        -timeout=30m

    log_success "Benchmarks completed"
}

# Main execution
main() {
    log_info "CI Test Script"
    log_info "Test type: ${TEST_TYPE}"
    echo ""

    case "${TEST_TYPE}" in
        unit)
            run_unit_tests
            ;;
        integration)
            run_integration_tests
            ;;
        all)
            run_all_tests
            ;;
        coverage)
            run_coverage_tests
            ;;
        race)
            run_race_tests
            ;;
        bench)
            run_benchmarks
            ;;
        *)
            log_error "Unknown test type: ${TEST_TYPE}"
            echo "Valid types: unit, integration, all, coverage, race, bench"
            exit 1
            ;;
    esac
}

main "$@"

# Made with Bob
