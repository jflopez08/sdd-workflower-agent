#!/usr/bin/env bash
# ci-release.sh — backward-compat shim; delegates to release.sh
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "${SCRIPT_DIR}/release.sh" "$@"
