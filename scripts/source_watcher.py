#!/usr/bin/env python3
"""Weekly source watcher: notices SAP changes and stale or broken sources.

It never edits content. It only reads a few public pages and opens or
updates GitHub issues labelled "watcher".

Checks:
  1. Fingerprints the pages and GitHub repositories in .github/source-watcher.json
     and reports any that changed since the last run.
  2. Checks one slice of the source registry's links each week (all links
     over a month) and reports links that are gone (404/410 or no host).
  3. Reports sources accessed longer ago than source_max_age_days and
     documents past their review date.

State (page fingerprints) is kept in the body of one closed issue labelled
"watcher-state", so the workflow needs no write access to the repository.

Usage:
  python3 scripts/source_watcher.py --dry-run     # print findings, touch nothing
  python3 scripts/source_watcher.py               # needs GITHUB_TOKEN and GITHUB_REPOSITORY
"""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

CONFIG = ROOT / ".github" / "source-watcher.json"
USER_AGENT = (
    "sap-engineering-knowledge-base-source-watcher/1.0 "
    "(weekly check of a few cited pages; +https://github.com/"
    + os.environ.get("GITHUB_REPOSITORY", "sap-engineering-knowledge-base")
    + ")"
)
LABEL = "watcher"
STATE_LABEL = "watcher-state"
STATE_TITLE = "Source watcher state (automated, do not edit)"
MIN_TEXT_CHARS = 400
GONE_CODES = {404, 410}


# ---------------------------------------------------------------- fetching

def fetch(url: str, method: str = "GET", headers: dict | None = None, timeout: int = 30):
    """Return (status, headers, body_bytes). status 0 means no response."""
    req = urllib.request.Request(url, method=method, headers={"User-Agent": USER_AGENT, **(headers or {})})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            return resp.status, dict(resp.headers), resp.read() if method == "GET" else b""
    except urllib.error.HTTPError as err:
        return err.code, dict(err.headers or {}), b""
    except (urllib.error.URLError, TimeoutError, ConnectionError, OSError) as err:
        return 0, {"error": str(err)}, b""


def page_text(html: bytes) -> str:
    text = html.decode("utf-8", errors="ignore")
    text = re.sub(r"(?is)<(script|style|noscript|svg)[^>]*>.*?</\1>", " ", text)
    text = re.sub(r"(?s)<!--.*?-->", " ", text)
    text = re.sub(r"<[^>]+>", " ", text)
    text = re.sub(r"&[a-z#0-9]+;", " ", text)
    # Drop volatile tokens (dates, times, long ids) so cosmetic changes do not count.
    text = re.sub(r"\b\d{4}-\d{2}-\d{2}T[\d:.]+Z?\b", " ", text)
    text = re.sub(r"\b[0-9a-f]{16,}\b", " ", text)
    return " ".join(text.split())


def fingerprint_page(url: str) -> dict:
    status, headers, body = fetch(url)
    if status != 200:
        return {"status": "unreachable", "detail": f"HTTP {status or headers.get('error', 'no response')}"}
    text = page_text(body)
    if len(text) < MIN_TEXT_CHARS:
        return {"status": "unreadable", "detail": f"only {len(text)} characters of text (page likely needs JavaScript)"}
    return {"status": "ok", "hash": hashlib.sha256(text.encode()).hexdigest(), "chars": len(text)}


def fingerprint_repo(repo: str, path: str, token: str | None) -> dict:
    query = {"per_page": "1"}
    if path:
        query["path"] = path
    url = f"https://api.github.com/repos/{repo}/commits?{urllib.parse.urlencode(query)}"
    headers = {"Accept": "application/vnd.github+json"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    status, _, body = fetch(url, headers=headers)
    if status != 200:
        return {"status": "unreachable", "detail": f"HTTP {status}"}
    commits = json.loads(body or b"[]")
    if not commits:
        return {"status": "unreadable", "detail": "no commits returned"}
    c = commits[0]
    return {
        "status": "ok",
        "hash": c["sha"],
        "date": c["commit"]["committer"]["date"],
        "message": c["commit"]["message"].splitlines()[0][:120],
        "link": c.get("html_url", ""),
    }


# ---------------------------------------------------------------- checks

def check_watch_list(cfg: dict, state: dict, token: str | None, delay: float) -> tuple[list[dict], dict, list[str]]:
    """Return (change findings, new state, notes about unreadable pages)."""
    findings, notes, new_state = [], [], dict(state)
    for page in cfg.get("pages", []):
        res = fingerprint_page(page["url"])
        time.sleep(delay)
        key = page["url"]
        if res["status"] != "ok":
            notes.append(f"- {page['name']}: {res['status']}, {res['detail']} ({page['url']})")
            continue
        old = state.get(key, {}).get("hash")
        new_state[key] = {"hash": res["hash"], "seen": today_iso()}
        if old and old != res["hash"]:
            findings.append({
                "title": f"SAP source changed: {page['name']}",
                "body": (
                    f"The watched page **{page['name']}** changed since the last weekly check.\n\n"
                    f"- Page: {page['url']}\n- Cited as: `{page.get('source_id', '?')}`\n"
                    f"- Text length now: {res['chars']} characters\n\n"
                    "Review it with the maintenance guide "
                    "(`37-Updates/01-maintaining-release-evidence.md`). The change may be cosmetic; "
                    "close this issue if nothing affects the knowledge base."
                ),
            })
    for item in cfg.get("github_repos", []):
        res = fingerprint_repo(item["repo"], item.get("path", ""), token)
        key = f"github:{item['repo']}:{item.get('path', '')}"
        if res["status"] != "ok":
            notes.append(f"- {item['name']}: {res['status']}, {res['detail']}")
            continue
        old = state.get(key, {}).get("hash")
        new_state[key] = {"hash": res["hash"], "seen": today_iso()}
        if old and old != res["hash"]:
            findings.append({
                "title": f"SAP source changed: {item['name']}",
                "body": (
                    f"New commits in **{item['repo']}**"
                    + (f" under `{item['path']}`" if item.get("path") else "")
                    + f" since the last weekly check.\n\n- Latest: {res['message']} ({res['date']})\n"
                    f"- Commit: {res['link']}\n- Cited as: `{item.get('source_id', '?')}`\n\n"
                    "Check affected release states, successors or examples with the maintenance guide "
                    "(`37-Updates/01-maintaining-release-evidence.md`)."
                ),
            })
    return findings, new_state, notes


def check_links(sources: list[dict], slices: int, delay: float, week: int) -> list[str]:
    """Check one slice of registry URLs. Report only links that are clearly gone."""
    urls = sorted({s["url"].split("#")[0] for s in sources if s.get("url", "").startswith("http")})
    part = [u for i, u in enumerate(urls) if i % slices == week % slices]
    broken = []
    for url in part:
        if "github.com" in urllib.parse.urlparse(url).netloc and "/blob/" in url and re.search(r"/blob/[0-9a-f]{40}/", url):
            continue  # pinned commit links do not change
        status, headers, _ = fetch(url, method="HEAD", timeout=20)
        if status in (403, 405) or status == 0:
            time.sleep(delay)
            status, headers, _ = fetch(url, timeout=20)
        time.sleep(delay)
        if status in GONE_CODES:
            broken.append(f"- HTTP {status}: {url}")
        elif status == 0 and re.search(r"Name or service not known|nodename nor servname|getaddrinfo", headers.get("error", "")):
            broken.append(f"- host not found: {url}")
    print(f"link check: {len(part)} of {len(urls)} URLs (slice {week % slices + 1}/{slices}), {len(broken)} gone")
    return broken


def check_ages(sources: list[dict], max_age: int) -> tuple[list[str], list[str]]:
    today = dt.date.today()
    old_sources = []
    for s in sources:
        try:
            accessed = dt.date.fromisoformat(str(s.get("accessed")))
        except ValueError:
            continue
        age = (today - accessed).days
        if age > max_age:
            old_sources.append((age, f"- `{s.get('id')}` accessed {accessed} ({age} days): {s.get('url', '')}"))
    old_sources.sort(reverse=True)

    from freshness_report import MAX_AGE_DAYS  # noqa: E402
    from kb_lib import load_docs  # noqa: E402

    stale_docs = []
    for doc in load_docs():
        m = doc.meta
        try:
            verified = dt.date.fromisoformat(str(m.get("last_verified")))
        except ValueError:
            continue
        limit = MAX_AGE_DAYS.get(m.get("review_frequency", "annual"), 366)
        age = (today - verified).days
        if age > limit:
            stale_docs.append((age, f"- `{m.get('id')}` `{doc.rel}` ({m.get('review_frequency')}, {age} days since verified)"))
    stale_docs.sort(reverse=True)
    return [x for _, x in old_sources], [x for _, x in stale_docs]


# ---------------------------------------------------------------- GitHub issues

class GitHub:
    def __init__(self, token: str, repo: str):
        self.token, self.repo = token, repo

    def call(self, method: str, path: str, data: dict | None = None):
        url = f"https://api.github.com/repos/{self.repo}{path}"
        body = json.dumps(data).encode() if data is not None else None
        req = urllib.request.Request(url, data=body, method=method, headers={
            "Authorization": f"Bearer {self.token}",
            "Accept": "application/vnd.github+json",
            "User-Agent": USER_AGENT,
            "Content-Type": "application/json",
        })
        try:
            with urllib.request.urlopen(req, timeout=30) as resp:
                raw = resp.read()
                return resp.status, json.loads(raw) if raw else None
        except urllib.error.HTTPError as err:
            return err.code, None

    def ensure_label(self, name: str, color: str, description: str) -> None:
        self.call("POST", "/labels", {"name": name, "color": color, "description": description})

    def issues(self, label: str, state: str = "open") -> list[dict]:
        out, page = [], 1
        while True:
            status, data = self.call("GET", f"/issues?labels={label}&state={state}&per_page=100&page={page}")
            if status != 200 or not data:
                return out
            out.extend(i for i in data if "pull_request" not in i)
            if len(data) < 100:
                return out
            page += 1

    def upsert(self, title: str, body: str, open_issues: list[dict]) -> str:
        existing = next((i for i in open_issues if i["title"] == title), None)
        if existing:
            self.call("POST", f"/issues/{existing['number']}/comments", {"body": f"Still open on {today_iso()}:\n\n{body}"})
            return f"updated #{existing['number']}"
        status, data = self.call("POST", "/issues", {"title": title, "body": body, "labels": [LABEL]})
        return f"opened #{data['number']}" if status == 201 and data else f"failed to open issue (HTTP {status})"

    def load_state(self) -> tuple[int | None, dict]:
        for issue in self.issues(STATE_LABEL, state="all"):
            if issue["title"] == STATE_TITLE:
                m = re.search(r"```json\n(.*?)\n```", issue.get("body") or "", re.S)
                return issue["number"], json.loads(m.group(1)) if m else {}
        return None, {}

    def save_state(self, number: int | None, state: dict) -> None:
        body = (
            "Fingerprints of watched pages, written by the weekly source watcher. "
            "Editing or deleting this issue only makes the next run start a new baseline.\n\n"
            "```json\n" + json.dumps(state, indent=1, sort_keys=True) + "\n```"
        )
        if number is None:
            status, data = self.call("POST", "/issues", {"title": STATE_TITLE, "body": body, "labels": [STATE_LABEL]})
            if status == 201 and data:
                self.call("PATCH", f"/issues/{data['number']}", {"state": "closed", "state_reason": "not_planned"})
        else:
            self.call("PATCH", f"/issues/{number}", {"body": body})


# ---------------------------------------------------------------- main

def today_iso() -> str:
    return dt.date.today().isoformat()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry-run", action="store_true", help="print findings; do not touch GitHub issues")
    ap.add_argument("--skip-links", action="store_true", help="skip the registry link check")
    ap.add_argument("--quarterly", action="store_true",
                    help="also open the quarterly manual-review issue (runs by itself in the first week of each review month)")
    args = ap.parse_args()

    cfg = json.loads(CONFIG.read_text(encoding="utf-8"))
    delay = float(cfg.get("request_delay_seconds", 1.5))
    token = os.environ.get("GITHUB_TOKEN")
    repo = os.environ.get("GITHUB_REPOSITORY")
    gh = None if args.dry_run else GitHub(token or "", repo or "")
    if gh and not (token and repo):
        print("GITHUB_TOKEN and GITHUB_REPOSITORY are required unless --dry-run is used", file=sys.stderr)
        return 2

    state_no, state = (None, {}) if gh is None else gh.load_state()
    first_run = not state
    changes, new_state, notes = check_watch_list(cfg, state, token, delay)

    from kb_lib import load_sources  # noqa: E402
    sources = load_sources()
    week = dt.date.today().isocalendar()[1]
    broken = [] if args.skip_links else check_links(sources, int(cfg.get("link_check_slices", 4)), delay, week)
    old_sources, stale_docs = check_ages(sources, int(cfg.get("source_max_age_days", 365)))

    findings = list(changes)
    if broken:
        findings.append({"title": "Source links that no longer resolve",
                         "body": "This week's link check found sources that are gone. Replace or retire each source.\n\n" + "\n".join(broken)})
    if old_sources:
        findings.append({"title": f"Sources not re-checked in over {cfg.get('source_max_age_days', 365)} days",
                         "body": "Re-read each source and update its `accessed` date, or replace it.\n\n" + "\n".join(old_sources[:200])})
    if stale_docs:
        findings.append({"title": "Documents past their review date",
                         "body": "Re-check each document against its sources before changing `last_verified`.\n\n" + "\n".join(stale_docs[:200])})
    today = dt.date.today()
    manual = cfg.get("manual_review", [])
    quarterly = args.quarterly or (today.month in cfg.get("manual_review_months", []) and today.day <= 7)
    if manual and quarterly:
        lines = [f"- [ ] {m['name']} ({m.get('source_id', 'no source id')}): {m['url']}" for m in manual]
        findings.append({"title": f"Quarterly manual check of SAP What's New and roadmap pages ({today.year}-{today.month:02d})",
                         "body": "These cited pages need JavaScript, so the watcher cannot fingerprint them. Open each one, "
                                 "compare it with the documents that cite it, and record changes through a reviewed pull request "
                                 "(see 37-Updates/01-maintaining-release-evidence.md).\n\n" + "\n".join(lines)})
    if notes:
        findings.append({"title": "Watched pages the source watcher could not read",
                         "body": "These pages could not be fingerprinted, so changes to them are not detected. "
                                 "Replace them in `.github/source-watcher.json` with a readable page, or review them by hand.\n\n" + "\n".join(notes)})

    print(f"baseline run: {first_run}; changed sources: {len(changes)}; gone links: {len(broken)}; "
          f"old sources: {len(old_sources)}; stale documents: {len(stale_docs)}; unreadable watched pages: {len(notes)}")
    if notes:
        print("\n".join(notes))

    if gh is None:
        for f in findings:
            print(f"\n=== would open or update: {f['title']}\n{f['body'][:800]}")
        return 0

    gh.ensure_label(LABEL, "5319e7", "Opened by the weekly source watcher")
    gh.ensure_label(STATE_LABEL, "ededed", "Source watcher state; do not edit")
    open_issues = gh.issues(LABEL)
    for f in findings:
        print(f"{f['title']}: {gh.upsert(f['title'], f['body'], open_issues)}")
    gh.save_state(state_no, new_state)
    summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary:
        with open(summary, "a", encoding="utf-8") as fh:
            fh.write(f"## Source watcher\n\nBaseline run: {first_run}\n\n"
                     f"- Changed sources: {len(changes)}\n- Gone links: {len(broken)}\n- Old sources: {len(old_sources)}\n"
                     f"- Stale documents: {len(stale_docs)}\n- Unreadable watched pages: {len(notes)}\n"
                     f"- Quarterly manual-review issue this run: {bool(manual and quarterly)}\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
