"""Shared helpers for the knowledge-base scripts.

Only the Python standard library plus PyYAML and jsonschema are used, so the
scripts run in CI and on a laptop without extra setup:

    python3 -m pip install -r scripts/requirements.txt
"""
from __future__ import annotations

import json
import re
from dataclasses import dataclass, field
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
CONTENT_DIR_RE = re.compile(r"^\d{2}-")
FRONT_MATTER_RE = re.compile(r"\A---\n(.*?)\n---\n", re.DOTALL)
SKIP_DIRS = {".git", ".github", "site", ".site-src", "node_modules", ".venv", "dist"}


@dataclass
class Doc:
    path: Path
    meta: dict
    body: str
    errors: list[str] = field(default_factory=list)

    @property
    def rel(self) -> str:
        return self.path.relative_to(ROOT).as_posix()


def content_files() -> list[Path]:
    """Markdown files that must carry front matter: everything inside the
    numbered content folders."""
    files: list[Path] = []
    for folder in sorted(ROOT.iterdir()):
        if not folder.is_dir() or folder.name in SKIP_DIRS:
            continue
        if not CONTENT_DIR_RE.match(folder.name):
            continue
        files.extend(sorted(p for p in folder.rglob("*.md") if not any(part in SKIP_DIRS for part in p.parts)))
    return files


def all_markdown_files() -> list[Path]:
    return sorted(
        p for p in ROOT.rglob("*.md")
        if not any(part in SKIP_DIRS for part in p.relative_to(ROOT).parts)
    )


def parse_doc(path: Path) -> Doc:
    text = path.read_text(encoding="utf-8")
    match = FRONT_MATTER_RE.match(text)
    if not match:
        return Doc(path, {}, text, ["missing front matter"])
    try:
        meta = yaml.safe_load(match.group(1)) or {}
    except yaml.YAMLError as exc:  # pragma: no cover - reported to the user
        return Doc(path, {}, text, [f"invalid YAML front matter: {exc}"])
    # YAML turns dates into date objects; normalise to ISO strings.
    for key in ("last_verified",):
        if key in meta and not isinstance(meta[key], str):
            meta[key] = str(meta[key])
    return Doc(path, meta, text[match.end():])


def load_docs() -> list[Doc]:
    return [parse_doc(p) for p in content_files()]


def load_sources() -> list[dict]:
    sources: list[dict] = []
    for frag in sorted((ROOT / "metadata" / "sources").glob("*.yaml")):
        data = yaml.safe_load(frag.read_text(encoding="utf-8")) or []
        if isinstance(data, dict):
            data = data.get("sources", [])
        for entry in data:
            for key in ("accessed", "published", "last_modified"):
                if key in entry and not isinstance(entry[key], str):
                    entry[key] = str(entry[key])
            entry.setdefault("_fragment", frag.name)
            sources.append(entry)
    return sources


def load_json(path: Path):
    return json.loads(path.read_text(encoding="utf-8"))


def write_json(path: Path, data) -> None:
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
