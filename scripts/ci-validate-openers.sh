#!/usr/bin/env bash
#
# ci-validate-openers.sh — Validate canonical subagent opener in all subagent-guide.md files
#
# For each skills/*/references/subagent-guide.md that is not a "Not applicable" stub,
# every spawn_subagent description block must have a first non-blank line that matches
# one of the two accepted opener forms:
#
#   Bold   : **Act as the <persona> agent persona.**
#   Unbolded: Act as the <persona> agent persona.
#
# The persona name must map to an existing agent_personas/<name>.md file.
#
# Usage:
#   ./scripts/ci-validate-openers.sh             # validate all guides in skills/
#   ./scripts/ci-validate-openers.sh --self-test  # run against fixture files and assert outcomes
#
# Exit codes:
#   0  All files pass (or self-test assertions all pass)
#   1  One or more files fail (or a self-test assertion fails)
#
# Output format on failure (one line per failing file):
#   FAIL: <path>: expected opener "Act as the <persona> agent persona." on first
#   non-blank line of spawn_subagent description block, got: "<actual line>"

set -euo pipefail

# ─── Resolve script location so relative paths work from any CWD ─────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

SKILLS_GLOB="${REPO_ROOT}/skills/*/references/subagent-guide.md"
PERSONAS_DIR="${REPO_ROOT}/agent_personas"
FIXTURES_DIR="${SCRIPT_DIR}/tests/fixtures"

# ─── Regex patterns ───────────────────────────────────────────────────────────
# Bold form:     **Act as the <name> agent persona.**
BOLD_PATTERN='^\s*\*\*Act as the [a-z][a-z0-9-]+ agent persona\.\*\*\s*$'
# Unbolded form: Act as the <name> agent persona.
UNBOLD_PATTERN='^\s*Act as the [a-z][a-z0-9-]+ agent persona\.\s*$'

# ─── Helpers ─────────────────────────────────────────────────────────────────
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

FAILURES=0

# validate_file <path> — returns 0 if the file passes, 1 if it fails.
# Prints a FAIL line to stdout on failure.
validate_file() {
    local filepath="$1"
    local content
    content="$(cat "${filepath}")"

    # Skip "Not applicable" stubs (case-insensitive, body only)
    if echo "${content}" | grep -qi '^\s*not applicable\s*$'; then
        return 0
    fi

    # Extract description blocks from two syntactic forms:
    #   JS:     description: `\n...\n`
    #   Python: description="""\n...\n"""
    # We delegate to Python for reliable multi-line extraction.
    local result
    result=$(python3 - "${filepath}" "${PERSONAS_DIR}" <<'PYEOF'
import re, sys, os

filepath  = sys.argv[1]
personas_dir = sys.argv[2]

content = open(filepath, encoding='utf-8').read()

# Two description-block patterns
patterns = [
    # JS backtick:  description: `\n...\`
    r'description:\s*`\s*\n(.*?)(?:`)',
    # Python triple-quote: description="""\n..."""
    r'description\s*=\s*"""\s*\n(.*?)(?:""")',
]

blocks = []
for pat in patterns:
    blocks.extend(re.findall(pat, content, re.DOTALL))

if not blocks:
    # No spawn blocks found — nothing to validate
    sys.exit(0)

persona_re_bold   = re.compile(r'^\s*\*\*Act as the ([a-z][a-z0-9-]+) agent persona\.\*\*\s*$')
persona_re_unbold = re.compile(r'^\s*Act as the ([a-z][a-z0-9-]+) agent persona\.\s*$')

fail_lines = []

for block in blocks:
    lines = [l for l in block.split('\n') if l.strip()]
    if not lines:
        continue
    first = lines[0]

    m = persona_re_bold.match(first) or persona_re_unbold.match(first)
    if not m:
        fail_lines.append(
            f'FAIL: {filepath}: expected opener "Act as the <persona> agent persona." '
            f'on first non-blank line of spawn_subagent description block, got: "{first.strip()}"'
        )
        continue

    persona = m.group(1)
    persona_file = os.path.join(personas_dir, f'{persona}.md')
    if not os.path.isfile(persona_file):
        fail_lines.append(
            f'FAIL: {filepath}: expected opener "Act as the {persona} agent persona." '
            f'on first non-blank line of spawn_subagent description block, got: "{first.strip()}" '
            f'(persona file agent_personas/{persona}.md does not exist)'
        )

for line in fail_lines:
    print(line)

sys.exit(1 if fail_lines else 0)
PYEOF
)
    local exit_code=$?
    if [ "${exit_code}" -ne 0 ]; then
        echo "${result}"
        return 1
    fi
    return 0
}

# ─── Self-test mode ───────────────────────────────────────────────────────────
self_test() {
    local pass_count=0
    local fail_count=0

    assert_pass() {
        local fixture="$1"
        local path="${FIXTURES_DIR}/${fixture}"
        if validate_file "${path}" >/dev/null 2>&1; then
            echo -e "${GREEN}SELF-TEST PASS (expected pass): ${fixture}${NC}"
            pass_count=$((pass_count + 1))
        else
            echo -e "${RED}SELF-TEST FAIL (expected pass but got fail): ${fixture}${NC}"
            validate_file "${path}" || true
            fail_count=$((fail_count + 1))
        fi
    }

    assert_fail() {
        local fixture="$1"
        local path="${FIXTURES_DIR}/${fixture}"
        local output
        output=$(validate_file "${path}" 2>&1 || true)
        if echo "${output}" | grep -q "^FAIL:"; then
            echo -e "${GREEN}SELF-TEST PASS (expected fail): ${fixture}${NC}"
            pass_count=$((pass_count + 1))
        else
            echo -e "${RED}SELF-TEST FAIL (expected fail but got pass): ${fixture}${NC}"
            fail_count=$((fail_count + 1))
        fi
    }

    echo "Running self-test against fixture files in ${FIXTURES_DIR}/"
    echo ""

    assert_pass  "opener-valid-bold.md"
    assert_pass  "opener-valid-unbolded.md"
    assert_pass  "opener-not-applicable.md"
    assert_fail  "opener-wrong-wording.md"
    assert_fail  "opener-wrong-persona.md"
    assert_fail  "opener-wrong-case.md"

    echo ""
    echo "Self-test results: ${pass_count} passed, ${fail_count} failed"

    if [ "${fail_count}" -gt 0 ]; then
        exit 1
    fi
    exit 0
}

# ─── Argument parsing ─────────────────────────────────────────────────────────
if [ "${1:-}" = "--self-test" ]; then
    self_test
fi

# ─── Main sweep ───────────────────────────────────────────────────────────────
shopt -s nullglob
FILES=( ${SKILLS_GLOB} )
shopt -u nullglob

if [ ${#FILES[@]} -eq 0 ]; then
    echo "No subagent-guide.md files found matching: ${SKILLS_GLOB}" >&2
    exit 1
fi

for filepath in "${FILES[@]}"; do
    if ! validate_file "${filepath}"; then
        FAILURES=$((FAILURES + 1))
    fi
done

if [ "${FAILURES}" -gt 0 ]; then
    echo "" >&2
    echo "${FAILURES} file(s) failed opener validation." >&2
    exit 1
fi

echo -e "${GREEN}All subagent-guide.md files pass opener validation.${NC}"
exit 0
