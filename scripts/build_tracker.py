#!/usr/bin/env python3
"""Generate the weekly learning tracker workbook (Excel).

Reads:
  33-Learning-Plans/weekly-plan.yaml   (optional; weeks, topics, hours)
  metadata/knowledge-index.json        (modules and IDs)
  metadata/skill-matrix.json           (skills and priorities)
Writes:
  dist/SAP-Learning-Tracker.xlsx       (git-ignored; attach to releases)

Usage: python3 scripts/build_tracker.py [--hours 5|10|15]
"""
from __future__ import annotations

import argparse
import datetime as dt

import yaml
from openpyxl import Workbook
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.datavalidation import DataValidation

from kb_lib import ROOT, load_json

HEADER_FILL = PatternFill("solid", fgColor="1F4E78")
HEADER_FONT = Font(bold=True, color="FFFFFF")
STATUSES = '"Not started,In progress,Completed,Revising,Skipped"'


def header(ws, cols, widths):
    ws.append(cols)
    for i, w in enumerate(widths, 1):
        c = ws.cell(row=1, column=i)
        c.fill, c.font = HEADER_FILL, HEADER_FONT
        c.alignment = Alignment(wrap_text=True, vertical="top")
        ws.column_dimensions[get_column_letter(i)].width = w
    ws.freeze_panes = "A2"
    ws.auto_filter.ref = f"A1:{get_column_letter(len(cols))}1"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--hours", type=int, choices=[5, 10, 15], default=10)
    ap.add_argument("--start", help="start date YYYY-MM-DD (default: next Monday)")
    args = ap.parse_args()

    today = dt.date.today()
    start = dt.date.fromisoformat(args.start) if args.start else today + dt.timedelta(days=(7 - today.weekday()) % 7 or 7)

    plan_path = ROOT / "33-Learning-Plans" / "weekly-plan.yaml"
    plan = yaml.safe_load(plan_path.read_text()) if plan_path.exists() else {}
    weeks = (plan or {}).get("weeks", [])

    wb = Workbook()
    ws = wb.active
    ws.title = "How to use"
    for line in [
        ["SAP Engineering Knowledge Base - weekly learning tracker"],
        [f"Generated {today.isoformat()} for {args.hours} hours per week, starting {start.isoformat()}."],
        ["Track Status, Hours spent and Evidence on Weekly plan. Record competence on Topics or Skills."],
        ["Competency: blank not assessed; 0 new, 1 beginner, 2 guided, 3 independent, 4 senior, 5 architect."],
        ["On Skills, set a level, target and role impact (1–3), then sort by Gap priority. Leave unknowns blank."],
        ["Use synthetic or private evidence links. The editorial score is not your competency."],
        ["Regenerate with: python3 scripts/build_tracker.py --hours 10"],
    ]:
        ws.append(line)
    ws.column_dimensions["A"].width = 100
    ws["A1"].font = Font(bold=True, size=14)

    wk = wb.create_sheet("Weekly plan")
    header(wk, ["Week", "Week start", "Focus", "Topic IDs", "Planned hours", "Hours spent", "Status", "Evidence", "Notes"],
           [7, 12, 40, 30, 10, 10, 13, 40, 40])
    dv = DataValidation(type="list", formula1=STATUSES, allow_blank=True)
    wk.add_data_validation(dv)
    n_weeks = max(len(weeks), 52)
    for i in range(n_weeks):
        w = weeks[i] if i < len(weeks) else {}
        hours = (w.get("hours") or {}).get(args.hours, args.hours) if isinstance(w.get("hours"), dict) else args.hours
        wk.append([i + 1, start + dt.timedelta(weeks=i), w.get("focus", ""), ", ".join(w.get("topics", [])),
                   hours, None, "Not started", "", ""])
        dv.add(f"G{i + 2}")
        wk.cell(row=i + 2, column=2).number_format = "yyyy-mm-dd"
    last = n_weeks + 1
    wk.append(["Total", None, None, None, f"=SUM(E2:E{last})", f"=SUM(F2:F{last})"])

    tp = wb.create_sheet("Topics")
    header(tp, ["ID", "Title", "Folder", "Priority", "Estimated hours", "Status", "Competency (0-5)", "Last reviewed", "Next review"],
           [32, 55, 28, 9, 10, 13, 12, 13, 13])
    dv2 = DataValidation(type="list", formula1=STATUSES, allow_blank=True)
    tp.add_data_validation(dv2)
    idx_path = ROOT / "metadata" / "knowledge-index.json"
    docs = load_json(idx_path)["documents"] if idx_path.exists() else []
    r = 2
    for d in docs:
        if d.get("type") not in {"module", "project", "guide", "reference"}:
            continue
        tp.append([d["id"], d["title"], d["path"].split("/")[0], d.get("priority", ""), d.get("estimated_hours"),
                   "Not started", None, None, None])
        dv2.add(f"F{r}")
        r += 1

    sk = wb.create_sheet("Skills")
    header(sk, ["Skill ID", "Skill", "Domain", "Editorial score", "Priority",
                "Evidence basis", "My level (0-5)", "Target level (0-5)",
                "Role impact (1-3)", "Gap", "Gap priority", "My evidence", "Next action"],
           [26, 45, 14, 13, 9, 13, 14, 14, 14, 8, 12, 38, 38])
    sm_path = ROOT / "metadata" / "skill-matrix.json"
    skills = load_json(sm_path)["skills"] if sm_path.exists() else []
    for row, skill in enumerate(skills, start=2):
        sk.append([
            skill["id"], skill["name"], skill["domain"], skill["weighted_score"],
            skill["priority"], skill["evidence_basis"], None, None, None,
            f'=IF(COUNT(G{row}:H{row})<2,"",MAX(0,H{row}-G{row}))',
            f'=IF(COUNT(J{row},I{row})<2,"",J{row}*I{row})',
        ])
    if skills:
        end = len(skills) + 1
        sk.auto_filter.ref = f"A1:M{end}"
        for cells, low, high in ((f"G2:H{end}", 0, 5), (f"I2:I{end}", 1, 3)):
            validation = DataValidation(
                type="whole", operator="between", formula1=low,
                formula2=high, allow_blank=True, showErrorMessage=True,
                errorTitle="Outside the range",
                error=f"Enter a whole number from {low} to {high}, or leave blank.",
            )
            sk.add_data_validation(validation)
            validation.add(cells)

    out = ROOT / "dist" / "SAP-Learning-Tracker.xlsx"
    out.parent.mkdir(exist_ok=True)
    wb.save(out)
    print(f"wrote {out.relative_to(ROOT)} ({n_weeks} weeks, {r - 2} topics)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
