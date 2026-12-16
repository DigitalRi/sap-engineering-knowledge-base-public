#!/usr/bin/env python3
"""Generate tool-specific agent instruction files from AGENTS.md.

AGENTS.md is the single source of truth. Codex, Cursor, Copilot and others
read AGENTS.md natively or via their own file; Claude Code reads CLAUDE.md;
Gemini CLI reads GEMINI.md. Each generated file is a short pointer plus the
full canonical text so that tools that do not follow links still get it.

Usage: python3 scripts/sync_agent_configs.py [--check]
"""
from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CANONICAL = (ROOT / "AGENTS.md").read_text(encoding="utf-8")
BANNER = (
    "<!-- Generated from AGENTS.md by scripts/sync_agent_configs.py. "
    "Edit AGENTS.md, then re-run the script. -->\n\n"
)

TARGETS = {
    "CLAUDE.md": "# CLAUDE.md\n\nClaude Code: follow the canonical instructions below (same text as AGENTS.md).\n\n",
    "GEMINI.md": "# GEMINI.md\n\nGemini CLI: follow the canonical instructions below (same text as AGENTS.md).\n\n",
    ".github/copilot-instructions.md": "# GitHub Copilot instructions\n\nFollow the canonical instructions below (same text as AGENTS.md).\n\n",
    ".cursor/rules/sap-kb.mdc": "---\ndescription: SAP engineering knowledge base operating rules\nalwaysApply: true\n---\n\n",
}


def render(prefix: str) -> str:
    body = CANONICAL.replace("](", "](")  # links stay relative to repo root for root-level files
    return BANNER + prefix + body


def main() -> int:
    check = "--check" in sys.argv
    stale = []
    for rel, prefix in TARGETS.items():
        path = ROOT / rel
        content = render(prefix)
        if rel.startswith(".github/") or rel.startswith(".cursor/"):
            depth = rel.count("/")
            up = "../" * depth
            content = content.replace("](", "](" + up).replace("](" + up + "http", "](http").replace("](" + up + "#", "](#")
        current = path.read_text(encoding="utf-8") if path.exists() else None
        if current != content:
            stale.append(rel)
            if not check:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(content, encoding="utf-8")
    if check and stale:
        print("Out of date:", ", ".join(stale))
        return 1
    print("Agent configs in sync." if not stale else "Wrote " + ", ".join(stale))
    return 0


if __name__ == "__main__":
    sys.exit(main())
