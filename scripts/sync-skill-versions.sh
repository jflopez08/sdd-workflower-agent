#!/usr/bin/env bash
# sync-skill-versions.sh
# Reads the VERSION file from the repository root and patches metadata.version
# in every SKILL.md found in the repository.
#
# Usage:
#   ./scripts/sync-skill-versions.sh           # live run
#   ./scripts/sync-skill-versions.sh --dry-run # preview only (no writes)
#
# Exit codes:
#   0  success
#   1  VERSION file not found
#   2  post-patch YAML validation failed on one or more files

set -euo pipefail

DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
fi

# Locate repo root (directory containing this script's parent)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

VERSION_FILE="${REPO_ROOT}/VERSION"

if [[ ! -f "${VERSION_FILE}" ]]; then
  echo "ERROR: VERSION file not found at ${VERSION_FILE}" >&2
  exit 1
fi

VERSION="$(tr -d '[:space:]' < "${VERSION_FILE}")"

if [[ -z "${VERSION}" ]]; then
  echo "ERROR: VERSION file is empty" >&2
  exit 1
fi

echo "Target version: ${VERSION}"
if "${DRY_RUN}"; then
  echo "Mode: dry-run (no files will be modified)"
else
  echo "Mode: live"
fi
echo ""

YAML_ERROR=false

# Find all SKILL.md files under skills/, excluding .git/
while IFS= read -r -d '' skill_file; do
  # Read current version from frontmatter
  current_version="$(python3 - "${skill_file}" <<'PYEOF'
import sys, re
path = sys.argv[1]
with open(path) as f:
    content = f.read()
m = re.search(r'^\s+version:\s*"([^"]*)"', content, re.MULTILINE)
print(m.group(1) if m else "")
PYEOF
)"

  if [[ -z "${current_version}" ]]; then
    echo "Skipped (no version field): ${skill_file}"
    continue
  fi

  if [[ "${current_version}" == "${VERSION}" ]]; then
    echo "Skipped (already ${VERSION}): ${skill_file}"
    continue
  fi

  if "${DRY_RUN}"; then
    echo "Would update (${current_version} → ${VERSION}): ${skill_file}"
    continue
  fi

  # Perform in-place replacement using python3 (portable macOS + Linux)
  python3 - "${skill_file}" "${VERSION}" <<'PYEOF'
import sys, re
path, new_version = sys.argv[1], sys.argv[2]
with open(path) as f:
    content = f.read()
updated = re.sub(
    r'(?m)^(\s+version:\s*")[^"]*(")',
    r'\g<1>' + new_version + r'\g<2>',
    content,
)
with open(path, 'w') as f:
    f.write(updated)
PYEOF

  echo "Updated: ${skill_file}"

  # Validate that the version line was written correctly (stdlib only — no pyyaml needed)
  if ! python3 - "${skill_file}" "${VERSION}" <<'PYEOF' 2>/dev/null; then
import sys, re
path, expected = sys.argv[1], sys.argv[2]
with open(path) as f:
    content = f.read()
# Confirm the patched version line exists and has no structural damage
m = re.search(r'^\s+version:\s*"([^"]*)"', content, re.MULTILINE)
if not m or m.group(1) != expected:
    sys.exit(1)
PYEOF
    echo "ERROR: YAML validation failed after patching: ${skill_file}" >&2
    YAML_ERROR=true
  fi

done < <(find "${REPO_ROOT}/skills" -name "SKILL.md" -not -path "*/.git/*" -print0 | sort -z)

if "${YAML_ERROR}"; then
  exit 2
fi
