---
id: SAP-CC-CHEATSHEET-001
title: Clean core cheat sheet
domain: CC
type: reference
difficulty: intermediate
priority: P0
prerequisites: []
related_topics:
  - SAP-CC-LEVELS-001
  - SAP-CC-ATC-001
  - SAP-CC-DECISIONS-001
  - SAP-CC-WRAPPER-001
  - SAP-CC-BROWNFIELD-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
  - ECC
minimum_release: "Level concept: all supported S/4HANA releases; ATC variant per row below"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
tags: [clean-core, cheat-sheet, levels, atc, release-contracts, quick-reference]
aliases: [clean core one-pager, clean core quick reference]
sources: [SRC-CC-001, SRC-CC-002, SRC-CC-003, SRC-CC-006, SRC-CC-007, SRC-CC-008, SRC-CC-013, SRC-CC-014, SRC-CC-016, SRC-CC-017, SRC-CC-024]
---

# Clean core cheat sheet

One-page summary. Details and sources in the linked documents. Verify volatile facts (variants, Notes, releases) before use.

## Levels (SRC-CC-001)

| Level | Name | Typical content | Upgrade risk |
| --- | --- | --- | --- |
| **A** | Extend with SAP Build | ABAP Cloud with released APIs, key user extensibility, side-by-side on BTP | None expected |
| **B** | Leverage classic APIs | Classic ABAP using classic APIs nominated by SAP (BAPIs, classic BAdIs, ALV and so on) | Low |
| **C** | Access internal objects | Reads of SAP tables, internal function modules and classes not classified as API | Medium, mitigated by changelog |
| **D** | Not recommended | Modifications, implicit and explicit enhancements, writes to SAP tables, "no API" objects | High |

An object's level is the level of its **weakest** dependency. Levels A and B are clean; C is conditionally clean; D is not clean.

## Cloudification Repository state to level (SRC-CC-003)

| State | Level |
| --- | --- |
| Released | A |
| Deprecated | A, switch to successor |
| Classic API | B |
| Not classified / not to be released | C |
| No API | D |

## ATC checks and severities (SRC-CC-002)

| Check | What it finds |
| --- | --- |
| Usage of APIs | Released: no finding; classic API: info; internal: warning; no API: error. SAP table read: warning; write: error |
| Allowed SAP enhancement technologies | Implicit/explicit enhancements and other disallowed techniques |
| Search for customer modifications | Modifications of SAP objects |
| Critical statements | Statements such as native SQL or system calls |

| Variant | Where |
| --- | --- |
| `ABAP_CLEAN_CORE_DEVELOPMENT` | SAP BTP ABAP environment; S/4HANA 2025 FPS01 and later |
| Copy of `ABAP_CLOUD_DEVELOPMENT_DEFAULT` plus the four checks | S/4HANA 2023 and 2025 before FPS01 |
| `ABAP_CLEAN_CORE_READINESS` | Remote checks of ECC and S/4HANA below 2023 via ATC on SAP BTP (SRC-CC-008) |

Governance basics: baseline for legacy findings; blocking mode for Priority 1 and 2 in development; exemptions with reason and expiry; changelog upload before upgrades (SRC-CC-006); KPIs Clean Core Share and Technical Debt Score in the RISE with SAP Methodology dashboard (SRC-CC-007). Variant details are volatile; see [ATC governance](02-atc-clean-core-governance.md).

## Release contracts (SRC-CC-013)

| Contract | Use |
| --- | --- |
| C0 | Extend (stable extension points) |
| C1 | Use system-internally (including in ABAP Cloud) |
| C2 | Use as remote API |
| C3 | Manage configuration content |
| C4 | Use in ABAP-managed database procedures |

## ABAP language versions (SRC-CC-014)

| Version | Typical use |
| --- | --- |
| Standard ABAP | Classic code; can reach Level B, C or D |
| ABAP for Cloud Development | Level A developer extensibility; released APIs only |
| ABAP for Key Users | Key user extensibility logic |

ABAP Cloud development on-premise and in private cloud needs S/4HANA 2022 or later.

## Quick decision path

1. Can **standard** or configuration do it? Use it.
2. Key user extensibility enough? Level A.
3. Released API or extension point available? ABAP Cloud, Level A.
4. Decoupled lifecycle or non-ABAP skills? Side-by-side on BTP, Level A.
5. Classic API available? Level B, preferably behind an interface.
6. Only internal objects? Narrow **wrapper** (Level C), released for cloud use, exemption with retirement trigger, request a released API.
7. Only modification or implicit enhancement? Level D: escalate, document, plan removal.

Full trees: [decision trees](03-clean-core-decision-trees.md).

## Wrapper rule (SRC-CC-024)

- Interface plus factory released for use in cloud development; implementation class not released.
- Wrapper lives in a Standard ABAP package; consumers in ABAP Cloud packages.
- Keep it narrow, testable and replaceable; record the retirement trigger.
- Details: [wrapper pattern](04-wrapper-pattern.md).

## Brownfield in five lines

1. Measure usage; delete unused code.
2. Run remote clean core ATC; compute weakest-link level per object.
3. Prioritise Level D in critical, frequently changed processes.
4. Baseline and block new debt.
5. Track in a technical debt register; accept B for stable classic code.

Details: [brownfield remediation](05-clean-core-brownfield-remediation.md).

## Key SAP Notes (access restricted, cited by SAP-authored sources)

| Note | Topic (as described by the citing source) |
| --- | --- |
| 3565942 | Clean core checks for S/4HANA 2023 |
| 3627152 | Updates and Note Analyzer files for clean core checks |

These Notes require an SAP for Me login; titles above paraphrase the citing source and may differ from the Note title. Further Notes are listed in [ATC governance](02-atc-clean-core-governance.md).

## Interview one-liners

- "Clean core is about upgrade-safe extensions, not about having no custom code."
- "Level B is clean; I rebuild in ABAP Cloud where the code changes often or the business benefits."
- "Weakest link decides the level of an object."
- "Wrappers make a gap explicit and temporary; they do not make internal access stable."

## Related

- [Clean Core Levels A to D](01-clean-core-levels.md) (SAP-CC-LEVELS-001)
- [ATC clean core governance](02-atc-clean-core-governance.md) (SAP-CC-ATC-001)
- [Clean core decision trees](03-clean-core-decision-trees.md) (SAP-CC-DECISIONS-001)
- [Wrapper pattern](04-wrapper-pattern.md) (SAP-CC-WRAPPER-001)
- [Clean core brownfield remediation](05-clean-core-brownfield-remediation.md) (SAP-CC-BROWNFIELD-001)
