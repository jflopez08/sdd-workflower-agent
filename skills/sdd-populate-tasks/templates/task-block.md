# Task Block Template

<!--
  PURPOSE: Annotated template for a single tasks.md task block.
  
  HOW TO USE:
    1. Copy everything from the horizontal rule below down to (and including) the closing `---`.
    2. Replace all <…> placeholders with your content.
    3. Remove ALL comments (<!-- … -->) before committing.
    4. Keep the field order: Objective → Expected changes → Dependencies → Implementation Steps
       → Validation → Gate.  Do not add, remove, or rename fields.
-->

---

<!-- Tier annotation — place this immediately above the task heading.
     
     Tier 0: no dependencies (safe to execute in parallel with other Tier-0 tasks).
     Tier 1: depends on at least one Tier-0 task.
     Tier 2: depends on at least one Tier-1 task (and so on).
     
     DO:   Set tier to the maximum tier of all direct dependencies + 1.
     DON'T: Set tier lower than your dependencies — doing so creates a cycle risk.
-->
<!-- Tier: 0 — no dependencies -->

### T<N>-XX — <Task Title>

<!--
  Title rule: short noun phrase, no verbs, ≤ 60 characters.
  DO:   "Create sdd-populate-tasks/SKILL.md"
  DON'T: "We need to create the SKILL.md file for sdd-populate-tasks"
-->

**Objective:** <One sentence that starts with a verb, names the artifact, and states its purpose.>

<!--
  DO:   "Create the SKILL.md for sdd-populate-tasks so the skill can be discovered and loaded."
  DON'T: "This task is about creating a SKILL.md file."  ← no leading verb, no stated purpose
-->

**Expected changes:**
- `<path/to/new-file>` (new file)
- `<path/to/existing-file>` (modified)

<!--
  List EVERY file this task creates or modifies — no more, no less.
  DO:   List with (new file) or (modified) annotations.
  DON'T: Omit a file the task touches, or list files a later task will create.
-->

**Dependencies:** None

<!--
  DO:   "T<N>-02 (produces the config file this task reads)"
  DON'T: Leave this blank, or write prose instead of a task ID.
  
  If this task has no predecessor, write exactly: None
-->

**Implementation Steps:**
1. <Step 1 — concrete, imperative action. Reference the exact file path.>
2. <Step 2.>
3. <Step 3 — add more steps as needed; aim for 2–8 total.>

<!--
  DO:   Write each step as a single imperative sentence starting with a verb.
        Example: "Write the YAML front-matter block including name, description, and metadata."
  DON'T: Combine multiple distinct actions in one step.
  DON'T: Add steps that belong to a different task (e.g. steps that modify files listed in
         another task's Expected changes block).
-->

**Validation:**
```bash
# <Describe what this command checks — one short comment per command>
<command>
# Expected: <what a passing run prints or returns>
```

<!--
  DO:   Use [ -s <file> ] && echo OK  for file-existence checks.
        Use grep -q "<pattern>" <file> && echo OK  for content checks.
        Use wc -l <file>  for line-count checks.
        Use the project's own CI script if one exists.
  DON'T: Leave the validation block empty, or write "# TODO" — every task needs
         at least one runnable bash assertion.
  DON'T: Use commands that only work on the author's machine (absolute paths,
         environment-specific binaries without a fallback note).
  
  Multiple commands are fine — stack them, one per line.
-->

**Gate:** <One sentence. Binary: either the criterion is met or the task is not complete.>

<!--
  DO:   Mirror the corresponding Exit Criterion from specs/plan.md.
        Example: "File exists and contains all seven required fields."
  DON'T: Use vague language like "looks good" or "seems correct".
  DON'T: Write more than one sentence — if you need two conditions, combine them with "and".
-->

---

<!--
  ─── DEPENDENCY-ORDER CHEAT SHEET ───────────────────────────────────────────
  
  When building a task list, order tasks so that every dependency appears
  BEFORE the tasks that depend on it.  Use the tier annotation to help:
  
    Tier 0  →  Tier 1  →  Tier 2  →  …
  
  Example ordering for a three-tier chain:
  
    <!-- Tier: 0 — no dependencies -->
    ### T9-01 — Create base config
    
    <!-- Tier: 1 — depends on T9-01 -->
    ### T9-02 — Add default rules
    Dependencies: T9-01 (base config must exist first)
    
    <!-- Tier: 1 — depends on T9-01 (parallel with T9-02) -->
    ### T9-03 — Add schema validation
    Dependencies: T9-01
    
    <!-- Tier: 2 — depends on T9-02 and T9-03 -->
    ### T9-04 — Write integration tests
    Dependencies: T9-02 (rules), T9-03 (schema)
  
  Tasks at the same tier with no shared dependencies can be worked in parallel.
  ─────────────────────────────────────────────────────────────────────────────
-->
