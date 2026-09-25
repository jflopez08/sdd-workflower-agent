#!/usr/bin/env bash
# validate-changelog.sh — Validate a release notes file against the CHANGELOG format.
#
# Usage:
#   ./scripts/validate-changelog.sh <release-notes-file> [<changelog-file>] [--dry-run]
#
# Arguments:
#   <release-notes-file>   Path to the release notes file to validate (e.g. release-notes/RELEASE_NOTES.md)
#   <changelog-file>       Path to the CHANGELOG.md (optional; reserved for future cross-reference checks)
#   --dry-run              Validate only; do not mutate anything (default behaviour — flag is a no-op but supported)
#
# Format reference: release-prepare/references/changelog-format.md
#
# Exit codes:
#   0  — file is valid
#   1  — validation failure (human-readable message printed to stderr)
#   2  — usage error

set -uo pipefail

FORMAT_REF="skills/release-prepare/references/changelog-format.md"
ALLOWED_SECTIONS="Added|Changed|Deprecated|Removed|Fixed|Security"

# ---------------------------------------------------------------------------
# Argument parsing
# ---------------------------------------------------------------------------
RELEASE_NOTES_FILE=""
CHANGELOG_FILE=""

for arg in "$@"; do
  case "$arg" in
    --dry-run) ;;  # supported; validate-only is already the default behaviour
    *)
      if [[ -z "$RELEASE_NOTES_FILE" ]]; then
        RELEASE_NOTES_FILE="$arg"
      elif [[ -z "$CHANGELOG_FILE" ]]; then
        CHANGELOG_FILE="$arg"
      fi
      ;;
  esac
done

if [[ -z "$RELEASE_NOTES_FILE" ]]; then
  echo "Usage: $0 <release-notes-file> [<changelog-file>] [--dry-run]" >&2
  echo "  Format reference: $FORMAT_REF" >&2
  exit 2
fi

if [[ ! -f "$RELEASE_NOTES_FILE" ]]; then
  echo "ERROR: Release notes file not found: $RELEASE_NOTES_FILE" >&2
  echo "  Format reference: $FORMAT_REF" >&2
  exit 1
fi

# ---------------------------------------------------------------------------
# Validation helper
# ---------------------------------------------------------------------------
fail() {
  local check="$1"
  local detail="$2"
  echo "FAIL [$check]: $detail" >&2
  echo "  Expected format described in: $FORMAT_REF" >&2
  exit 1
}

# ---------------------------------------------------------------------------
# Check 1 — First non-blank line must be a conforming version heading
#   Expected: ## [vX.Y.Z] - YYYY-MM-DD
# ---------------------------------------------------------------------------
first_non_blank=""
while IFS= read -r line || [[ -n "$line" ]]; do
  if [[ -n "$line" ]]; then
    first_non_blank="$line"
    break
  fi
done < "$RELEASE_NOTES_FILE"

version_pattern='^## \[v[0-9]+\.[0-9]+\.[0-9]+\] - [0-9]{4}-[0-9]{2}-[0-9]{2}$'
if ! echo "$first_non_blank" | grep -qE "$version_pattern"; then
  fail "version-heading" \
    "First non-blank line does not match '## [vX.Y.Z] - YYYY-MM-DD'. Got: $first_non_blank"
fi

# ---------------------------------------------------------------------------
# Check 2 — Only allowed ### <Section> headings
#   Allowed: Added | Changed | Deprecated | Removed | Fixed | Security
# ---------------------------------------------------------------------------
while IFS= read -r line || [[ -n "$line" ]]; do
  if echo "$line" | grep -qE '^### '; then
    section="${line#'### '}"
    if ! echo "$section" | grep -qE "^($ALLOWED_SECTIONS)$"; then
      fail "allowed-sections" \
        "Disallowed section heading: '$line'. Allowed: ### Added | ### Changed | ### Deprecated | ### Removed | ### Fixed | ### Security"
    fi
  fi
done < "$RELEASE_NOTES_FILE"

# ---------------------------------------------------------------------------
# Check 3 — No trailing blank lines at end of file
#   The last non-empty character in the file must not be preceded by a blank line.
# ---------------------------------------------------------------------------
# Collect all lines; check if the final line(s) are blank
last_line_content=""
has_trailing_blank=false
while IFS= read -r line || [[ -n "$line" ]]; do
  if [[ -z "$line" ]]; then
    has_trailing_blank=true
  else
    has_trailing_blank=false
  fi
  last_line_content="$line"
done < "$RELEASE_NOTES_FILE"

# If the very last line we read is blank OR the loop ended having seen a blank
# after the last content line, the file has trailing blanks.
if [[ -z "$last_line_content" ]] || $has_trailing_blank; then
  fail "trailing-blank-lines" \
    "File ends with one or more trailing blank lines. Remove them from: $RELEASE_NOTES_FILE"
fi

# ---------------------------------------------------------------------------
# All checks passed
# ---------------------------------------------------------------------------
echo "OK: $RELEASE_NOTES_FILE passes all release notes validation checks."
exit 0
