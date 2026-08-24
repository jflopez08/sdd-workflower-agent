# git-workflows

Manage Git workflows with safe defaults and best practices.

## What it does

Provides comprehensive Git workflow guidance covering branching strategies, commit conventions, pull requests, repository maintenance, and troubleshooting. Emphasizes focused, reversible steps and follows Conventional Commits format.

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

## Key features

- Branch naming conventions (`feature/`, `fix/`, `hotfix/`, etc.)
- Conventional Commits format
- Pull request workflows
- Branch cleanup and maintenance
- Interactive rebase
- Cherry-pick and stash operations
- History viewing and comparison
- Tag management
- Troubleshooting common issues

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions