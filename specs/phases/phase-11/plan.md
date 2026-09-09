# SDD Workflow Skills — Multi-Phase Roadmap

## Roadmap Overview

| Phase | Title | Status | Version Range |
|-------|-------|--------|---------------|
| Phase 1 | Skill Metadata Audit & Version Automation | ✅ Complete | v1.0.0 → v1.1.0 |
| Phase 2 | CI/CD Integration, Install Scripts & Skill Distribution | ✅ Complete | v1.1.0 → v1.2.0 |
| Phase 3 | Script Modernization & Skill Enhancement | ✅ Complete | v1.2.0 → v1.3.0 |
| Phase 4 | Eval Infrastructure & Skill Quality Validation | ✅ Complete | v1.3.0 → v1.4.0 |
| Phase 5 | New Skills, Subagent Personas & Workflow Completion | ✅ Complete | v1.4.0 → v1.5.0 |
| Phase 6 | Release Skill Enhancement & Script Templates | ✅ Complete | v1.5.0 → v1.6.0 |
| Phase 7 | CHANGELOG Format Enforcement & Release Skill Eval Infrastructure | ✅ Complete | v1.6.0 → v1.7.0 |
| Phase 8 | Subagent Personas for Release Skills & Deferred Skill Candidates | ✅ Complete | v1.7.0 → v1.8.0 |
| Phase 9 | `quick-commit` Skill Enhancement | ✅ Complete | v1.8.0 → v1.9.0 |
| Phase 10 | `go-qa` Skill Enhancement | ✅ Complete | v1.9.0 → v1.10.0 |
| Phase 11 | `rust-qa` Skill Enhancement | ✅ Complete | v1.10.0 → v1.11.0 |

### Phase Dependencies

- Phase 2 depends on Phase 1: the version-sync script must be proven correct locally before
  being wired into GitHub Actions.
- Phase 3 depends on Phase 2: the CI/CD scripts and install scripts must be complete before
  the script modernization workstream refactors them.
- Phase 4 depends on Phase 3: skill SKILL.md enhancements must be complete before eval sets
  can be written against the stabilized content.
- Phase 5 depends on Phase 4: new skills must pass the eval infrastructure before shipping.
- Phase 6 depends on Phase 5: new skills, agent personas and workflows must pass the eval infrastructure before enhancing the release skills.
- Phase 7 depends on Phase 6: release skill `references/` subdirectories must be complete
  before eval sets can be written and CI validation added.
- Phase 8 depends on Phase 7: Phase 7 eval results are the primary evidence for go/no-go
  decisions on agent personas and deferred skill candidates.
- Phase 9 depends on Phase 8: Phase 8 must be complete (v1.8.0 released) before Phase 9 work
  begins.
- Phase 10 depends on Phase 9: Phase 9 must be complete (v1.9.0 released) before Phase 10 work
  begins.
- Phase 11 depends on Phase 10: Phase 10 must be complete (v1.10.0 released) before Phase 11
  work begins.

---

## Architecture Overview

### System Components

```
sdd-workflow/
├── SKILL.md files          # One per skill directory; frontmatter = metadata contract
├── VERSION                 # Single source of version truth ("1.0.0", no v prefix)
├── CHANGELOG.md            # Keep a Changelog format; updated per release
├── agents/                 # Agent persona YAML files for subagent-enhanced skills
│                           # (use persona-creator skill before authoring — see §7.6)
├── scripts/
│   ├── sync-skill-versions.sh   # [Phase 1] Updates metadata.version in all SKILL.md files
│   ├── ci-lint.sh               # [Phase 2] Metadata completeness + YAML validity lint gate
│   └── ci-release.sh            # [Phase 2] Full release pipeline (tag → sync → push → GH release)
├── install.sh              # [Phase 2] macOS/Linux skill + agent installer
├── install.ps1             # [Phase 2] Windows skill + agent installer
├── docs/
│   └── INSTALL.md          # [Phase 2] Installation guide
├── .github/
│   └── workflows/
│       ├── skill-lint.yml  # [Phase 2] PR gate: metadata lint on every PR
│       └── release.yml     # [Phase 2] Release gate: version sync + GH release on tag push
└── specs/                  # SDD specification documents (this folder)
```

### Component Responsibilities

| Component | Responsibility |
|-----------|----------------|
| `SKILL.md` frontmatter | Declares skill identity, metadata, and trigger patterns |
| `VERSION` file | Single version source of truth for the repository |
| `sync-skill-versions.sh` | Reads VERSION, patches `metadata.version` in every SKILL.md |
| `ci-lint.sh` | Validates metadata completeness + YAML validity; called from CI and locally |
| `ci-release.sh` | Full release pipeline: preflight → sync → tag → push → GitHub release |
| `install.sh` | Installs all skills into `~/.bob/skills/` and agents into `~/.bob/agents/` |
| `install.ps1` | Windows equivalent of `install.sh` |
| `release-prepare` skill | Analyzes git log, proposes version bump, writes RELEASE_NOTES.md |
| `release-publish` skill | Tags the repo, runs build/release scripts |
| `release-run` skill | Orchestrates prepare → review → publish end-to-end |
| `agents/` directory | Holds persona YAML files for skills that use subagents; governed by DEC-008 |

### Data Flow

```
git tag vX.Y.Z
     │
     ▼
release-publish / ci-release.sh runs sync-skill-versions.sh
     │
     ▼
VERSION file read  →  version string extracted
     │
     ▼
Each SKILL.md  →  metadata.version: "X.Y.Z"  (patch-in-place)
     │
     ▼
git commit "chore: sync skill versions to vX.Y.Z"
     │
     ▼
GitHub Actions release.yml uploads GitHub Release (tag-triggered)

━━━━ Install flow ━━━━

User: curl -fsSL .../install.sh | bash
     │
     ▼
Script fetches latest GitHub release tag (or uses $VERSION env var)
     │
     ▼
Clones repository at that tag (or downloads source tarball)
     │
     ▼
Copies skill dirs  →  ~/.bob/skills/<skill-name>/
Copies agents/     →  ~/.bob/agents/
     │
     ▼
Prints confirmation + list of installed skills
```

---

## Data Model

### Entities

#### SKILL.md Frontmatter (required fields)

```yaml
---
name: <kebab-case>               # Unique skill identifier
description: >-                  # One+ sentence; trigger phrases included
  ...
metadata:
  author: <string>               # e.g. "Product Excellence Office"
  version: "<semver>"            # e.g. "1.0.0" — synced by release script
  display_name: <string>         # Human-readable title
  short_description: <string>    # One sentence shown in skill list UI
  iconName: <string>             # Icon identifier (e.g. "notebook", "tools")
  example_prompts:               # 3-5 example invocations
    - "..."
---
```

Optional metadata fields (allowed, not required):
- `argument-hint`: Short hint shown in command palette (e.g. `"[version, e.g. v1.9.0]"`)
- `user-invocable`: Boolean (default true)
- `disable-model-invocation`: Boolean (default false)

#### VERSION File

Plain text, single line, no `v` prefix. Example: `1.0.0`

### Invariants

- `metadata.version` in every SKILL.md must always equal the content of the `VERSION` file
  after a release commit.
- The `---` YAML frontmatter delimiters must always appear on their own lines (no trailing
  content on the same line as `---`).
- `name` must be kebab-case and match the containing directory name.

### Data Lifecycle

1. **Initial authoring**: `metadata.version` is set to `"1.0"` (placeholder) by the author.
2. **First release commit**: `sync-skill-versions.sh` overwrites placeholder with
   authoritative version from VERSION file.
3. **Subsequent releases**: Script applies in-place patch; only the version value changes.

---

## Interfaces & API Contracts

### `scripts/sync-skill-versions.sh` Interface

```bash
# Usage
./scripts/sync-skill-versions.sh [--dry-run]

# Exit codes
0   All SKILL.md files updated (or already up-to-date)
1   VERSION file not found
2   At least one SKILL.md produced invalid YAML after patching

# Dry-run output format
[DRY RUN] Would update: git-workflows/SKILL.md  1.0 -> 1.1.0
```

### SKILL.md Metadata Audit Output

The Phase 1 metadata audit (agent-assisted) produces findings in this format for each file:

```
FILE: <skill-dir>/SKILL.md
  MISSING: metadata.iconName
  MISSING: metadata.example_prompts
  MALFORMED: description (too short, no trigger phrases)
  OK: name, author, version, display_name, short_description
```

### Error Responses

| Condition | Script Behavior |
|-----------|-----------------|
| VERSION file missing | Print error, exit 1 |
| SKILL.md has no frontmatter | Print warning, skip file, continue |
| Post-patch YAML invalid | Print error with file path, exit 2 |
| version: line not found | Print warning, append version line after last metadata field |

---

## Failure Modes & Resilience

### Script Idempotency

The `sync-skill-versions.sh` script must be safe to run multiple times. If the version in
SKILL.md already matches VERSION, the file is not written (no git diff). This is verified
by comparing the `version:` value before and after substitution.

### Partial Failure Handling

If patching fails for one SKILL.md (e.g. invalid YAML produced), the script prints an error
and exits with code 2. It does not roll back already-written files — the caller (release
pipeline) is responsible for running `git checkout -- .` if the release should be aborted.

### Dry-Run Safety

The `--dry-run` flag makes the script completely read-only. It prints what would change but
writes nothing. This allows safe preview before a release commit.

---

## Security & Privacy

### Sensitive Data Handling

- No credentials, tokens, or API keys appear in any SKILL.md file or in the version-sync script.
- The VERSION file contains only a semver string.

### Logging Rules

- The script prints one line per modified file to stdout.
- Errors print to stderr.
- No file contents are printed to stdout (only file paths and version values).

---

## Observability

### Script Logging

```
Syncing skill versions to 1.1.0...
  Updated: git-workflows/SKILL.md
  Skipped (already 1.1.0): sdd-docs/SKILL.md
Done. 11 updated, 1 skipped.
```

### Validation

After every release commit, the CI/CD pipeline (Phase 2) or the release engineer manually
verifies that all SKILL.md files have the correct `metadata.version` using:

```bash
grep -r 'version:' */SKILL.md | grep -v '1.1.0'
# Should produce no output
```

> **pyyaml / virtual environment requirement:** `pyyaml` is not installed by default on
> macOS or many Linux distributions. All YAML validation commands that import `yaml` must
> use a virtual environment:
> ```bash
> VENV_DIR=$(mktemp -d)
> python3 -m venv "$VENV_DIR"
> "$VENV_DIR/bin/pip" install --quiet pyyaml
> # Use "$VENV_DIR/bin/python3" for any "import yaml" commands.
> rm -rf "$VENV_DIR"
> ```
> The `sync-skill-versions.sh` script itself does not import `yaml` — it uses pure regex
> patching — so it does **not** require this virtual environment.

---

## Risks & Tradeoffs

### Technical Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-01 | `sed` behavior differs between macOS and GNU | M | M | Use `sed -i ''` (macOS) with fallback `sed -i` (Linux); or use `python3` for in-place edit |
| R-02 | SKILL.md body accidentally truncated by script | H | L | Script only modifies the `version:` line inside `---` delimiters; validate post-patch with `python3 yaml.safe_load` |
| R-03 | New skills added after Phase 1 audit miss metadata fields | M | M | Add lint check in Phase 2 CI gate |
| R-04 | `version:` appears in SKILL.md body (not just frontmatter) | L | L | Script only operates within first `---...---` block |

### Operational Risks

| ID | Risk | Mitigation |
|----|------|------------|
| R-05 | Release engineer forgets to run sync script | Integrate sync call into `release-publish` skill (Phase 1 exit criteria) |
| R-06 | VERSION file diverges from latest git tag | `release-publish` writes VERSION before tagging; enforced by script |

---

## Phase 11 — `rust-qa` Skill Enhancement

**Target Release:** v1.11.0
**Status:** ✅ Complete
**Depends On:** Phase 10 complete (v1.10.0 released)

### Objectives

- Slim `rust-qa/SKILL.md` to ≤ 500 lines by extracting heavy reference content into companion
  files under `references/`, `templates/`, and `scripts/`.
- Provide Rust-specific scaffolding for clippy, rustfmt, criterion, and proptest.
- Introduce a headless `rust-qa-runner` agent persona for CI-quality reporting.
- Add eval infrastructure so `rust-qa` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Rewrite `rust-qa/SKILL.md` (activate `skill-creator` first — §7.5) to ≤ 500 lines.
  Move full clippy config blocks, CI YAML, criterion benchmark templates, and unsafe-code
  guidelines into reference files. Version bumped to `"1.11.0"` in frontmatter; run
  `scripts/sync-skill-versions.sh` at release time.

#### Workstream B — Reference Files

- **B1** — `rust-qa/references/testing-patterns.md` — unit tests, integration tests, doc tests,
  async testing, property-based tests with proptest, and test fixture helpers with full examples.
- **B2** — `rust-qa/references/linting-config.md` — full `clippy.toml` and `rustfmt.toml`
  reference with rationale; common clippy lint categories and known false-positive workarounds.
- **B3** — `rust-qa/references/ci-templates.md` — GitHub Actions and GitLab CI templates for
  `cargo test`, `cargo clippy`, `cargo fmt --check`, and criterion benchmark runs.
- **B4** — `rust-qa/references/unsafe-guidelines.md` — when unsafe is justified, required safety
  comments, ownership invariant documentation, and audit checklist.

#### Workstream C — Templates

- **C1** — `rust-qa/templates/unit_test.rs` — annotated unit test module stub with AAA pattern,
  error testing, and `#[cfg(test)]` block.
- **C2** — `rust-qa/templates/clippy.toml` — opinionated clippy config with commented rationale.
- **C3** — `rust-qa/templates/rustfmt.toml` — opinionated rustfmt config.
- **C4** — `rust-qa/templates/criterion_bench.rs` — criterion benchmark scaffold with
  `black_box` usage and throughput measurement example.

#### Workstream D — Scripts

- **D1** — `rust-qa/scripts/bootstrap_qa.sh` — idempotent script that ensures `clippy` and
  `rustfmt` are installed via `rustup component add`, writes template config files if absent,
  and configures pre-commit hooks. Must be cross-platform (macOS + Linux).
- **D2** — `rust-qa/scripts/run_checks.sh` — runs `cargo fmt --check`, `cargo clippy -- -D warnings`,
  `cargo test`, and optionally `cargo tarpaulin` for coverage; exits non-zero on any failure
  with a per-check summary.

#### Workstream E — Agent Persona

- **E1** — `agents/rust-qa-runner.yaml` — headless agent that accepts a Rust workspace path
  and a scope (unit / clippy / all); runs `run_checks.sh`; returns a structured report with
  sections: Test Results, Clippy Findings, Format Issues, Coverage, Unsafe Usage, and Blocking
  Issues. Activate `persona-creator` skill before authoring (§7.6). Agent disposition recorded
  in `specs/decisions.md` as DEC-023.

#### Workstream F — Eval Infrastructure

- **F1** — `rust-qa/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) write unit tests for a Rust module using AAA pattern, (2) configure clippy with strict
  settings, (3) add criterion benchmarks, (4) set up property-based tests with proptest,
  (5) configure pre-commit hooks for Rust, (6) interpret a clippy warning output and apply
  the suggested fix.
- **F2** — `rust-qa/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **F3** — `rust-qa/eval-viewer/` — copy shared eval-viewer pattern.
- **F4** — `rust-qa/scripts/validate_skill.py` — per-skill validation wrapper.
- **F5** — Update `scripts/ci-validate.sh` to include `rust-qa` in the eval pass.

#### Workstream G — SDD Docs Phase 11

- Update `specs/spec-index.md` with SPEC-058–SPEC-062.
- Update `specs/tasks.md` with Phase 11 tasks.
- Update `specs/validation.md` with Phase 11 validation gates.
- Update `specs/decisions.md` with DEC-023 (rust-qa-runner disposition).
- Update `specs/risk-register.md` with risks R-13 and R-14 (see Risks below).
- Snapshot Phase 10 → `specs/phases/phase-10/` and rotate root files.
- Cut `v1.11.0` release.

### Interfaces

#### `rust-qa/scripts/bootstrap_qa.sh` Interface

```bash
# Usage
bash rust-qa/scripts/bootstrap_qa.sh [--workspace <path>] [--dry-run] [--force]

# Exit codes
0   Bootstrap complete (or already up-to-date)
1   rustup not found — cannot install components
2   Template write failed (permissions error)

# Flags
--workspace <path>   Target a specific Rust workspace (default: current directory)
--dry-run            Print actions without writing any files
--force              Overwrite existing clippy.toml / rustfmt.toml (skips [SKIP] guard)

# Dry-run output format
[DRY RUN] Would run: rustup component add clippy rustfmt
[DRY RUN] Would write: <workspace>/clippy.toml (template)
[SKIP] clippy.toml already exists — not overwriting (use --force to overwrite)
```

#### `rust-qa/scripts/run_checks.sh` Interface

```bash
# Usage
bash rust-qa/scripts/run_checks.sh [--workspace <path>] [--scope unit|clippy|all] [--coverage]

# Exit codes
0   All checks passed
1   One or more checks failed — summary printed to stdout

# Output format
[PASS] cargo fmt --check
[FAIL] cargo clippy -- -D warnings: 2 warnings promoted to errors
[PASS] cargo test
[INFO] Coverage: run with --coverage to enable tarpaulin
```

### Failure Modes

| Scenario | Behaviour |
|----------|-----------|
| `bootstrap_qa.sh` run without `rustup` on PATH | Exits 1 with message: `ERROR: rustup not found; install from https://rustup.rs` |
| `bootstrap_qa.sh` detects existing `clippy.toml` or `rustfmt.toml` | Skips write, prints `[SKIP]`; never overwrites without `--force` |
| `run_checks.sh` run against a workspace that does not compile | Runs `cargo check` first; if it fails, marks all downstream checks as `[SKIP]` and exits 1 |
| `cargo tarpaulin` not installed when `--coverage` is requested | Prints installation hint; skips coverage without failing the overall run |

### Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-13 | `rust-qa-runner` agent invoked against a workspace using nightly-only features without the correct toolchain pinned | M | L | `run_checks.sh` emits the active toolchain from `rustup show active-toolchain` in its output header; agent schema surfaces this in Blocking Issues |
| R-14 | `clippy.toml` template uses lint rules not available in the user's toolchain version | L | M | Template header documents the minimum stable Rust version required; `bootstrap_qa.sh` warns if `rustc --version` is below the minimum |

### Non-Goals for Phase 11

- Do **not** add MIRI or address-sanitizer integration in this phase.
- Do **not** create a custom derive macro testing guide.
- Do **not** change the skill's frontmatter `name` field.

### Dependencies

- Phase 10 must be complete.
- `skill-creator` must be activated before modifying `rust-qa/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring `agents/rust-qa-runner.yaml` (§7.6).
- `scripts/ci-validate.sh` must be passing for `rust-qa` before adding it to the CI eval gate.

### Exit Criteria

- [x] `rust-qa/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [x] `rust-qa/references/testing-patterns.md`, `linting-config.md`, `ci-templates.md`, and `unsafe-guidelines.md` exist.
- [x] `rust-qa/templates/unit_test.rs`, `clippy.toml`, `rustfmt.toml`, and `criterion_bench.rs` exist.
- [x] `rust-qa/scripts/bootstrap_qa.sh` exits 0 on a fresh Rust workspace and skips existing configs.
- [x] `rust-qa/scripts/run_checks.sh` exits 0 on a passing workspace and non-zero on failures.
- [x] `agents/rust-qa-runner.yaml` exists and passes `scripts/validate_agent.py`.
- [x] `rust-qa/evals/evals.json` contains 6 prompts and all pass the grader.
- [x] `rust-qa/evals/train.json` contains ≥ 20 entries.
- [x] `scripts/ci-validate.sh` includes `rust-qa` in its eval pass.
- [x] `specs/decisions.md` contains DEC-023.
- [x] `specs/risk-register.md` contains R-13 and R-14.
- [x] `specs/spec-index.md` updated with SPEC-058–SPEC-062.
- [x] `v1.11.0` tag published and GitHub release visible.

---