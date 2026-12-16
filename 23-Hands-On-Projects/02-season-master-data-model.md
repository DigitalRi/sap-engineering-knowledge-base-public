---
id: SAP-PROJECT-SEASON-MASTER-DATA-MODEL-001
title: Season master data model
domain: PROJECT
type: project
difficulty: foundation
priority: P1
prerequisites:
- SAP-CDS-VIEW-ENTITIES-001
- SAP-CDS-ASSOCIATIONS-001
- SAP-CDS-DCL-001
- SAP-RETAIL-ARTICLE-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- S4HANA_ON_PREMISE
- S4HANA_PRIVATE_CLOUD
- S4HANA_PUBLIC_CLOUD
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: illustrative
last_verified: '2026-12-15'
review_frequency: quarterly
volatility: moderate
tags:
- hands-on
- foundation
sources:
- SRC-CDS-001
- SRC-CDS-002
- SRC-CDS-003
- SRC-RETAIL-016
estimated_hours: 7
---

# Season master data model

## Goal and scope

Provide a deterministic season lookup for a generic article and variants, with language-aware text. Work with synthetic data only. Document the system, exact release and deployment model, ABAP language version where applicable, and which actions are not in scope.

## Prerequisites and access

Compatible ADT sandbox. A spreadsheet mock can test keys, not DCL, activation or client handling. Pricing, trial availability and exact entitlements are **unverified**.

## Architecture, data model and objects

Synthetic season, text and article-season relation→CDS interface→consumer projection; explicit fallback language and authorization boundary.

Before writing code, capture business keys, transaction boundary, role matrix and rollback plan. Prefer standard functionality and released APIs; record and classify any unsupported dependency before proceeding.

## Implementation steps and fixtures

1. Seed two season halves in the current year plus three upcoming halves, duplicate text languages and one missing translation.
2. Freeze the reference date and model season order by year and half
3. do not hardcode business season keys.
4. Specify association cardinalities and a deterministic fallback for missing text.
5. Add a role-scoped view test with two role assignments in the target system.

## Acceptance criteria

- Five rows across a year boundary.
- exactly one row per business key and locale.
- a restricted user never sees an unassigned site.
- missing label follows the agreed fallback.

## Troubleshooting and portfolio evidence

Publish key map and fixture with expected/actual row counts and a negative-role screenshot. If the first run fails, capture the failing fixture, release and observed result before changing the model. For performance, report the fixture, measurement method and result instead of claiming a universal response time.

## Code and verification

No sample code supplied for this lab. **Illustrative; not executed or activated in an SAP system.** Separate local/mock evidence from checks requiring a compatible SAP tenant/system.

## Practise or review these modules

- [CDS view entities and the modern CDS entity family](../05-CDS/01-cds-view-entities.md) (SAP-CDS-VIEW-ENTITIES-001)
- [CDS associations, compositions and path expressions](../05-CDS/02-associations-and-path-expressions.md) (SAP-CDS-ASSOCIATIONS-001)
- [CDS access control (DCL roles and PFCG aspects)](../05-CDS/04-access-control.md) (SAP-CDS-DCL-001)
- [Retail article master data model: generic and variant articles, characteristics, segmentation, seasons, assortments and released APIs](../12-IBP-Retail-Fashion/02-article-master-data-model.md) (SAP-RETAIL-ARTICLE-001)

## Sources

- [ABAP Keyword Documentation (latest) - ABAP CDS chapters](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/index.htm) (SRC-CDS-001)
- [ABAP Keyword Documentation - News for ABAP Release 8.1x (release mapping and CDS news for 8.16)](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/ABENNEWS-81.html) (SRC-CDS-002)
- [ABAP Keyword Documentation - CDS View Entity, cardinality](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/ABENCDS_CARDINALITY_V2.html) (SRC-CDS-003)
- [Creating a Generic Article (SAP Learning, Configuring Master Data in SAP S/4HANA Cloud Private Edition, Retail)](https://learning.sap.com/courses/configuring-master-data-in-sap-s-4hana-cloud-private-edition-retail/creating-a-generic-article-1-1) (SRC-RETAIL-016)
