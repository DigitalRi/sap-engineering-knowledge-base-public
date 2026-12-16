#!/usr/bin/env python3
"""Validate the knowledge base.

Checks:
  * every content document has front matter that matches the schema
  * topic IDs are unique
  * prerequisites / related_topics point at existing IDs
  * sources point at entries in the source registry
  * source registry entries match their schema and have unique IDs
  * structured JSON files in metadata/ validate against their schemas
  * documents are not empty placeholders (minimum body length)
  * relative Markdown links resolve to files

Exit code 1 on any error. Warnings (one-way related links, stale reviews)
do not fail the build.

Usage: python3 scripts/validate_kb.py [--strict]
"""
from __future__ import annotations

import argparse
import re
import sys
from datetime import date
from pathlib import Path

from jsonschema import Draft202012Validator

from kb_lib import ROOT, all_markdown_files, load_docs, load_json, load_sources

LINK_RE = re.compile(r"(?<!!)\[[^\]]*\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)")
MIN_BODY_CHARS = 400
STRUCTURED = {
    "knowledge-index.json": "knowledge-index.schema.json",
    "topic-dependencies.json": "topic-dependencies.schema.json",
    "skill-matrix.json": "skill-matrix.schema.json",
    "technology-radar.json": "technology-radar.schema.json",
    "release-compatibility.json": "release-compatibility.schema.json",
    "source-registry.json": "source-registry.schema.json",
    "learning-progress-template.json": "learning-progress.schema.json",
    "api-replacement-index.json": "api-replacement-index.schema.json",
}


def strip_code(text: str) -> str:
    return re.sub(r"```.*?```", "", text, flags=re.DOTALL)


def check_links(path: Path, text: str) -> list[str]:
    errors = []
    for target in LINK_RE.findall(strip_code(text)):
        if re.match(r"^[a-z]+:", target) or target.startswith("#"):
            continue
        file_part = target.split("#", 1)[0]
        if not file_part:
            continue
        resolved = (path.parent / file_part).resolve()
        if not resolved.exists():
            errors.append(f"broken link -> {target}")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--strict", action="store_true", help="treat warnings as errors")
    args = parser.parse_args()

    errors: list[str] = []
    warnings: list[str] = []

    fm_schema = load_json(ROOT / "metadata/schemas/frontmatter.schema.json")
    fm_validator = Draft202012Validator(fm_schema)
    src_validator = Draft202012Validator(load_json(ROOT / "metadata/schemas/source.schema.json"))

    sources = load_sources()
    source_ids: set[str] = set()
    for src in sources:
        clean = {k: v for k, v in src.items() if not k.startswith("_")}
        for err in src_validator.iter_errors(clean):
            errors.append(f"metadata/sources/{src['_fragment']}: {src.get('id', '?')}: {err.message}")
        sid = src.get("id")
        if sid in source_ids:
            errors.append(f"duplicate source id {sid}")
        source_ids.add(sid)

    docs = load_docs()
    ids: dict[str, str] = {}
    for doc in docs:
        for e in doc.errors:
            errors.append(f"{doc.rel}: {e}")
        if not doc.meta:
            continue
        for err in fm_validator.iter_errors(doc.meta):
            path = "/".join(str(p) for p in err.path)
            errors.append(f"{doc.rel}: front matter {path}: {err.message}")
        did = doc.meta.get("id")
        if did in ids:
            errors.append(f"{doc.rel}: duplicate id {did} (also in {ids[did]})")
        elif did:
            ids[did] = doc.rel
        if len(strip_code(doc.body).strip()) < MIN_BODY_CHARS and doc.meta.get("type") != "index":
            errors.append(f"{doc.rel}: body shorter than {MIN_BODY_CHARS} characters (placeholder?)")

    related_map = {d.meta.get("id"): set(d.meta.get("related_topics", []) or []) for d in docs if d.meta}
    for doc in docs:
        if not doc.meta:
            continue
        for key in ("prerequisites", "related_topics"):
            for ref in doc.meta.get(key, []) or []:
                if ref not in ids:
                    errors.append(f"{doc.rel}: {key} references unknown id {ref}")
        for ref in doc.meta.get("related_topics", []) or []:
            if ref in related_map and doc.meta["id"] not in related_map[ref]:
                warnings.append(f"{doc.rel}: related_topics {ref} is one-way")
        for ref in doc.meta.get("sources", []) or []:
            if ref not in source_ids:
                errors.append(f"{doc.rel}: unknown source {ref}")

    for md in all_markdown_files():
        for e in check_links(md, md.read_text(encoding="utf-8")):
            errors.append(f"{md.relative_to(ROOT).as_posix()}: {e}")

    schema_dir = ROOT / "metadata" / "schemas"
    for data_name, schema_name in STRUCTURED.items():
        data_path = ROOT / "metadata" / data_name
        schema_path = schema_dir / schema_name
        if not data_path.exists():
            warnings.append(f"metadata/{data_name} missing")
            continue
        if not schema_path.exists():
            errors.append(f"metadata/schemas/{schema_name} missing")
            continue
        validator = Draft202012Validator(load_json(schema_path))
        for err in validator.iter_errors(load_json(data_path)):
            loc = "/".join(str(p) for p in err.path)
            errors.append(f"metadata/{data_name} {loc}: {err.message}")

    today = date.today().isoformat()
    for doc in docs:
        lv = doc.meta.get("last_verified") if doc.meta else None
        if lv and lv > today:
            errors.append(f"{doc.rel}: last_verified {lv} is in the future")

    for w in warnings:
        print(f"WARNING: {w}")
    for e in errors:
        print(f"ERROR: {e}")
    print(f"\n{len(docs)} documents, {len(source_ids)} sources, {len(errors)} errors, {len(warnings)} warnings")
    if errors or (args.strict and warnings):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
