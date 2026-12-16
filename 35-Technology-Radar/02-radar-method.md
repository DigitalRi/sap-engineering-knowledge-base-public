---
id: SAP-RADAR-METHOD-001
title: "Technology radar method: how entries are placed, labelled, reviewed and retired"
domain: RADAR
type: guide
difficulty: foundation
priority: P1
related_topics:
  - SAP-RADAR-OVERVIEW-001
  - SAP-REL-MATRIX-001
deployment_models: [NOT_APPLICABLE]
clean_core_status: not_applicable
verification_status: expert_judgment
last_verified: 2026-12-15
review_frequency: annual
volatility: stable
estimated_hours: 1
tags: [technology-radar, method, governance, review-process, forecast, evidence]
aliases: [radar process, how the radar works]
sources: [SRC-REL-003, SRC-CC-001, SRC-AI-002]
---

# Technology radar method

This guide explains how the [Technology radar](01-technology-radar.md) (SAP-RADAR-OVERVIEW-001) is built and kept current. It also covers how the radar uses the [Release compatibility matrix](../36-Release-Compatibility/01-release-compatibility-matrix.md) (SAP-REL-MATRIX-001). Anyone changing [`metadata/technology-radar.json`](../metadata/technology-radar.json) should follow it.

## 1. Purpose and audience

The radar answers one question for an ABAP professional: **where should I put my learning and design effort now, and what should I stop investing in?** It is not a product catalogue and not SAP's own positioning. The audience is a developer moving towards architecture roles, so entries include skills and techniques as well as products.

## 2. What an entry is

An entry is one technology, technique or skill with:

| Field | Rule |
| --- | --- |
| `id` | `RADAR-` plus upper-case words joined by hyphens. Never reused after deletion |
| `name` | Current SAP product name where it is a product; a plain description otherwise |
| `quadrant` | One of: Languages and frameworks, Platforms, Tools, Techniques |
| `ring` | One of the seven rings in section 3 |
| `rationale` | One to three sentences: the facts that justify the ring, with SAP facts traceable to `sources` |
| `basis` | What the rationale rests on (section 4) |
| `outlook` | Four short forecasts: 12 months, 3 years, 5 years, 10 years |
| `sources` | Source IDs from `metadata/sources/`; empty only for `independent_analysis` entries built on expert judgment |

The Markdown page and the JSON file carry the same entries. Edit the JSON first, then regenerate or edit the page to match.

## 3. Rings and the test for each

| Ring | Placement test (all must hold) |
| --- | --- |
| Adopt | Generally available in the releases the learner profile works with; SAP recommends it or it is the only supported way; low risk of reversal |
| Implement selectively | Available and useful, but only under conditions (release, scenario, cost) that the rationale names |
| Learn | Expected to matter for the learner's work within about 3 years; study pays off before project demand peaks |
| Evaluate | Available but unproven for the learner's context; needs a pilot with measured outcomes (quality, cost, risk) |
| Monitor | Announced, early, or of uncertain relevance; no investment beyond reading |
| Maintain | Still in productive use and supported, but no new use should start |
| Retire where appropriate | SAP has announced an end date or a successor, or the technique conflicts with clean core; plan removal |

> **Recommended practice:** When an entry could fit two rings, choose the more cautious ring and say why in the rationale. Moving up later is cheap; a premature Adopt costs projects money.

### 3.1 Release availability check

Before an entry goes to Adopt or Implement selectively, check its availability in the release compatibility matrix. If the matrix says "No" or "Unverified" for the releases most readers use (S/4HANA 2023 and 2025), the entry cannot be Adopt. Planned features on the SAP ABAP roadmap (SRC-REL-003) go to Monitor until they ship in at least one column.

## 4. Basis labels

| Basis | Use when | Example |
| --- | --- | --- |
| `sap_official` | The rationale's key facts come from SAP primary sources (help portal, release posts, guides, roadmap, SAP news) | ABAP Cloud recommended for new extensions (SRC-CC-001) |
| `independent_analysis` | The rationale rests on analyst coverage, community material or this KB's expert judgment | Value of functional process knowledge |
| `forecast` | The entry exists mainly because of expected future developments with no shipped product yet | Reserved; no current entry uses it |
| `mixed` | SAP facts plus material independent judgment | Classic ABAP: SAP recommends ABAP Cloud (fact) but demand for classic remains high (judgment) |

The basis describes the evidence, not the ring. The ring is always this knowledge base's judgment. An `sap_official` basis means "the facts are SAP's", never "SAP placed it here".

## 5. Outlooks

- Every outlook cell is a forecast and the page says so in a **Forecast:** callout above the outlook table.
- A cell may repeat a dated SAP announcement (for example an end of maintenance date). The consequence drawn from it is still a forecast.
- Use "Uncertain." when there is no reasonable basis for a forecast. An honest blank is better than a guess.
- 10-year cells describe a scenario. Do not use them for planning without a fresh review.

## 6. Evidence thresholds

| Change | Minimum evidence |
| --- | --- |
| New entry | One source or a written expert judgment in the rationale |
| Move to Adopt | SAP primary source for availability and recommendation, plus matrix check (section 3.1) |
| Move to Retire where appropriate | SAP end-of-maintenance date, named successor, or conflict with SAP's clean core guidance (SRC-CC-001) |
| Move from Evaluate to Implement selectively | Documented pilot outcome or several independent experience reports |
| Commercial or licensing statements | SAP FAQ or contract documentation only, for example the AI Unit model (SRC-AI-002); never inferred |

Statements about job market demand need a market data source. Without one, write them as expert judgment and list them under "Unverified" in the radar's verification section.

## 7. Review process

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A[Quarterly trigger: new Public Edition or ABAP environment release, SAP event, or 3 months passed] --> B[Read SAP release posts and the SAP ABAP roadmap]
    B --> C[Update release compatibility matrix first]
    C --> D[For each radar entry: do the facts in the rationale still hold?]
    D -->|Yes| E[Keep ring; refresh outlook if needed]
    D -->|No| F[Apply placement tests and evidence thresholds]
    F --> G[Change ring, rationale, basis, sources]
    E --> H[Look for new candidates: new products, renamed products, new techniques]
    G --> H
    H --> I[Update JSON, then Markdown page]
    I --> J[Add a review history row with date and changes]
    J --> K[Run build_indexes.py and validate_kb.py]
```

Steps in words:

1. **Trigger.** Review each quarter, aligned with the ABAP environment and Public Edition releases, and after major SAP events.
2. **Matrix first.** The radar depends on release availability, so update [the matrix](../36-Release-Compatibility/01-release-compatibility-matrix.md) before the radar.
3. **Entry check.** For each entry, re-read the cited sources. If a fact changed (rename, new date, GA reached), apply the tests in sections 3 and 6.
4. **Candidates.** Add entries for new SAP products or techniques the learner is likely to meet within 3 years. Fold or remove entries that no longer help a decision.
5. **Record.** Update JSON and Markdown, add a review history row, update `last_reviewed` and `last_verified`.
6. **Validate.** Run `python3 scripts/build_indexes.py && python3 scripts/validate_kb.py` from the repository root.

## 8. Renames and retirements of entries

- **Product renamed:** keep the `id`, change `name`, mention the former name in the name or rationale (example: the ABAP environment entry after the 2026 rename).
- **Entry no longer relevant:** move to Retire where appropriate first if users may still rely on it; delete only after one review cycle. Note the deletion in the review history. Do not reuse the ID.
- **Entry split or merged:** create new IDs, explain the mapping in the review history.

## 9. Common mistakes

| Mistake | Why it matters | Instead |
| --- | --- | --- |
| Copying SAP marketing priority into the ring | SAP promotes products for commercial reasons | Apply the placement tests; record SAP's statement as a fact in the rationale |
| Putting planned features in Learn or Adopt | Readers design on features their system lacks | Monitor until shipped; check the matrix |
| Unlabelled forecasts | Readers cannot tell fact from guess | Forecast callout and outlook table only |
| Rings without dates | Radars age fast | Always update `last_reviewed` and the review history |

## 10. Verification

| Item | Status |
| --- | --- |
| Verification status | Expert judgment (method) |
| Last verified | 2026-12-15 |
| Review frequency | Annual, or when the radar schema changes |
