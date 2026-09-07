# Review Report

**PR:** <!-- e.g. #42 or URL -->
**Branch:** <!-- feature/... → main -->
**Reviewer:** <!-- @handle or "Bob" -->
**Date:** <!-- YYYY-MM-DD -->

---

## Dimension results

| # | Dimension | Verdict | Findings |
|---|-----------|---------|----------|
| 1 | Correctness | ✅ / ⚠️ / ❌ | <!-- What was checked; any defect, gap, or concern --> |
| 2 | Tests | ✅ / ⚠️ / ❌ | <!-- Coverage observed; any missing or brittle tests --> |
| 3 | Naming & Style | ✅ / ⚠️ / ❌ | <!-- Naming clarity, formatting, dead code, duplication --> |
| 4 | Security | ✅ / ⚠️ / ❌ | <!-- Auth, input validation, secrets, dependencies --> |
| 5 | Architecture & Alignment | ✅ / ⚠️ / ❌ | <!-- Fit with repo architecture and task requirements --> |

---

## Warnings (⚠️)

> List each ⚠️ Warn finding here with a suggested follow-up owner or ticket. Delete this section if there are none.

- **[Dimension]:** <!-- Finding description --> — Follow-up: <!-- owner / ticket / "no action needed" -->

---

## Blocking findings (❌)

> List each ❌ Block finding here. All blocks must be resolved or formally waived before merging.

- **[Dimension]:** <!-- Finding description --> — Resolution: <!-- fix required / waived by @owner -->

---

## Overall verdict

**APPROVED** / **NEEDS-CHANGES** / **BLOCKED**

> - **APPROVED** — all dimensions pass (⚠️ Warn is acceptable); safe to proceed to merge.
> - **NEEDS-CHANGES** — one or more dimensions have findings the author must address before re-review.
> - **BLOCKED** — one or more ❌ Block findings are unresolved; do not merge until cleared.

---

## Proceed to merge?

> **Action required:** Confirm the verdict above, then reply to the agent with one of the following:
>
> - **`yes`** — proceed to Phase 4 (merge execution).
> - **`no`** — stop here; the author will address findings and re-request review.
> - **`waive <dimension>`** — formally waive a blocking finding and proceed (authorized owners only).

Waiting for confirmation before advancing to Phase 4.
