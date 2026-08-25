---
name: gh-workflows
description: >-
  Manage GitHub workflows using the GitHub CLI (gh) including pull requests, issues, releases,
  and repository operations. Use when the user asks for GitHub operations, PR management, issue
  tracking, release workflows, or GitHub-specific automation. Also trigger for phrases like
  "create a PR", "merge pull request", "open an issue", "create a GitHub release", "list PRs",
  "approve a PR", "set up GitHub Actions", or any gh CLI operation.
metadata:
  author: Product Excellence Office
  version: "1.0.0"
  display_name: GitHub Workflows
  short_description: Guides GitHub CLI (gh) operations — PRs, issues, releases, repository settings, and GitHub Actions — with safe defaults.
  iconName: wrench
  example_prompts:
    - "Create a pull request for this branch"
    - "Approve and merge the PR"
    - "Create a GitHub release with release notes"
    - "List open issues assigned to me"
    - "Set up a GitHub Actions workflow"
---

Guide GitHub CLI operations with safe defaults and clear workflow recommendations. Prefer focused, reversible steps over broad changes.

## When to use

Use this skill when the user:
- asks for GitHub CLI operations like PR creation, issue management, or releases
- wants GitHub workflow or automation guidance
- needs help with pull request reviews or approvals
- wants issue tracking or project management help
- needs help with GitHub Actions, releases, or repository settings
- wants to interact with GitHub without leaving the terminal

## Prerequisites

Ensure GitHub CLI is installed and authenticated:
```bash
# Check if gh is installed
gh --version

# Authenticate with GitHub
gh auth login

# Check authentication status
gh auth status
```

## Core guidance

### Pull request workflows

#### Create pull request

```bash
# Create PR with title and body
gh pr create --title "feat: Add new feature" --body "Description of changes"

# Create PR interactively
gh pr create

# Create PR with specific base branch
gh pr create --base main --head feature/new-feature

# Create draft PR
gh pr create --draft --title "WIP: Feature in progress"

# Create PR with reviewers and assignees
gh pr create --reviewer @user1,@user2 --assignee @me

# Create PR with labels
gh pr create --label bug,urgent --title "fix: Critical bug"

# Create PR from template
gh pr create --template .github/PULL_REQUEST_TEMPLATE.md
```

#### View and list PRs

```bash
# List open PRs
gh pr list

# List PRs with filters
gh pr list --state all
gh pr list --author @me
gh pr list --assignee @me
gh pr list --label bug
gh pr list --base main

# View PR details
gh pr view 123
gh pr view 123 --web

# View PR diff
gh pr diff 123

# View PR checks
gh pr checks 123
```

#### Review PRs

```bash
# Check out PR locally
gh pr checkout 123

# Review PR
gh pr review 123 --approve
gh pr review 123 --request-changes --body "Please fix X"
gh pr review 123 --comment --body "Looks good overall"

# Add review comment to specific file
gh pr review 123 --comment --body "Fix this" --file path/to/file.js --line 42
```

#### Manage PRs

```bash
# Merge PR
gh pr merge 123
gh pr merge 123 --squash
gh pr merge 123 --rebase
gh pr merge 123 --merge

# Merge with auto-delete branch
gh pr merge 123 --squash --delete-branch

# Close PR without merging
gh pr close 123

# Reopen closed PR
gh pr reopen 123

# Mark PR as ready for review
gh pr ready 123

# Edit PR details
gh pr edit 123 --title "New title"
gh pr edit 123 --body "Updated description"
gh pr edit 123 --add-label bug
gh pr edit 123 --add-reviewer @user
```

### Issue workflows

#### Create issues

```bash
# Create issue interactively
gh issue create

# Create issue with title and body
gh issue create --title "Bug: App crashes on startup" --body "Steps to reproduce..."

# Create issue with labels and assignees
gh issue create --label bug,urgent --assignee @me

# Create issue from template
gh issue create --template bug_report.md

# Create issue with milestone
gh issue create --milestone v1.0.0
```

#### View and list issues

```bash
# List open issues
gh issue list

# List issues with filters
gh issue list --state all
gh issue list --author @me
gh issue list --assignee @me
gh issue list --label bug
gh issue list --milestone v1.0.0

# View issue details
gh issue view 456
gh issue view 456 --web

# View issue comments
gh issue view 456 --comments
```

#### Manage issues

```bash
# Close issue
gh issue close 456
gh issue close 456 --comment "Fixed in PR #123"

# Reopen issue
gh issue reopen 456

# Edit issue
gh issue edit 456 --title "Updated title"
gh issue edit 456 --add-label enhancement
gh issue edit 456 --add-assignee @user

# Comment on issue
gh issue comment 456 --body "Working on this"

# Pin issue
gh issue pin 456

# Transfer issue to another repo
gh issue transfer 456 owner/other-repo
```

### Release workflows

#### Create releases

```bash
# Create release interactively
gh release create v1.0.0

# Create release with notes
gh release create v1.0.0 --title "Version 1.0.0" --notes "Release notes here"

# Create release with auto-generated notes
gh release create v1.0.0 --generate-notes

# Create draft release
gh release create v1.0.0 --draft

# Create pre-release
gh release create v1.0.0-beta --prerelease

# Create release with assets
gh release create v1.0.0 ./dist/*.zip ./dist/*.tar.gz
```

#### View and list releases

```bash
# List releases
gh release list

# View release details
gh release view v1.0.0
gh release view v1.0.0 --web

# Download release assets
gh release download v1.0.0
gh release download v1.0.0 --pattern "*.zip"
```

#### Manage releases

```bash
# Edit release
gh release edit v1.0.0 --title "New title"
gh release edit v1.0.0 --notes "Updated notes"

# Upload additional assets
gh release upload v1.0.0 ./new-asset.zip

# Delete release
gh release delete v1.0.0

# Delete release and tag
gh release delete v1.0.0 --yes --cleanup-tag
```

### Repository operations

#### View repository info

```bash
# View repository details
gh repo view
gh repo view owner/repo
gh repo view --web

# Clone repository
gh repo clone owner/repo
gh repo clone owner/repo target-directory

# Fork repository
gh repo fork owner/repo
gh repo fork owner/repo --clone
```

#### Create and manage repositories

```bash
# Create new repository
gh repo create my-new-repo --public
gh repo create my-new-repo --private
gh repo create my-new-repo --public --clone

# Create from template
gh repo create my-new-repo --template owner/template-repo

# Archive repository
gh repo archive owner/repo

# Delete repository
gh repo delete owner/repo
```

#### Repository settings

```bash
# Edit repository settings
gh repo edit --description "New description"
gh repo edit --homepage "https://example.com"
gh repo edit --enable-issues
gh repo edit --enable-wiki
gh repo edit --default-branch main

# Sync fork
gh repo sync owner/fork
```

### GitHub Actions workflows

#### View workflow runs

```bash
# List workflow runs
gh run list

# List runs for specific workflow
gh run list --workflow=ci.yml

# View run details
gh run view 123456
gh run view 123456 --web

# View run logs
gh run view 123456 --log

# Download run artifacts
gh run download 123456
```

#### Manage workflow runs

```bash
# Rerun workflow
gh run rerun 123456

# Rerun failed jobs only
gh run rerun 123456 --failed

# Cancel workflow run
gh run cancel 123456

# Watch workflow run
gh run watch 123456
```

#### Trigger workflows

```bash
# Trigger workflow manually
gh workflow run ci.yml

# Trigger with inputs
gh workflow run deploy.yml --field environment=production

# List workflows
gh workflow list

# View workflow details
gh workflow view ci.yml

# Enable/disable workflow
gh workflow enable ci.yml
gh workflow disable ci.yml
```

### Code review workflows

#### Review checklist

Before approving:
- [ ] Code follows project conventions
- [ ] Tests are included and passing
- [ ] Documentation is updated
- [ ] No security vulnerabilities introduced
- [ ] Performance impact is acceptable
- [ ] Breaking changes are documented

#### Review commands

```bash
# Check out PR for local testing
gh pr checkout 123
# Run tests locally
# Review code changes

# Approve if everything looks good
gh pr review 123 --approve --body "LGTM! Tests pass locally."

# Request changes if issues found
gh pr review 123 --request-changes --body "Please address the following:\n- Fix X\n- Update Y"

# Add comments during review
gh pr review 123 --comment --body "Consider refactoring this section"
```

### Search and discovery

```bash
# Search issues
gh search issues "bug" --repo owner/repo
gh search issues "is:open label:bug"

# Search PRs
gh search prs "is:open review:required"
gh search prs "author:@me is:merged"

# Search code
gh search code "function authenticate" --repo owner/repo

# Search repositories
gh search repos "topic:machine-learning language:python"
```

### Gist management

```bash
# Create gist
gh gist create file.txt
gh gist create file1.txt file2.txt --public
gh gist create --desc "Description" file.txt

# List gists
gh gist list

# View gist
gh gist view abc123

# Edit gist
gh gist edit abc123

# Delete gist
gh gist delete abc123
```

## Common workflows

### Feature development with PR

```bash
# 1. Create feature branch (use git)
git checkout -b feature/new-feature

# 2. Make changes and commit
git add .
git commit -m "feat: implement new feature"

# 3. Push branch
git push -u origin feature/new-feature

# 4. Create PR
gh pr create --title "feat: Add new feature" \
  --body "## Description
Implements new feature X

## Changes
- Added feature Y
- Updated documentation

## Testing
- [ ] Unit tests pass
- [ ] Integration tests pass" \
  --label enhancement \
  --reviewer @teammate

# 5. Monitor PR checks
gh pr checks

# 6. Address review feedback
git add .
git commit -m "fix: address review feedback"
git push

# 7. Merge when approved
gh pr merge --squash --delete-branch
```

### Bug fix workflow

```bash
# 1. Create issue for bug
gh issue create --label bug --title "Bug: Description" \
  --body "## Steps to reproduce
1. Step 1
2. Step 2

## Expected behavior
...

## Actual behavior
..."

# 2. Create fix branch
git checkout -b fix/bug-description

# 3. Fix and commit
git add .
git commit -m "fix: resolve bug description"
git push -u origin fix/bug-description

# 4. Create PR that references issue
gh pr create --title "fix: Resolve bug description" \
  --body "Fixes #123" \
  --label bug

# 5. Merge and close issue automatically
gh pr merge --squash --delete-branch
```

### Release workflow

```bash
# 1. Ensure main branch is up to date
git checkout main
git pull origin main

# 2. Create and push tag
git tag -a v1.0.0 -m "Release version 1.0.0"
git push origin v1.0.0

# 3. Create release with auto-generated notes
gh release create v1.0.0 \
  --title "Version 1.0.0" \
  --generate-notes

# 4. Upload release assets if needed
gh release upload v1.0.0 ./dist/*.zip

# 5. Announce release
gh issue create --title "Version 1.0.0 Released" \
  --label announcement \
  --body "See release notes: https://github.com/owner/repo/releases/tag/v1.0.0"
```

### Hotfix workflow

```bash
# 1. Create hotfix branch from main
git checkout main
git pull origin main
git checkout -b hotfix/critical-fix

# 2. Apply fix
git add .
git commit -m "fix: critical production issue"
git push -u origin hotfix/critical-fix

# 3. Create urgent PR
gh pr create --title "fix: Critical production issue" \
  --body "## Issue
Critical bug affecting production

## Fix
Applied immediate fix

## Testing
Tested locally and in staging" \
  --label urgent,hotfix \
  --reviewer @lead

# 4. Fast-track merge
gh pr merge --squash --delete-branch

# 5. Create hotfix release
git checkout main
git pull origin main
git tag -a v1.0.1 -m "Hotfix release 1.0.1"
git push origin v1.0.1
gh release create v1.0.1 --title "Hotfix 1.0.1" --notes "Critical bug fix"
```

## Advanced usage

### Aliases

Create custom aliases in `~/.config/gh/config.yml`:

```yaml
aliases:
  pv: pr view
  pc: pr create --web
  il: issue list --assignee @me
  co: pr checkout
  prs: pr status
```

Usage:
```bash
gh pv 123
gh pc
gh il
```

### Scripting with gh

```bash
# Get PR number from current branch
PR_NUM=$(gh pr view --json number -q .number)

# Check if PR is approved
APPROVED=$(gh pr view $PR_NUM --json reviewDecision -q .reviewDecision)
if [ "$APPROVED" = "APPROVED" ]; then
  gh pr merge $PR_NUM --squash
fi

# List all open PRs and check status
gh pr list --json number,title,statusCheckRollup | \
  jq -r '.[] | "\(.number): \(.title) - \(.statusCheckRollup.state)"'
```

### Environment variables

```bash
# Set default repository
export GH_REPO="owner/repo"

# Set default editor
export GH_EDITOR="code --wait"

# Use specific GitHub host
export GH_HOST="github.enterprise.com"
```

## Safety checks

Before creating PR:
- ensure branch is up to date with base
- run tests locally
- review your own diff
- write clear PR description
- add appropriate labels and reviewers

Before merging PR:
- ensure all checks pass
- ensure required approvals are met
- review final diff
- confirm no conflicts
- verify CI/CD pipeline is ready

Before creating release:
- ensure all PRs are merged
- verify version number follows semver
- review changelog
- test release artifacts
- prepare release notes

## Best practices

- use descriptive PR and issue titles
- link PRs to issues with "Fixes #123" or "Closes #123"
- add labels for better organization
- request reviews from relevant team members
- keep PRs focused and small
- respond to review feedback promptly
- use draft PRs for work in progress
- automate repetitive tasks with gh aliases
- leverage GitHub Actions for CI/CD
- document complex workflows in repository
- use templates for consistent PRs and issues
- clean up merged branches regularly

## Troubleshooting

Authentication issues:
```bash
# Re-authenticate
gh auth login

# Check auth status
gh auth status

# Switch accounts
gh auth switch
```

API rate limits:
```bash
# Check rate limit status
gh api rate_limit
```

PR conflicts:
```bash
# Update branch with latest from base
gh pr checkout 123
git fetch origin
git rebase origin/main
git push --force-with-lease
```

Failed checks:
```bash
# View check details
gh pr checks 123

# View logs
gh run view <run-id> --log

# Rerun checks
gh run rerun <run-id>
```

## Integration with git workflows

GitHub CLI complements git workflows:

1. Use `git` for local version control operations
2. Use `gh` for GitHub-specific operations (PRs, issues, releases)
3. Combine both for complete SDLC workflows

Example combined workflow:
```bash
# Git operations
git checkout -b feature/new-feature
git add .
git commit -m "feat: add feature"
git push -u origin feature/new-feature

# GitHub operations
gh pr create --title "feat: Add feature"
gh pr checks
gh pr merge --squash
```

## Boundaries

Provide guidance and commands, but do not assume destructive GitHub actions are safe without confirmation. Be extra explicit before:
- deleting repositories
- force-merging PRs
- closing issues in bulk
- deleting releases
- modifying repository settings
- transferring repositories

Always confirm with user before executing potentially destructive operations.