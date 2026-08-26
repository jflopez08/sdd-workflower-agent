#!/usr/bin/env python3
"""Grade a skill eval run against expected_behaviors.

Reads an eval run JSON produced by running a skill against an evals.json set.
Each entry in the run JSON must have:
    - id             (int)    — eval case ID
    - prompt         (str)    — the input prompt
    - actual_output  (str)    — the model's response
    - expected_behaviors (list[str]) — list of behavior strings to check

Each expected behavior is checked with a case-insensitive substring search
of the actual_output.  This is deterministic (no LLM calls).

Usage:
    python3 grade-skill-evals.py --input path/to/run.json
    python3 grade-skill-evals.py --input run.json --output results/grading.json
    python3 grade-skill-evals.py --input run.json --dry-run

Output grading.json schema:
    {
      "results": [
        {
          "id": 1,
          "prompt": "...",
          "expectations": [
            {"text": "...", "passed": true, "evidence": "..."}
          ],
          "summary": {"total": 7, "passed": 6, "failed": 1, "score": 0.857}
        }
      ],
      "summary": {"total": 42, "passed": 38, "failed": 4, "score": 0.905}
    }

Exit codes:
    0 — grading written (or dry-run completed)
    1 — usage / IO error
    2 — one or more eval cases scored below 100%
"""

import argparse
import json
import re
import sys
from pathlib import Path


# ── Grading helpers ───────────────────────────────────────────────────────────

def _normalize(text: str) -> str:
    """Collapse whitespace, normalize punctuation, and lowercase for fuzzy matching."""
    # Normalize em-dash, en-dash, and similar to ASCII hyphen
    text = text.replace("\u2014", "-").replace("\u2013", "-").replace("\u2012", "-")
    # Collapse whitespace
    text = re.sub(r"\s+", " ", text).strip().lower()
    return text


def _behavior_passed(expected: str, actual: str) -> tuple[bool, str]:
    """Return (passed, evidence) for a single expected behavior string."""
    needle = _normalize(expected)
    haystack = _normalize(actual)

    # Direct substring match
    if needle in haystack:
        return True, f"Found '{expected[:80]}' in actual output"

    # Key-phrase match: split on common conjunctions / punctuation and check
    # that *all* key phrases (>= 4 chars) appear in the output
    phrases = [p.strip() for p in re.split(r"[,;:]|\band\b|\bor\b", needle) if len(p.strip()) >= 4]
    if phrases and all(p in haystack for p in phrases):
        return True, f"All key phrases found: {phrases[:3]}"

    return False, f"Expected behavior not found in actual output: '{expected[:120]}'"


def grade_entry(entry: dict) -> dict:
    """Grade a single eval run entry.  Returns a per-entry result dict."""
    actual = entry.get("actual_output", "")
    behaviors = entry.get("expected_behaviors", [])

    expectations = []
    for behavior in behaviors:
        passed, evidence = _behavior_passed(behavior, actual)
        expectations.append({"text": behavior, "passed": passed, "evidence": evidence})

    passed_count = sum(1 for e in expectations if e["passed"])
    total = len(expectations)
    failed_count = total - passed_count
    score = round(passed_count / total, 4) if total > 0 else 0.0

    return {
        "id": entry.get("id"),
        "prompt": entry.get("prompt", ""),
        "expectations": expectations,
        "summary": {
            "total": total,
            "passed": passed_count,
            "failed": failed_count,
            "score": score,
        },
    }


def grade_run(run_data: list[dict]) -> dict:
    """Grade all entries in the run.  Returns the full grading.json structure."""
    results = [grade_entry(entry) for entry in run_data]

    total = sum(r["summary"]["total"] for r in results)
    passed = sum(r["summary"]["passed"] for r in results)
    failed = total - passed
    score = round(passed / total, 4) if total > 0 else 0.0

    return {
        "results": results,
        "summary": {
            "total": total,
            "passed": passed,
            "failed": failed,
            "score": score,
        },
    }


# ── Summary table ─────────────────────────────────────────────────────────────

_STATUS = {True: "✅", False: "❌"}


def print_summary(grading: dict) -> None:
    """Print a human-readable summary table to stdout."""
    results = grading["results"]
    summary = grading["summary"]

    col_id = max(len("ID"), max((len(str(r["id"])) for r in results), default=2))
    col_score = 7  # "  7/7 " style

    header = f"{'ID':<{col_id}}  {'Score':<{col_score}}  {'Status'}  Prompt"
    print(header)
    print("-" * min(len(header) + 40, 100))

    for r in results:
        s = r["summary"]
        score_str = f"{s['passed']}/{s['total']}"
        status = "✅ PASS" if s["failed"] == 0 else ("⚠️ WARN" if s["score"] >= 0.5 else "❌ FAIL")
        prompt_preview = r["prompt"][:60].replace("\n", " ")
        if len(r["prompt"]) > 60:
            prompt_preview += "…"
        print(f"{str(r['id']):<{col_id}}  {score_str:<{col_score}}  {status:<10}  {prompt_preview}")

    print()
    rate_pct = round(summary["score"] * 100)
    overall = "✅" if summary["score"] >= 0.8 else ("⚠️" if summary["score"] >= 0.5 else "❌")
    print(f"{overall} Overall: {summary['passed']}/{summary['total']} expectations passed ({rate_pct}%)")


# ── CLI ───────────────────────────────────────────────────────────────────────

def main() -> None:
    parser = argparse.ArgumentParser(
        description=(
            "Grade a skill eval run JSON against expected_behaviors. "
            "Produces grading.json with per-prompt pass/fail and a summary score."
        ),
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    parser.add_argument(
        "--input",
        required=True,
        metavar="RUN_JSON",
        help="Path to the eval run JSON file (list of eval entries with actual_output)",
    )
    parser.add_argument(
        "--output",
        metavar="GRADING_JSON",
        default=None,
        help="Destination for grading.json (default: <run_json_dir>/grading.json)",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Print grading to stdout without writing grading.json",
    )
    args = parser.parse_args()

    input_path = Path(args.input).resolve()
    if not input_path.is_file():
        print(f"Error: input file not found: {input_path}", file=sys.stderr)
        sys.exit(1)

    try:
        run_data = json.loads(input_path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        print(f"Error: invalid JSON in {input_path}: {exc}", file=sys.stderr)
        sys.exit(1)

    if not isinstance(run_data, list):
        print("Error: input JSON must be a list of eval entries", file=sys.stderr)
        sys.exit(1)

    grading = grade_run(run_data)
    print_summary(grading)

    if args.dry_run:
        print()
        print(json.dumps(grading, indent=2))
        return

    output_path = Path(args.output).resolve() if args.output else input_path.parent / "grading.json"
    output_path.write_text(json.dumps(grading, indent=2) + "\n", encoding="utf-8")
    print(f"\n   Written: {output_path}")

    if grading["summary"]["failed"] > 0:
        sys.exit(2)


if __name__ == "__main__":
    main()
