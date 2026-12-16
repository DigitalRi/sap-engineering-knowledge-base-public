"""Smoke tests for the tracker generator; run with python scripts/test_build_tracker.py."""
from __future__ import annotations

import datetime as dt
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from openpyxl import load_workbook

import build_tracker


class TrackerTests(unittest.TestCase):
    def test_skills_gap_sheet_and_weekly_budget(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for directory, files in (
                ("metadata", ["knowledge-index.json", "skill-matrix.json"]),
                ("33-Learning-Plans", ["weekly-plan.yaml"]),
            ):
                (root / directory).mkdir()
                for name in files:
                    (root / directory / name).write_bytes(
                        (build_tracker.ROOT / directory / name).read_bytes()
                    )
            with patch.object(build_tracker, "ROOT", root):
                for hours in (5, 10, 15):
                    with self.subTest(hours=hours), patch.object(
                        sys, "argv", ["build_tracker.py", "--hours", str(hours),
                                      "--start", "2026-12-21"]
                    ):
                        self.assertEqual(build_tracker.main(), 0)
                        wb = load_workbook(root / "dist/SAP-Learning-Tracker.xlsx")
                        try:
                            self.assertEqual(wb.sheetnames, ["How to use", "Weekly plan", "Topics", "Skills"])
                            weekly = wb["Weekly plan"]
                            self.assertEqual(weekly["B2"].value.date(), dt.date(2026, 12, 21))
                            self.assertEqual(weekly["E2"].value, hours)
                            self.assertEqual(weekly["E54"].value, "=SUM(E2:E53)")
                            self.assertEqual(sum(bool(c.value) for c in weekly["C"][1:53]), 12)
                            self.assertIsNone(wb["Topics"]["G2"].value)
                            skills = wb["Skills"]
                            last = len(json.loads((root / "metadata/skill-matrix.json").read_text())["skills"]) + 1
                            self.assertGreater(last, 1)
                            self.assertEqual(skills.max_row, last)
                            self.assertIsNone(skills["G2"].value)
                            self.assertIsNone(skills["H2"].value)
                            self.assertEqual(skills["J2"].value, '=IF(COUNT(G2:H2)<2,"",MAX(0,H2-G2))')
                            self.assertEqual(skills[f"K{last}"].value, f'=IF(COUNT(J{last},I{last})<2,"",J{last}*I{last})')
                            self.assertEqual(skills.auto_filter.ref, f"A1:M{last}")
                            self.assertIn(f"G2:H{last}", [str(v.sqref) for v in skills.data_validations.dataValidation])
                            self.assertIn(f"I2:I{last}", [str(v.sqref) for v in skills.data_validations.dataValidation])
                        finally:
                            wb.close()


if __name__ == "__main__":
    unittest.main()
