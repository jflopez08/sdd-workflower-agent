# Current Tasks — SDD Workflow Skills

**Phase:** 18 — `task-verify` Skill Enhancement

**Version:** v1.17.0 → v1.18.0

**Target Release:** `v1.18.0`

**Status:** 🔲 Planned

---

> **Lifecycle notice**
>
> At Phase 18 close, this file will be snapshotted to
> `specs/phases/phase-18/tasks.md` before root rotation.
>
> **Phase 17 tasks** are archived in [`specs/phases/phase-17/tasks.md`](phases/phase-17/tasks.md).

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
| T18-02 | Create `task-verify/references/parallel-verification.md` | B | — | [ ] |
| T18-03 | Create `task-verify/references/companion-skills.md` | B | — | [ ] |
| T18-04 | Create `task-verify/references/troubleshooting.md` | B | — | [ ] |
| T18-05 | Create `task-verify/templates/verification-report.md` | C | — | [ ] |
| T18-06 | Create `task-verify/evals/train.json` (≥ 20 entries) | E | — | [ ] |
| T18-07 | Copy shared `eval-viewer/` pattern into `task-verify/eval-viewer/` | E | — | [ ] |
| T18-08 | Create `task-verify/scripts/validate_skill.py` | E | — | [ ] |
| T18-09 | Update `specs/tasks.md` (this file) | F | — | [ ] |
| T18-10 | Record DEC-032 in `specs/decisions.md` | F | — | [ ] |
| T18-11 | Evaluate existing personas for `task-verify` reuse (DEC-032) | D | T18-10 | [ ] |
| T18-12 | Update `specs/validation.md` with Phase 18 gates | F | T18-09 | [ ] |
| T18-13 | Rewrite `task-verify/SKILL.md` (≤ 500 lines, v1.18.0) | A | T18-01, T18-02, T18-03, T18-04 | [ ] |
| T18-14 | Create `task-verify/evals/evals.json` (6 prompts) | E | T18-13 | [ ] |
| T18-15 | Author `agents/task-verify-coordinator.yaml` (if DEC-032 warrants) | D | T18-11 | N/A |
| T18-16 | Update `scripts/ci-validate.sh` to include `task-verify` | E | T18-06, T18-08, T18-14 | [ ] |
| T18-17 | Update `specs/spec-index.md` (SPEC-095 – SPEC-099) | F | T18-01 – T18-16 | [ ] |
| T18-18 | Snapshot Phase 18 → `specs/phases/phase-18/` and cut `v1.18.0` release | F | T18-01 – T18-17 | [ ] |

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 18**
>
> These rules are codified in [`constitution.md §7.5`](constitution.md) and
> [`§7.6`](constitution.md) and enforced at PR review time (§6.2 checklist):
>
> - **Any SKILL.md in a managed skill directory that is created or modified** — activate
>   `skill-creator` first:
>   ```
>   use_skill("skill-creator")
>   ```
>
> - **Any agent persona YAML file in `agents/` that is created or modified** — activate
>   `persona-creator` first:
>   ```
>   use_skill("persona-creator")
>   ```
>
> A task that modifies both a SKILL.md and an `agents/` file must activate **both** skills
> before proceeding.

---

## Upcoming Phases

| Phase | Title | Target Release |
|-------|-------|----------------|
| Phase 19 | `sdd-docs` Skill Enhancement | v1.19.0 |

---

## Workstream B — Reference Files

### T18-01 — Create `task-verify/references/toolchain-detection.md`

**Workstream:** B
**Depends on:** —

**Description:**
Document heuristics for identifying the project's test toolchain. Create `task-verify/references/`
directory if it does not exist. Include:

- How to detect Go: presence of `go.mod`, Makefile `test` target invoking `go test`
- How to detect Rust: presence of `Cargo.toml`, Makefile target invoking `cargo test` or `cargo clippy`
- How to detect Python: presence of `pyproject.toml` with a `[tool.pytest]` or `[tool.ruff]`
  section, or a `setup.cfg` / `tox.ini` file
- How to detect Node.js: presence of `package.json` with a `test` script
- Fallback order when multiple toolchains are present
- How to report ambiguity to the user when auto-detection is inconclusive

**Acceptance criteria:**
- `task-verify/references/toolchain-detection.md` exists and is non-empty
- All four toolchain detections documented: `grep -i "go\.mod\|Cargo\.toml\|pyproject\.toml\|package\.json" task-verify/references/toolchain-detection.md` matches
- Fallback order section is present
- Ambiguity reporting section is present

---

### T18-02 — Create `task-verify/references/parallel-verification.md`

**Workstream:** B
**Depends on:** —

**Description:**
Document the strategy for spawning independent test suites as parallel subagents. Include:

- Which test targets can safely run in parallel (e.g., unit tests vs. integration tests that share
  state or ports)
- How to collect results from parallel subagents and merge into a single report
- Fail-fast semantics: when to cancel remaining subagents on first failure vs. collect all results
- Integration with QA runner agents: `go-qa-runner`, `rust-qa-runner`, `python-qa-runner`
- How to surface partial failures when some suites pass and others fail

**Acceptance criteria:**
- `task-verify/references/parallel-verification.md` exists and is non-empty
- QA runner agents referenced: `grep -i "go-qa-runner\|rust-qa-runner\|python-qa-runner" task-verify/references/parallel-verification.md` matches
- Fail-fast semantics section is present
- Result collection / merging section is present

---

### T18-03 — Create `task-verify/references/companion-skills.md`

**Workstream:** B
**Depends on:** —

**Description:**
Catalogue all companion skills for `task-verify`, when to invoke each, which verification pipeline
step they serve, and example invocation patterns. Write concise entries for all seven companions:
`qa-go`, `qa-rust`, `qa-python`, `git-workflows`, `github-cli`, `release-prepare`,
`release-publish`.

**Acceptance criteria:**
- `task-verify/references/companion-skills.md` exists and is non-empty
- All seven companions present: `grep -c "qa-go\|qa-rust\|qa-python\|git-workflows\|github-cli\|release-prepare\|release-publish" task-verify/references/companion-skills.md` → ≥ 7
- Each entry covers: when to invoke, which pipeline step it serves, and an example invocation pattern

---

### T18-04 — Create `task-verify/references/troubleshooting.md`

**Workstream:** B
**Depends on:** —

**Description:**
Document common failure patterns encountered during the `task-verify` workflow. Write entries for
all six failure patterns, each covering symptom, root cause, and resolution:

1. Missing expected file — file listed in the task's Verification block does not exist
2. Test command not found — toolchain binary missing or PATH misconfigured
3. Flaky test — test passes intermittently; how to identify and isolate
4. Partial test suite failure — some test targets pass and others fail
5. Coverage delta reporting — test runner reports a coverage decrease; how to interpret and report
6. Lint/vet failure vs. test failure — distinguishing a code style failure from a logic failure

**Acceptance criteria:**
- `task-verify/references/troubleshooting.md` exists and is non-empty
- Contains all six failure sections: heading count ≥ 6
- Each entry includes symptom, root cause, and resolution
- `grep -i "missing\|not found\|flaky\|coverage" task-verify/references/troubleshooting.md` matches

---

## Workstream C — Templates

### T18-05 — Create `task-verify/templates/verification-report.md`

**Workstream:** C
**Depends on:** —

**Description:**
Provide a template for the Step 5 verification report produced at the end of each task
verification run. The template must include all required sections:

- Per-command result table with ✅ / ❌ status, command run, and observed output
- Full suite result summary (pass/fail, number of tests, duration)
- Lint/vet result (pass/fail, tool used)
- Failure details: file path, line number, and error message for each failing check
- Coverage delta (if provided by the test runner; "N/A" otherwise)
- Readiness conclusion: PASS / FAIL with a one-sentence rationale

**Acceptance criteria:**
- `task-verify/templates/verification-report.md` exists and is non-empty
- All required sections present: `grep -i "suite result\|lint\|coverage\|readiness" task-verify/templates/verification-report.md` matches
- Per-command ✅ / ❌ table is present
- Readiness conclusion section includes PASS / FAIL wording

---

## Workstream E — Eval Infrastructure

### T18-06 — Create `task-verify/evals/train.json` (≥ 20 entries)

**Workstream:** E
**Depends on:** —

**Description:**
Create trigger-training eval set covering `task-verify` vocabulary. Write ≥ 20 entries covering
trigger phrases: "verify T18-xx", "run tests for this task", "validate the task", "check my
implementation", "verify task", "task verification", and variants. Include both positive (should
trigger) and negative (should not trigger) examples.

**Acceptance criteria:**
- `task-verify/evals/train.json` exists and is valid JSON
- ≥ 20 entries: `python -c "import json; d=json.load(open('task-verify/evals/train.json')); assert len(d)>=20"`
- Both positive and negative examples are present

---

### T18-07 — Copy shared `eval-viewer/` pattern into `task-verify/eval-viewer/`

**Workstream:** E
**Depends on:** —

**Description:**
Add the shared eval-viewer to `task-verify` for local result inspection. Identify the canonical
eval-viewer source (e.g., `task-implement/eval-viewer/` or `git-workflows/eval-viewer/`) and copy
the directory into `task-verify/eval-viewer/`.

**Acceptance criteria:**
- `task-verify/eval-viewer/` directory exists
- Contains the same files as the source eval-viewer

---

### T18-08 — Create `task-verify/scripts/validate_skill.py`

**Workstream:** E
**Depends on:** —

**Description:**
Add a per-skill validation wrapper for `task-verify`. Create `task-verify/scripts/` directory if it
does not exist. Copy and adapt `validate_skill.py` from another skill (e.g.,
`task-implement/scripts/validate_skill.py`), updating all skill name references to `task-verify`.
Use stdlib only — no third-party imports, no venv required.

**Acceptance criteria:**
- `task-verify/scripts/validate_skill.py` exists
- `python -m py_compile task-verify/scripts/validate_skill.py` exits 0 (no syntax errors)
- `python3 task-verify/scripts/validate_skill.py` exits 0 without any venv activation

---

### T18-14 — Create `task-verify/evals/evals.json` (6 prompts)

**Workstream:** E
**Depends on:** T18-13 (SKILL.md must be final)

**Pre-condition:** Locate the eval schema reference file before starting. The canonical copy is
at `task-verify/references/eval-schemas.md` (to be created as part of this phase) or an
equivalent skill-local copy such as `task-implement/references/eval-schemas.md`. Confirm the
file exists before authoring prompts: `ls task-verify/references/ || ls task-implement/references/eval-schemas.md`

**Description:**
Add 6 execution-quality eval prompts for the `task-verify` pipeline. Create `task-verify/evals/`
directory if it does not exist. Follow the eval schema from a skill-local
`references/eval-schemas.md` (e.g., `task-implement/references/eval-schemas.md`). Cover all six
required scenarios:

1. Verify a Go task with passing tests — detect toolchain, run commands, report pass
2. Detect a missing expected file and stop with a clear report
3. Run a task verification command that fails and diagnose the error
4. Detect the toolchain from `pyproject.toml` and run the correct commands
5. Spawn parallel subagents for independent test suites
6. Report a coverage delta when the test runner provides it

**Acceptance criteria:**
- `task-verify/evals/evals.json` exists and is valid JSON
- Contains exactly 6 prompts: `python -c "import json; d=json.load(open('task-verify/evals/evals.json')); assert len(d)==6"`
- All six required scenarios are covered (one entry per scenario listed above)

---

### T18-16 — Update `scripts/ci-validate.sh` to include `task-verify`

**Workstream:** E
**Depends on:** T18-06, T18-08, T18-14

**Description:**
Ensure `task-verify` participates in the CI eval gate. Add `task-verify` to the skill list
iterated in `scripts/ci-validate.sh`. Run `./scripts/ci-validate.sh` locally to confirm it exits 0
with `task-verify` included.

**Acceptance criteria:**
- `grep "task-verify" scripts/ci-validate.sh` returns a match
- `./scripts/ci-validate.sh` exits 0

---

## Workstream F — SDD Docs Phase 18

### T18-09 — Update `specs/tasks.md` (this file)

**Workstream:** F
**Depends on:** —

**Description:**
Populate Phase 18 tasks (this file is the deliverable). Ensure all T18-01 through T18-17 tasks are
present with correct workstream assignments, dependencies, and acceptance criteria.

**Acceptance criteria:**
- `specs/tasks.md` contains T18-01 through T18-18
- All task IDs present with workstream, dependencies, and acceptance criteria

---

### T18-10 — Record DEC-032 in `specs/decisions.md`

**Workstream:** F
**Depends on:** — (placeholder must exist before T18-11 executes)

**Description:**
Add the DEC-032 placeholder entry to `specs/decisions.md` (to be finalized during T18-11
execution). The placeholder must record the question being decided and the four candidate
personas; the go/no-go verdict will be filled in during T18-11 execution.

**Acceptance criteria:**
- `grep "DEC-032" specs/decisions.md` matches
- The entry names all four candidate personas (`go-qa-runner`, `rust-qa-runner`,
  `python-qa-runner`, `git-workflows-runner`)
- The verdict field is marked **TBD** (to be filled by T18-11)

---

### T18-12 — Update `specs/validation.md` with Phase 18 gates

**Workstream:** F
**Depends on:** T18-09

**Description:**
Replace the placeholder validation gates with concrete Phase 18 acceptance criteria. Ensure all
Phase 18 exit criteria from `plan.md §Phase 18` have a corresponding validation gate row.

**Acceptance criteria:**
- All Phase 18 exit criteria from `plan.md §Phase 18` have a corresponding gate row
- Every required gate has a machine-checkable evidence command

---

## Workstream D — Agent Personas

### T18-11 — Evaluate existing personas for `task-verify` reuse (DEC-032)

**Workstream:** D
**Depends on:** T18-10 (placeholder entry must exist); must precede T18-15

**Description:**
Assess existing personas in `agents/` for potential reuse in the verification workflow.
Specifically evaluate:

- `agents/go-qa-runner.yaml` — can it be directly delegated to from `task-verify` Phase 4 (Broader
  Test Suite) for Go projects?
- `agents/rust-qa-runner.yaml` — same assessment for Rust projects
- `agents/python-qa-runner.yaml` — same assessment for Python projects
- `agents/git-workflows-runner.yaml` — can it handle pre-verify branch hygiene checks?

Apply the three-criterion framework (isolation benefit, context savings, idempotency) from DEC-017.
Determine whether `task-verify` needs a new language-agnostic `task-verify-coordinator` persona
that detects the toolchain and dispatches to the appropriate QA runner agent, or whether existing
personas can be delegated to directly. Record the assessment and a clear go/no-go verdict in
`specs/decisions.md` as **DEC-032**. The verdict determines whether T18-15 is executed or marked
N/A.

**Acceptance criteria:**
- `grep "DEC-032" specs/decisions.md` matches
- All four candidate personas (`go-qa-runner`, `rust-qa-runner`, `python-qa-runner`,
  `git-workflows-runner`) are assessed in DEC-032
- A clear go/no-go verdict for T18-15 is explicitly stated in DEC-032

---

### T18-15 — Author `agents/task-verify-coordinator.yaml` (if DEC-032 warrants)

**Workstream:** D
**Depends on:** T18-11 (DEC-032 must confirm go verdict)
**Skill consultation:** Activate `persona-creator` before starting (§7.6)

**Description:**
If DEC-032 concludes that a language-agnostic verification coordinator persona provides meaningful
value, create `agents/task-verify-coordinator.yaml`. The persona must:

- Accept a repository path and task ID as inputs
- Detect the active toolchain from the repository (using heuristics in
  `task-verify/references/toolchain-detection.md`)
- Dispatch to the appropriate QA runner agent (`go-qa-runner`, `rust-qa-runner`,
  `python-qa-runner`) based on the detected toolchain
- Collect and merge results from the dispatched QA runner
- Return a consolidated structured verification report

Define canonical output schema covering: task_id, toolchain_detected, qa_runner_used,
suite_result (pass/fail), failing_tests (list), coverage_delta (null if unavailable), and
readiness (PASS/FAIL).

**Acceptance criteria:**
- `agents/task-verify-coordinator.yaml` exists (if DEC-032 = go)
- Output schema covers all seven required fields
- System prompt enforces toolchain detection before dispatching to a QA runner
- `python scripts/validate_agent.py agents/task-verify-coordinator.yaml` exits 0

---

## Workstream A — SKILL.md Rewrite

### T18-13 — Rewrite `task-verify/SKILL.md` (≤ 500 lines, v1.18.0)

**Workstream:** A
**Depends on:** T18-01, T18-02, T18-03, T18-04 (reference files must exist first)
**Skill consultation:** Activate `skill-creator` before starting (§7.5)

**Description:**
Rewrite `task-verify/SKILL.md` to ≤ 500 lines by moving the toolchain detection heuristics and
verbose command examples to `task-verify/references/` files. Keep the five-step verification
workflow lean and cross-reference companion files for additional detail.

Add a **Companion Skills** section listing:

- `qa-go` — delegate Go test and vet runs; spawn `go-qa-runner` for parallel execution
- `qa-rust` — delegate Cargo test and Clippy runs; spawn `rust-qa-runner`
- `qa-python` — delegate pytest and ruff runs; spawn `python-qa-runner`
- `git-workflows` — pre-merge hygiene checks alongside verify
- `github-cli` — check CI workflow run status as a verify gate
- `release-prepare` / `release-publish` — when verify is a release pre-flight

Bump frontmatter `metadata.version` to `"1.18.0"`.

**Acceptance criteria:**
- `wc -l task-verify/SKILL.md` → ≤ 500
- `grep 'version:.*1.18.0' task-verify/SKILL.md` matches
- `grep -i "Companion Skills" task-verify/SKILL.md` matches
- All seven companion skills (`qa-go`, `qa-rust`, `qa-python`, `git-workflows`, `github-cli`,
  `release-prepare`, `release-publish`) present in the Companion Skills section
- `./scripts/ci-validate.sh` exits 0

---

## Workstream F — SDD Docs Phase 18 (continued)

### T18-17 — Update `specs/spec-index.md` (SPEC-095 – SPEC-099)

**Workstream:** F
**Depends on:** T18-01 through T18-16

**Description:**
Confirm SPEC-095 through SPEC-099 entries are accurate and reflect the delivered state. Verify each
row matches the actual deliverable and update status from `Planned` to `Implemented` for each
delivered spec.

**Acceptance criteria:**
- `grep "SPEC-09[5-9]" specs/spec-index.md` returns 5 rows
- All five rows show `Implemented`

---

### T18-18 — Snapshot Phase 18 → `specs/phases/phase-18/` and cut `v1.18.0` release

**Workstream:** F
**Depends on:** T18-01 through T18-17

**Pre-condition:** `specs/phases/phase-17/` must already exist (snapshot of the previous phase).
Verify with `ls specs/phases/phase-17/` before proceeding. Phase 17 snapshot is confirmed present
(delivered as part of Phase 17 close); this check is a guard against accidental re-rotation.

**Description:**
Activate `rotate-phase-sdd`. Copy `plan.md`, `tasks.md`, `validation.md`, and `notes.md` into
`specs/phases/phase-18/`. Rotate the root spec files to Phase 19 stubs. Update `CHANGELOG.md`
with Phase 18 entries. Tag `v1.18.0` and publish the GitHub release.

**Acceptance criteria:**
- `specs/phases/phase-18/` contains `plan.md`, `tasks.md`, `validation.md`, `notes.md`
- `git tag | grep -q "^v1.18.0$"` exits 0
- `gh release view v1.18.0 --json tagName -q .tagName` returns `v1.18.0`
