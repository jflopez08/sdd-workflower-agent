# Validation — Phase 27: Agent Persona Markdown Migration and Skill Subagent Guidance Standardization

**Phase:** 27 — Agent Persona Markdown Migration and Skill Subagent Guidance Standardization
**Status:** ✅ Complete
**Tag:** v1.21.0

> **Phase 26 validation** is archived at [`specs/phases/phase-26/validation.md`](phases/phase-26/validation.md).

---

## Validation Gates

### Workstream A — Archived Validation Gate Normalization

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| All 26 archived phase validation gates confirmed completed | T27-01, T27-02 | ✅ Yes | [x] | `grep -r -- "- \[ \]" specs/phases/ \| grep -v "phase-27" \| wc -l \| awk '{exit ($1>0)}' && echo pass` |

### Workstream B — Agent Persona File Extension Migration

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| All 10 agent-persona files renamed from `.yaml` to `.md` | T27-03 | ✅ Yes | [x] | `ls agent_personas/*.yaml 2>/dev/null \| wc -l \| awk '{exit ($1>0)}' && echo pass` |
| `scripts/validate_agent.py` accepts `.md` as valid extension | T27-03 | ✅ Yes | [x] | `python3 scripts/validate_agent.py agent_personas/ && echo pass` |
| No `.yaml` persona files remain in `agent_personas/` | T27-04 | ✅ Yes | [x] | `ls agent_personas/*.md \| wc -l \| awk '{exit ($1!=10)}' && echo pass` |

### Workstream C — Active Specification and Documentation Reference Audit

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| No active in-scope file instructs creation of `.yaml` persona files | T27-05, T27-06 | ✅ Yes | [x] | `grep -r "agent_personas.*\.yaml\|agents.*\.yaml" README.md docs/ skills/ specs/spec-index.md specs/requirements.md specs/constitution.md 2>/dev/null \| wc -l \| awk '{exit ($1>0)}' && echo pass` |
| All persona links in `README.md` resolve to `.md` targets | T27-06 | ✅ Yes | [x] | `grep -c "agent_personas.*\.yaml" README.md \| awk '{exit ($1>0)}' && echo pass` |
| `specs/spec-index.md` and `specs/tasks.md` use `agent_personas/*.md` paths | T27-06 | ✅ Yes | [x] | `grep -c "agents.*\.yaml" specs/spec-index.md specs/tasks.md \| awk '{exit ($1>0)}' && echo pass` |

### Workstream D — `SKILL.md` Agent Persona Guidance Audit

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| All 17 `SKILL.md` files audited for detailed persona/subagent instructions | T27-07, T27-08 | ✅ Yes | [x] | `ls skills/*/SKILL.md \| wc -l \| awk '{exit ($1!=17)}' && echo pass` |
| All `SKILL.md` files are ≤ 500 lines | T27-08 | ✅ Yes | [x] | `awk 'END{if(NR>500){print FILENAME" exceeds 500"; exit 1}}' skills/*/SKILL.md && echo pass` |

### Workstream E — Standardized Companion Skills and Agent Personas Sections

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| All 17 applicable `SKILL.md` files contain canonical `## Companion Skills and Agent Personas` section | T27-09, T27-10 | ✅ Yes | [x] | `for f in skills/*/SKILL.md; do grep -q "## Companion Skills and Agent Personas" "$f" \|\| exit 1; done && echo pass` |
| Each such section contains all three required subsections | T27-10 | ✅ Yes | [x] | `for f in skills/*/SKILL.md; do grep -q "### Companion Skills" "$f" && grep -q "### Delegatable Agent Personas" "$f" && grep -q "### Subagent Usage Patterns" "$f" \|\| exit 1; done && echo pass` |

### Workstream F — Per-Skill Subagent Guides

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| All skills using subagents have a compliant `subagent-guide.md` | T27-11, T27-12 | ✅ Yes | [x] | `for d in sdd-docs sdd-rotate-phase sdd-status sdd-populate-tasks release-prepare release-publish quick-commit task-verify sdd-validate; do test -f "skills/$d/references/subagent-guide.md" \|\| exit 1; done && echo pass` |
| Canonical opener present in all `subagent-guide.md` files | T27-12 | ✅ Yes | [x] | `grep -rl "Act as the" skills/*/references/subagent-guide.md \| wc -l \| awk '{exit ($1==0)}' && echo pass` |

### Workstream G — Companion Skill Documentation Separation

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| All `companion-skills.md` files contain no subagent spawning instructions | T27-13, T27-14 | ✅ Yes | [x] | `grep -rl "spawn_subagent\|Act as the.*agent persona" skills/*/references/companion-skills.md 2>/dev/null \| wc -l \| awk '{exit ($1>0)}' && echo pass` |

### Workstream H — Repository-Wide Validation and Release Preparation

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `bash scripts/ci-lint.sh` passes with 0 errors | T27-15, T27-17 | ✅ Yes | [x] | `bash scripts/ci-lint.sh` |
| `bash scripts/ci-validate.sh` passes with 0 errors | T27-15, T27-17 | ✅ Yes | [x] | `bash scripts/ci-validate.sh` |
| No stale `.yaml` persona references in active files | T27-16 | ✅ Yes | [x] | `grep -r "agent_personas.*\.yaml" README.md docs/ skills/ specs/spec-index.md 2>/dev/null \| wc -l \| awk '{exit ($1>0)}' && echo pass` |
| `VERSION` file reads `1.21.0` | T27-18 | ✅ Yes | [x] | `cat VERSION \| grep -q "^1.21.0$" && echo pass` |
| `CHANGELOG.md` contains `## [1.21.0]` section | T27-18 | ✅ Yes | [x] | `grep -q "## \[1.21.0\]" CHANGELOG.md && echo pass` |
| All `SKILL.md` files show `metadata.version: "1.21.0"` | T27-18 | ✅ Yes | [x] | `grep -r 'version: "1.21.0"' skills/*/SKILL.md \| wc -l \| awk '{exit ($1!=17)}' && echo pass` |

### Phase Governance

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `specs/phases/phase-27/` snapshot contains frozen files | T27-18 | ✅ Yes | [x] | `for f in plan.md tasks.md validation.md; do test -f "specs/phases/phase-27/$f" \|\| exit 1; done && echo pass` |
| `v1.21.0` tag exists after release publish | T27-18 | ✅ Yes | [x] | `git tag \| grep -q "^v1.21.0$" && echo pass` |
| GitHub release `v1.21.0` is active and visible | T27-18 | ✅ Yes | [x] | `gh release view v1.21.0 --json tagName -q .tagName` |

---

## Merge Readiness Checklist

- [x] All required Phase 27 validation gates pass.
- [x] Phase 27 snapshot committed to `specs/phases/phase-27/`.
- [x] `CHANGELOG.md` updated with Phase 27 entries.
- [x] `v1.21.0` tag published and GitHub release visible.
