# Validation — Phase 3: Script Modernization & Skill Enhancement

**Phase:** 3 — Script Modernization & Skill Enhancement
**Status:** ⬜ IN PROGRESS — Phase 3 execution in progress
**Target tag:** `v1.3.0`

> **Phase 2 validation** is archived at [`specs/phases/phase-02/validation.md`](phases/phase-02/validation.md).

---

> **Lifecycle notice**
>
> **At Phase 3 close:** This file will be snapshotted verbatim to `specs/phases/phase-03/validation.md`
> before any changes are made to the root file.

---

## Sign-Off Process

- Every `Result` cell must be `✅ PASS` or `❌ FAIL`.
- `✅ PASS` requires a concrete evidence reference.
- `❌ FAIL` requires a blocking issue description. Phase cannot close with any `❌ FAIL`.

---

## Gate V3-01: `scripts/cleanup.sh` — Functional

**Maps to:** T3-01, Plan Phase 3 Exit Criterion 1

### Verification

```bash
chmod +x scripts/cleanup.sh
./scripts/cleanup.sh --dry-run
echo "Dry-run exit: $?"
# Expected: [DRY-RUN] line printed, exit 0, CHANGELOG.md unchanged
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `scripts/cleanup.sh` exists and is executable | `ls -la scripts/cleanup.sh` | ⬜ PENDING | |
| `--dry-run` exits 0 | `echo $?` → `0` | ⬜ PENDING | |
| `--dry-run` prints `[DRY-RUN]` line | Output visible | ⬜ PENDING | |
| `--dry-run` makes no file changes | `git diff` shows nothing | ⬜ PENDING | |
| Live run prepends RELEASE_NOTES.md into CHANGELOG.md | `head -30 CHANGELOG.md` shows notes | ⬜ PENDING | |

---

## Gate V3-02: `scripts/ci-validate.sh` — Functional

**Maps to:** T3-02, Plan Phase 3 Exit Criterion 2

### Verification

```bash
chmod +x scripts/ci-validate.sh
./scripts/ci-validate.sh
echo "Exit: $?"
# Expected: all OK: lines, exit 0
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `scripts/ci-validate.sh` exists and is executable | `ls -la scripts/ci-validate.sh` | ⬜ PENDING | |
| All SKILL.md files print `OK:` | Zero `FAIL:` lines | ⬜ PENDING | |
| Script exits 0 on clean repo | `echo $?` → `0` | ⬜ PENDING | |
| Corrupt SKILL.md detected (negative test) | Script prints `FAIL:` and exits 1 | ⬜ PENDING | |

### Negative Test

```bash
cp git-workflows/SKILL.md git-workflows/SKILL.md.bak
python3 -c "
content = open('git-workflows/SKILL.md').read()
parts = content.split('---', 2)
import re; parts[1] = re.sub(r'  iconName:.*\n', '', parts[1])
open('git-workflows/SKILL.md', 'w').write('---'.join(parts))
"
./scripts/ci-validate.sh; echo "Exit: $?"
# Expected: FAIL line printed, exit 1
cp git-workflows/SKILL.md.bak git-workflows/SKILL.md && rm git-workflows/SKILL.md.bak
```

---

## Gate V3-03: `scripts/ci-release.sh` — Delegates to `ci-validate.sh`

**Maps to:** T3-03, Plan Phase 3 Exit Criterion 3

### Verification

```bash
grep 'ci-validate.sh' scripts/ci-release.sh
# Expected: one match in run_lint()

DRY_RUN=true ./scripts/ci-release.sh 1.3.0
echo "Dry-run exit: $?"
# Expected: all six steps print, exit 0
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `scripts/ci-release.sh` references `ci-validate.sh` | `grep` finds match | ⬜ PENDING | |
| No Python venv block in `ci-release.sh` | `grep -c 'python3 -m venv'` → `0` | ⬜ PENDING | |
| Dry-run exits 0 | `echo $?` → `0` | ⬜ PENDING | |

---

## Gate V3-04: SKILL.md Rewrites — Line Count & Content

**Maps to:** T3-04, T3-05, T3-06, Plan Phase 3 Exit Criteria 4–5

### Verification

```bash
for skill in sdd-docs rotate-phase-sdd status-sdd; do
  lines=$(wc -l < "${skill}/SKILL.md")
  echo "${skill}: ${lines} lines"
  [ "${lines}" -le 500 ] && echo "OK: ≤ 500" || echo "FAIL: > 500"
done

for skill in sdd-docs rotate-phase-sdd status-sdd; do
  grep -l 'Companion Skills\|companion skills' "${skill}/SKILL.md" && echo "OK: cross-skill ref" || echo "FAIL"
  grep -l 'Subagent\|subagent\|spawn_subagent' "${skill}/SKILL.md" && echo "OK: subagent ref" || echo "FAIL"
done
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `sdd-docs/SKILL.md` ≤ 500 lines | `wc -l` ≤ 500 | ⬜ PENDING | |
| `rotate-phase-sdd/SKILL.md` ≤ 500 lines | `wc -l` ≤ 500 | ⬜ PENDING | |
| `status-sdd/SKILL.md` ≤ 500 lines | `wc -l` ≤ 500 | ⬜ PENDING | |
| All three have `Companion Skills` section | `grep` matches | ⬜ PENDING | |
| All three have `Subagent Usage` section | `grep` matches | ⬜ PENDING | |
| YAML frontmatter valid for all three | `yaml.safe_load` exits 0 | ⬜ PENDING | |

### YAML Validity Check

```bash
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR" && "$VENV_DIR/bin/pip" install --quiet pyyaml
for skill in sdd-docs rotate-phase-sdd status-sdd; do
  "$VENV_DIR/bin/python3" -c "
import yaml
content = open('${skill}/SKILL.md').read()
yaml.safe_load(content.split('---')[1])
print('OK: ${skill}/SKILL.md')
" || echo "FAIL: ${skill}/SKILL.md"
done
rm -rf "$VENV_DIR"
```

---

## Gate V3-05: Reference & Template Files

**Maps to:** T3-07, T3-08, T3-09, T3-10, Plan Phase 3 Exit Criteria 6–7

### Verification

```bash
# sdd-docs references
for f in sdd-docs/references/doc-conventions.md \
          sdd-docs/references/cross-skill-map.md \
          sdd-docs/references/subagent-guide.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done

# sdd-docs templates
for f in sdd-docs/templates/requirements.md.template \
          sdd-docs/templates/plan.md.template \
          sdd-docs/templates/tasks.md.template \
          sdd-docs/templates/validation.md.template \
          sdd-docs/templates/constitution.md.template; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done

# rotate-phase-sdd references
for f in rotate-phase-sdd/references/phase-rotation-patterns.md \
          rotate-phase-sdd/references/subagent-guide.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done

# status-sdd references
for f in status-sdd/references/commit-patterns.md \
          status-sdd/references/subagent-guide.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `sdd-docs/references/` has 3 files | All `OK:` lines | ⬜ PENDING | |
| `sdd-docs/templates/` has 5 template files | All `OK:` lines | ⬜ PENDING | |
| `rotate-phase-sdd/references/` has 2 files | All `OK:` lines | ⬜ PENDING | |
| `status-sdd/references/` has 2 files | All `OK:` lines | ⬜ PENDING | |

---

## Gate V3-06: Agent Persona Files

**Maps to:** T3-11, T3-12, Plan Phase 3 Exit Criterion 8

### Verification

```bash
for f in agents/sdd-snapshot-agent.yaml agents/sdd-status-analyzer.yaml; do
  [ -s "$f" ] && echo "OK: $f exists" || echo "FAIL: $f missing"
  grep 'name:\|tools:' "$f" 2>/dev/null || echo "FAIL: missing fields in $f"
done
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `agents/sdd-snapshot-agent.yaml` exists and non-empty | `[ -s ]` passes | ⬜ PENDING | |
| `agents/sdd-status-analyzer.yaml` exists and non-empty | `[ -s ]` passes | ⬜ PENDING | |
| Both have `name:` and `tools:` fields | `grep` matches | ⬜ PENDING | |
| `sdd-snapshot-agent` uses `[read, write]` tools | `grep 'write'` matches | ⬜ PENDING | |
| `sdd-status-analyzer` uses `[read]` only | `grep 'tools:' \| grep -v 'write'` | ⬜ PENDING | |

---

## Gate V3-07: Phase 2 Snapshot

**Maps to:** T3-14, Plan Phase 3 Exit Criterion 9

### Verification

```bash
for f in specs/phases/phase-02/plan.md specs/phases/phase-02/tasks.md \
          specs/phases/phase-02/validation.md specs/phases/phase-02/notes.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `specs/phases/phase-02/plan.md` exists | `[ -s ]` | ⬜ PENDING | |
| `specs/phases/phase-02/tasks.md` exists | `[ -s ]` | ⬜ PENDING | |
| `specs/phases/phase-02/validation.md` exists | `[ -s ]` | ⬜ PENDING | |
| `specs/phases/phase-02/notes.md` exists | `[ -s ]` | ⬜ PENDING | |

---

## Gate V3-08: `specs/spec-index.md` and `specs/decisions.md` Updated

**Maps to:** T3-15, Plan Phase 3 Exit Criterion 10

### Verification

```bash
grep -c 'SPEC-02[4-7]' specs/spec-index.md
# Expected: ≥ 4

grep -c 'DEC-01[23]' specs/decisions.md
# Expected: ≥ 2
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `spec-index.md` contains Phase 3 entries (SPEC-024+) | `grep -c` ≥ 4 | ⬜ PENDING | |
| `decisions.md` contains DEC-012 | `grep -q 'DEC-012'` | ⬜ PENDING | |

---

## Gate V3-09: Release `v1.3.0` Published

**Maps to:** T3-16, Plan Phase 3 Exit Criterion 11

### Verification

```bash
cat VERSION           # Expected: 1.3.0
git tag -l 'v1.3.0'  # Expected: v1.3.0

# All SKILL.md at 1.3.0
grep -r 'version:' */SKILL.md | grep -v '"1.3.0"'
# Expected: no output
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `cat VERSION` returns `1.3.0` | Exact match | ⬜ PENDING | |
| Git tag `v1.3.0` exists | `git tag -l` returns `v1.3.0` | ⬜ PENDING | |
| All SKILL.md `metadata.version` = `"1.3.0"` | Zero mismatches | ⬜ PENDING | |
| GitHub release `v1.3.0` published | Visible at repo releases page | ⬜ PENDING | |

---

## Merge Readiness Checklist

Before merging Phase 3 work into `main`:

- [ ] All gates above are `✅ PASS`.
- [ ] `git log --oneline` shows Phase 3 commits:
  - `feat(scripts): add cleanup.sh and ci-validate.sh`
  - `refactor(scripts): ci-release delegates to ci-validate`
  - `feat(skills): rewrite sdd-docs, rotate-phase-sdd, status-sdd SKILL.md`
  - `feat(references): add references/ and templates/ to SDD skills`
  - `feat(agents): add sdd-snapshot-agent and sdd-status-analyzer`
  - `docs(specs): update SDD documents for Phase 3`
- [ ] No secrets or tokens in any committed file.
- [ ] Phase 3 snapshot committed to `specs/phases/phase-03/`.
- [ ] `CHANGELOG.md` updated via `scripts/cleanup.sh`.
- [ ] `install.sh` and `install.ps1` agent lists reference new agent files (if applicable).
