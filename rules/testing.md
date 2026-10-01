# Testing Rules

Rules for script validation, YAML validity, regression prevention, and CI gates.

- Every script in `scripts/` must have `--dry-run` mode verified to make no file changes before merging. (T-01)
- Every script must be validated for idempotency: running twice produces no second change. (T-02)
- Every script must be tested against a SKILL.md with an unquoted `version:` value as an edge case. (T-03)
- Every SKILL.md change must pass the YAML validity check in Gate V-03 before committing. (T-04)
- After any Workstream A or B commit, `find . -name 'SKILL.md' ... | xargs grep -L 'iconName'` must produce no output. (T-05)
- After any Workstream A or B commit, `find . -name 'SKILL.md' ... | xargs grep -L 'example_prompts'` must produce no output. (T-06)
- When verification involves independent test suites, spawn them as parallel subagents (`name: "general"`) in the same turn. (T-07)
- Always derive specific test commands from the target project's specs and manifests; never hard-code toolchain commands without first confirming the project uses that toolchain. (T-08)
- Collect all parallel verification results before continuing; fail-fast on any non-zero exit code. (T-09)
- Run the task's Verification block immediately after implementation; do not advance to the commit gate until it passes. (T-10)
- GitHub Actions workflows must declare explicit `permissions:` blocks (least privilege). (T-11)
- GitHub Actions workflows must use `actions/checkout@v4` and `actions/setup-python@v5` for Python-based steps. (T-12)
- GitHub Actions workflows must use `ubuntu-latest` as the default runner. (T-13)
- GitHub Actions workflows must use only `GITHUB_TOKEN` for authentication; no PATs committed or referenced as secrets. (T-14)
- GitHub Actions workflow YAML must be valid (parseable by `yaml.safe_load`). (T-15)
