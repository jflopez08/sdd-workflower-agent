# Validation — Phase 2: CI/CD Integration, Install Scripts & Skill Distribution

**Phase:** 2 — CI/CD Integration, Install Scripts & Skill Distribution
**Status:** ⬜ IN PROGRESS — Execution begins after SDD docs are committed
**Target tag:** `v1.2.0`

> **Phase 1 validation** is archived at [`specs/phases/phase-01/validation.md`](phases/phase-01/validation.md).

---

> **Lifecycle notice**
>
> **At Phase 2 close:** This file will be snapshotted verbatim to `specs/phases/phase-02/validation.md`
> (with all _Result_ and _Evidence_ cells filled in) before any changes are made to the root file.
>
> **Post-Phase-2 purpose:** The root `validation.md` will be replaced with a fresh validation
> document for Phase 3.

---

## Sign-Off Process

Each gate must be **individually signed off** before the phase can close.

**Sign-off rules:**
- Every `Result` cell must be `✅ PASS` or `❌ FAIL` — never left as `⬜ PENDING`.
- `✅ PASS` requires a concrete evidence reference in the `Evidence` column.
- `❌ FAIL` requires a blocking issue description. Phase cannot close with any `❌ FAIL`.

**Phase close condition:** All gates are `✅ PASS` and the phase snapshot has been committed.

---

## Gate V2-01: CI Lint Script — Local Pass

**Maps to:** T2-01, Plan Phase 2 Exit Criterion 1

Verifies that `scripts/ci-lint.sh` exists, is executable, and passes against the current
repository (all SKILL.md files have correct metadata).

### Verification

```bash
chmod +x scripts/ci-lint.sh
./scripts/ci-lint.sh
echo "Exit: $?"
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `scripts/ci-lint.sh` exists and is executable | `ls -la scripts/ci-lint.sh` | ⬜ PENDING | |
| All SKILL.md files print `OK:` | Zero `FAIL:` lines | ⬜ PENDING | |
| Script exits 0 | `echo $?` → `0` | ⬜ PENDING | |

### Negative Test

```bash
# Temporarily corrupt a SKILL.md to confirm the script catches it
cp git-workflows/SKILL.md git-workflows/SKILL.md.bak
python3 -c "
content = open('git-workflows/SKILL.md').read()
parts = content.split('---', 2)
import re
parts[1] = re.sub(r'  iconName:.*\n', '', parts[1])
open('git-workflows/SKILL.md', 'w').write('---'.join(parts))
"
./scripts/ci-lint.sh; echo "Exit: $?"
# Expected: FAIL line printed, exit 1
cp git-workflows/SKILL.md.bak git-workflows/SKILL.md && rm git-workflows/SKILL.md.bak
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| Corrupt SKILL.md detected | Script prints `FAIL:` and exits non-zero | ⬜ PENDING | |

---

## Gate V2-02: CI Release Script — Dry-Run Pass

**Maps to:** T2-02, Plan Phase 2 Exit Criterion 5

Verifies that `scripts/ci-release.sh` exists, is executable, and the dry-run mode
completes all steps without error.

### Verification

```bash
chmod +x scripts/ci-release.sh
DRY_RUN=true ./scripts/ci-release.sh 1.2.0
echo "Exit: $?"
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `scripts/ci-release.sh` exists and is executable | `ls -la scripts/ci-release.sh` | ⬜ PENDING | |
| Dry-run exits 0 | `echo $?` → `0` | ⬜ PENDING | |
| Dry-run prints `[DRY_RUN]` for tag/push/release steps | Output visible in terminal | ⬜ PENDING | |
| Dry-run produces no git tag | `git tag -l 'v1.2.0'` returns empty | ⬜ PENDING | |

---

## Gate V2-03: GitHub Actions Workflows — YAML Validity

**Maps to:** T2-03, T2-04, Plan Phase 2 Exit Criterion 6

Verifies that both workflow files exist and contain valid YAML.

### Verification

```bash
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR" && "$VENV_DIR/bin/pip" install --quiet pyyaml

for f in .github/workflows/skill-lint.yml .github/workflows/release.yml; do
  [ -f "$f" ] && echo "EXISTS: $f" || echo "MISSING: $f"
  "$VENV_DIR/bin/python3" -c "import yaml; yaml.safe_load(open('$f').read())" \
    && echo "YAML OK: $f" || echo "YAML FAIL: $f"
done
rm -rf "$VENV_DIR"
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `.github/workflows/skill-lint.yml` exists | File present | ⬜ PENDING | |
| `.github/workflows/skill-lint.yml` is valid YAML | `yaml.safe_load` exits 0 | ⬜ PENDING | |
| `.github/workflows/release.yml` exists | File present | ⬜ PENDING | |
| `.github/workflows/release.yml` is valid YAML | `yaml.safe_load` exits 0 | ⬜ PENDING | |
| `skill-lint.yml` triggers on `pull_request` | `grep 'pull_request' .github/workflows/skill-lint.yml` | ⬜ PENDING | |
| `release.yml` triggers on `push` with `v*` tags | `grep "tags:" .github/workflows/release.yml` | ⬜ PENDING | |

---

## Gate V2-04: install.sh Functional (macOS / Linux)

**Maps to:** T2-05, Plan Phase 2 Exit Criterion 3

Verifies that `install.sh` installs all skills to an override `SKILLS_DIR` and agents to
`AGENTS_DIR` without error.

### Verification

```bash
chmod +x install.sh

# Test with override dirs to avoid touching the real ~/.bob
TEST_SKILLS=$(mktemp -d)/skills
TEST_AGENTS=$(mktemp -d)/agents

SKILLS_DIR="${TEST_SKILLS}" AGENTS_DIR="${TEST_AGENTS}" VERSION=v1.1.0 bash install.sh
echo "Install exit: $?"

echo "Skills installed:"
ls "${TEST_SKILLS}"

echo "Agents installed (empty if agents/ dir is empty):"
ls "${TEST_AGENTS}" 2>/dev/null || echo "(none)"
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `install.sh` exists and is executable | `ls -la install.sh` | ⬜ PENDING | |
| Install exits 0 | `echo $?` → `0` | ⬜ PENDING | |
| All 17 skill directories present in `SKILLS_DIR` | `ls` shows all 17 names | ⬜ PENDING | |
| Re-run is idempotent (no error on second run) | Second `bash install.sh` exits 0 | ⬜ PENDING | |

### Skills Checklist

All 17 skill directories must be present after install:

| Skill | Present | Evidence |
|-------|---------|----------|
| `git-workflows` | ⬜ | |
| `go-qa` | ⬜ | |
| `python-qa` | ⬜ | |
| `quick-commit` | ⬜ | |
| `release-notes` | ⬜ | |
| `release-prepare` | ⬜ | |
| `release-publish` | ⬜ | |
| `release-run` | ⬜ | |
| `rotate-phase-sdd` | ⬜ | |
| `rust-qa` | ⬜ | |
| `sdd-docs` | ⬜ | |
| `status-sdd` | ⬜ | |
| `task-commit` | ⬜ | |
| `task-implement` | ⬜ | |
| `task-merge` | ⬜ | |
| `task-run` | ⬜ | |
| `task-verify` | ⬜ | |

---

## Gate V2-05: install.ps1 Exists and Is Well-Formed

**Maps to:** T2-06, Plan Phase 2 Exit Criterion 4

Verifies that `install.ps1` exists and has the correct PowerShell structure. Full functional
testing requires a Windows environment and is validated manually.

### Verification

```bash
[ -f install.ps1 ] && echo "EXISTS" || echo "MISSING"
head -5 install.ps1
# Expected: #Requires -Version 5.1, [CmdletBinding()], etc.
grep -c "function" install.ps1
# Expected: ≥ 5 functions (Resolve-Version, Clone-Repo, Install-Skills, Install-Agents, Main)
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `install.ps1` exists | File present | ⬜ PENDING | |
| `#Requires -Version 5.1` present | `head -1 install.ps1` | ⬜ PENDING | |
| `Set-StrictMode` present | `grep 'StrictMode' install.ps1` | ⬜ PENDING | |
| `$HOME\.bob\skills` default path present | `grep '\.bob\\skills' install.ps1` | ⬜ PENDING | |
| `$HOME\.bob\agents` default path present | `grep '\.bob\\agents' install.ps1` | ⬜ PENDING | |
| All 17 skill names referenced | `grep -c 'task-verify\|sdd-docs\|git-workflows' install.ps1` ≥ 1 | ⬜ PENDING | |

---

## Gate V2-06: docs/INSTALL.md Completeness

**Maps to:** T2-07, Plan Phase 2 Exit Criterion 7

Verifies that the installation guide exists and covers all required sections.

### Verification

```bash
[ -s docs/INSTALL.md ] && echo "EXISTS and non-empty" || echo "FAIL"

# Check required section headings
for heading in "Quick Start" "Prerequisites" "Install a Specific Version" \
               "Windows" "What Gets Installed" "Upgrade" "Uninstall" "Troubleshooting"; do
  grep -qi "${heading}" docs/INSTALL.md && echo "OK: ${heading}" || echo "MISSING: ${heading}"
done

# Check all 17 skill names are mentioned
for skill in git-workflows go-qa python-qa quick-commit release-notes \
             release-prepare release-publish release-run rotate-phase-sdd \
             rust-qa sdd-docs status-sdd task-commit task-implement \
             task-merge task-run task-verify; do
  grep -q "${skill}" docs/INSTALL.md && echo "OK: ${skill}" || echo "MISSING: ${skill}"
done
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `docs/INSTALL.md` exists and is non-empty | `[ -s docs/INSTALL.md ]` | ⬜ PENDING | |
| Quick Start section present | `grep -qi 'quick start'` | ⬜ PENDING | |
| Prerequisites section present | `grep -qi 'prerequisites'` | ⬜ PENDING | |
| Windows / PowerShell section present | `grep -qi 'windows'` | ⬜ PENDING | |
| What Gets Installed section present | `grep -qi 'gets installed'` | ⬜ PENDING | |
| Uninstall section present | `grep -qi 'uninstall'` | ⬜ PENDING | |
| All 17 skill names mentioned | Zero `MISSING:` lines from skill loop above | ⬜ PENDING | |

---

## Gate V2-07: SDD Documents Updated

**Maps to:** T2-08, T2-09

Verifies that all Phase 2 SDD documents are present, non-empty, and reference Phase 2 content.

### Verification

```bash
for f in specs/plan.md specs/requirements.md specs/tasks.md specs/validation.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done

# Check Phase 2 content markers
grep -q "Phase 2" specs/plan.md && echo "OK: plan.md has Phase 2 content" || echo "FAIL"
grep -q "v1.2.0" specs/tasks.md && echo "OK: tasks.md targets v1.2.0" || echo "FAIL"
grep -q "V2-0" specs/validation.md && echo "OK: validation.md has Phase 2 gates" || echo "FAIL"
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `specs/plan.md` present and non-empty | `[ -s specs/plan.md ]` | ⬜ PENDING | |
| `specs/requirements.md` present and non-empty | `[ -s specs/requirements.md ]` | ⬜ PENDING | |
| `specs/tasks.md` present and non-empty | `[ -s specs/tasks.md ]` | ⬜ PENDING | |
| `specs/validation.md` present and non-empty (this file) | `[ -s specs/validation.md ]` | ⬜ PENDING | |
| `specs/plan.md` contains Phase 2 section | `grep -q 'Phase 2' specs/plan.md` | ⬜ PENDING | |
| `specs/tasks.md` targets v1.2.0 | `grep -q 'v1.2.0' specs/tasks.md` | ⬜ PENDING | |

---

## Gate V2-08: Release v1.2.0 Published

**Maps to:** T2-11, Plan Phase 2 Exit Criterion 8

Verifies the final Phase 2 release: VERSION file, all SKILL.md versions, git tag, and
GitHub release.

### Verification

```bash
# VERSION file
cat VERSION
# Expected: 1.2.0

# All SKILL.md files carry metadata.version: "1.2.0"
grep -r 'version:' */SKILL.md | grep -v '"1.2.0"'
# Expected: no output

# Git tag exists
git tag -l 'v1.2.0'
# Expected: v1.2.0

# YAML validity (all SKILL.md files)
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR" && "$VENV_DIR/bin/pip" install --quiet pyyaml
for f in $(find . -name 'SKILL.md' -not -path './.git/*'); do
  "$VENV_DIR/bin/python3" -c "import yaml; yaml.safe_load(open('$f').read().split('---')[1])" \
    && echo "OK: $f" || echo "FAIL: $f"
done
rm -rf "$VENV_DIR"
# Expected: all lines print OK:
```

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `cat VERSION` returns `1.2.0` | Exact match | ⬜ PENDING | |
| All SKILL.md `metadata.version` = `"1.2.0"` | Zero mismatches from grep | ⬜ PENDING | |
| All SKILL.md files are valid YAML | Zero FAIL lines | ⬜ PENDING | |
| Git tag `v1.2.0` exists | `git tag -l 'v1.2.0'` returns `v1.2.0` | ⬜ PENDING | |
| GitHub release `v1.2.0` published | Visible at repo releases page | ⬜ PENDING | |

---

## Merge Readiness Checklist

Before merging Phase 2 work into `main`:

- [ ] All gates above are `✅ PASS`.
- [ ] `git log --oneline` shows Phase 2 commits following Phase 1 commits:
  - `feat(scripts): add ci-lint.sh and ci-release.sh`
  - `feat(ci): add skill-lint.yml and release.yml workflows`
  - `feat: add install.sh and install.ps1`
  - `docs: add docs/INSTALL.md`
  - `docs(specs): update SDD documents for Phase 2`
- [ ] No secrets or tokens appear in any committed file.
- [ ] Phase 2 snapshot committed to `specs/phases/phase-02/`.
- [ ] `CHANGELOG.md` updated with Phase 2 changes.
- [ ] `install.sh` tested locally with a real GitHub release tag.
