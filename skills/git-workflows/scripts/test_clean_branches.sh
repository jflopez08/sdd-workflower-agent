#!/usr/bin/env bash
# test_clean_branches.sh — unit tests for clean_branches.sh.
# Each test creates a temporary git repository so the suite is fully self-contained.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLEANER="${SCRIPT_DIR}/clean_branches.sh"
PASS=0
FAIL=0

pass() { printf 'PASS: %s\n' "$1"; PASS=$((PASS + 1)); }
fail() { printf 'FAIL: %s\n' "$1"; FAIL=$((FAIL + 1)); }

# Create a throwaway git repo with an initial commit on <default_branch>.
make_repo() {
  local default_branch="${1:-main}"
  local dir
  dir=$(mktemp -d)
  git -C "$dir" init -q -b "$default_branch"
  git -C "$dir" config user.email "test@test.com"
  git -C "$dir" config user.name  "Test"
  git -C "$dir" commit --allow-empty -q -m "init"
  printf '%s' "$dir"
}

# ---------------------------------------------------------------------------
# 1. --help exits 0
# ---------------------------------------------------------------------------
if bash "$CLEANER" --help >/dev/null 2>&1; then
  pass "--help exits 0"
else
  fail "--help exits 0"
fi

# ---------------------------------------------------------------------------
# 2. unknown option exits 1
# ---------------------------------------------------------------------------
if bash "$CLEANER" --bogus 2>/dev/null; then
  fail "unknown option exits 1"
else
  pass "unknown option exits 1"
fi

# ---------------------------------------------------------------------------
# 3. invalid base branch exits 1
# ---------------------------------------------------------------------------
repo=$(make_repo)
if (cd "$repo" && bash "$CLEANER" --base no-such-branch 2>/dev/null); then
  fail "invalid base branch exits 1"
else
  pass "invalid base branch exits 1"
fi
rm -rf "$repo"

# ---------------------------------------------------------------------------
# 4. dry-run lists a merged branch with correct [DRY RUN] prefix
# ---------------------------------------------------------------------------
repo=$(make_repo)
git -C "$repo" checkout -q -b feature/old
git -C "$repo" checkout -q main
output=$(cd "$repo" && bash "$CLEANER" --base main --dry-run 2>&1)
exit_code=$?
if [[ $exit_code -eq 0 && "$output" == *"[DRY RUN] Would delete merged branch: feature/old"* ]]; then
  pass "dry-run lists merged branch with correct prefix"
else
  fail "dry-run lists merged branch with correct prefix (exit=$exit_code, output='$output')"
fi
rm -rf "$repo"

# ---------------------------------------------------------------------------
# 5. --delete removes the merged branch
# ---------------------------------------------------------------------------
repo=$(make_repo)
git -C "$repo" checkout -q -b feature/gone
git -C "$repo" checkout -q main
(cd "$repo" && bash "$CLEANER" --base main --delete) >/dev/null 2>&1
if git -C "$repo" rev-parse --verify feature/gone &>/dev/null; then
  fail "--delete removes merged branch"
else
  pass "--delete removes merged branch"
fi
rm -rf "$repo"

# ---------------------------------------------------------------------------
# 6. --delete with no merged branches exits 0 and prints expected message
# ---------------------------------------------------------------------------
repo=$(make_repo)
output=$(cd "$repo" && bash "$CLEANER" --base main --delete 2>&1)
exit_code=$?
if [[ $exit_code -eq 0 && "$output" == *"No merged branches to delete"* ]]; then
  pass "--delete with no candidates exits 0 with 'No merged branches to delete'"
else
  fail "--delete with no candidates exits 0 with 'No merged branches to delete' (exit=$exit_code, output='$output')"
fi
rm -rf "$repo"

# ---------------------------------------------------------------------------
# 7. [PROTECTED] skips and never deletes the currently checked-out branch
# ---------------------------------------------------------------------------
repo=$(make_repo)
git -C "$repo" checkout -q -b feature/active
output=$(cd "$repo" && bash "$CLEANER" --base main --delete 2>&1)
if git -C "$repo" rev-parse --verify feature/active &>/dev/null && \
   [[ "$output" == *"[PROTECTED]"* ]]; then
  pass "[PROTECTED] skips currently checked-out branch"
else
  fail "[PROTECTED] skips currently checked-out branch (output='$output')"
fi
rm -rf "$repo"

# ---------------------------------------------------------------------------
# 8. --stale-days 1 lists a branch whose last commit is 2 days old
# ---------------------------------------------------------------------------
repo=$(make_repo)
git -C "$repo" checkout -q -b feature/old-docs
# backdate the branch tip by 3 days using a fixed Unix timestamp
two_days_ago=$(( $(date +%s) - 3 * 86400 ))
GIT_COMMITTER_DATE="${two_days_ago} +0000" GIT_AUTHOR_DATE="${two_days_ago} +0000" \
  git -C "$repo" commit --allow-empty -q -m "old work"
git -C "$repo" checkout -q main
output=$(cd "$repo" && bash "$CLEANER" --base main --stale-days 1 --dry-run 2>&1)
if [[ "$output" == *"[STALE]"*"feature/old-docs"* ]]; then
  pass "--stale-days lists branch not updated in N days"
else
  fail "--stale-days lists branch not updated in N days (output='$output')"
fi
rm -rf "$repo"

# ---------------------------------------------------------------------------
# 9. base branch auto-detected as main when no --base given
# ---------------------------------------------------------------------------
repo=$(make_repo)
git -C "$repo" checkout -q -b feature/auto-detect
git -C "$repo" checkout -q main
output=$(cd "$repo" && bash "$CLEANER" --dry-run 2>&1)
exit_code=$?
if [[ $exit_code -eq 0 && "$output" == *"feature/auto-detect"* ]]; then
  pass "base branch auto-detected as main"
else
  fail "base branch auto-detected as main (exit=$exit_code, output='$output')"
fi
rm -rf "$repo"

# ---------------------------------------------------------------------------
# 10. base branch auto-detected as master when only master exists
# ---------------------------------------------------------------------------
repo=$(make_repo master)
git -C "$repo" checkout -q -b feature/master-base
git -C "$repo" checkout -q master
output=$(cd "$repo" && bash "$CLEANER" --dry-run 2>&1)
exit_code=$?
if [[ $exit_code -eq 0 && "$output" == *"feature/master-base"* ]]; then
  pass "base branch auto-detected as master"
else
  fail "base branch auto-detected as master (exit=$exit_code, output='$output')"
fi
rm -rf "$repo"

# ---------------------------------------------------------------------------
printf 'Results: %d passed, %d failed\n' "${PASS}" "${FAIL}"
[[ "${FAIL}" -eq 0 ]]
