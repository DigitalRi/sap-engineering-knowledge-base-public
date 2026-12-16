"""Regression checks for inline and adjacent Markdown metadata."""
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

from build_site import stage_page
from kb_lib import FRONT_MATTER_RE, parse_doc
import yaml


class PageMetadataTests(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.page = self.root / "module.md"
        self.sidecar = self.page.with_suffix(".meta.yaml")
        self.content = "# Reader-facing title\n\nStart with a concise explanation.\n"
        self.yaml = "id: SAP-CDS-TEST-001\nlast_verified: 2026-12-16\ntags: [cds, preview]\n"

    def test_inline_format_still_works(self):
        text = f"---\n{self.yaml}---\n\n{self.content}"
        self.page.write_text(text, encoding="utf-8")
        doc = parse_doc(self.page)
        self.assertEqual(doc.errors, [])
        self.assertEqual(doc.meta["id"], "SAP-CDS-TEST-001")
        target = self.root / "site" / "module.md"
        stage_page(self.page, target)
        self.assertEqual(target.read_text(encoding="utf-8"), text)

    def test_sidecar_preserves_metadata_and_first_heading(self):
        self.page.write_text(self.content, encoding="utf-8")
        self.sidecar.write_text(self.yaml, encoding="utf-8")
        doc = parse_doc(self.page)
        self.assertEqual(doc.errors, [])
        self.assertEqual(doc.meta, {"id": "SAP-CDS-TEST-001",
                                    "last_verified": "2026-12-16",
                                    "tags": ["cds", "preview"]})
        self.assertEqual(doc.body, self.content)
        self.assertTrue(self.page.read_text(encoding="utf-8").startswith("# "))
        target = self.root / "site" / "module.md"
        stage_page(self.page, target)
        self.assertTrue(target.read_text(encoding="utf-8").startswith("---\n"))
        staged_meta = yaml.safe_load(FRONT_MATTER_RE.match(
            target.read_text(encoding="utf-8")).group(1))
        self.assertEqual(str(staged_meta["last_verified"]), doc.meta["last_verified"])
        self.assertEqual(staged_meta["id"], doc.meta["id"])
        self.assertEqual(staged_meta["tags"], doc.meta["tags"])
        self.assertEqual(target.with_suffix(".meta.yaml").read_text(encoding="utf-8"), self.yaml)

    def test_duplicate_metadata_is_rejected(self):
        self.page.write_text(f"---\n{self.yaml}---\n{self.content}", encoding="utf-8")
        self.sidecar.write_text(self.yaml, encoding="utf-8")
        self.assertIn("both", " ".join(parse_doc(self.page).errors))

    def test_missing_or_invalid_sidecar_is_rejected(self):
        self.page.write_text(self.content, encoding="utf-8")
        self.assertIn("missing", " ".join(parse_doc(self.page).errors))
        for data in ("tags: [", "a scalar", ""):
            with self.subTest(data=data):
                self.sidecar.write_text(data, encoding="utf-8")
                self.assertTrue(parse_doc(self.page).errors)


if __name__ == "__main__":
    unittest.main()
