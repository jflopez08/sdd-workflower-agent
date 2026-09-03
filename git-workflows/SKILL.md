---
name: git-workflows
description: >-
  Manage Git workflows including branching, commits, pull requests, and repository maintenance.
  Use when the user asks for Git operations, workflow guidance, branch management, pull request
  help, commit conventions, or version control best practices. Also trigger for phrases like
  "create a branch", "write a commit message", "rebase", "resolve merge conflict", "cherry-pick",
  "stash changes", "clean up branches", or "squash commits".
metadata:
  author: Product Excellence Office
  version: "1.12.0"
  display_name: Git Workflows
  short_description: Guides Git operations — branching, commits, rebasing, conflict resolution, and repo maintenance — with safe defaults.
  iconName: wrench
  example_prompts:
    - "Create a feature branch for this task"
    - "Write a conventional commit message for my changes"
    - "How do I rebase my branch onto main?"
    - "Help me resolve this merge conflict"
    - "Clean up my local branches"
---

Guide Git operations with safe defaults and clear workflow recommendations. Prefer focused, reversible steps over broad Git changes.

## When to use

Use this skill when the user:
- asks for Git operations like branch, commit, merge, rebase, stash, or cherry-pick
- wants Git workflow or best-practice guidance
- needs help with pull requests or code reviews
- wants branch cleanup or repository maintenance guidance
- needs help with Git history management or troubleshooting

## Core guidance

### Branch naming

Format:
```text
<type>/<short-description>
```

Common types:
- `feature/` — new features or enhancements
- `fix/` — bug fixes
- `hotfix/` — urgent production fixes
- `refactor/` — code refactoring
- `docs/` — documentation updates
- `test/` — test additions or modifications
- `chore/` — maintenance tasks

Examples:
- `feature/add-csv-export`
- `fix/handle-empty-input`
- `refactor/improve-error-handling`
- `docs/update-readme`

### Commit messages

Use Conventional Commits:

```text
<type>(<scope>): <subject>

<body>

<footer>
```

Common types:
- `feat`
- `fix`
- `docs`
- `style`
- `refactor`
- `test`
- `chore`
- `perf`

Examples:
```text
feat(api): add user authentication endpoint

Implement JWT-based authentication with refresh tokens.
Includes middleware for protected routes.

Closes #123
```

```text
fix(validation): handle null values in form inputs

Add null checks before validation to prevent crashes.
Affects login and registration forms.

Fixes #456
```

### Pull request titles

Format:
```text
<type>: <clear description>
```

Examples:
- `feat: Add user authentication system`
- `fix: Handle null values in form validation`
- `docs: Update API documentation`
- `refactor: Simplify database query logic`

## Common workflows

### Feature development

```bash
git checkout -b feature/new-feature
git add .
git commit -m "feat: implement new feature"
git push -u origin feature/new-feature
# Create PR using GitHub CLI (if available)
gh pr create --title "feat: Add new feature" --body "Description"

# Or push and create PR through web interface
# Visit repository URL to create PR manually
```

### Update a feature branch

```bash
git fetch origin
git rebase origin/main
git push --force-with-lease
```

### Resolve merge conflicts

```bash
git rebase origin/main
git add <resolved-files>
git rebase --continue
git rebase --abort
```

### Clean branches

List merged branches:
```bash
# Local branches merged into main
git branch --merged main | grep -v "^\*\|main\|develop"

# Remote branches merged into main
git branch -r --merged main | grep -v "main\|develop"
```

Delete local merged branches:
```bash
# Delete single branch
git branch -d feature/completed-feature

# Delete multiple branches (review list first)
git branch --merged main | grep -v "^\*\|main\|develop" | xargs git branch -d
```

Delete remote branches:
```bash
# Delete single remote branch
git push origin --delete feature/completed-feature

# Prune remote tracking branches
git fetch --prune
git remote prune origin
```

List stale branches:
```bash
# Branches not updated in 30 days
git for-each-ref --sort=-committerdate refs/heads/ \
  --format='%(committerdate:short) %(refname:short)' | \
  awk '$1 < "'$(date -d '30 days ago' +%Y-%m-%d)'"'
```

### Interactive rebase

```bash
git rebase -i HEAD~3
```

Useful actions:
- `pick` — keep commit
- `reword` — change commit message
- `edit` — modify commit
- `squash` — combine with previous commit
- `fixup` — combine and discard message
- `drop` — remove commit

### Cherry-pick

```bash
git cherry-pick <commit-hash>
git cherry-pick -n <commit-hash>
```

### Stash

```bash
git stash save "WIP: feature description"
git stash list
git stash apply stash@{0}
git stash pop
```

### Amend last commit

```bash
# Amend commit message
git commit --amend -m "new message"

# Add forgotten files to last commit
git add forgotten-file.txt
git commit --amend --no-edit

# Amend and update timestamp
git commit --amend --reset-author
```

### View history

```bash
# Compact log
git log --oneline --graph --decorate --all

# Detailed log with diffs
git log -p -2

# Search commits by message
git log --grep="keyword"

# Search commits by author
git log --author="name"

# View file history
git log --follow -- path/to/file
```

### Compare branches

```bash
# Show commits in feature not in main
git log main..feature

# Show commits in either branch but not both
git log main...feature

# Show file differences between branches
git diff main..feature -- path/to/file
```

### Tag releases

```bash
# Create annotated tag
git tag -a v1.0.0 -m "Release version 1.0.0"

# Create lightweight tag
git tag v1.0.0

# Push tags to remote
git push origin v1.0.0
git push origin --tags

# List tags
git tag -l

# Delete tag
git tag -d v1.0.0
git push origin --delete v1.0.0
```

## Safety checks

Before committing:
- run tests
- check types if applicable
- run linting if applicable
- review staged diff with `git diff --staged`

Before pushing:
- keep commits atomic and focused
- ensure commit messages follow convention
- confirm no secrets or sensitive data are included
- verify tests pass on current branch

Before merging:
- ensure PR approval is complete
- ensure CI passes
- resolve conflicts
- update branch against target if needed

## Troubleshooting

Undo last commit, keep changes:
```bash
git reset --soft HEAD~1
```

Undo last commit, discard changes:
```bash
git reset --hard HEAD~1
```

Recover deleted branch:
```bash
git reflog
git checkout -b recovered-branch <commit-hash>
```

Move work to correct branch:
```bash
git stash
git checkout correct-branch
git stash pop
```

## Best practices

- commit often with small, focused diffs
- write clear messages
- keep branches short-lived
- review your own diff before opening a PR
- rebase or sync regularly to reduce conflicts
- test before pushing
- never commit secrets or generated junk
- clean up merged branches regularly
- use descriptive branch and tag names
- document complex Git operations in commit messages

## Boundaries

Provide guidance and commands, but do not assume destructive Git actions are safe without confirmation. Be extra explicit before force-push, hard reset, branch deletion, or history rewrite.