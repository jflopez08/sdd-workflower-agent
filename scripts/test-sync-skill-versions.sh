#!/usr/bin/env bash
# test-sync-skill-versions.sh
# Self-contained test suite for sync-skill-versions.sh.
# Creates isolated temp fixtures, runs assertions, then cleans up.
#
# Usage:
#   ./scripts/test-sync-skill-versions.sh
#
# Exit codes:
#   0  all tests passed
#   1  one or more tests failed

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYNC_SCRIPT="${SCRIPT_DIR}/sync-skill-versions.sh"

# ── helpers ────────────────────────────────────────────────────────────────────

PASS=0
FAIL=0

pass() { echo "  ✅ PASS: $1"; PASS=$((PASS + 1)); }
fail() { echo "  ❌ FAIL: $1"; FAIL=$((FAIL + 1)); }

assert_contains() {
  local label="$1" needle="$2" haystack="$3"
  if echo "${haystack}" | grep -qF "${needle}"; then
    pass "${label}"
  else
    fail "${label} — expected to find: ${needle}"
    echo "     output was: ${haystack}" | head -5
  fi
}

assert_not_contains() {
  local label="$1" needle="$2" haystack="$3"
  if ! echo "${haystack}" | grep -qF "${needle}"; then
    pass "${label}"
  else
    fail "${label} — expected NOT to find: ${needle}"
  fi
}

assert_exit() {
  local label="$1" expected="$2" actual="$3"
  if [[ "${actual}" == "${expected}" ]]; then
    pass "${label}"
  else
    fail "${label} — expected exit ${expected}, got ${actual}"
  fi
}

assert_file_contains() {
  local label="$1" needle="$2" file="$3"
  if grep -qF "${needle}" "${file}"; then
    pass "${label}"
  else
    fail "${label} — '${needle}' not found in ${file}"
  fi
}

assert_file_not_contains() {
  local label="$1" needle="$2" file="$3"
  if ! grep -qF "${needle}" "${file}"; then
    pass "${label}"
  else
    fail "${label} — '${needle}' unexpectedly found in ${file}"
  fi
}

# Build a minimal fake repo tree under a temp dir.
# $1 = version string to write into VERSION
make_fixture() {
  local version="${1:-2.0.0}"
  local tmp
  tmp="$(mktemp -d)"

  echo "${version}" > "${tmp}/VERSION"

  # Skill A — version needs updating
  mkdir -p "${tmp}/skills/skill-a"
  cat > "${tmp}/skills/skill-a/SKILL.md" <<'EOF'
---
name: skill-a
metadata:
  author: Test
  version: "0.9"
  display_name: Skill A
---
Body text.
EOF

  # Skill B — version already matches (should be skipped in live run)
  mkdir -p "${tmp}/skills/skill-b"
  cat > "${tmp}/skills/skill-b/SKILL.md" <<EOF
---
name: skill-b
metadata:
  author: Test
  version: "${version}"
  display_name: Skill B
---
Body text.
EOF

  # Skill C — no version field (should be treated as missing / empty current)
  mkdir -p "${tmp}/skills/skill-c"
  cat > "${tmp}/skills/skill-c/SKILL.md" <<'EOF'
---
name: skill-c
metadata:
  author: Test
  display_name: Skill C
---
Body text.
EOF

  echo "${tmp}"
}

run_sync() {
  local repo_root="$1"
  shift
  # Override REPO_ROOT by temporarily symlinking scripts/ into the fixture root,
  # then invoking the script so BASH_SOURCE resolves correctly.
  # Easier: just wrap the invocation so the script's REPO_ROOT derivation
  # points at our fixture. We do this by placing a shim scripts/ symlink.
  local fake_scripts="${repo_root}/scripts"
  mkdir -p "${fake_scripts}"
  ln -sf "${SYNC_SCRIPT}" "${fake_scripts}/sync-skill-versions.sh"
  "${fake_scripts}/sync-skill-versions.sh" "$@"
}

# ── tests ──────────────────────────────────────────────────────────────────────

echo ""
echo "Running sync-skill-versions.sh tests…"
echo ""

# ── T1: --dry-run lists all SKILL.md files, exits 0, writes nothing ───────────
echo "T1: dry-run lists files, no writes"
FIXTURE="$(make_fixture "2.0.0")"
OUT="$(run_sync "${FIXTURE}" --dry-run 2>&1)"
EXIT=$?

assert_exit        "T1 exit code is 0"                              "0" "${EXIT}"
assert_contains    "T1 skill-a listed"                              "skills/skill-a/SKILL.md" "${OUT}"
assert_contains    "T1 skill-b listed or skipped"                   "skills/skill-b/SKILL.md" "${OUT}"
assert_contains    "T1 dry-run message present"                     "dry-run" "${OUT}"
assert_contains    "T1 skill-a shows would-update"                  "Would update" "${OUT}"
assert_contains    "T1 skill-b shows skipped"                       "Skipped" "${OUT}"
# No files modified
AFTER="$(cat "${FIXTURE}/skills/skill-a/SKILL.md")"
assert_file_contains  "T1 skill-a unchanged after dry-run"         'version: "0.9"' "${FIXTURE}/skills/skill-a/SKILL.md"
rm -rf "${FIXTURE}"
echo ""

# ── T2: live run updates version fields ───────────────────────────────────────
echo "T2: live run updates version fields"
FIXTURE="$(make_fixture "2.0.0")"
OUT="$(run_sync "${FIXTURE}" 2>&1)"
EXIT=$?

assert_exit           "T2 exit code is 0"                          "0" "${EXIT}"
assert_contains       "T2 skill-a reported Updated"                "Updated" "${OUT}"
assert_file_contains  "T2 skill-a version patched to 2.0.0"       'version: "2.0.0"' "${FIXTURE}/skills/skill-a/SKILL.md"
assert_file_not_contains "T2 skill-a old version gone"             'version: "0.9"'   "${FIXTURE}/skills/skill-a/SKILL.md"
rm -rf "${FIXTURE}"
echo ""

# ── T3: already-current version is skipped ────────────────────────────────────
echo "T3: already-current version skipped"
FIXTURE="$(make_fixture "2.0.0")"
OUT="$(run_sync "${FIXTURE}" 2>&1)"
EXIT=$?

assert_exit        "T3 exit code is 0"                             "0" "${EXIT}"
assert_contains    "T3 skill-b reported Skipped"                   "Skipped (already 2.0.0)" "${OUT}"
assert_not_contains "T3 skill-b not in Updated list"               "Updated: ${FIXTURE}/skills/skill-b" "${OUT}"
rm -rf "${FIXTURE}"
echo ""

# ── T4: missing VERSION file exits 1 ─────────────────────────────────────────
echo "T4: missing VERSION exits 1"
FIXTURE="$(make_fixture "2.0.0")"
rm "${FIXTURE}/VERSION"
OUT="$(run_sync "${FIXTURE}" 2>&1)" || EXIT=$?

assert_exit        "T4 exit code is 1"                             "1" "${EXIT:-0}"
assert_contains    "T4 error message present"                      "ERROR" "${OUT}"
rm -rf "${FIXTURE}"
echo ""

# ── T5: idempotency — second live run skips all files ────────────────────────
echo "T5: idempotency — second run skips all"
FIXTURE="$(make_fixture "2.0.0")"
run_sync "${FIXTURE}" > /dev/null 2>&1       # first run
OUT="$(run_sync "${FIXTURE}" 2>&1)"          # second run
EXIT=$?

assert_exit        "T5 exit code is 0"                             "0" "${EXIT}"
assert_not_contains "T5 no Updated lines on second run"            "Updated:" "${OUT}"
rm -rf "${FIXTURE}"
echo ""

# ── summary ───────────────────────────────────────────────────────────────────
echo "────────────────────────────────────"
echo "Results: ${PASS} passed, ${FAIL} failed"
echo ""

if [[ "${FAIL}" -gt 0 ]]; then
  exit 1
fi
