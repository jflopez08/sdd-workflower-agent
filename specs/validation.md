# Validation — Phase 9: `quick-commit` Skill Enhancement

**Phase:** 9 — `quick-commit` Skill Enhancement
**Status:** 🔲 Planned
**Target tag:** v1.9.0

> **Phase 8 validation** is archived at [`specs/phases/phase-08/validation.md`](phases/phase-08/validation.md).
> This file will be snapshotted verbatim to [`specs/phases/phase-09/validation.md`](phases/phase-09/validation.md) at phase close.

---

> **Lifecycle notice**
>
> **At Phase 9 close:** This file will be snapshotted verbatim to `specs/phases/phase-09/validation.md`
> before any changes are made to the root file.

---

## Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| V9-01 | T9-01 | `quick-commit/SKILL.md` exists and is non-empty | ⬜ PENDING | |
| V9-02 | T9-01 | `wc -l quick-commit/SKILL.md` ≤ 500 | ⬜ PENDING | |
| V9-03 | T9-01 | `./scripts/ci-validate.sh` passes on `quick-commit/SKILL.md` | ⬜ PENDING | |
| V9-04 | T9-01 | `quick-commit/SKILL.md` frontmatter `version` is `"1.9.0"` | ⬜ PENDING | |
| V9-05 | T9-01 | `quick-commit/SKILL.md` contains `git branch --show-current` | ⬜ PENDING | |
| V9-06 | T9-01 | `quick-commit/SKILL.md` contains advisory warning step for protected branches | ⬜ PENDING | |
| V9-07 | T9-02 | `quick-commit/references/branch-strategy.md` exists and is non-empty | ✅ PASS | |
| V9-08 | T9-02 | File first paragraph mentions that remote branch protection is the authoritative gate | ✅ PASS | |
| V9-09 | T9-03 | `quick-commit/references/conventional-commits.md` exists and is non-empty | ✅ PASS | |
| V9-10 | T9-03 | File contains ≥ 5 distinct sections | ✅ PASS | 15 sections found |
| V9-11 | T9-03 | File includes ≥ 10 annotated examples | ✅ PASS | 10 annotated examples in Section 8 |
| V9-12 | T9-04 | `quick-commit/templates/commit-message.md` exists and is non-empty | ⬜ PENDING | |
| V9-13 | T9-04 | File references `references/conventional-commits.md` | ⬜ PENDING | |
| V9-14 | T9-05 | `quick-commit/scripts/validate_commit.py` exists | ⬜ PENDING | |
| V9-15 | T9-05 | Valid conventional commit → exit 0 | ⬜ PENDING | `python3 quick-commit/scripts/validate_commit.py "feat(api): add endpoint"` → exit 0 |
| V9-16 | T9-05 | Invalid type → exit 1 with `ERROR:` to stderr | ⬜ PENDING | `python3 quick-commit/scripts/validate_commit.py "hotfix: something"` → exit 1 |
| V9-17 | T9-05 | File not found (`--file`) → exit 2 | ⬜ PENDING | `python3 quick-commit/scripts/validate_commit.py --file /nonexistent` → exit 2 |
| V9-18 | T9-05 | Non-standard scope → exit 0 with `WARNING:` to stderr (advisory only — R-08 mitigation) | ⬜ PENDING | |
| V9-19 | T9-05 | Script has no external dependencies beyond Python stdlib | ⬜ PENDING | `import` check — no third-party packages |
| V9-20 | T9-06 | `agents/quick-commit-agent.yaml` exists | ⬜ PENDING | |
| V9-21 | T9-06 | `quick-commit/references/subagent-guide.md` exists | ⬜ PENDING | |
| V9-22 | T9-06 | Agent YAML defines input schema: `branch`, `staged_files`, `change_summary` | ⬜ PENDING | |
| V9-23 | T9-06 | Agent YAML defines structured output: `commit_sha`, `pushed_branch`, `push_outcome`, `error` | ⬜ PENDING | |
| V9-24 | T9-06 | Agent YAML constrains against force-push and amend | ⬜ PENDING | |
| V9-25 | T9-07 | `quick-commit/evals/evals.json` exists and is valid JSON | ⬜ PENDING | |
| V9-26 | T9-07 | `quick-commit/evals/evals.json` contains exactly 6 prompts | ⬜ PENDING | |
| V9-27 | T9-07 | Evals cover all 6 required scenarios (feature branch, main-accept, main-decline, invalid type, non-fast-forward, staged subset) | ⬜ PENDING | |
| V9-28 | T9-08 | `quick-commit/evals/train.json` exists and is valid JSON | ⬜ PENDING | |
| V9-29 | T9-08 | `quick-commit/evals/train.json` contains ≥ 20 entries | ⬜ PENDING | |
| V9-30 | T9-09 | `quick-commit/eval-viewer/` directory exists | ⬜ PENDING | |
| V9-31 | T9-09 | `quick-commit/eval-viewer/` contains the same files as `scripts/eval-viewer/` | ⬜ PENDING | |
| V9-32 | T9-10 | `quick-commit/scripts/validate_skill.py` exists | ⬜ PENDING | |
| V9-33 | T9-10 | `python3 quick-commit/scripts/validate_skill.py` exits 0 | ⬜ PENDING | |
| V9-34 | T9-11 | `scripts/ci-validate.sh` includes `quick-commit` in the eval validation pass | ⬜ PENDING | `grep 'quick-commit' scripts/ci-validate.sh` returns a match |
| V9-35 | T9-11 | `./scripts/ci-validate.sh` exits 0 after the update | ⬜ PENDING | |
| V9-36 | T9-12 | `specs/spec-index.md` contains SPEC-048 through SPEC-052 | ⬜ PENDING | |
| V9-37 | T9-12 | `specs/decisions.md` contains DEC-021 and DEC-022 | ⬜ PENDING | |
| V9-38 | T9-12 | `specs/risk-register.md` contains R-08 and R-09 | ⬜ PENDING | |
| V9-39 | T9-12 | `specs/phases/phase-08/` contains `plan.md`, `tasks.md`, `validation.md` | ⬜ PENDING | |
| V9-40 | T9-13 | `git tag --list v1.9.0` returns `v1.9.0` | ⬜ PENDING | |
| V9-41 | T9-13 | GitHub release `v1.9.0` is published with release notes | ⬜ PENDING | |
| V9-42 | T9-13 | `cat VERSION` returns `1.9.0` | ⬜ PENDING | |
| V9-43 | T9-13 | `quick-commit/SKILL.md` frontmatter shows `version: "1.9.0"` after sync | ⬜ PENDING | |

---

## Edge Cases & Negative Tests

| Check | Scenario | Expected Behaviour |
|-------|----------|-------------------|
| EC9-01 | `git branch --show-current` returns empty (detached HEAD) | Skill warns and requires explicit branch name; does not proceed |
| EC9-02 | `validate_commit.py` receives subject > 72 chars | Exit 1 with `ERROR: subject line exceeds 72 characters` |
| EC9-03 | `validate_commit.py` receives empty string | Exit 1 with `ERROR:` message |
| EC9-04 | `git push` fails non-fast-forward | Skill stops, prints remediation instructions; never force-pushes |
| EC9-05 | User declines the main-branch advisory warning | Skill exits cleanly with a summary; no commit created |
| EC9-06 | `validate_commit.py --file` receives a file containing a valid message | Exit 0 |
| EC9-07 | `quick-commit-agent.yaml` receives `branch=main` without `confirmed_main_push: true` | Agent returns `push_outcome: failed` with descriptive error |

---

## Non-Functional Checks

| Check | Requirement | Gate |
|-------|-------------|------|
| NFR9-01 | `validate_commit.py` runs on macOS and Linux with only Python stdlib | V9-19 |
| NFR9-02 | `quick-commit/SKILL.md` ≤ 500 lines | V9-02 |
| NFR9-03 | `./scripts/ci-validate.sh` passes on all managed SKILL.md files including `quick-commit` | V9-03, V9-35 |
| NFR9-04 | No secrets or tokens in any committed file | Pre-merge checklist |

---

## Merge Readiness Checklist

Before merging Phase 9 work into `main`:

- [ ] All gates above are `✅ PASS` (V9-40/V9-41 confirmed after tag push).
- [ ] Phase 8 snapshot committed to `specs/phases/phase-08/`.
- [ ] No secrets or tokens in any committed file.
- [ ] `CHANGELOG.md` updated with Phase 9 entries.
- [ ] `specs/spec-index.md` updated with SPEC-048–SPEC-052 and Phase 9 version history entry.
- [ ] `specs/decisions.md` contains DEC-021 and DEC-022.
- [ ] `specs/risk-register.md` contains R-08 and R-09.
