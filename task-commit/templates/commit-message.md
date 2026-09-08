# Commit Message Template

> **Upstream source:** This template is aligned with
> [`git-workflows/templates/commit-message.txt`](../../git-workflows/templates/commit-message.txt).
> For the full conventional-commits reference (amend patterns, squash strategies, rebase recipes)
> see [`task-commit/references/commit-message-guide.md`](../references/commit-message-guide.md).

---

## Template

```
<type>(<scope>): <subject>
# ^ Required.  Format: type(scope): subject
# type   — one of: feat fix docs refactor test chore perf ci build
# scope  — optional; lowercase kebab-case subsystem (e.g. task-commit, api, auth)
# subject — imperative mood, ≤ 50 chars total including "type(scope): ", no trailing period
#            Example: feat(task-commit): add commit-message template

<body>
# ^ Optional.  Separate from the subject with ONE blank line.
# Wrap at 72 characters per line.
# Explain the *why*, not the *what* — the diff already shows what changed.
# Omit this section entirely when the subject line is self-explanatory.
#
# Example:
#   This template centralises the commit-format rules the task-commit skill
#   needs to produce well-formed messages, aligned with the upstream
#   git-workflows template for consistency across projects.

<footer>
# ^ Optional.  One or more footer tokens, each on its own line.
# Required tokens:
#   Refs <TASK-ID>          — always include for task-driven commits
#   Closes #<issue>         — closes a linked GitHub/GitLab issue
#   Fixes GH-<number>       — alternative issue-close syntax
#
# BREAKING CHANGE footer (required when the commit introduces a breaking change):
#   BREAKING CHANGE: <description of what broke and how to migrate>
#
# The "!" suffix on the type/scope is also recommended for breaking changes:
#   feat(api)!: remove deprecated /v1/login endpoint
#
# Example footer block:
#   Refs T16-11
#   BREAKING CHANGE: /v1/login removed. Migrate to /v2/auth/token.
```

---

## Annotated Examples

### Minimal — subject only

```
docs(task-commit): add commit-message template
```

*Use when the subject alone fully describes the change and there is no breaking change.*

---

### With body

```
feat(task-commit): add commit-message template

Provides an annotated template aligned with the conventional-commits
format and cross-referenced to the upstream git-workflows source.
Agents can use this template as a fill-in-the-blanks scaffold rather
than re-deriving the format rules from first principles.

Refs T16-11
```

---

### With breaking change

```
feat(api)!: replace /v1/login with /v2/auth/token

The v1 endpoint has been deprecated since v2.0 and is now removed.
All consumers must update their auth flow to use /v2/auth/token,
which accepts the same credentials and returns a JWT instead of a
session cookie.

BREAKING CHANGE: /v1/login is removed. Clients must migrate to
/v2/auth/token. See docs/api-migration.md for details.

Refs T16-11
Closes #88
```

---

## Quick Checklist

Before running `git commit`, confirm:

- [ ] `type` is one of the nine approved types
- [ ] Subject is ≤ 50 characters (count includes `type(scope): ` prefix)
- [ ] Subject uses imperative mood — "add", not "added" or "adding"
- [ ] No trailing period on the subject line
- [ ] Body present if the *why* is not obvious (wrapped at 72 chars)
- [ ] `Refs <TASK-ID>` in the footer for every task-driven commit
- [ ] `BREAKING CHANGE:` footer present if the commit breaks an interface
