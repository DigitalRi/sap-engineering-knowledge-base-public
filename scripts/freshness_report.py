#!/usr/bin/env python3
"""List documents whose last_verified date is older than their review_frequency allows.

Usage: python3 scripts/freshness_report.py [--markdown] [--today YYYY-MM-DD]
Informational only: always exits 0 so it never blocks CI.
"""
from __future__ import annotations

import argparse
import datetime as dt

from kb_lib import load_docs

MAX_AGE_DAYS = {"monthly": 31, "quarterly": 92, "semiannual": 183, "annual": 366}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--markdown", action="store_true", help="print a Markdown table")
    ap.add_argument("--today", help="override today's date (for testing)")
    args = ap.parse_args()
    today = dt.date.fromisoformat(args.today) if args.today else dt.date.today()

    stale = []
    for doc in load_docs():
        m = doc.meta
        try:
            verified = dt.date.fromisoformat(str(m.get("last_verified")))
        except ValueError:
            continue
        limit = MAX_AGE_DAYS.get(m.get("review_frequency", "annual"), 366)
        age = (today - verified).days
        if age > limit:
            stale.append((m.get("id"), doc.rel, m.get("review_frequency"), age))

    stale.sort(key=lambda r: -r[3])
    if args.markdown:
        print("Documents past their review date. Re-check each against its sources.\n")
        print("| ID | Path | Review frequency | Days since verified |")
        print("| --- | --- | --- | --- |")
        for sid, rel, freq, age in stale:
            print(f"| {sid} | `{rel}` | {freq} | {age} |")
    else:
        print(f"{len(stale)} stale document(s)")
        for sid, rel, freq, age in stale:
            print(f"  {sid}  {rel}  ({freq}, {age} days)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
