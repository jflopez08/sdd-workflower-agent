# Current Tasks — SDD Workflow Skills

**Phase:** 18 — `task-verify` Skill Enhancement

**Version:** v1.17.0 → v1.18.0

**Target Release:** `v1.18.0`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> Snapshot created at phase close.
>
> **Phase 17 tasks** are archived in [`specs/phases/phase-17/tasks.md`](../phase-17/tasks.md).

---

## Phase 18 — `task-verify` Skill Enhancement

### Overview

Phase 18 slims `task-verify/SKILL.md` to ≤ 500 lines by extracting supporting content into
companion reference files, following the `external-references/persona-creator/` directory pattern,
adds companion skills cross-references, evaluates existing agent personas for reuse, and adds eval
infrastructure so `task-verify` participates in the CI eval gate.

**Workstreams:**
- **A**: SKILL.md Rewrite — 1 task
- **B**: Reference Files — 4 tasks
- **C**: Templates — 1 task
- **D**: Agent Personas — 2 tasks
- **E**: Eval Infrastructure — 5 tasks
- **F**: SDD Docs Phase 18 — 6 tasks

### Task Index

Tasks are ordered by dependency depth: no-dependency tasks first, then tasks grouped by increasing
number of internal dependencies.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T18-01 | Create `task-verify/references/toolchain-detection.md` | B | — | [x] |
| T18-02 | Create `task-verify/references/parallel-verification.md` | B | — | [x] |
| T18-03 | Create `task-verify/references/companion-skills.md` | B | — | [x] |
| T18-04 | Create `task-verify/references/troubleshooting.md` | B | — | [x] |
| T18-05 | Create `task-verify/templates/verification-report.md` | C | — | [x] |
| T18-06 | Create `task-verify/evals/train.json` (≥ 20 entries) | E | — | [x] |
| T18-07 | Copy shared `eval-viewer/` pattern into `task-verify/eval-viewer/` | E | — | [x] |
| T18-08 | Create `task-verify/scripts/validate_skill.py` | E | — | [x] |
| T18-09 | Update `specs/tasks.md` (this file) | F | — | [x] |
| T18-10 | Record DEC-032 in `specs/decisions.md` | F | — | [x] |
| T18-11 | Evaluate existing personas for `task-verify` reuse (DEC-032) | D | T18-10 | [x] |
| T18-12 | Update `specs/validation.md` with Phase 18 gates | F | T18-09 | [x] |
| T18-13 | Rewrite `task-verify/SKILL.md` (≤ 500 lines, v1.18.0) | A | T18-01, T18-02, T18-03, T18-04 | [x] |
| T18-14 | Create `task-verify/evals/evals.json` (6 prompts) | E | T18-13 | [x] |
| T18-15 | Author `agents/task-verify-coordinator.yaml` (if DEC-032 warrants) | D | T18-11 | N/A |
| T18-16 | Update `scripts/ci-validate.sh` to include `task-verify` | E | T18-06, T18-08, T18-14 | [x] |
| T18-17 | Update `specs/spec-index.md` (SPEC-095 – SPEC-099) | F | T18-01 – T18-16 | [x] |
| T18-18 | Snapshot Phase 18 → `specs/phases/phase-18/` and cut `v1.18.0` release | F | T18-01 – T18-17 | [x] |

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 18**
>
> These rules are codified in [`constitution.md §7.5`](constitution.md) and
> [`§7.6`](constitution.md) and enforced at PR review time (§6.2 checklist):
>
> 1. **Before modifying any `SKILL.md`:** You MUST activate the `skill-creator` skill.
>    Do not write or edit frontmatter or instructions without `skill-creator` active.
> 2. **Before authoring any agent persona (`agents/*.yaml`):** You MUST activate the
>    `persona-creator` skill. Follow its structured process: identity design, tool selection,
>    output schema, behavioral constraints.
>
> *Violating these rules violates project constitution and will block PR approval.*

---

## Detailed Task Specifications

### Workstream B — Reference Files

---

#### T18-01 — Create `task-verify/references/toolchain-detection.md`

- **Task ID:** `T18-01`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `task-verify/references/toolchain-detection.md`
- **Goal:** Provide authoritative heuristics for identifying a project's test and lint toolchain across multiple language ecosystems, resolving ambiguities, and determining fallback test targets.

**Context & requirements:**
- Cover Go (`go.mod`), Rust (`Cargo.toml`), Python (`pyproject.toml`, `setup.cfg`, `requirements.txt`), JavaScript/TypeScript (`package.json`), Makefiles (`Makefile`), shell-based projects (`scripts/`), and generic fallback heuristics.
- Detail detection priority order when multiple indicator files exist (e.g. `Makefile` wrapping `go test`).
- Document explicit error reporting and diagnostic questions to ask when toolchain cannot be determined.

**Verification:**
- File exists at `task-verify/references/toolchain-detection.md`.
- Content includes detection rules for Go, Rust, Python, JS/TS, Makefile, and scripts.

---

#### T18-02 — Create `task-verify/references/parallel-verification.md`

- **Task ID:** `T18-02`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `task-verify/references/parallel-verification.md`
- **Goal:** Document the architecture, dispatch rules, and result-collection patterns for running independent verification suites in parallel using subagents.

**Context & requirements:**
- Detail criteria for test suite independence (read-only operations, distinct workspaces/processes, zero shared mutation).
- Document parallel subagent dispatch pattern with `spawn_subagent` and `fork_context: false`.
- Explain fail-fast aggregation logic: how to process parallel results, report early non-zero exits, and merge stdout/stderr summaries into a consolidated view.
- Document delegation patterns to specialized QA runner personas: `go-qa-runner`, `rust-qa-runner`, `python-qa-runner`.

**Verification:**
- File exists at `task-verify/references/parallel-verification.md`.
- Contains subagent dispatch mechanics, fail-fast aggregation rules, and QA runner references.

---

#### T18-03 — Create `task-verify/references/companion-skills.md`

- **Task ID:** `T18-03`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `task-verify/references/companion-skills.md`
- **Goal:** Provide a comprehensive reference catalogue mapping companion skills and subagent personas to specific verification phases and error conditions.

**Context & requirements:**
- Document companion skills: `qa-go`, `qa-rust`, `qa-python`, `git-workflows`, `github-cli`, `release-prepare`, `release-publish`.
- Document subagent runner personas: `go-qa-runner`, `rust-qa-runner`, `python-qa-runner`, `git-workflows-runner`.
- Provide concrete triggering examples and delegation patterns for each skill/persona.

**Verification:**
- File exists at `task-verify/references/companion-skills.md`.
- Lists all 7 companion skills and 4 runner personas with usage triggers and delegation patterns.

---

#### T18-04 — Create `task-verify/references/troubleshooting.md`

- **Task ID:** `T18-04`
- **Workstream:** B (Reference Files)
- **Dependencies:** None
- **Files:** `task-verify/references/troubleshooting.md`
- **Goal:** Document common verification failure modes, diagnostic decision trees, and remediation paths.

**Context & requirements:**
- Address: missing expected files, test command failure / non-zero exit, lint / format errors, toolchain detection failure / missing binaries, flaky tests / timeout issues, and coverage regression below required threshold.
- Provide clear diagnostic steps and remediation actions for each failure mode.

**Verification:**
- File exists at `task-verify/references/troubleshooting.md`.
- Contains diagnostic steps for all 6 failure modes.

---

### Workstream C — Templates

---

#### T18-05 — Create `task-verify/templates/verification-report.md`

- **Task ID:** `T18-05`
- **Workstream:** C (Templates)
- **Dependencies:** None
- **Files:** `task-verify/templates/verification-report.md`
- **Goal:** Provide a standard markdown report template for summarizing task verification outcomes.

**Context & requirements:**
- Include structured sections: Task Header, Expected Changes Check, Task-Specific Verification, Broader Test Suite, Lint / Static Analysis, Coverage Delta, and Verification Conclusion (PASS / FAIL with next action).

**Verification:**
- File exists at `task-verify/templates/verification-report.md`.
- Includes all required report sections.

---

### Workstream E — Eval Infrastructure

---

#### T18-06 — Create `task-verify/evals/train.json` (≥ 20 entries)

- **Task ID:** `T18-06`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** None
- **Files:** `task-verify/evals/train.json`
- **Goal:** Build trigger-training evaluation dataset for `task-verify` with at least 20 diverse verification prompt examples.

**Verification:**
- File exists at `task-verify/evals/train.json`.
- `python3 -c "import json; data=json.load(open('task-verify/evals/train.json')); assert len(data) >= 20"` passes.

---

#### T18-07 — Copy shared `eval-viewer/` pattern into `task-verify/eval-viewer/`

- **Task ID:** `T18-07`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** None
- **Files:** `task-verify/eval-viewer/index.html`, `task-verify/eval-viewer/viewer.js`, etc.
- **Goal:** Stand up the local web-based eval result viewer for `task-verify`.

**Verification:**
- Directory `task-verify/eval-viewer` exists and contains viewer files.

---

#### T18-08 — Create `task-verify/scripts/validate_skill.py`

- **Task ID:** `T18-08`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** None
- **Files:** `task-verify/scripts/validate_skill.py`
- **Goal:** Create self-contained skill validator for `task-verify` verifying frontmatter, line count (≤ 500 lines), reference links, and eval file syntax.

**Verification:**
- File exists at `task-verify/scripts/validate_skill.py`.
- `python3 task-verify/scripts/validate_skill.py` executes and passes.

---

### Workstream F — SDD Docs Phase 18

---

#### T18-09 — Update `specs/tasks.md`

- **Task ID:** `T18-09`
- **Workstream:** F (SDD Docs Phase 18)
- **Dependencies:** None
- **Files:** `specs/tasks.md`
- **Goal:** Initialize `specs/tasks.md` with complete Phase 18 task table and specifications.

**Verification:**
- `specs/tasks.md` contains T18-01 through T18-18.

---

#### T18-10 — Record DEC-032 in `specs/decisions.md`

- **Task ID:** `T18-10`
- **Workstream:** F (SDD Docs Phase 18)
- **Dependencies:** None
- **Files:** `specs/decisions.md`
- **Goal:** Record architecture decision DEC-032 evaluating agent persona reuse and determining `task-verify-coordinator` necessity.

**Verification:**
- `specs/decisions.md` contains DEC-032 heading and content.

---

#### T18-11 — Evaluate existing personas for `task-verify` reuse (DEC-032)

- **Task ID:** `T18-11`
- **Workstream:** D (Agent Personas)
- **Dependencies:** T18-10
- **Files:** `specs/decisions.md`
- **Goal:** Conduct evaluation of `go-qa-runner.yaml`, `rust-qa-runner.yaml`, `python-qa-runner.yaml`, and `git-workflows-runner.yaml` under the DEC-017 three-criterion framework and record go/no-go verdict for T18-15.

**Verification:**
- `specs/decisions.md` DEC-032 details evaluation for all candidate personas and issues verdict on `task-verify-coordinator`.

---

#### T18-12 — Update `specs/validation.md` with Phase 18 gates

- **Task ID:** `T18-12`
- **Workstream:** F (SDD Docs Phase 18)
- **Dependencies:** T18-09
- **Files:** `specs/validation.md`
- **Goal:** Configure validation gates table for Phase 18 deliverables.

**Verification:**
- `specs/validation.md` contains Phase 18 validation gates and evidence commands.

---

### Workstream A — SKILL.md Rewrite

---

#### T18-13 — Rewrite `task-verify/SKILL.md` (≤ 500 lines, v1.18.0)

- **Task ID:** `T18-13`
- **Workstream:** A (SKILL.md Rewrite)
- **Dependencies:** T18-01, T18-02, T18-03, T18-04
- **Files:** `task-verify/SKILL.md`
- **Goal:** Rewrite `task-verify/SKILL.md` to be concise (≤ 500 lines), referencing companion files, containing Companion Skills section, and version set to `"1.18.0"`.

**Verification:**
- `wc -l task-verify/SKILL.md` ≤ 500.
- `grep -q "Companion Skills" task-verify/SKILL.md` passes.
- `./scripts/ci-validate.sh` passes.

---

### Workstream E (continued) & D (continued)

---

#### T18-14 — Create `task-verify/evals/evals.json` (6 prompts)

- **Task ID:** `T18-14`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** T18-13
- **Files:** `task-verify/evals/evals.json`
- **Goal:** Author 6 execution-quality evaluation test cases for `task-verify`.

**Verification:**
- `task-verify/evals/evals.json` exists and contains exactly 6 prompt entries.

---

#### T18-15 — Author `agents/task-verify-coordinator.yaml` (if DEC-032 warrants)

- **Task ID:** `T18-15`
- **Workstream:** D (Agent Personas)
- **Dependencies:** T18-11
- **Files:** `agents/task-verify-coordinator.yaml` (conditional)
- **Goal:** If DEC-032 warrants, author coordinator persona; otherwise mark N/A.

**Status:** N/A (DEC-032 determined coordinator persona is not needed; direct delegation from `task-verify` skill is superior).

---

#### T18-16 — Update `scripts/ci-validate.sh` to include `task-verify`

- **Task ID:** `T18-16`
- **Workstream:** E (Eval Infrastructure)
- **Dependencies:** T18-06, T18-08, T18-14
- **Files:** `scripts/ci-validate.sh`
- **Goal:** Include `task-verify` in the list of validated skills in `ci-validate.sh`.

**Verification:**
- `grep -q "task-verify" scripts/ci-validate.sh` passes.
- `./scripts/ci-validate.sh` passes.

---

#### T18-17 — Update `specs/spec-index.md` (SPEC-095 – SPEC-099)

- **Task ID:** `T18-17`
- **Workstream:** F (SDD Docs Phase 18)
- **Dependencies:** T18-01 – T18-16
- **Files:** `specs/spec-index.md`
- **Goal:** Register specifications SPEC-095 through SPEC-099 covering Phase 18 deliverables and mark them Implemented.

**Verification:**
- `grep -c "SPEC-09[5-9]" specs/spec-index.md` equals 5.
- All five rows show `Implemented`.

---

### T18-18 — Snapshot Phase 18 → `specs/phases/phase-18/` and cut `v1.18.0` release

- **Task ID:** `T18-18`
- **Workstream:** F (SDD Docs Phase 18)
- **Dependencies:** T18-01 through T18-17
- **Pre-condition:** `specs/phases/phase-17/` must exist.
- **Description:** Activate `rotate-phase-sdd`. Copy `plan.md`, `tasks.md`, `validation.md`, and `notes.md` into `specs/phases/phase-18/`. Rotate root spec files to Phase 19 stubs. Update `CHANGELOG.md`. Tag `v1.18.0` and publish release.

**Acceptance criteria:**
- `specs/phases/phase-18/` contains `plan.md`, `tasks.md`, `validation.md`, `notes.md`.
- `git tag | grep -q "^v1.18.0$"` exits 0.
- `gh release view v1.18.0 --json tagName -q .tagName` returns `v1.18.0`.
