# T27-07 — SKILL.md Persona/Subagent Content Inventory

**Task ID:** T27-07
**Workstream:** D (`SKILL.md` Agent Persona Guidance Audit)
**Generated:** Phase 27
**Sources scanned:** `skills/*/SKILL.md` (all 17 files)

This inventory records current line count, presence of detailed persona/subagent instructions, content candidates for relocation to `subagent-guide.md`, and any `.yaml`-path references that must be updated to `.md`.

---

## Inventory Table

| Skill | Lines | Detailed persona/subagent instructions? | Content candidates for relocation | `.yaml`-path references |
|-------|-------|-----------------------------------------|-----------------------------------|------------------------|
| `git-workflows` | 206 | No | None | None |
| `go-qa` | 391 | No | None | None |
| `python-qa` | 409 | No | None | `templates/pre_commit_config.yaml` (×2) — template filename, not a persona path; no update needed |
| `quick-commit` | 186 | No | None | None |
| `release-prepare` | 326 | **Yes** — full `spawn_subagent({…})` call block with inline persona prompt for `release-changelog-validator` (lines 204–226) | Inline `spawn_subagent` block and output-schema description → relocate to `release-prepare/references/subagent-guide.md` | None |
| `release-publish` | 331 | **Yes** — three named inline "Subagent 1/2/3" blocks describing parallel preflight checks (lines 135–156) | Inline subagent task descriptions → relocate to `release-publish/references/subagent-guide.md` | None |
| `rust-qa` | 450 | No | None | `.pre-commit-config.yaml` in a prose reference (line 358) — template filename, not a persona path; no update needed |
| `sdd-docs` | 299 | **Yes** — `### Delegatable Agent Personas` table (lines 277–286), `## Subagent Usage Patterns` prose (lines 290–298), `spawn_subagent` mention | Persona table and subagent usage narrative → keep a concise routing pointer; full detail belongs in `sdd-docs/references/subagent-guide.md` | None |
| `sdd-plan-next-phase` | 273 | **Yes** — `## Companion Skills` table includes two "Subagent persona" rows for `git-workflows-runner` and `gh-workflows-runner` with invocation descriptions (lines 260–261) | Subagent persona rows in companion table → reduce to routing pointer; detail belongs in `sdd-plan-next-phase/references/subagent-guide.md` | None |
| `sdd-populate-tasks` | 283 | **Yes** — `### Delegatable Agent Personas` table (lines 276–283) with two personas; inline delegation instruction in Step 5 (lines 241–244) | Persona table and Step-5 delegation block → keep concise pointer; detail belongs in `sdd-populate-tasks/references/subagent-guide.md` | None |
| `sdd-rotate-phase` | 418 | **Yes** — `## Subagent Usage` section (lines 256–351) contains full `spawn_subagent({…})` call template, variable table, post-call verification script, and output schema | Entire `## Subagent Usage` section → relocate to `sdd-rotate-phase/references/subagent-guide.md`; retain one-line routing pointer | None |
| `sdd-status` | 206 | **Yes** — `## Subagent Usage` section (lines 152–194) contains full `spawn_subagent({…})` call template and merge guidance | Entire `## Subagent Usage` section → relocate to `sdd-status/references/subagent-guide.md`; retain one-line routing pointer | None |
| `sdd-validate` | 263 | No | None | None |
| `task-commit` | 139 | No | None | None |
| `task-implement` | 99 | No | None | None |
| `task-merge` | 238 | No | None | None |
| `task-verify` | 101 | No — "subagent" mentioned only in a one-sentence generic tip (lines 63–66); no call template or persona table | None (tip is appropriate inline guidance) | None |

---

## Summary

**Total files scanned:** 17

**Files with detailed persona/subagent instructions (affected by T27-08):** 8

| # | Skill | Type of content to relocate |
|---|-------|-----------------------------|
| 1 | `sdd-rotate-phase` | Full `spawn_subagent` call template + variable table + verification script + output schema (`## Subagent Usage`, lines 256–351) |
| 2 | `sdd-status` | Full `spawn_subagent` call template + merge guidance (`## Subagent Usage`, lines 152–194) |
| 3 | `sdd-docs` | `### Delegatable Agent Personas` table + `## Subagent Usage Patterns` prose (lines 277–299) |
| 4 | `sdd-populate-tasks` | `### Delegatable Agent Personas` table + Step-5 inline delegation block (lines 241–244, 276–283) |
| 5 | `sdd-plan-next-phase` | Two "Subagent persona" rows in `## Companion Skills` table (lines 260–261) |
| 6 | `release-prepare` | Full `spawn_subagent` call block for `release-changelog-validator` (lines 204–226) |
| 7 | `release-publish` | Three inline "Subagent 1/2/3" preflight-check blocks (lines 135–156) |
| 8 | `task-verify` | (Borderline — single-sentence generic tip; recommended to retain inline, no relocation needed) |

**Files with `.yaml`-path references requiring update to `.md`:** 0

- `python-qa` and `rust-qa` reference `.pre-commit-config.yaml` as a template filename (not an agent-persona path). No update needed.

**Files requiring no changes:** 9

`git-workflows`, `go-qa`, `python-qa`, `quick-commit`, `rust-qa`, `sdd-validate`, `task-commit`, `task-implement`, `task-merge`

---

## Notes for T27-08

Each affected skill's `SKILL.md` should retain a concise routing pointer such as:

> For detailed spawning instructions, input/output contract, and failure modes, see [`references/subagent-guide.md`](references/subagent-guide.md).

The relocated content becomes the body of each skill's `references/subagent-guide.md` (created or updated in T27-12).
