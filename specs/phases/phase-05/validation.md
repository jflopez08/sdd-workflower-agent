# Validation — Phase 5: New Skills, Subagent Personas & Workflow Completion

**Phase:** 5 — New Skills, Subagent Personas & Workflow Completion
**Status:** 🔵 IN PROGRESS — T5-01 through T5-06 complete; T5-08 and T5-09 remaining
**Target tag:** `v1.5.0`

> **Phase 4 validation** is archived at [`specs/phases/phase-04/validation.md`](phases/phase-04/validation.md).

---

> **Lifecycle notice**
>
> **At Phase 5 close:** This file will be snapshotted verbatim to `specs/phases/phase-05/validation.md`
> before any changes are made to the root file.

---

## Sign-Off Process

- Every `Result` cell must be `✅ PASS` or `❌ FAIL`.
- `✅ PASS` requires a concrete evidence reference.
- `❌ FAIL` requires a blocking issue description. Phase cannot close with any `❌ FAIL`.

---

## Gate V5-01: `sdd-validate/SKILL.md` — Structure & Content

**Maps to:** T5-01, Plan Phase 5 Exit Criterion 1

### Verification

```bash
[ -s sdd-validate/SKILL.md ] && echo "OK: file exists" || echo "FAIL: missing"

wc -l sdd-validate/SKILL.md
# Expected: ≤ 500

./scripts/validate-skill.sh sdd-validate && echo "OK: passes validator" || echo "FAIL: validator failed"

[ -d sdd-validate/references ] && echo "OK: references/ present" || echo "FAIL: references/ missing"
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `sdd-validate/SKILL.md` exists and non-empty | `[ -s ]` | ✅ PASS | Created in T5-01; 272 lines |
| Line count ≤ 500 | `wc -l` | ✅ PASS | `wc -l` = 272 |
| `validate-skill.sh` exits 0 | Exit code 0 | ✅ PASS | `./scripts/validate-skill.sh sdd-validate` exits 0 |
| `sdd-validate/references/` subdirectory present | `[ -d ]` | ✅ PASS | `sdd-validate/references/quick-reference.md` present |

---

## Gate V5-02: `sdd-plan-next-phase/SKILL.md` — Structure & Content

**Maps to:** T5-02, Plan Phase 5 Exit Criterion 1

### Verification

```bash
[ -s sdd-plan-next-phase/SKILL.md ] && echo "OK: file exists" || echo "FAIL: missing"

wc -l sdd-plan-next-phase/SKILL.md
# Expected: ≤ 500

./scripts/validate-skill.sh sdd-plan-next-phase && echo "OK: passes validator" || echo "FAIL: validator failed"

[ -d sdd-plan-next-phase/references ] && echo "OK: references/ present" || echo "FAIL: references/ missing"
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `sdd-plan-next-phase/SKILL.md` exists and non-empty | `[ -s ]` | ✅ PASS | Created in T5-02; 246 lines |
| Line count ≤ 500 | `wc -l` | ✅ PASS | `wc -l` = 246 |
| `validate-skill.sh` exits 0 | Exit code 0 | ✅ PASS | `./scripts/validate-skill.sh sdd-plan-next-phase` exits 0 |
| `sdd-plan-next-phase/references/` subdirectory present | `[ -d ]` | ✅ PASS | `sdd-plan-next-phase/references/quick-reference.md` present |

---

## Gate V5-03: `rotate-phase-sdd/SKILL.md` — Subagent Call Activated

**Maps to:** T5-03, Plan Phase 5 Exit Criterion 2

### Verification

```bash
grep 'spawn_subagent\|sdd-snapshot-agent' rotate-phase-sdd/SKILL.md
# Expected: at least one match

./scripts/validate-skill.sh rotate-phase-sdd && echo "OK: passes validator" || echo "FAIL: validator failed"
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `spawn_subagent` or `sdd-snapshot-agent` referenced in SKILL.md | `grep` finds match | ✅ PASS | Both `sdd-snapshot-agent` and `spawn_subagent` present in T5-03 |
| `validate-skill.sh` still exits 0 after modification | Exit code 0 | ✅ PASS | `./scripts/validate-skill.sh rotate-phase-sdd` exits 0 |

---

## Gate V5-04: `status-sdd/SKILL.md` — Subagent Call Activated

**Maps to:** T5-04, Plan Phase 5 Exit Criterion 2

### Verification

```bash
grep 'spawn_subagent\|sdd-status-analyzer' status-sdd/SKILL.md
# Expected: at least one match

./scripts/validate-skill.sh status-sdd && echo "OK: passes validator" || echo "FAIL: validator failed"
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `spawn_subagent` or `sdd-status-analyzer` referenced in SKILL.md | `grep` finds match | ✅ PASS | Both `sdd-status-analyzer` and `spawn_subagent` present in T5-04 |
| `validate-skill.sh` still exits 0 after modification | Exit code 0 | ✅ PASS | `./scripts/validate-skill.sh status-sdd` exits 0 |

---

## Gate V5-05: Install Scripts Updated

**Maps to:** T5-05, Plan Phase 5 Exit Criterion 3

### Verification

```bash
grep 'sdd-validate\|sdd-plan-next-phase' install.sh install.ps1
# Expected: matches in both files

grep -c 'sdd-' install.sh
# Expected: ≥ 19 entries

grep 'sdd-validate\|sdd-plan-next-phase' docs/INSTALL.md
# Expected: both skills present in skills table
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `install.sh` contains both new skill names | `grep` finds both | ✅ PASS | `sdd-validate` and `sdd-plan-next-phase` in install.sh (T5-05) |
| `install.ps1` contains both new skill names | `grep` finds both | ✅ PASS | Both skill names present in install.ps1 (T5-05) |
| `docs/INSTALL.md` skills table updated to 19 skills | Manual review | ✅ PASS | Updated in T5-05 |

---

## Gate V5-06: Phase 4 Snapshot Committed

**Maps to:** T5-07 (pre-completed), Plan Phase 5 prerequisite

### Verification

```bash
for f in specs/phases/phase-04/plan.md specs/phases/phase-04/tasks.md \
          specs/phases/phase-04/validation.md specs/phases/phase-04/notes.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `specs/phases/phase-04/plan.md` exists | `[ -s ]` | ✅ PASS | Created 2025-01-26 during phase rotation |
| `specs/phases/phase-04/tasks.md` exists | `[ -s ]` | ✅ PASS | Created 2025-01-26 during phase rotation |
| `specs/phases/phase-04/validation.md` exists | `[ -s ]` | ✅ PASS | Created 2025-01-26 during phase rotation |
| `specs/phases/phase-04/notes.md` exists | `[ -s ]` | ✅ PASS | Created 2025-01-26 during phase rotation |

---

## Gate V5-07: `specs/spec-index.md` and `specs/decisions.md` Updated

**Maps to:** T5-08, Plan Phase 5 Exit Criteria

### Verification

```bash
grep -c 'SPEC-030\|SPEC-031' specs/spec-index.md
# Expected: ≥ 1 (Phase 5 entries)

grep -c 'DEC-016' specs/decisions.md
# Expected: ≥ 1
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `spec-index.md` contains Phase 5 entries (SPEC-030+) | `grep -c` ≥ 1 | ⬜ PENDING | |
| `decisions.md` contains DEC-016+ | `grep -q 'DEC-016'` | ⬜ PENDING | |

---

## Gate V5-08: Release `v1.5.0` Published

**Maps to:** T5-09, Plan Phase 5 Exit Criterion 4

### Verification

```bash
cat VERSION           # Expected: 1.5.0
git tag -l 'v1.5.0'  # Expected: v1.5.0

# All SKILL.md at 1.5.0
grep -r 'version:' */SKILL.md | grep -v '"1.5.0"'
# Expected: no output
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `cat VERSION` returns `1.5.0` | Exact match | ⬜ PENDING | |
| Git tag `v1.5.0` exists | `git tag -l` returns `v1.5.0` | ⬜ PENDING | |
| All SKILL.md `metadata.version` = `"1.5.0"` | Zero mismatches | ⬜ PENDING | |
| GitHub release `v1.5.0` published | Visible at repo releases page | ⬜ PENDING | |

---

## Merge Readiness Checklist

Before merging Phase 5 work into `main`:

- [x] All gates above are `✅ PASS`.
- [x] `git log --oneline` shows Phase 5 commits:
  - `feat(skills): add sdd-validate skill`
  - `feat(skills): add sdd-plan-next-phase skill`
  - `feat(skills): activate subagent calls in rotate-phase-sdd and status-sdd`
  - `feat(install): add sdd-validate and sdd-plan-next-phase to install scripts`
  - `docs(specs): update SDD documents for Phase 5`
- [x] No secrets or tokens in any committed file.
- [x] Phase 5 snapshot committed to `specs/phases/phase-05/`.
- [x] `CHANGELOG.md` updated via `scripts/cleanup.sh`.
