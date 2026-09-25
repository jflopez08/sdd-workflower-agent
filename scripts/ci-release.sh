#!/usr/bin/env bash
# ci-release.sh — backward-compat shim; delegates to release.sh
# Release pipeline for skills under skills/ directory
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "${SCRIPT_DIR}/release.sh" "$@"
