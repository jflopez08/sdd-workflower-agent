# Exit Criteria Checklist — Phase N

<!-- PURPOSE                                                                                  -->
<!-- This template provides the standard Exit Criteria block for a plan.md phase section.    -->
<!-- Copy the entire checklist into the "Exit Criteria" section of the target phase entry.   -->
<!-- Replace every <placeholder> with the concrete value for your phase.                     -->
<!--                                                                                          -->
<!-- FORMAT RULES                                                                             -->
<!-- • Every item is a Markdown checkbox: "- [ ]"                                            -->
<!-- • Every criterion must be deterministic: pass or fail, no judgment calls.               -->
<!-- • Use exact file paths, exact commands, and exact expected outputs.                      -->
<!-- • Evidence commands are shell one-liners you (or CI) can run to verify the gate.        -->
<!--                                                                                          -->
<!-- TRACEABILITY                                                                             -->
<!-- Each criterion that maps to a deliverable should cite:                                  -->
<!--   • The workstream deliverable label (A1, B2, C1 …) from tasks.md                      -->
<!--   • The task ID (T<phase>-<seq>, e.g. T20-05)                                           -->
<!-- This makes it unambiguous which task produced the artifact being checked.               -->

---

## ── File Existence Checks ──────────────────────────────────────────────────────────────────

<!-- Add one checkbox per deliverable from tasks.md.                                         -->
<!-- Cite the workstream label and task ID in parentheses for traceability.                  -->
<!-- Evidence command: `test -f <path> && echo OK` or the CI validation script.              -->

- [ ] `<path/to/deliverable-A1>` exists.
      <!-- Deliverable A1 · T<phase>-01 -->
      <!-- Evidence: `test -f <path/to/deliverable-A1> && echo OK` -->

- [ ] `<path/to/deliverable-B1>` exists and passes the CI validation script.
      <!-- Deliverable B1 · T<phase>-02 -->
      <!-- Evidence: `./scripts/ci-validate.sh <path/to/deliverable-B1>` exits 0 -->

- [ ] `<path/to/deliverable-C1>` exists and contains the required sections.
      <!-- Deliverable C1 · T<phase>-03 -->
      <!-- Evidence: `grep -c "^## " <path/to/deliverable-C1>` returns ≥ N -->

<!-- Repeat the pattern for every deliverable (D1, E1, …).                                  -->

---

## ── Content & Quality Gates ───────────────────────────────────────────────────────────────

<!-- Quality gates check that deliverables are not just present but correct.                 -->
<!-- Use grep, python3 assertions, or jq to verify content requirements.                     -->

- [ ] `<path/to/deliverable-A1>` includes `<required-section-or-keyword>`.
      <!-- Spec reference: SPEC-<NNN> §<section> -->
      <!-- Evidence: `grep -q "<required-keyword>" <path/to/deliverable-A1> && echo OK` -->

- [ ] `<path/to/evals-file.json>` contains at least <N> entries and is valid JSON.
      <!-- Deliverable E1 · T<phase>-0N -->
      <!-- Evidence: `python3 -c "import json; d=json.load(open('<path>')); assert len(d) >= <N>"` -->

- [ ] `<path/to/template-file.md>` contains checkbox items (`- [ ]`), traceability examples,
      and merge-readiness gates.
      <!-- Deliverable C1 · T<phase>-0N -->
      <!-- Evidence:
           grep -q "^\- \[ \]"              <path/to/template-file.md> && \
           grep -qE "SPEC-[0-9]+"           <path/to/template-file.md> && \
           grep -qi "CI passing"            <path/to/template-file.md> && echo OK -->

---

## ── Merge-Readiness Gates ─────────────────────────────────────────────────────────────────

<!-- These gates apply to every phase, regardless of workstream. Do not remove them.        -->

- [ ] CI passes on the feature branch with no new failures.
      <!-- Evidence: check the branch's CI status badge or run `./scripts/ci-validate.sh` -->

- [ ] All deliverable files are committed and no untracked changes remain.
      <!-- Evidence: `git status --short` returns empty output -->

- [ ] No secrets, tokens, or credentials appear in any committed file.
      <!-- Evidence: run secret-scan tool or `grep -rE "(api_key|secret|password)\s*=" <deliverable-paths>` returns nothing -->

- [ ] Documentation updated: any reference files or index pages that list phase deliverables
      have been updated to include the new files.
      <!-- Evidence: manual review of references/ index entries, or grep for the new file name -->

---

## ── Documentation & Index Updates ───────────────────────────────────────────────────────

- [ ] `specs/tasks.md` status column shows `[x]` for all Phase N tasks.
      <!-- Evidence: `grep "T<phase>-" specs/tasks.md | grep -v "\[x\]"` returns nothing -->

- [ ] `specs/plan.md` Phase N entry status updated to `✅ Complete`.
      <!-- Evidence: `grep "Phase N" specs/plan.md | grep "✅ Complete"` -->

- [ ] `CHANGELOG.md` entry added for `v<X.Y.Z>` listing all Phase N deliverables.
      <!-- Evidence: `grep "v<X.Y.Z>" CHANGELOG.md` returns a non-empty line -->

---

## ── Snapshot & Release ────────────────────────────────────────────────────────────────────

- [ ] Phase N snapshot directory `specs/phases/phase-N/` created and contains:
      `tasks.md`, the `plan.md` excerpt for Phase N, and any phase notes.
      <!-- Evidence: `ls specs/phases/phase-N/` lists the expected files -->

- [ ] `v<X.Y.Z>` tag pushed to `origin/main`.
      <!-- Evidence: `git tag --list "v<X.Y.Z>"` returns the tag; visible on GitHub Releases -->

---

<!-- USAGE NOTE                                                                               -->
<!-- When all items above are checked, the phase is complete. Proceed with:                  -->
<!--   1. Merging the final feature branch into main.                                        -->
<!--   2. Cutting and pushing the release tag (`git tag vX.Y.Z && git push origin vX.Y.Z`). -->
<!--   3. Updating specs/plan.md phase status to ✅ Complete.                                -->
