# Critical Rules

Rules in this file override all topic-file rules on conflict. When any rule in
`code-style.md`, `testing.md`, or `documentation.md` contradicts a rule listed here,
the rule here takes precedence.

- Never commit directly to `main` without a PR unless the user explicitly approves a direct push. (C-01)
- Never force-push. If `git push` fails due to non-fast-forward, stop and report to the user. (C-02)
- Gate every irreversible or destructive action behind explicit user confirmation (`ask_followup_question`) before proceeding. (C-03)
- Never invent task IDs, file paths, test results, or commit SHAs. (C-04)
- Never hard-code or guess a date; always run `date +%Y-%m-%d` first and use its output. (C-05)
- Never rewrite a SKILL.md body in full without explicit user instruction. (C-06)
- Never rename skill directories. (C-07)
- Never change the `name` field in a SKILL.md without changing the directory name to match, or vice versa. (C-08)
- Never add dependencies not listed in §3.1 of `constitution.md`. (C-09)
- Never commit API tokens, passwords, or personal access tokens to any file. (C-10)
- Never log or print values from environment variables that could contain credentials. (C-11)
- Mark a task `[x]` in `specs/tasks.md` only after implementation AND verification pass. (C-12)
- Do not proceed to a confirmation gate if any verification command fails; diagnose and fix first. (C-13)
- If `create_pull_request` is unavailable, output the equivalent `gh` CLI command instead; do not skip PR creation. (C-14)
- Before committing: confirm proposed message and staged file list via `ask_followup_question`. (C-15)
- Before opening a PR: present title, target branch, and full body via `ask_followup_question`. (C-16)
- Before merging a PR: present merge strategy and diff summary via `ask_followup_question`. (C-17)
- Before tagging or releasing: present version, release notes summary, and scripts via `ask_followup_question`. (C-18)
- Before pushing to a remote branch: confirm target remote and branch name via `ask_followup_question`. (C-19)
