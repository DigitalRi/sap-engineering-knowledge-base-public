"""Summarise job-postings-sample.csv into Markdown tables.

Usage (from the repository root):
    python3 20-Career-Market-Research/data/analyse_sample.py

Reads only the CSV next to this script and prints tables to stdout.
Counts are postings that mention a skill at least once (not mentions).
"""
from __future__ import annotations

import csv
from collections import Counter, defaultdict
from itertools import combinations
from pathlib import Path

CSV = Path(__file__).with_name("job-postings-sample.csv")
MAIN = ["India", "Germany", "United Kingdom", "Netherlands", "Switzerland",
        "United Arab Emirates", "United States"]


def load() -> list[dict]:
    with CSV.open(encoding="utf-8") as fh:
        rows = list(csv.DictReader(fh))
    for r in rows:
        r["skills"] = [s for s in r["skills_mentioned"].split(";") if s]
    return rows


def table(headers: list[str], rows: list[list]) -> str:
    out = ["| " + " | ".join(headers) + " |", "| " + " | ".join("---" for _ in headers) + " |"]
    out += ["| " + " | ".join(str(c) for c in row) + " |" for row in rows]
    return "\n".join(out)


def market(r: dict) -> str:
    return r["country"] if r["country"] in MAIN else "Other / remote"


def main() -> None:
    rows = load()
    n = len(rows)
    print(f"Postings: {n}\n")

    by_market = Counter(market(r) for r in rows)
    print("## Postings by market\n")
    print(table(["Market", "Postings", "Share"],
                [[m, c, f"{c / n:.0%}"] for m, c in by_market.most_common()]))

    print("\n## Role family\n")
    print(table(["Role family", "Postings"], Counter(r["role_family"] for r in rows).most_common()))

    print("\n## Seniority\n")
    print(table(["Seniority", "Postings"], Counter(r["seniority"] for r in rows).most_common()))

    print("\n## Employer type\n")
    print(table(["Employer type", "Postings"], Counter(r["employer_type"] for r in rows).most_common()))

    print("\n## Description coverage\n")
    print(table(["Coverage", "Postings"], Counter(r["description_coverage"] for r in rows).most_common()))

    skill_total = Counter(s for r in rows for s in r["skills"])
    print("\n## Skills, all postings\n")
    print(table(["Skill", "Postings", "Share"],
                [[s, c, f"{c / n:.0%}"] for s, c in skill_total.most_common()]))

    markets = [m for m, _ in by_market.most_common()]
    top = [s for s, _ in skill_total.most_common(20)]
    per = defaultdict(Counter)
    for r in rows:
        per[market(r)].update(r["skills"])
    print("\n## Top 20 skills by market (share of that market's postings)\n")
    body = []
    for s in top:
        body.append([s] + [f"{per[m][s] / by_market[m]:.0%}" for m in markets])
    print(table(["Skill"] + [f"{m} (n={by_market[m]})" for m in markets], body))

    fam = Counter(r["role_family"] for r in rows)
    perf = defaultdict(Counter)
    for r in rows:
        perf[r["role_family"]].update(r["skills"])
    fams = [f for f, c in fam.most_common() if c >= 5]
    print("\n## Top skills by role family (families with 5+ postings)\n")
    body = []
    for f in fams:
        tops = ", ".join(f"{s} {c / fam[f]:.0%}" for s, c in perf[f].most_common(6))
        body.append([f, fam[f], tops])
    print(table(["Role family", "n", "Most mentioned skills (share of family)"], body))

    pairs = Counter()
    for r in rows:
        pairs.update(combinations(sorted(set(r["skills"])), 2))
    print("\n## Most frequent skill pairs\n")
    print(table(["Pair", "Postings"], [[" + ".join(p), c] for p, c in pairs.most_common(15)]))

    print("\n## Remote, salary and certification signals\n")
    remote = sum(r["remote_flag"] == "yes" for r in rows)
    sal = sum(bool(r["salary_listed"]) for r in rows)
    cert = skill_total.get("Certification", 0)
    print(table(["Signal", "Postings", "Share"], [
        ["Remote flag yes", remote, f"{remote / n:.0%}"],
        ["Salary listed", sal, f"{sal / n:.0%}"],
        ["Certification mentioned", cert, f"{cert / n:.0%}"],
    ]))
    print("\n## Salary listed by market\n")
    body = []
    for m in markets:
        k = sum(bool(r["salary_listed"]) for r in rows if market(r) == m)
        body.append([m, by_market[m], k])
    print(table(["Market", "Postings", "With salary"], body))


if __name__ == "__main__":
    main()
