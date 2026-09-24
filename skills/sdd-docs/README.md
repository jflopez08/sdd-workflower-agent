# sdd-docs

Create and maintain spec-driven development (SDD) documents with phase snapshots.

## What it does

Establishes a streamlined spec-driven development workflow with five core documents (`requirements.md`, `plan.md`, `tasks.md`, `validation.md`, `constitution.md`) and a phase snapshot system. Root files represent current intent and work, while `phases/` contains frozen snapshots of executed phases for auditability.

## How to invoke

```
create SDD documents
set up spec-driven development
initialize SDD project
rotate phase documents
create phase snapshot
help with SDD workflow
```

## Example output

Question: "Initialize SDD for my project"

Normal response:
> Created SDD structure:
> 
> ```text
> .
> ├── requirements.md    # Problem statement, goals, constraints
> ├── plan.md           # Multi-phase roadmap, architecture
> ├── tasks.md          # Current phase tasks
> ├── validation.md     # Acceptance criteria
> ├── constitution.md   # Ground rules, standards
> └── phases/
>     └── README.md     # Snapshot navigation guide
> ```
> 
> Start by documenting requirements, then develop the multi-phase plan. When a phase completes, snapshot it to `phases/phase-01/` before starting the next phase.

## Document structure

- **requirements.md** — why (problem, goals, users, constraints)
- **plan.md** — how (roadmap, architecture, phases, tradeoffs)
- **tasks.md** — what (current phase actionable tasks)
- **validation.md** — done (acceptance criteria, test plans)
- **constitution.md** — rules (standards, conventions, boundaries)
- **phases/** — history (frozen snapshots of completed phases)

## Phase rotation

When completing a phase:
1. Snapshot current `plan.md`, `tasks.md`, `validation.md` to `phases/phase-N/`
2. Add `notes.md` with retrospective and lessons learned
3. Update root `tasks.md` for next phase
4. Update root `plan.md` to reflect current state

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions