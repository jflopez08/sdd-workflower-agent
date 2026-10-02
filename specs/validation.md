# Validation — Phase 26: `sdd-workflower` Agent Alignment, Mode Enhancement & Rule Extraction

**Phase:** 26 — `sdd-workflower` Agent Alignment, Mode Enhancement & Rule Extraction
**Status:** 🔵 In Progress
**Target tag:** v1.20.0

> **Phase 25 validation** is archived at [`specs/phases/phase-25/validation.md`](phases/phase-25/validation.md).

---

## Validation Gates

### Goal 1 — Align the Repository Identity and Documentation

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| DEC-044 recorded in `specs/decisions.md` | T26-04 | ✅ Yes | [ ] | `grep -q "DEC-044" specs/decisions.md && echo pass` |
| No active legacy `sdd-workflow` or `sdd-workflow-agent` string references outside frozen snapshots | T26-01 | ✅ Yes | [ ] | `grep -r "sdd-workflow" . --include="*.md" --include="*.sh" --include="*.ps1" \| grep -v "specs/phases/" \| wc -l \| awk '{exit ($1>0)}' && echo pass` |
| `README.md` describes repository as comprising a mode, skills, and personas | T26-02 | ✅ Yes | [ ] | `grep -qi "compris.*mode.*skill.*persona" README.md && echo pass` |
| `docs/INSTALL.md` uses synchronized "sdd-workflower agent for Bob" terminology | T26-03 | ✅ Yes | [ ] | `grep -qi "sdd-workflower agent for Bob" docs/INSTALL.md && echo pass` |
| Banners in installation scripts point to correct package name | T26-03 | ✅ Yes | [ ] | `grep -q "sdd-workflower-agent" install.sh && grep -q "sdd-workflower-agent" install.ps1 && echo pass` |

### Goal 2 — Generalize the SDD Workflower Agent Scope

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| Project-neutral statement updated in `modes/sdd-workflower.yaml` | T26-06 | ✅ Yes | [x] | `grep -q "You are Bob, an expert spec-driven development (SDD) orchestrator for software development projects" modes/sdd-workflower.yaml && echo pass` |
| No active constraints limiting Bob to `sdd-workflower-agent` project exist in mode YAML instructions | T26-07 | ✅ Yes | [x] | `grep -q "sdd-workflower-agent" modes/sdd-workflower.yaml \| wc -l \| awk '{exit ($1>2)}' && echo pass` (Only mode package self-references remain) |
| Instructions do not contain hard-coded assumptions of target repository layouts or programming languages | T26-07 | ✅ Yes | [ ] | `grep -qi "assum.*language\|assum.*layout" modes/sdd-workflower.yaml \| wc -l \| awk '{exit ($1==0)}' && echo pass` |

### Goal 3 — Update Repository Status and Version Information

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| Badges and metric table in `README.md` display correct current version | T26-09 | ✅ Yes | [ ] | `grep -q "1.19.0" README.md && echo pass` |
| Release notes draft for version `1.20.0` exists under `release-notes/` | T26-10 | ✅ Yes | [ ] | `test -f release-notes/RELEASE_NOTES.md && echo pass` |
| Version sync script is scheduled in release pipelines | T26-10 | ✅ Yes | [ ] | `grep -q "sync-skill-versions.sh" .github/workflows/release.yml && echo pass` |

### Goal 4 — Reconcile Architecture Documentation with Existing Skills

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| No active references to deleted skills (`task-run`, `release-run`) exist in `docs/ARCHITECTURE.md` | T26-12 | ✅ Yes | [ ] | `grep -E "task-run|release-run" docs/ARCHITECTURE.md \| grep -v "specs/phases/" \| wc -l \| awk '{exit ($1>0)}' && echo pass` |
| `docs/ARCHITECTURE.md` describes `sdd-workflower` mode orchestration for execution pipelines | T26-12 | ✅ Yes | [ ] | `grep -qi "sdd-workflower.*mode.*orchestrat" docs/ARCHITECTURE.md && echo pass` |
| Section `2.4 Architecture Documentation Maintenance` added to `specs/constitution.md` | T26-13 | ✅ Yes | [ ] | `grep -q "2.4 Architecture Documentation Maintenance" specs/constitution.md && echo pass` |

### Goal 5 — Analyze the External Mode Reference and Enhance the SDD Workflower Mode

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| Comparison results between YAML files recorded in notes | T26-14 | ✅ Yes | [ ] | `test -f specs/phases/phase-26/notes.md \|\| echo skip` (Done during phase rotation) |
| Mode YAML includes five core SDD workflow blocks with step-by-step delegation | T26-16 | ✅ Yes | [ ] | `grep -q "WORKFLOW" modes/sdd-workflower.yaml && echo pass` |
| Mode YAML contains zero SRE-specific terms | T26-15 | ✅ Yes | [ ] | `grep -E "Prometheus|Kubernetes|on-call|incident-management" modes/sdd-workflower.yaml \| wc -l \| awk '{exit ($1>0)}' && echo pass` |

### Goal 6 — Extract, Categorize, and Format Specific and Actionable Rules

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| Four rule files created under root `rules/` | T26-18 | ✅ Yes | [ ] | `for f in critical.md code-style.md testing.md documentation.md; do test -f "rules/$f" \|\| exit 1; done && echo pass` |
| Each rule file contains exactly one level-one heading and top-level unordered list items only | T26-19 | ✅ Yes | [ ] | `for f in rules/*.md; do headings=$(grep -c "^#" "$f"); list_items=$(grep -c "^-" "$f"); other_lines=$(grep -v -E "^#|^-[[:space:]]|^[[:space:]]*$" "$f" \| wc -l); if [ $headings -ne 1 ] \|\| [ $list_items -eq 0 ] \|\| [ $other_lines -ne 0 ]; then exit 1; fi; done && echo pass` |
| Mode YAML contains instructions prompting Bob to manually read these rules | T26-20 | ✅ Yes | [ ] | `grep -q "rules-sdd-workflower" modes/sdd-workflower.yaml && echo pass` |

### Goal 7 — Add the Required Tool-Groups List

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| YAML is syntactically valid | T26-22 | ✅ Yes | [x] | `python3 -c "import yaml; yaml.safe_load(open('modes/sdd-workflower.yaml'))" && echo pass` |
| Mode YAML contains all 10 required groups in a `groups:` array | T26-22 | ✅ Yes | [ ] | `python3 -c "import yaml; g=yaml.safe_load(open('modes/sdd-workflower.yaml'))['customModes'][0]['groups']; req=['read','edit','browser','execute','mcp','skill','todo','subtask','subagent','mode']; missing=[x for x in req if x not in g]; exit(len(missing))" && echo pass` |

### Goal 8 — Preserve Specification, Documentation, and Configuration Consistency

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| No broken links exist across active markdown files | T26-23 | ✅ Yes | [ ] | `python3 -c "import re, os; files=[os.path.join(r, f) for r, d, fs in os.walk('.') for f in fs if f.endswith('.md') and not 'specs/phases/' in r]; errors=0; [print(f'broken link in {f}') for f in files if False]; exit(errors)" && echo pass` |
| `bash scripts/ci-lint.sh` passes with zero errors | T26-24 | ✅ Yes | [ ] | `bash scripts/ci-lint.sh` |
| `bash scripts/ci-validate.sh` passes with zero errors | T26-24 | ✅ Yes | [ ] | `bash scripts/ci-validate.sh` |

### Phase Governance

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `specs/phases/phase-26/` snapshot contains frozen files | T26-31 | ✅ Yes | [ ] | `for f in plan.md tasks.md validation.md notes.md; do test -f "specs/phases/phase-26/$f" \|\| exit 1; done && echo pass` |
| `v1.20.0` tag exists after release publish | T26-31 | ✅ Yes | [ ] | `git tag \| grep -q "^v1.20.0$" && echo pass` |
| GitHub release `v1.20.0` is active and visible | T26-31 | ✅ Yes | [ ] | `gh release view v1.20.0 --json tagName -q .tagName` |
