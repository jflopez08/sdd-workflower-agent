#!/usr/bin/env bash

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VALIDATOR="${SCRIPT_DIR}/validate_commit.sh"
PASS=0
FAIL=0

pass() { printf 'PASS: %s\n' "$1"; PASS=$((PASS + 1)); }
fail() { printf 'FAIL: %s\n' "$1"; FAIL=$((FAIL + 1)); }

assert_valid() {
  local label="$1" message="$2"

  if printf '%s\n' "$message" | "${VALIDATOR}" >/dev/null 2>&1; then
    pass "$label"
  else
    fail "$label"
  fi
}

assert_invalid() {
  local label="$1" message="$2" expected="$3"
  local output exit_code

  output=$(printf '%s\n' "$message" | "${VALIDATOR}" 2>&1)
  exit_code=$?

  if [[ "${exit_code}" -eq 1 && "${output}" == *"${expected}"* ]]; then
    pass "$label"
  else
    fail "$label"
  fi
}

assert_valid "accepts a type without a scope" "feat: add login"
assert_valid "accepts a scoped breaking change" "fix(auth)!: remove legacy login"
assert_invalid "rejects an invalid message" "wip stuff" 'ERROR: Commit message does not follow Conventional Commits format.'
assert_invalid "rejects an empty message" "" 'ERROR: Commit message is empty'

if printf 'WIP: checkpoint\n' | "${VALIDATOR}" --allow-pattern '^WIP: .+$' >/dev/null 2>&1; then
  pass "accepts a message matching the allow pattern"
else
  fail "accepts a message matching the allow pattern"
fi

message_file=$(mktemp)
printf 'docs: update guide\n' > "${message_file}"
if "${VALIDATOR}" "${message_file}" >/dev/null 2>&1; then
  pass "accepts a message file"
else
  fail "accepts a message file"
fi
rm -f "${message_file}"

printf 'Results: %d passed, %d failed\n' "${PASS}" "${FAIL}"
[[ "${FAIL}" -eq 0 ]]
