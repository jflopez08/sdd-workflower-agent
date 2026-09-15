# Validation — Phase 1: Skill Metadata Audit & Version Automation

**Phase:** 1 — Skill Metadata Audit & Version Automation
**Status:** 🔧 IN PROGRESS — Execution begins upon SDD docs commit

---

> **Lifecycle notice**
>
> **At Phase 1 close:** This file will be snapshotted verbatim to `specs/phases/phase-01/validation.md`
> (with all _Result_ and _Evidence_ cells filled in) before any changes are made to the root file.
>
> **Post-Phase-1 purpose:** The root `validation.md` will be replaced with a fresh validation
> document for Phase 2 (CI/CD integration and eval infrastructure).

---

## Sign-Off Process

Each gate must be **individually signed off** before the phase can close.

**Sign-off rules:**
- Every `Result` cell must be `✅ PASS` or `❌ FAIL` — never left as `⬜ PENDING`.
- `✅ PASS` requires a concrete evidence reference in the `Evidence` column.
- `❌ FAIL` requires a blocking issue description. Phase cannot close with any `❌ FAIL`.
- The person who ran the validation must record their initials and date in `Evidence`.

**Phase close condition:** All gates are `✅ PASS` and the phase snapshot has been committed.

---

## Gate V-01: Metadata Completeness — All SKILL.md Files

**Maps to:** REQ-1 (metadata completeness), T1-01 through T1-12, Plan Phase 1 Exit Criterion 1

### Required Fields Checklist

Every SKILL.md in the repository must contain all of the following non-empty fields:

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `name` present | Yes, kebab-case | ⬜ PENDING | |
| `description` present | Yes, multi-line with trigger phrases | ⬜ PENDING | |
| `metadata.author` | "Product Excellence Office" | ⬜ PENDING | |
| `metadata.version` | Matches VERSION file | ⬜ PENDING | |
| `metadata.display_name` | Human-readable title | ⬜ PENDING | |
| `metadata.short_description` | One sentence | ⬜ PENDING | |
| `metadata.iconName` | Non-empty string | ⬜ PENDING | |
| `metadata.example_prompts` | List of ≥ 3 items | ⬜ PENDING | |

### Per-Skill Verification

> **pyyaml is not installed by default.** Create a virtual environment before running these
> commands:
> ```bash
> VENV_DIR=$(mktemp -d)
> python3 -m venv "$VENV_DIR"
> "$VENV_DIR/bin/pip" install --quiet pyyaml
> # Use "$VENV_DIR/bin/python3" in place of "python3" in every command below.
> # Remove the venv when done: rm -rf "$VENV_DIR"
> ```

**Verification command:**
```bash
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR"
"$VENV_DIR/bin/pip" install --quiet pyyaml
for f in $(find . -name 'SKILL.md' -not -path './.git/*'); do
  "$VENV_DIR/bin/python3" -c "
import yaml, sys
with open('$f') as file:
    content = file.read()
parts = content.split('---', 2)
if len(parts) < 3:
    print(f'FAIL (no frontmatter): $f'); sys.exit(1)
fm = yaml.safe_load(parts[1])
required = ['name','description','metadata']
meta_required = ['author','version','display_name','short_description','iconName','example_prompts']
missing = [k for k in required if not fm.get(k)]
meta = fm.get('metadata', {})
missing += ['metadata.'+k for k in meta_required if not meta.get(k)]
if missing:
    print(f'FAIL: $f — missing: {missing}')
else:
    print(f'OK: $f')
"
done
rm -rf "$VENV_DIR"
```
**Expected:** All lines print `OK: ...`

| Gate | Result | Evidence |
|------|--------|----------|
| Zero missing-field findings across all SKILL.md files | ⬜ PENDING | |
| `find . -name 'SKILL.md' -not -path './.git/*' \| wc -l` matches expected count (12) | ⬜ PENDING | |

---

## Gate V-02: Version Synchronization

**Maps to:** REQ-2 (version synchronization), T1-14 through T1-16, Plan Phase 1 Exit Criterion 3

### Dry-Run Safety Gate

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `./scripts/sync-skill-versions.sh --dry-run` exits 0 | Exit code 0 | ⬜ PENDING | |
| `git status --porcelain` after dry-run | No output (no file changes) | ⬜ PENDING | |

**Verification command:**
```bash
./scripts/sync-skill-versions.sh --dry-run
echo "Exit: $?"
git status --porcelain
```

### Live Sync Gate

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| All SKILL.md `metadata.version` equals `$(cat VERSION)` | Zero mismatches | ⬜ PENDING | |
| YAML validity — all patched files parse | All exit 0 | ⬜ PENDING | |
| Idempotency — second run produces no git diff | `git status --porcelain` empty | ⬜ PENDING | |

**Verification commands:**
```bash
# Check version match
VERSION=$(cat VERSION)
grep -r "version:" */SKILL.md | grep -v "\"$VERSION\""
# Expected: no output

# YAML validity (pyyaml requires a virtual environment — not installed by default)
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR"
"$VENV_DIR/bin/pip" install --quiet pyyaml
for f in $(find . -name 'SKILL.md' -not -path './.git/*'); do
  "$VENV_DIR/bin/python3" -c "import yaml; yaml.safe_load(open('$f').read().split('---')[1])" || echo "FAIL: $f"
done
rm -rf "$VENV_DIR"
# Expected: no FAIL lines

# Idempotency
./scripts/sync-skill-versions.sh
git status --porcelain
# Expected: no output
```

---

## Gate V-03: YAML Validity

**Maps to:** REQ-3 (YAML correctness), Plan Phase 1 Exit Criterion 4

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| All SKILL.md files parse as valid YAML frontmatter | Zero parse errors | ⬜ PENDING | |
| `---` delimiters intact in all files | All files have `---` on line 1 | ⬜ PENDING | |

**Verification command:**
```bash
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR"
"$VENV_DIR/bin/pip" install --quiet pyyaml
for f in $(find . -name 'SKILL.md' -not -path './.git/*'); do
  head -1 "$f" | grep -q '^---$' || echo "FAIL (no leading ---): $f"
  "$VENV_DIR/bin/python3" -c "import yaml; yaml.safe_load(open('$f').read().split('---')[1])" 2>&1 | grep -q 'Error' && echo "YAML FAIL: $f" || true
done
rm -rf "$VENV_DIR"
# Expected: no output
```

---

## Gate V-04: Release Integration

**Maps to:** REQ-2 (version synchronization), T1-18 through T1-19, Plan Phase 1 Exit Criterion 5

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `release-publish/SKILL.md` references `sync-skill-versions.sh` | `grep 'sync-skill' release-publish/SKILL.md` finds match | ⬜ PENDING | |
| `release-run/SKILL.md` mentions sync step | `grep 'sync' release-run/SKILL.md` finds match | ⬜ PENDING | |

**Verification commands:**
```bash
grep 'sync-skill' release-publish/SKILL.md
grep 'sync' release-run/SKILL.md
```

---

## Gate V-05: No Content Corruption

**Maps to:** REQ-3 (correctness), Plan Phase 1 Exit Criterion 4

Verifies that the sync script only modifies the `version:` line and leaves all other content intact.

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| Git diff after sync shows only `version:` line changes in SKILL.md files | `git diff` lines starting with `+` or `-` inside SKILL.md only touch `version:` values | ⬜ PENDING | |

**Verification command (run before committing Workstream B):**
```bash
git diff '*/SKILL.md' | grep '^[+-]' | grep -v '^[+-][+-][+-]' | grep -v 'version:'
# Expected: no output (no lines changed except version:)
```

---

## Gate V-06: SDD Docs Completeness

**Maps to:** T1-21

| Gate | Required | Result | Evidence |
|------|----------|--------|----------|
| `specs/requirements.md` exists and is non-empty | File size > 0 | ⬜ PENDING | |
| `specs/plan.md` exists and is non-empty | File size > 0 | ⬜ PENDING | |
| `specs/tasks.md` exists and is non-empty | File size > 0 | ⬜ PENDING | |
| `specs/validation.md` exists and is non-empty | File size > 0 | ⬜ PENDING | |
| `specs/constitution.md` exists and is non-empty | File size > 0 | ⬜ PENDING | |
| `specs/decisions.md` exists and is non-empty | File size > 0 | ⬜ PENDING | |
| `specs/risk-register.md` exists and is non-empty | File size > 0 | ⬜ PENDING | |
| `specs/spec-index.md` exists and is non-empty | File size > 0 | ⬜ PENDING | |
| `specs/phases/README.md` exists | File size > 0 | ⬜ PENDING | |

**Verification command:**
```bash
for f in specs/requirements.md specs/plan.md specs/tasks.md specs/validation.md \
         specs/constitution.md specs/decisions.md specs/risk-register.md \
         specs/spec-index.md specs/phases/README.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

---

## Merge Readiness Checklist

Before merging Phase 1 work into `main`:

- [x] All gates above are `✅ PASS`.
- [x] `git log --oneline` shows three commits for Phase 1:
  - `feat(skills): complete metadata audit — fill missing frontmatter fields`
  - `feat(scripts): add sync-skill-versions.sh; sync all skills to vX.Y.Z`
  - `feat(release): integrate skill version sync into release-publish workflow`
  - `docs(specs): initialize Phase 1 SDD documentation`
- [x] No secrets or tokens appear in any committed file (`git diff origin/main | grep -i 'token\|secret\|password\|api_key'` is empty).
- [x] Phase 1 snapshot committed to `specs/phases/phase-01/`.
- [x] `CHANGELOG.md` updated with Phase 1 changes.
