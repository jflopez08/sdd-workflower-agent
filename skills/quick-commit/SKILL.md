---
name: quick-commit
description: >
  Commit and push miscellaneous changes on any branch — changes that are unrelated to any
  task.md task. Invoked explicitly as /quick-commit. Detects the current branch automatically;
  surfaces an advisory confirmation when pushing directly to a protected branch (main, master,
  develop). Stages changed files, writes a conventional commit message, and pushes. No PR is
  opened. Use when the user says /quick-commit, "quick commit these changes", "push this hotfix
  directly", "commit and push without a PR", "stage everything and push", or any similar
  ad-hoc commit-and-push request outside of a tracked task workflow.
metadata:
  disable-model-invocation: false
  author: Product Excellence Office
  version: "1.21.0"
  display_name: Quick Commit
  short_description: Stages miscellaneous changes, writes a conventional commit message, and pushes on any branch — advisory warning on protected branches.
  iconName: upload
  example_prompts:
    - "/quick-commit"
    - "Quick commit these config changes"
    - "Push this hotfix directly — no PR needed"
    - "Commit and push these docs changes without a PR"
    - "Stage everything and push a quick fix"
    - "feat!: breaking change — commit and push"
---

# Quick Commit

Commit and push miscellaneous changes directly from the current branch. No PR, no task context.

> **Scope:** Use this skill for ad-hoc, out-of-band changes (typos, config tweaks, version bumps)
> that don't belong to a tracked task. For task-scoped work use the `sdd-workflower` mode (full pipeline) or `task-commit` (commit step only).

---

## Step 1 — Review the Working Tree

Run both commands and review the output:

```bash
git status
git diff --stat
```

Show the user what is staged, unstaged, and untracked. If there are changes the user may not
intend to commit (build artifacts, temp files, secrets), flag them explicitly before proceeding.

---

## Step 2 — Detect the Current Branch

Run:

```bash
git branch --show-current
```

**Detached HEAD (empty output):** Stop immediately. Tell the user they are in a detached HEAD
state and ask them to checkout a named branch before proceeding.

**Protected branch detected:** If the output matches `main`, `master`, or `develop`, surface
the advisory warning block below and wait for explicit confirmation before continuing.

```
⚠️  ADVISORY WARNING ─────────────────────────────────────────────────────────
You are about to push directly to '<branch-name>'.

This branch is treated as protected at most remotes. Direct pushes bypass
pull-request review and may trigger branch-protection rules.

Remote branch protection rules are the authoritative gate — if protections
are enabled on the remote, this push will be rejected regardless.

Do you want to proceed? (yes / no)
─────────────────────────────────────────────────────────────────────────────
```

Proceed only if the user responds **yes**. On **no**, stop here and summarise that the push
was cancelled — the staged changes are preserved locally.

**Any other branch:** Confirm the branch name and continue without a warning.

> **Reference:** `git-workflows/reference/branching.md` documents which branch patterns trigger
> the advisory, the full branch-naming convention, and the bypass guidance in full.
> `references/branch-strategy.md` remains available for a concise summary.

---

## Step 3 — Stage Files

Ask the user: "Should I stage all changes (`git add .`) or only specific files?"

- If all: run `git add .`
- If specific: run `git add <file1> <file2> ...` using the files the user names

---

## Step 4 — Write the Commit Message

Write a [Conventional Commits](https://www.conventionalcommits.org/) message based on the diff:

- **Subject line:** `<type>(<scope>): <imperative summary>` — ≤72 chars, no trailing period
- **Type:** choose the best fit for out-of-band work:
  - `fix` — patches a bug
  - `feat` — introduces a new capability
  - `feat!` — breaking change (appends `BREAKING CHANGE:` footer automatically)
  - `chore` — maintenance, dependency bumps, tooling
  - `docs` — documentation only
  - `refactor` — restructures code without behaviour change
  - `style` — formatting, whitespace (no logic change)
  - `test` — adds or updates tests
  - `build` — build system or external dependency changes
  - `ci` — CI/CD configuration changes
- **Body:** include only when the *why* is non-obvious; omit for trivial changes
- **Footer:** required for `feat!`; add `BREAKING CHANGE: <description>`

**Examples:**

```
docs(readme): fix typo in installation section

chore(deps): bump pyyaml from 6.0.1 to 6.0.2

feat(skill): add detached-HEAD guard to quick-commit

feat!(api): remove deprecated /v1/commit endpoint

BREAKING CHANGE: /v1/commit is no longer served; migrate to /v2/commit
```

Show the proposed message to the user and wait for approval before committing.

> **Reference:** `git-workflows/reference/commits.md` is the canonical Conventional Commits
> reference — full type taxonomy, scope guidelines, subject/body/footer rules, and annotated
> examples. `references/conventional-commits.md` is a thin adapter that summarises the key
> types and defers to `git-workflows/reference/commits.md` for the full specification.
> `scripts/validate_commit.py` can validate a message before committing.

---

## Step 5 — Commit

```bash
git commit -m "<subject>"
```

If a body or footer is needed, use additional `-m` flags:

```bash
git commit -m "<subject>" -m "<body>" -m "<footer>"
```

---

## Step 6 — Push

```bash
git push origin <branch>
```

Where `<branch>` is the value detected in Step 2.

**Non-fast-forward failure:** If the push is rejected because the remote has commits the local
branch doesn't have, stop and tell the user — do not force-push. Ask them to pull and resolve
the divergence manually before retrying.

**No upstream set:** If push fails with "no upstream branch", run:

```bash
git push --set-upstream origin <branch>
```

> **Reference:** `git-workflows/reference/troubleshooting.md` contains detailed recovery
> patterns for non-fast-forward rejections, missing upstream configuration, and other common
> push failure modes.

---

## Step 7 — Confirm

Report:

- Commit SHA (from `git log -1 --oneline`)
- Branch pushed to
- Files committed
- Push result

---

## Companion Skills and Agent Personas

Use these skills and agent personas alongside `quick-commit` for ad-hoc commit and push operations. For comprehensive details, see [`references/companion-skills.md`](references/companion-skills.md) if present.

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| [`git-workflows`](../git-workflows/SKILL.md) | Conventional commit message conventions and branch-naming guidance |
| [`task-commit`](../task-commit/SKILL.md) | When the change belongs to a tracked task and a PR is required |
| [`github-cli`](../github-cli/SKILL.md) | When the push must also open a PR despite the quick-commit context |

### Delegatable Agent Personas

`quick-commit` does not spawn dedicated subagents. It operates inline. For workflows that require a headless commit agent, the `git-workflows-runner` persona from `git-workflows` can be used as a delegate.

For the full `quick-commit-agent` invocation contract, output schema, and failure modes, see [`references/subagent-guide.md`](references/subagent-guide.md).

### Subagent Usage Patterns

N/A — this skill runs entirely in the main context. No subagent delegation is performed by `quick-commit`.
