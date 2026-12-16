#!/usr/bin/env python3
"""Build or serve the documentation site locally with MkDocs Material.

MkDocs does not allow docs_dir to be the folder that holds mkdocs.yml, so this
script copies the content into .site-src/ first (front matter is kept; MkDocs
reads it as page metadata).

Usage:
  pip install -r scripts/requirements.txt -r requirements-docs.txt
  python3 scripts/build_site.py build   # writes site/
  python3 scripts/build_site.py serve   # http://127.0.0.1:8000 (local only)

The site is never deployed by this script. Keep it private.
"""
from __future__ import annotations

import re
import shutil
import subprocess
import sys

from kb_lib import ROOT, all_markdown_files

SRC = ROOT / ".site-src"


def stage() -> None:
    if SRC.exists():
        shutil.rmtree(SRC)
    for path in all_markdown_files():
        rel = path.relative_to(ROOT)
        target = SRC / rel
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(path, target)
    # Home page: the root README becomes index.md; links to it are rewritten.
    (SRC / "README.md").rename(SRC / "index.md")
    for page in SRC.rglob("*.md"):
        text = page.read_text(encoding="utf-8")
        new = re.sub(r"\]\(((?:\.\./)+)README\.md", r"](\1index.md", text)
        if page.parent == SRC:
            new = new.replace("](README.md", "](index.md")
        if new != text:
            page.write_text(new, encoding="utf-8")
    # Non-Markdown files that pages link to
    for pattern in (
        "30-Code-Examples/**/*",
        "metadata/*.json",
        "metadata/*.mmd",
        "20-Career-Market-Research/data/job-postings-sample.csv",
    ):
        for path in ROOT.glob(pattern):
            if path.is_file() and path.suffix != ".md":
                target = SRC / path.relative_to(ROOT)
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(path, target)


def main() -> int:
    mode = sys.argv[1] if len(sys.argv) > 1 else "build"
    if mode not in {"build", "serve"}:
        print(__doc__)
        return 2
    stage()
    cmd = [sys.executable, "-m", "mkdocs", mode, "-f", str(ROOT / "mkdocs.yml")]
    if mode == "serve":
        cmd += ["-a", "127.0.0.1:8000"]
    return subprocess.call(cmd, cwd=ROOT)


if __name__ == "__main__":
    raise SystemExit(main())
