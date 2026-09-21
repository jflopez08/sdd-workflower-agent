# Companion Skills

Reference catalogue for the skills and delegatable personas that the `sdd-rotate-phase` workflow
depends on during phase rotation.

---

## 1 — `git-workflows`

**What it is:** Skill that encodes commit-message conventions, branch-naming rules, and tagging
patterns for spec-driven development projects.

**When it is relevant:** Any time `sdd-rotate-phase` needs to author a rotation commit or a
snapshot tag. The skill defines the exact subject line format (`chore(sdd): rotate to phase N`),
body conventions, and trailer fields used to make rotation commits machine-readable.

**How it is used:** Activated (loaded into context with `use_skill`). The agent reads its
conventions and applies them when constructing the commit message for the rotation commit and,
optionally, the annotated tag.

**Example invocation pattern:**
```
use_skill git-workflows
# Then compose the commit:
git commit -m "chore(sdd): rotate to phase 3" \
  -m "Snapshot phase 2 artifacts into specs/phases/phase-02/.
Cleared tasks.md and validation.md for phase 3.
Updated plan.md exit status and trimmed completed phases."
```

---

## 2 — `github-cli`

**What it is:** Skill covering the `gh` CLI — pull-request creation, CI status inspection,
review management, and release operations against GitHub or GitHub Enterprise.

**When it is relevant:** After the rotation commit is pushed, `sdd-rotate-phase` optionally opens
a PR so the team can review snapshot artifacts before they are merged into `main`. This skill
provides the exact `gh pr create` flags and body format to use. It is also used to poll CI status
after the push (`gh run watch`) to confirm the snapshot build passes.

**How it is used:** Activated via `use_skill` when Phase 3 (Commit) is reached and the agent
needs to open a PR or check CI. If the `create_pull_request` built-in tool is available, the
skill is consulted only for the PR body format; otherwise the agent falls back to the `gh`
commands provided by the skill.

**Example invocation pattern:**
```
use_skill github-cli
# Open a PR for the rotation branch:
gh pr create \
  --base main \
  --head feature/rotate-phase-2 \
  --title "chore(sdd): rotate to phase 3" \
  --body "## Phase 2 → Phase 3 rotation

Snapshot artifacts archived to \`specs/phases/phase-02/\`.
Fresh \`tasks.md\` and \`validation.md\` ready for phase 3 planning.

### Verification
- \`test -d specs/phases/phase-02 && echo pass\`
- \`test -f specs/phases/phase-02/plan.md && echo pass\`"
```

---

## 3 — `git-workflows-runner` (persona)

**What it is:** A delegatable subagent persona specialised in executing local Git operations —
staging, committing, tagging, and pushing — in an isolated context. It knows nothing about SDD
or phase rotation; it only executes Git commands as instructed.

**When it is relevant:** When the parent `sdd-rotate-phase` agent wants to off-load the commit
and push sequence to a focused delegate so that Git output does not pollute the rotation
planning context. Particularly useful in long rotation sessions where context is already large.

**How it is used:** Delegated via `spawn_subagent`. The parent passes a precise instruction
block describing exactly which files to stage, the commit message, and the tag (if any). The
persona executes and returns the commit SHA and push result.

**Example invocation pattern:**
```python
spawn_subagent(
    name="general",
    description="""
You are git-workflows-runner. Execute these Git steps exactly:

1. git add specs/phases/phase-02/ specs/plan.md specs/tasks.md specs/validation.md
2. git commit -m "chore(sdd): rotate to phase 3" -m "<body>"
3. git tag -a phase-02-snapshot -m "Phase 2 snapshot"
4. git push origin feature/rotate-phase-2 --follow-tags

Return the commit SHA and push confirmation. Stop on any error.
"""
)
```

---

## 4 — `gh-workflows-runner` (persona)

**What it is:** A delegatable subagent persona specialised in remote GitHub operations — creating
PRs, checking CI run status, merging PRs, and managing releases — using the `gh` CLI.

**When it is relevant:** When the parent `sdd-rotate-phase` agent has finished the local commit
and push but needs to handle remote GitHub steps (open PR, wait for CI, auto-merge on green)
without loading `github-cli` skill content into the rotation context.

**How it is used:** Delegated via `spawn_subagent` immediately after `git-workflows-runner`
confirms a successful push. The parent passes the branch name, base branch, PR title, and body.
The persona creates the PR, polls CI, and returns the PR URL and final CI status.

**Example invocation pattern:**
```python
spawn_subagent(
    name="general",
    description="""
You are gh-workflows-runner. Perform these GitHub steps:

1. gh pr create \
     --base main \
     --head feature/rotate-phase-2 \
     --title "chore(sdd): rotate to phase 3" \
     --body "<rotation PR body>"
2. gh run watch --exit-status   # wait for CI to finish; fail if any check fails
3. Return the PR URL and CI outcome (pass / fail).

Stop on any error and report it clearly.
"""
)
```

---

## Quick-reference table

| Companion | Type | Activation | Primary use in rotation |
|---|---|---|---|
| `git-workflows` | Skill | `use_skill git-workflows` | Commit message format, tag conventions |
| `github-cli` | Skill | `use_skill github-cli` | PR creation flags, CI polling commands |
| `git-workflows-runner` | Persona / subagent | `spawn_subagent` | Local stage → commit → tag → push |
| `gh-workflows-runner` | Persona / subagent | `spawn_subagent` | Remote PR creation, CI wait, merge |
