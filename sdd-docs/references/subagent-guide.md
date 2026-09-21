# Subagent Usage Guide — `sdd-docs`

When to use `spawn_subagent` in SDD workflows, which tasks benefit from delegation,
and how to pass SDD context to a subagent.

---

## When to Use a Subagent

Subagents add overhead. Use them only when the benefit (context savings, parallelism) outweighs
the setup cost. The general rule:

> **Spawn a subagent when the work is clearly self-contained, the result can be summarised back
> in a few lines, and doing the work inline would significantly inflate the main context.**

| Scenario | Spawn? | Reason |
|----------|--------|--------|
| `specs/tasks.md` has ≤ 30 tasks | ❌ No | Read inline — overhead not worth it |
| `specs/tasks.md` has > 30 tasks and you need a status summary | ✅ Yes | Avoids loading the full file into main context |
| Phase snapshot requires 3–4 new files | ✅ Yes | Parallel writes; keeps main context free for rotation steps |
| Only 1–2 snapshot files to write | ❌ No | Write inline — subagent adds latency for little benefit |
| Running independent test suites (unit, lint, integration) | ✅ Yes | All suites run concurrently; collect results before continuing |
| Sequential steps that share state (build then test) | ❌ No | Dependencies prevent parallelism |

---

## Subagent Types Available

| Name | Model | Best for |
|------|-------|----------|
| `"explore"` | Explorer (fast) | Read-only analysis — scanning files, counting tasks, producing summaries |
| `"general"` | Default (capable) | Multi-file writes, synthesis, anything requiring generation |

Use `"explore"` for read-only work; it is faster and cheaper.
Use `"general"` for any task that writes files.

---

## Task Patterns That Benefit From Subagents

### 1. Large Task-List Analysis

When `specs/tasks.md` exceeds ~30 tasks, spawn `sdd-status-analyzer` to count completions,
surface blocked items, and return a structured summary.

```javascript
spawn_subagent({
  name: "explore",
  description: `
Read specs/tasks.md. For each task extract:
  - Task ID (e.g. T3-01)
  - Short title
  - Status: [ ] pending | [-] in-progress | [x] complete
  - Workstream (letter suffix or "—" if none)

Return a JSON array:
[
  { "id": "T3-01", "title": "...", "status": "complete", "workstream": "A" },
  ...
]

Then append a plain-text summary:
  Phase N: X complete, Y in-progress, Z pending
  In-progress: T3-XX, T3-YY
  Next pending: T3-ZZ

No file modifications. Read-only.
  `
})
```

**Integrating the output:** Use the JSON array to drive task status updates in `specs/tasks.md`.
Use the plain-text summary as the `Phase:` line in the status commit report.

---

### 2. Phase Snapshot File Creation

When `sdd-rotate-phase` closes a phase, it must write four frozen artifact files. Delegate to
`sdd-snapshot-agent` when all four files are needed and the main context should stay clean.

```javascript
spawn_subagent({
  name: "general",
  description: `
You are sdd-snapshot-agent. Write exactly four snapshot files for Phase XX into
specs/phases/phase-XX/. Do not write any other files.

Source content to snapshot:
- specs/plan.md excerpt for Phase XX (provided below)
- specs/tasks.md (full content provided below)
- specs/validation.md (full content provided below)

Files to create:
1. specs/phases/phase-XX/plan.md  — copy the Phase XX section from specs/plan.md
2. specs/phases/phase-XX/tasks.md — copy specs/tasks.md verbatim
3. specs/phases/phase-XX/validation.md — copy specs/validation.md verbatim
4. specs/phases/phase-XX/notes.md — synthesize from the fields below

notes.md fields:
- Summary: <brief description of what was delivered>
- Deviations: <list any tasks that deviated from the plan>
- Lessons learned: <observations worth noting>
- Risks discovered: <any new risks surfaced during the phase>
- Carryover items: <incomplete tasks carried to next phase>

<PASTE SOURCE CONTENT HERE>

Return JSON:
{
  "files_written": ["specs/phases/phase-XX/plan.md", ...],
  "notes_summary": "<one sentence summary>",
  "warnings": []
}
  `
})
```

---

### 3. Parallel Test Suite Runs

When verifying a task, independent test targets (unit tests, lint, vet, integration tests) can
run concurrently. Spawn one subagent per target in the same turn.

```javascript
// Spawn all three in one turn — they run concurrently
spawn_subagent({ name: "general", description: "Run: go test ./... in /path/to/project. Report exit code and any failures." })
spawn_subagent({ name: "general", description: "Run: go vet ./... in /path/to/project. Report exit code and any warnings." })
spawn_subagent({ name: "general", description: "Run: golangci-lint run ./... in /path/to/project. Report exit code and any issues." })
```

Collect all three results before continuing. Fail-fast if any returns a non-zero exit code.

---

## Passing SDD Context to a Subagent

By default, subagents run in a fresh context. Pass relevant content explicitly in the `description`:

```javascript
spawn_subagent({
  name: "general",
  fork_context: false,           // keep subagent context clean
  description: `
Project: <project name>
Phase: Phase 3
Relevant constraint: all SDD spec files must live inside specs/

<paste the relevant content inline>

Task: ...
  `
})
```

**Use `fork_context: true`** only when the subagent needs decisions made earlier in the
conversation — for example, if the user confirmed a non-standard path earlier in the session.
Forking is expensive (passes the full parent context); use it sparingly.

---

## Constraints for Subagents Writing SDD Files

Always instruct write-capable subagents to:

- Write **only** to the paths explicitly listed in the description.
- **Not** modify `specs/tasks.md`, `specs/plan.md`, `specs/validation.md`, or root files
  unless that is the explicit purpose.
- **Not** run git commands.
- Return a structured JSON result so the parent agent can verify the output.

---

## Verifying Subagent Output

After any subagent that writes files, the parent agent must verify:

```bash
for f in <list of expected files>; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

If a file is missing or empty:
1. Check the subagent's `warnings` field.
2. Write the missing file inline — do not re-spawn for a single missing file.

---

## Avoiding Unnecessary Subagents

- If `git diff --name-only` shows only 2–3 changed files, a subagent adds overhead without benefit.
- If the user explicitly lists which tasks are complete, trust that input — no task-analysis subagent needed.
- Subagents cannot see the parent agent's in-memory state — everything they need must be in the description.
