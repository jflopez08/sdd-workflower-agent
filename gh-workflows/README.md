# gh-workflows

Manage GitHub workflows using the GitHub CLI (gh).

## What it does

Provides comprehensive guidance for GitHub CLI operations including pull requests, issues, releases, repository management, and GitHub Actions workflows. Covers common workflows like feature development, bug fixes, releases, and hotfixes with safe defaults and clear commands.

## How to invoke

```
create a pull request
list open issues
create a release
help with GitHub workflow
manage GitHub Actions
review pull request
```

## Example output

Question: "Create a pull request for my feature branch"

Normal response:
> ```bash
> gh pr create --title "feat: Add new feature" \
>   --body "## Description
> Implements new feature X
> 
> ## Changes
> - Added feature Y
> - Updated documentation
> 
> ## Testing
> - [x] Unit tests pass
> - [x] Integration tests pass" \
>   --label enhancement \
>   --reviewer @teammate
> ```

## Key features

- Pull request creation and management
- Issue tracking and management
- Release workflows
- Repository operations
- GitHub Actions integration
- Code review workflows
- Search and discovery
- Gist management

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions