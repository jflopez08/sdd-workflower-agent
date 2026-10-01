# Validation — Phase 25: Repository Restructure, Architecture Documentation & `sdd-workflower` Mode

**Phase:** 25 — Repository Restructure, Architecture Documentation & `sdd-workflower` Mode
**Status:** ✅ Complete
**Target tag:** v1.19.0

> **Phase 24 validation** is archived at [`specs/phases/phase-24/validation.md`](phases/phase-24/validation.md).

---

## Validation Gates

### Goal 1 — Repository Rename

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| DEC-041 recorded in `specs/decisions.md` | T25-01 | ✅ Yes | [ ] | `grep -q "DEC-041" specs/decisions.md && echo pass` |
| `git remote -v` shows `sdd-workflower-agent` in origin URL | T25-02/03 | ✅ Yes | [ ] | `git remote -v \| grep -q "sdd-workflower-agent" && echo pass` |
| No active `sdd-workflow` string references outside frozen snapshots | T25-04/05 | ✅ Yes | [ ] | `grep -r "sdd-workflow" . --include="*.md" --include="*.sh" --include="*.yaml" --include="*.yml" --include="*.ps1" \| grep -v "specs/phases/" \| wc -l \| awk '{exit ($1>0)}' && echo pass` |
| `specs/phases/README.md` explains repo rename | T25-05 | ✅ Yes | [ ] | `grep -q "sdd-workflower-agent" specs/phases/README.md && echo pass` |
| `scripts/ci-lint.sh` passes after rename updates | T25-06 | ✅ Yes | [ ] | `bash scripts/ci-lint.sh` |

### Goal 2 — Agent Personas Directory Rename

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| DEC-042 recorded in `specs/decisions.md` | T25-07 | ✅ Yes | [ ] | `grep -q "DEC-042" specs/decisions.md && echo pass` |
| `agent_personas/` directory exists | T25-08 | ✅ Yes | [x] | `test -d agent_personas && echo pass` |
| `agents/` directory does not exist | T25-08 | ✅ Yes | [x] | `test ! -d agents && echo pass` |
| No `agents/` references outside frozen snapshots (excluding `~/.bob/agents`) | T25-09–T25-16 | ✅ Yes | [ ] | `grep -r "agents/" . --include="*.md" --include="*.sh" --include="*.yaml" --include="*.yml" --include="*.ps1" \| grep -v "specs/phases/" \| grep -v '~/.bob/agents' \| wc -l \| awk '{exit ($1>0)}' && echo pass` |
| `install.sh` sources from `agent_personas/` | T25-10 | ✅ Yes | [ ] | `grep -q "agent_personas" install.sh && echo pass` |
| `install.ps1` sources from `agent_personas/` | T25-10 | ✅ Yes | [ ] | `grep -q "agent_personas" install.ps1 && echo pass` |
| `scripts/ci-lint.sh` passes after rename updates | T25-16 | ✅ Yes | [x] | `bash scripts/ci-lint.sh` |

### Goal 3 — Skills Directory Consolidation

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `skills/` directory exists | T25-17 | ✅ Yes | [ ] | `test -d skills && echo pass` |
| All 17 skill directories exist under `skills/` (post-Goal-6 count) | T25-18 | ✅ Yes | [ ] | `for s in git-workflows go-qa python-qa quick-commit release-prepare release-publish sdd-docs sdd-plan-next-phase sdd-populate-tasks sdd-rotate-phase sdd-status sdd-validate rust-qa task-commit task-implement task-merge task-verify; do test -d "skills/$s" \|\| exit 1; done && echo pass` |
| No skill directories remain at repository root | T25-18 | ✅ Yes | [ ] | `for s in git-workflows go-qa python-qa quick-commit release-prepare release-publish sdd-docs sdd-plan-next-phase sdd-populate-tasks sdd-rotate-phase sdd-status sdd-validate rust-qa task-commit task-implement task-merge task-verify; do test ! -d "$s" \|\| exit 1; done && echo pass` |
| `install.sh` sources skill dirs from `skills/` prefix | T25-20 | ✅ Yes | [ ] | `grep -q "skills/" install.sh && echo pass` |
| `install.ps1` sources skill dirs from `skills/` prefix | T25-21 | ✅ Yes | [ ] | `grep -q "skills/" install.ps1 && echo pass` |
| `scripts/sync-skill-versions.sh` discovers SKILL.md under `skills/` | T25-22 | ✅ Yes | [x] | `grep -q "skills/" scripts/sync-skill-versions.sh && echo pass` |
| `scripts/ci-lint.sh` discovers SKILL.md under `skills/` | T25-22 | ✅ Yes | [x] | `grep -q "skills/" scripts/ci-lint.sh && echo pass` |
| `scripts/ci-validate.sh` references `skills/` paths | T25-22 | ✅ Yes | [x] | `grep -q "skills/" scripts/ci-validate.sh && echo pass` |
| `bash scripts/ci-lint.sh` passes with no new warnings | T25-30 | ✅ Yes | [x] | `bash scripts/ci-lint.sh` |
| `bash scripts/ci-validate.sh` passes with no new warnings | T25-30 | ✅ Yes | [x] | `bash scripts/ci-validate.sh` |

### Goal 4 — Architecture Documentation

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `docs/ARCHITECTURE.md` exists | T25-31–T25-34 | ✅ Yes | [ ] | `test -f docs/ARCHITECTURE.md && echo pass` |
| `docs/ARCHITECTURE.md` contains an overview section | T25-34 | ✅ Yes | [ ] | `grep -qi "overview" docs/ARCHITECTURE.md && echo pass` |
| `docs/ARCHITECTURE.md` contains a skill inventory | T25-34 | ✅ Yes | [ ] | `grep -qi "skill inventory\|skill.*table\|all skills" docs/ARCHITECTURE.md && echo pass` |
| `docs/ARCHITECTURE.md` contains an agent persona inventory | T25-34 | ✅ Yes | [ ] | `grep -qi "agent persona\|persona inventory" docs/ARCHITECTURE.md && echo pass` |
| `docs/ARCHITECTURE.md` contains at least one workflow diagram | T25-34 | ✅ Yes | [ ] | `grep -q "\`\`\`mermaid\|→\|──" docs/ARCHITECTURE.md && echo pass` |
| `docs/ARCHITECTURE.md` contains a directory layout section | T25-34 | ✅ Yes | [ ] | `grep -qi "directory\|layout" docs/ARCHITECTURE.md && echo pass` |
| All 17 skills mentioned in `docs/ARCHITECTURE.md` (post-Goal-6) | T25-35 | ✅ Yes | [ ] | `python3 -c "content=open('docs/ARCHITECTURE.md').read(); skills=['git-workflows','go-qa','python-qa','quick-commit','release-prepare','release-publish','sdd-docs','sdd-plan-next-phase','sdd-populate-tasks','sdd-rotate-phase','sdd-status','sdd-validate','rust-qa','task-commit','task-implement','task-merge','task-verify']; missing=[s for s in skills if s not in content]; print(missing); exit(len(missing))"` |
| All 10 agent personas mentioned in `docs/ARCHITECTURE.md` | T25-35 | ✅ Yes | [ ] | `python3 -c "content=open('docs/ARCHITECTURE.md').read(); personas=['sdd-snapshot-agent','sdd-status-analyzer','git-workflows-runner','gh-workflows-runner','go-qa-runner','python-qa-runner','rust-qa-runner','quick-commit-agent','release-qa-reviewer','release-changelog-validator']; missing=[p for p in personas if p not in content]; print(missing); exit(len(missing))"` |

### Goal 5 — `sdd-workflower` Mode

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `modes/` directory exists | T25-36 | ✅ Yes | [ ] | `test -d modes && echo pass` |
| `modes/sdd-workflower.yaml` exists | T25-37–T25-39 | ✅ Yes | [ ] | `test -f modes/sdd-workflower.yaml && echo pass` |
| `modes/sdd-workflower.yaml` is valid YAML | T25-40 | ✅ Yes | [ ] | `python3 -c "import yaml; yaml.safe_load(open('modes/sdd-workflower.yaml'))"` |
| Mode YAML contains `slug: sdd-workflower` | T25-39 | ✅ Yes | [ ] | `grep -q "slug.*sdd-workflower\|sdd-workflower.*slug" modes/sdd-workflower.yaml && echo pass` |
| Mode YAML contains `roleDefinition` | T25-39 | ✅ Yes | [ ] | `grep -q "roleDefinition" modes/sdd-workflower.yaml && echo pass` |
| Mode YAML contains `whenToUse` documenting task pipeline replacement | T25-39 | ✅ Yes | [ ] | `grep -q "whenToUse" modes/sdd-workflower.yaml && echo pass` |
| Mode YAML documents `spawn_subagent` (general type) and `start_subtask` usage | T25-39 | ✅ Yes | [ ] | `grep -q "spawn_subagent" modes/sdd-workflower.yaml && grep -q "start_subtask" modes/sdd-workflower.yaml && echo pass` |
| Mode YAML mandates using `date` command for timestamped content | T25-39 | ✅ Yes | [ ] | `grep -q "date" modes/sdd-workflower.yaml && echo pass` |
| `README.md` documents the `sdd-workflower` mode | T25-41 | ✅ Yes | [x] | `grep -q "sdd-workflower" README.md && echo pass` |

### Goal 6 — `task-run` and `release-run` Deprecation

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| DEC-043 recorded in `specs/decisions.md` | T25-43 | ✅ Yes | [x] | `grep -q "DEC-043" specs/decisions.md && echo pass` |
| `skills/task-run/` does not exist | T25-44 | ✅ Yes | [x] | `test ! -d skills/task-run && echo pass` |
| `skills/release-run/` does not exist | T25-44 | ✅ Yes | [x] | `test ! -d skills/release-run && echo pass` |
| `task-run` removed from `install.sh` `SKILL_DIRS` | T25-45 | ✅ Yes | [ ] | `grep -v "task-run" install.sh \| grep -q "SKILL_DIRS" && echo pass` |
| `release-run` removed from `install.sh` `SKILL_DIRS` | T25-45 | ✅ Yes | [ ] | `grep -v "release-run" install.sh \| grep -q "SKILL_DIRS" && echo pass` |
| SPEC-008 in `specs/spec-index.md` shows status Removed | T25-49 | ✅ Yes | [ ] | `grep "SPEC-008" specs/spec-index.md \| grep -q "Removed" && echo pass` |
| SPEC-011 in `specs/spec-index.md` shows status Removed | T25-49 | ✅ Yes | [ ] | `grep "SPEC-011" specs/spec-index.md \| grep -q "Removed" && echo pass` |
| `bash scripts/ci-lint.sh` passes after removal | T25-52 | ✅ Yes | [x] | `bash scripts/ci-lint.sh` |
| `bash scripts/ci-validate.sh` passes after removal | T25-52 | ✅ Yes | [x] | `bash scripts/ci-validate.sh` |

### Phase Governance

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `specs/phases/phase-25/` snapshot contains required files | T25-53 | ✅ Yes | [ ] | `for f in plan.md tasks.md validation.md notes.md; do test -f "specs/phases/phase-25/$f" \|\| exit 1; done && echo pass` |
| `v1.19.0` tag exists | T25-53 | ✅ Yes | [ ] | `git tag \| grep -q "^v1.19.0$" && echo pass` |
| GitHub release `v1.19.0` visible | T25-53 | ✅ Yes | [ ] | `gh release view v1.19.0 --json tagName -q .tagName` |

---

## Merge Readiness Checklist

- [x] All required Phase 25 validation gates pass.
- [x] Phase 25 snapshot committed to `specs/phases/phase-25/`.
- [x] `CHANGELOG.md` updated with Phase 25 entries.
- [x] `v1.19.0` tag published and GitHub release visible.
- [x] Migration notes (repo rename, `agents/` rename, `skills/` path change, `task-run`/`release-run` removal) present in CHANGELOG.
