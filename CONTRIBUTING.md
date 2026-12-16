# Contributing and Authoring Conventions

This file is the single authoring standard for humans and AI agents. Every
knowledge document in this repository must follow it. CI enforces the
machine-checkable parts (`scripts/validate_kb.py`).

## 1. Golden rules

1. **Accuracy over completeness.** A short, correct, sourced section beats a
   long, plausible one.
2. **Never fabricate** SAP Notes, APIs, classes, methods, tables, function
   modules, transactions, CDS annotations, certification codes, salaries or
   statistics. If you cannot verify something, write
   `> **Unverified:** ...` and set the document's `verification_status`
   accordingly.
3. **Label every code example** with one of the verification categories in
   section 5. Nothing in this repository has been executed in an SAP system
   unless a document says so explicitly with the system release.
4. **Separate fact from judgment.** Use the callouts in section 6.
5. **No confidential content.** No employer names in technical examples, no
   customer code, no system names, no credentials, no production data. Use
   the `Z`/`Y` namespace and synthetic data, and mark custom objects as
   *example custom objects*.
6. **Volatile facts live in volatile places.** Release dates, prices,
   certification codes, roadmap items and salaries go into documents with
   `volatility: volatile` (career, certifications, radar, release
   compatibility, updates). Stable fundamentals should not repeat them; link
   instead.

## 2. File naming

- Content folders use the numbered names in the root (`05-CDS/`).
- Files: `NN-kebab-case-title.md` inside a folder, for example
  `05-CDS/04-change-data-capture.md`. The two-digit prefix controls reading
  order.
- Every folder has a `README.md` that acts as the folder's landing page and
  lists its documents in reading order.
- Code examples: `30-Code-Examples/<domain>/<object_name>.<ext>` using native
  extensions (`.abap`, `.asddls` for CDS DDL source, `.asbdef` for behavior
  definitions, `.asdcls` for access controls, `.sql`, `.js`, `.ts`, `.cds`
  for CAP CDS).

## 3. Topic IDs

Format: `SAP-<DOMAIN>-<SLUG>-<NNN>`, all upper case, for example
`SAP-CDS-CDC-001`.

| Domain code | Folder |
| --- | --- |
| ASSESS | 00-Assessment |
| PROJ | 00-Project (repository governance) |
| ARCH | 01-SAP-Architecture |
| ABAP | 02-Modern-ABAP |
| CC | 03-Clean-Core |
| CLOUD | 04-ABAP-Cloud |
| CDS | 05-CDS |
| RAP | 06-RAP |
| HANA | 07-HANA-Performance |
| BTP | 08-BTP |
| CAP | 09-CAP-Fullstack |
| INT | 10-Integration |
| DATA | 11-Data-Analytics |
| IBP / RETAIL / SCM | 12-IBP-Retail-Fashion |
| ENH | 13-Enhancements-Debugging |
| SWE | 14-Software-Engineering |
| DEVOPS | 15-DevOps |
| SEC | 16-Security |
| MIG | 17-Migration |
| AI | 18-AI-Engineering |
| EA | 19-Enterprise-Architecture |
| CAREER | 20-Career-Market-Research |
| CERT | 21-Certifications |
| INTV | 22-Interview-Preparation |
| PROJECT | 23-Hands-On-Projects |
| CASE | 24-Case-Studies |
| DM | 25-Decision-Matrices |
| REPL | 26-Replacement-Catalogue |
| CHEAT | 27-Cheat-Sheets |
| TRBL | 28-Troubleshooting |
| PROMPT | 29-Prompt-Library |
| CODE | 30-Code-Examples |
| PATTERN | 31-Architecture-Patterns |
| TMPL | 32-Reference-Templates |
| PLAN | 33-Learning-Plans |
| SRC | 34-Research-Sources |
| RADAR | 35-Technology-Radar |
| REL | 36-Release-Compatibility |
| UPD | 37-Updates |
| IDX | folder landing pages (`README.md`) |

IDs are permanent. If a document is split, the original ID stays with the
main part and new IDs are added. Retired IDs are listed in
`metadata/retired-ids.yaml` and never reused.

## 4. Document metadata (mandatory)

For each indexed Markdown page in a numbered folder, keep schema-validated
YAML in an adjacent `<page>.meta.yaml` file. Use the same stem as the
Markdown filename; for example, `01-cds-view-entities.md` pairs with
`01-cds-view-entities.meta.yaml`. The schema is
`metadata/schemas/frontmatter.schema.json`. Validators still accept legacy
inline front matter, but never use both forms on one page.

```yaml
id: SAP-CDS-CDC-001
title: Change Data Capture in ABAP CDS
domain: CDS
type: module            # module | reference | catalogue | matrix | project | case-study | template | plan | index | guide | question-bank | assessment | report
difficulty: advanced    # foundation | intermediate | advanced | expert
priority: P0            # P0..P5 | Legacy | Avoid | n/a
prerequisites:
  - SAP-CDS-FOUNDATIONS-001
related_topics:
  - SAP-IBP-INTEGRATION-001
deployment_models:      # ECC | S4HANA_ON_PREMISE | S4HANA_PRIVATE_CLOUD | S4HANA_PUBLIC_CLOUD | BTP_ABAP_ENVIRONMENT | BTP_CLOUD_FOUNDRY | BTP_KYMA | NOT_APPLICABLE
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
minimum_release: requires_verification   # free text, e.g. "S/4HANA 1909", "ABAP 7.55", "requires_verification"
clean_core_status: context_dependent      # level_a | level_b | level_c | level_d | context_dependent | not_applicable
verification_status: documentation_verified  # documentation_verified | partially_verified | requires_verification | illustrative | expert_judgment
last_verified: 2026-12-15
review_frequency: quarterly  # monthly | quarterly | semiannual | annual
volatility: moderate         # stable | moderate | volatile
estimated_hours: 6           # learning effort, optional for non-module types
tags: [abap, cds, cdc, extraction, delta]
aliases: [CDC, change data capture]
sources: [SRC-CDS-001, SRC-CDS-002]
```

Rules:

- `prerequisites` and `related_topics` must reference existing IDs. The
  validator reports dangling references. Related topics should be
  bidirectional; `scripts/build_indexes.py` reports one-way links.
- `sources` must reference IDs in the source registry
  (`metadata/sources/*.yaml`).
- `last_verified` is the date someone actually checked the sources, not the
  date the file was edited.

### Reader-first page order

Start with a title and the first thing the reader can use: the takeaway for
a module, the choice for a matrix, the goal for a project, or the reading order
for an index. Make release limits, prerequisites and evidence warnings visible
before a reader can act on an example. Long pages can link to examples, diagrams
and decision sections near the opening. Put optional module attributes and the
link to the YAML metadata at the bottom.

The generated index and validator read the same YAML. The MkDocs build adds
front matter only to its staged copy, not to the GitHub article.

## 5. Code verification categories

Every code block longer than five lines is preceded by a metadata table:

```markdown
| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (on-premise / private cloud) |
| Target release | 2023 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects: ZI_PURORDITEM (CDS), ZCL_... |
| Required released APIs | I_PurchaseOrderItemAPI01 (verify C1 release in your system) |
| Clean Core | Level A: uses only released APIs in ABAP Cloud |
| Known limitations | ... |
| Verification | Documentation-verified but unexecuted |
```

Allowed values for **Verification**:

| Category | Meaning |
| --- | --- |
| Executed and tested | Run in a named SAP system and release; result recorded. |
| Syntax-checked in a compatible SAP system | Activated in a named system and release, not functionally tested. |
| Documentation-verified but unexecuted | Each statement and API was checked against official documentation; never run. |
| Illustrative or pseudocode | Shows a concept; may not compile as-is. |
| Requires target-system verification | Depends on objects or release states that must be checked in the reader's system (for example, API release state in transaction or ADT). |

As of the repository's creation, **no example has been executed or
syntax-checked** because no SAP system was available to the authors.

## 6. Callouts

Use these consistently so readers and agents can tell claims apart:

```markdown
> **SAP official:** statement from SAP documentation or SAP-authored material (cite).
> **Technical restriction:** something the platform enforces (cite).
> **Recommended practice:** widely accepted practice, not enforced (cite or justify).
> **Expert judgment:** the author's opinion with reasoning.
> **Forecast:** a prediction about the future; never presented as fact.
> **Unverified:** could not be confirmed; treat with care.
> **Release note:** behaviour differs by release; see release compatibility.
```

## 7. Standard learning-module structure

Major modules use the 37-part structure below. Scale it: minor topics may
merge or skip sections, but sections 1 to 12 (as metadata plus a short
header table), the explanation, best practices, common mistakes, exercises,
interview questions, mastery checklist and references are always present.

1. Unique topic ID (metadata)
2. Topic name (H1)
3. Executive summary
4. Learning objectives
5. Prerequisites
6. Difficulty level
7. Estimated learning effort
8. Market relevance
9. Future relevance
10. Clean Core relevance
11. Applicable SAP products and releases
12. Deployment model compatibility
13. Conceptual explanation
14. Internal working and architecture
15. Business use cases
16. Technical use cases
17. Step-by-step implementation
18. Working code examples where applicable
19. Explanation of code
20. Architecture or sequence diagrams (Mermaid)
21. Best practices
22. Common mistakes
23. Anti-patterns
24. Performance considerations
25. Security considerations
26. Testing strategies
27. Debugging and troubleshooting
28. Alternatives and trade-offs
29. Real-world enterprise scenarios
30. Hands-on exercises
31. Exercises with reference solutions
32. Interview questions and answers
33. Mastery checklist
34. Related topics
35. Official documentation and references
36. Last verification date
37. Confidence and verification status

The blank template is `32-Reference-Templates/00-learning-module-template.md`.

## 8. Sources

- Add each source once to a YAML fragment in `metadata/sources/` (one file
  per domain, for example `metadata/sources/cds.yaml`).
- Priority order for authority follows `34-Research-Sources/README.md`.
- Record `published` (if shown) and `accessed` dates.
- SAP Notes: cite the number only if you saw it referenced in an SAP-authored
  source; mark `access: restricted` because Notes need an S-user.
- Do not copy large passages from sources. Summarise in your own words and
  link.

## 9. Diagrams

Use Mermaid and keep labels short. For diagrams that use HTML labels by
default (flowcharts, class, state and ER diagrams), put
`%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%` on
the first line inside the fence. Set both flags for compatibility across
Mermaid versions and diagram types. Native SVG text avoids
clipping inside HTML label boxes. Check that every chart label fits its
canvas, including titles and points near the edges.

For diagram changes, use this optional local browser audit from the repo root
(Node.js 22 recommended); it checks text geometry at desktop and phone widths
in light and dark themes. The browser run itself needs no network access.

```sh
npm install --prefix /tmp/sap-mermaid-audit mermaid@11.12.0 playwright-core@1.56.1
/tmp/sap-mermaid-audit/node_modules/.bin/playwright-core install --only-shell chromium
NODE_PATH=/tmp/sap-mermaid-audit/node_modules node scripts/check_mermaid.cjs
```

## 10. Commits, branches and reviews

- Branch from `main`: `content/<domain>-<topic>`, `fix/<topic>`,
  `research/<yyyy-mm>-<topic>`, `chore/<topic>`.
- Conventional commit prefixes: `docs:`, `feat:` (new module), `fix:`,
  `research:`, `chore:`, `ci:`.
- Substantive research changes arrive through pull requests with sources and
  verification status in the description. Automated research never merges
  itself.
- Run `python3 scripts/validate_kb.py` and
  `python3 scripts/build_indexes.py --check` before pushing.

## 11. Writing style

Professional, clear, direct English. Explain the hard thing simply without
losing depth. Use tables for comparisons and headings for navigation. Avoid
motivational filler and corporate jargon. State which items are mandatory
and which are optional good practice.
