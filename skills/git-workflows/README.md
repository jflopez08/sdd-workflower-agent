# git-workflows

Manage Git workflows with safe defaults and best practices.

## What it does

Provides comprehensive Git workflow guidance covering branching strategies, commit conventions,
pull requests, repository maintenance, and troubleshooting. Emphasizes focused, reversible steps
and follows Conventional Commits format. Also serves as the knowledge source for the
`git-workflows-runner` agent persona, which other skills spawn to perform headless local Git
operations.

## How to invoke

```
create a feature branch
help with git workflow
resolve merge conflicts
clean up branches
write a commit message
rebase my branch
```

## Example output

Question: "How do I create a feature branch and commit?"

Normal response:
> ```bash
> # Create feature branch
> git checkout -b feature/add-csv-export
>
> # Make changes and commit
> git add .
> git commit -m "feat(export): add CSV export functionality
>
> Implement CSV export with configurable columns.
> Includes error handling for large datasets.
>
> Closes #123"
>
> # Push branch
> git push -u origin feature/add-csv-export
> ```

## Workflow structure

- **Branching** — `feature/`, `fix/`, `hotfix/`, `docs/`, `chore/` naming; trunk-based vs GitFlow; stale-branch cleanup
- **Commit messages** — Conventional Commits (`<type>(<scope>): <subject>`); full type taxonomy in `reference/commits.md`
- **Pull requests** — title format, description templates, review etiquette, merge strategies, post-merge cleanup
- **Conflict resolution** — rebase-based resolution; `git stash`; `--force-with-lease` safety
- **Troubleshooting** — detached HEAD recovery, `git reflog`, lost stash, non-fast-forward rejections
- **Safety checks** — pre-commit, pre-push, and pre-merge gatekeeping rules

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| github-cli | Remote GitHub operations — PR creation, CI status, GitHub Release management |
| task-commit | Commit a completed and verified task from `tasks.md` with a PR |
| quick-commit | Commit miscellaneous ad-hoc changes directly on any branch |
| release-prepare | Conventional commit and tag conventions for version bump commits |
| release-publish | Tag creation and push at release time |

## Subagent usage

`git-workflows` runs entirely in the main context. It does not spawn subagents.

Instead, it is the **knowledge source** for the `git-workflows-runner` agent persona, which is
spawned by other skills (`sdd-status`, `sdd-rotate-phase`, `sdd-populate-tasks`, etc.) to execute
local Git operations headlessly — branch creation, commit-lint, pre-merge checks, stage → commit
→ push pipelines.

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
