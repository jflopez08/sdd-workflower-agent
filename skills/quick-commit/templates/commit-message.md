# Conventional Commit Message Template

> Fill in each field marked `<…>`. Delete lines you do not need.

---

## Template

```
<type>(<scope>): <subject>

<body>

<footer>
```

---

## Field Guide

### `<type>` — required

Choose **one** type that best describes the change:

| Type       | Use when… |
|------------|-----------|
| `feat`     | Adding a new feature |
| `fix`      | Patching a bug |
| `docs`     | Documentation only |
| `style`    | Formatting or whitespace (no logic change) |
| `refactor` | Restructuring code without changing behaviour |
| `perf`     | Improving performance |
| `test`     | Adding or correcting tests |
| `build`    | Build system or dependency changes |
| `ci`       | CI/CD configuration changes |
| `chore`    | Maintenance tasks (version bumps, config) |
| `revert`   | Reverting a previous commit |

---

### `(<scope>)` — optional

A single noun identifying the area affected. Omit the parentheses entirely if not needed.

```
fix(auth): ...          ← scoped
fix: ...                ← no scope, also valid
```

- Use lowercase, hyphen-separated words: `user-profile`, not `user profile`.
- Scope is advisory only — teams define their own vocabulary.

---

### `<subject>` — required

A short imperative summary of the change (≤ 72 characters):

- Start with a **lowercase verb**: `add`, `fix`, `remove`, `update`, `rename`.
- No full stop at the end.
- Describe *what* the commit does, not *why*: the body handles the why.

```
feat(api): add pagination support to /users endpoint
fix: prevent crash when config file is missing
docs(quick-commit): add scope selection guidance
```

---

### `<body>` — optional

Separate from the subject with a **blank line**. Explain the motivation and contrast with
prior behaviour. Use plain prose or a short bullet list. Wrap at 80 characters.

```
Switched from polling to WebSocket to reduce server load.
The previous polling interval (5 s) caused noticeable lag at scale.
```

Delete the `<body>` line entirely if the subject says enough.

---

### `<footer>` — optional

Separate from the body (or subject, if no body) with a **blank line**.
Common tokens:

```
BREAKING CHANGE: <description of what breaks and how to migrate>
Fixes #<issue-number>
Closes #<issue-number>
Refs <TASK-ID>
```

Multiple footers are allowed, one per line.

Delete the `<footer>` line entirely if not needed.

---

## Filled-in Example

```
feat(auth): add OAuth2 login with GitHub provider

Users can now sign in with their GitHub account in addition to
the existing email/password flow. The OAuth state parameter is
validated server-side to prevent CSRF attacks.

Fixes #142
Refs T9-04
```

---

## Full Reference

For the complete guide covering all types, scope rules, breaking-change notation, and
annotated examples, see [`references/conventional-commits.md`](../references/conventional-commits.md).

---

## Upstream Source of Truth

The canonical commit message format used by this template is defined in the
[`git-workflows`](../../git-workflows/) skill. If you adopt the `git-workflows` templates in
your project, the two are kept deliberately consistent:

- **Plain-text editor template** — [`git-workflows/templates/commit-message.txt`](../../git-workflows/templates/commit-message.txt):
  drop-in template for `git config commit.template`.
- **`.gitmessage` hook template** — [`git-workflows/templates/.gitmessage`](../../git-workflows/templates/.gitmessage):
  compact inline prompt used by `git-workflows/scripts/setup_hooks.sh`.

Any change to the Conventional Commits format (new type, scope rules, footer tokens) should be
made in `git-workflows/templates/` first, then reflected here.
