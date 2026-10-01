# Audit: T26-06 — Mode Scope & Target-Project Assumption Audit

**Task:** T26-06  
**Date:** 2025-07-18  
**Target File:** `modes/sdd-workflower.yaml`  
**Goal:** Locate, categorize, and document all hard-coded project constraints, repository-limiting clauses, and technology stack assumptions in custom mode configurations to prepare for generalization in T26-07 and T26-08.

---

## Executive Summary

An audit of `modes/sdd-workflower.yaml` identified **12 distinct findings** across 4 categories:
- **Category 1: Repo-Limiting Identity & Project Constraints** (1 item) — Explicitly restricts the mode to the `sdd-workflower-agent` repository.
- **Category 2: Hard-Coded Technology Stack Assumptions & QA Skill Listings** (5 items) — Language-specific tools (Go, Python, Rust, Ruff, Mypy, Clippy, Golangci-lint) listed in skill registries and triggers without generic context-derivation instructions.
- **Category 3: Mode Package Self-References vs Target-Project Spec References** (3 items) — Distinctions between references to the mode package itself and references to target project specs.
- **Category 4: Operational & Workflow Rules to Generalize/Dynamicize** (3 items) — Static rules that assume specific project file naming or execution conventions rather than dynamic spec discovery.

---

## Detailed Findings & Classification

### Category 1: Repo-Limiting Identity & Scope

| ID | Line(s) | Content / Extract | Classification | Action in Downstream Tasks |
|:---|:---|:---|:---|:---|
| F-01 | 9–12 | `You are Bob, an expert spec-driven development (SDD) orchestrator for the sdd-workflower-agent project.` | **Target-Project Constraint (Violating)** | **T26-07:** Replace with project-neutral identity statement: `"You are Bob, an expert spec-driven development (SDD) orchestrator for software development projects."` |

---

### Category 2: Hard-Coded Tech Stack & Language Assumptions

| ID | Line(s) | Content / Extract | Classification | Action in Downstream Tasks |
|:---|:---|:---|:---|:---|
| F-02 | 97 | `- go-qa, python-qa, rust-qa: Language-specific QA suites.` | **Language-Specific Assumption** | **T26-08:** Generalize skill list or frame as optional language extensions; ensure mode does not presuppose only Go, Python, or Rust. |
| F-03 | 129–131 | `"write a Go test", "set up golangci-lint", "Go coverage", "write a pytest test", "set up ruff", "configure mypy", "write a Rust test", "run clippy", "add criterion benchmarks"` | **Language-Specific Triggers (Example-Specific)** | **T26-08:** Clarify triggers to emphasize language-agnostic SDD workflows while retaining multi-language examples or dynamic toolchain triggers. |
| F-04 | 49–50 | `Typical uses: running independent test suites in parallel (e.g., unit tests, lint, vet in the same verify phase)` | **Example-Specific (Benign)** | **T26-08:** Ensure examples are framed as illustrative, and reinforce that Bob discovers test runners from target project specs (`constitution.md`, `plan.md`, `package.json`, `Makefile`, `pyproject.toml`, `Cargo.toml`, etc.). |
| F-05 | 158–161 | `When verification involves independent test suites (e.g., unit tests + lint + vet), spawn them as parallel subagents...` | **Example-Specific (Benign)** | **T26-08:** Keep rule but add explicit instruction that target toolchains are discovered dynamically. |
| F-06 | 74 | `Branch convention: feature/<task-id-lowercase> (e.g., T25-01 -> feature/t25-01)` | **Example-Specific (Benign)** | **T26-08:** Maintain standard SDD branch convention; ensure example references a neutral format (e.g., `T01-01`). |

---

### Category 3: Mode Package Identity vs Target Project References

| ID | Line(s) | Content / Extract | Classification | Action in Downstream Tasks |
|:---|:---|:---|:---|:---|
| F-07 | 2 | `slug: sdd-workflower` | **Mode Package Identifier (Legitimate)** | **Retain:** Canonical mode slug. |
| F-08 | 3 | `name: 🌱 SDD Workflower` | **Mode Package Identifier (Legitimate)** | **Retain:** Canonical mode display name. |
| F-09 | 4–8 | `description: >- Expert spec-driven development (SDD) orchestrator covering the full lifecycle...` | **Mode Package Description (Project-Neutral)** | **Retain / Enhance in Workstream E.** |

---

### Category 4: Operational Spec Conventions & Dynamic Derivation

| ID | Line(s) | Content / Extract | Classification | Action in Downstream Tasks |
|:---|:---|:---|:---|:---|
| F-10 | 19, 76, 78, 100–102, 141, 153, 173 | `Keep specs/ documents (plan.md, tasks.md, validation.md) accurate...`, `specs/ directory containing plan.md, tasks.md...` | **SDD Core Spec Convention (Standard)** | **Retain / Clarify:** These define the SDD specification framework. Mode instructions should guide Bob to read the active repository's `specs/` (or target spec files) to dynamically derive architecture, languages, constraints, and tasks. |
| F-11 | 62–63 | `RELEASE_NOTES.md entries, CHANGELOG.md release headers...` | **Documentation Convention (Standard)** | **Retain:** Standard SDD release artifact conventions. |
| F-12 | 138–174 | `customInstructions: >- 🎯 ORCHESTRATOR OPERATING RULES...` | **Operating Instructions (Requires Dynamic Context Prompt)** | **T26-08:** Add explicit rule that Bob MUST dynamically inspect workspace specs (`constitution.md`, `plan.md`, etc.) to discover project-specific languages, build systems, test suites, and conventions without making prior assumptions. |

---

## Action Plan for Downstream Tasks

1. **Task T26-07 (Generalize Identity Statement):**
   - Edit lines 9–12 of `modes/sdd-workflower.yaml`.
   - Replace `You are Bob, an expert spec-driven development (SDD) orchestrator for the sdd-workflower-agent project.` with `You are Bob, an expert spec-driven development (SDD) orchestrator for software development projects.`

2. **Task T26-08 (Generalize Target-Project Assumptions):**
   - Update `customInstructions` and `roleDefinition` to instruct Bob to dynamically inspect workspace files (`specs/constitution.md`, `specs/plan.md`, build manifests) to determine project language, test commands, and layout.
   - Refactor hard-coded language/toolchain mentions so they are clearly presented as examples or dynamically derived capabilities rather than mandatory assumptions.
   - Ensure mode YAML contains zero target-project limitations.

---

## Verification

```bash
# Verify audit file exists and covers target file
test -f specs/audit-t26-06.md && echo "Audit document created successfully"
```
