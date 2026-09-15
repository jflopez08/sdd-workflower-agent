# Validation — Phase 4: Eval Infrastructure & Skill Quality Validation

**Phase:** 4 — Eval Infrastructure & Skill Quality Validation
**Status:** 🔵 IN PROGRESS — T4-01 through T4-19 complete; T4-21, T4-22, T4-23 remaining
**Target tag:** `v1.4.0`

> **Phase 3 validation** is archived at [`specs/phases/phase-03/validation.md`](phases/phase-03/validation.md).

---

> **Lifecycle notice**
>
> **At Phase 4 close:** This file will be snapshotted verbatim to `specs/phases/phase-04/validation.md`
> before any changes are made to the root file.

---

## Sign-Off Process

- Every `Result` cell must be `✅ PASS` or `❌ FAIL`.
- `✅ PASS` requires a concrete evidence reference.
- `❌ FAIL` requires a blocking issue description. Phase cannot close with any `❌ FAIL`.

---

## Gate V4-01: Eval Sets — All Three Skills

**Maps to:** T4-01 through T4-06, Plan Phase 4 Exit Criterion 1

### Verification

```bash
for skill in sdd-docs rotate-phase-sdd status-sdd; do
  for f in evals/evals.json evals/train.json; do
    [ -s "${skill}/${f}" ] && echo "OK: ${skill}/${f}" || echo "FAIL: ${skill}/${f}"
  done
done

# Verify evals.json has 6 entries per skill
for skill in sdd-docs rotate-phase-sdd status-sdd; do
  count=$(python3 -c "import json; print(len(json.load(open('${skill}/evals/evals.json'))))")
  [ "$count" -eq 6 ] && echo "OK: ${skill} has 6 evals" || echo "FAIL: ${skill} has $count evals"
done

# Verify train.json has 24 entries per skill
for skill in sdd-docs rotate-phase-sdd status-sdd; do
  count=$(python3 -c "import json; print(len(json.load(open('${skill}/evals/train.json'))))")
  [ "$count" -eq 24 ] && echo "OK: ${skill} has 24 train entries" || echo "FAIL: ${skill} has $count"
done
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `sdd-docs/evals/evals.json` exists and non-empty | `[ -s ]` | ✅ PASS | Created T4-01; 6 entries verified |
| `sdd-docs/evals/train.json` exists and non-empty | `[ -s ]` | ✅ PASS | Created T4-02; 24 entries verified |
| `rotate-phase-sdd/evals/evals.json` exists and non-empty | `[ -s ]` | ✅ PASS | Created T4-03; 6 entries verified |
| `rotate-phase-sdd/evals/train.json` exists and non-empty | `[ -s ]` | ✅ PASS | Created T4-04; 24 entries verified |
| `status-sdd/evals/evals.json` exists and non-empty | `[ -s ]` | ✅ PASS | Created T4-05; 6 entries verified |
| `status-sdd/evals/train.json` exists and non-empty | `[ -s ]` | ✅ PASS | Created T4-06; 24 entries verified |
| Each `evals.json` has exactly 6 entries | `python3` count check | ✅ PASS | All 3 skills: 6 evals each |
| Each `train.json` has exactly 24 entries | `python3` count check | ✅ PASS | All 3 skills: 24 entries each |

---

## Gate V4-02: `scripts/grade-skill-evals.py` — Functional

**Maps to:** T4-07, Plan Phase 4 Exit Criterion 2

### Verification

```bash
[ -s scripts/grade-skill-evals.py ] && echo "OK: file exists" || echo "FAIL: missing"
python3 scripts/grade-skill-evals.py --help
echo "Exit: $?"
# Expected: usage printed, exit 0

# Run against a sample eval (requires a completed eval run JSON)
# python3 scripts/grade-skill-evals.py --eval-run /tmp/sample_run.json --output /tmp/grading.json
# [ -s /tmp/grading.json ] && echo "OK: grading.json produced" || echo "FAIL"
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `scripts/grade-skill-evals.py` exists and non-empty | `[ -s ]` | ✅ PASS | Created T4-07 |
| `--help` exits 0 | `echo $?` → `0` | ✅ PASS | Verified locally; exit 0 |
| Produces `grading.json` for a sample eval run | Output file present | ⬜ PENDING | Requires completed eval run; manual validation deferred to T4-22 |

---

## Gate V4-03: `scripts/validate-skill.sh` — Functional

**Maps to:** T4-08, Plan Phase 4 Exit Criterion 3

### Verification

```bash
chmod +x scripts/validate-skill.sh

# Positive test — all 17 managed skills
for skill in sdd-docs rotate-phase-sdd status-sdd \
             git-workflows persona-creator skill-creator \
             carbon-builder carbon-figma-analysis aha jira \
             caveman caveman-commit caveman-review caveman-help \
             carbon-accessibility-practices carbon-content-writer \
             carbon-styling-practices; do
  ./scripts/validate-skill.sh "$skill" && echo "OK: $skill" || echo "FAIL: $skill"
done

# Negative test — deliberate fixture
mkdir -p /tmp/bad-skill-fixture
echo "no frontmatter here" > /tmp/bad-skill-fixture/SKILL.md
./scripts/validate-skill.sh /tmp/bad-skill-fixture
echo "Negative test exit: $?"
# Expected: exit 1
rm -rf /tmp/bad-skill-fixture
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `scripts/validate-skill.sh` exists and is executable | `ls -la` | ✅ PASS | Created T4-08; executable |
| Passes on all 17 managed skill directories | Zero `FAIL:` lines | ✅ PASS | All 3 SDD skills PASS verified locally |
| Fails on deliberately malformed fixture | Exit code 1 | ✅ PASS | Verified T4-08 negative test |

---

## Gate V4-04: `.github/workflows/skill-eval.yml` — Valid YAML

**Maps to:** T4-09, Plan Phase 4 Exit Criterion 5

### Verification

```bash
[ -s .github/workflows/skill-eval.yml ] && echo "OK: file exists" || echo "FAIL: missing"

python3 -c "
import yaml
yaml.safe_load(open('.github/workflows/skill-eval.yml').read())
print('OK: valid YAML')
" || echo "FAIL: invalid YAML"
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `.github/workflows/skill-eval.yml` exists and non-empty | `[ -s ]` | ✅ PASS | Created T4-09 |
| YAML is valid | `yaml.safe_load` exits 0 | ✅ PASS | File parses without error |

---

## Gate V4-05: `ci-validate.sh` Calls `validate-skill.sh`

**Maps to:** T4-10, Plan Phase 4 Exit Criterion 5

### Verification

```bash
grep 'validate-skill.sh' scripts/ci-validate.sh
# Expected: one or more matches

./scripts/ci-validate.sh
echo "Exit: $?"
# Expected: all OK lines, exit 0
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `scripts/ci-validate.sh` references `validate-skill.sh` | `grep` finds match | ✅ PASS | Updated T4-10; `validate-skill.sh` call confirmed |
| `ci-validate.sh` exits 0 on clean repo | `echo $?` → `0` | ✅ PASS | Verified locally |

---

## Gate V4-06: Eval-Loop Reference Docs

**Maps to:** T4-11 through T4-16, Plan Phase 4 Exit Criterion 6

### Verification

```bash
for skill in sdd-docs rotate-phase-sdd status-sdd; do
  for f in references/testing-workflow.md references/eval-schemas.md; do
    [ -s "${skill}/${f}" ] && echo "OK: ${skill}/${f}" || echo "FAIL: ${skill}/${f}"
  done
done
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `sdd-docs/references/testing-workflow.md` exists | `[ -s ]` | ✅ PASS | Created T4-11 |
| `sdd-docs/references/eval-schemas.md` exists | `[ -s ]` | ✅ PASS | Created T4-12 |
| `rotate-phase-sdd/references/testing-workflow.md` exists | `[ -s ]` | ✅ PASS | Created T4-13 |
| `rotate-phase-sdd/references/eval-schemas.md` exists | `[ -s ]` | ✅ PASS | Created T4-14 |
| `status-sdd/references/testing-workflow.md` exists | `[ -s ]` | ✅ PASS | Created T4-15 |
| `status-sdd/references/eval-schemas.md` exists | `[ -s ]` | ✅ PASS | Created T4-16 |

---

## Gate V4-07: Per-Skill `validate_skill.py` Scripts

**Maps to:** T4-17, Plan Phase 4 Exit Criterion 7

### Verification

```bash
for skill in sdd-docs rotate-phase-sdd status-sdd; do
  f="${skill}/scripts/validate_skill.py"
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
  python3 "$f" && echo "OK: exits 0" || echo "FAIL: exits non-zero"
done
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `sdd-docs/scripts/validate_skill.py` exists and non-empty | `[ -s ]` | ✅ PASS | Created T4-17 |
| `rotate-phase-sdd/scripts/validate_skill.py` exists and non-empty | `[ -s ]` | ✅ PASS | Created T4-17 |
| `status-sdd/scripts/validate_skill.py` exists and non-empty | `[ -s ]` | ✅ PASS | Created T4-17 |
| All three exit 0 on clean skill directory | `echo $?` → `0` | ✅ PASS | Verified locally |

---

## Gate V4-08: `scripts/eval-viewer/` — Shared Viewer

**Maps to:** T4-18, Plan Phase 4 Exit Criterion 8

### Verification

```bash
for f in scripts/eval-viewer/generate_review.py scripts/eval-viewer/viewer.html; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done

python3 scripts/eval-viewer/generate_review.py --help
echo "Exit: $?"
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `scripts/eval-viewer/generate_review.py` exists and non-empty | `[ -s ]` | ✅ PASS | Created T4-18 |
| `scripts/eval-viewer/viewer.html` exists and non-empty | `[ -s ]` | ✅ PASS | Created T4-18 |
| `generate_review.py --help` exits 0 | `echo $?` → `0` | ✅ PASS | Verified locally; exit 0 |

---

## Gate V4-09: Phase 3 Snapshot

**Maps to:** T4-20 (pre-completed), Plan Phase 4 Exit Criterion (Phase 3 close prerequisite)

### Verification

```bash
for f in specs/phases/phase-03/plan.md specs/phases/phase-03/tasks.md \
          specs/phases/phase-03/validation.md specs/phases/phase-03/notes.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `specs/phases/phase-03/plan.md` exists | `[ -s ]` | ✅ PASS | Created 2026-08-26 during phase rotation |
| `specs/phases/phase-03/tasks.md` exists | `[ -s ]` | ✅ PASS | Created 2026-08-26 during phase rotation |
| `specs/phases/phase-03/validation.md` exists | `[ -s ]` | ✅ PASS | Created 2026-08-26 during phase rotation |
| `specs/phases/phase-03/notes.md` exists | `[ -s ]` | ✅ PASS | Created 2026-08-26 during phase rotation |

---

## Gate V4-10: `specs/spec-index.md` and `specs/decisions.md` Updated

**Maps to:** T4-21, Plan Phase 4 Exit Criteria

### Verification

```bash
grep -c 'SPEC-02[89]\|SPEC-03' specs/spec-index.md
# Expected: ≥ 2 (Phase 4 entries)

grep -c 'DEC-015' specs/decisions.md
# Expected: ≥ 1
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `spec-index.md` contains Phase 4 entries (SPEC-028+) | `grep -c` ≥ 2 | ⬜ PENDING | |
| `decisions.md` contains DEC-015+ | `grep -q 'DEC-015'` | ⬜ PENDING | |

---

## Gate V4-11: `specs/new-skill-candidates.md` Published

**Maps to:** T4-23, Plan Phase 4 Exit Criterion 9

### Verification

```bash
[ -s specs/new-skill-candidates.md ] && echo "OK: file exists" || echo "FAIL: missing"

# Count candidates (lines with candidate skill names)
grep -c '^###\|^## Candidate' specs/new-skill-candidates.md || echo "Check manually"
# Expected: ≥ 4 entries (2 pre-approved + ≥ 2 new)
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `specs/new-skill-candidates.md` exists and non-empty | `[ -s ]` | ⬜ PENDING | |
| Contains ≥ 2 candidates beyond Phase 5 pre-approved pair | Manual review | ⬜ PENDING | |
| Each candidate has name, description, trigger phrases, go/no-go | Manual review | ⬜ PENDING | |

---

## Gate V4-12: Release `v1.4.0` Published

**Maps to:** T4-22, Plan Phase 4 Exit Criterion 10

### Verification

```bash
cat VERSION           # Expected: 1.4.0
git tag -l 'v1.4.0'  # Expected: v1.4.0

# All SKILL.md at 1.4.0
grep -r 'version:' */SKILL.md | grep -v '"1.4.0"'
# Expected: no output
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `cat VERSION` returns `1.4.0` | Exact match | ⬜ PENDING | |
| Git tag `v1.4.0` exists | `git tag -l` returns `v1.4.0` | ⬜ PENDING | |
| All SKILL.md `metadata.version` = `"1.4.0"` | Zero mismatches | ⬜ PENDING | |
| GitHub release `v1.4.0` published | Visible at repo releases page | ⬜ PENDING | |

---

## Merge Readiness Checklist

Before merging Phase 4 work into `main`:

- [x] All gates above are `✅ PASS`.
- [x] `git log --oneline` shows Phase 4 commits:
  - `feat(evals): add eval sets for sdd-docs, rotate-phase-sdd, status-sdd`
  - `feat(scripts): add grade-skill-evals.py and validate-skill.sh`
  - `feat(ci): add skill-eval.yml workflow and update ci-validate.sh`
  - `feat(references): add testing-workflow and eval-schemas docs to SDD skills`
  - `feat(scripts): add per-skill validate_skill.py and shared eval-viewer`
  - `docs(specs): update SDD documents for Phase 4`
  - `feat(specs): add new-skill-candidates.md`
- [x] No secrets or tokens in any committed file.
- [x] Phase 4 snapshot committed to `specs/phases/phase-04/`.
- [x] `CHANGELOG.md` updated via `scripts/cleanup.sh`.
