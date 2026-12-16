---
id: SAP-PROJECT-CDC-EXTRACTION-RECONCILIATION-001
title: CDC extraction reconciliation
domain: PROJECT
type: project
difficulty: advanced
priority: P1
prerequisites:
- SAP-CDS-CDC-001
- SAP-DATA-REPLICATION-001
- SAP-CDS-ASSOCIATIONS-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- ECC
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
- advanced
sources:
- SRC-CDS-008
- SRC-DATA-006
- SRC-CDS-001
- SRC-CDS-003
estimated_hours: 13
---

# CDC extraction reconciliation

## Goal and scope

Build an extraction proof comparing full and change-based updates for synthetic purchasing item data. Work with synthetic data only. Document the system, exact release and deployment model, ABAP language version where applicable, and which actions are not in scope.

## Prerequisites and access

Compatible S/4 source and extraction subscriber needed to validate actual deltas. Offline CSV fixtures can prove reconciliation only. Pricing, trial availability and exact entitlements are **unverified**.

## Architecture, data model and objects

Root extraction entity keyed by document/item→subscriber→staging ledger→consumer; load ID, source key, operation and applied version.

Before writing code, capture business keys, transaction boundary, role matrix and rollback plan. Prefer standard functionality and released APIs; record and classify any unsupported dependency before proceeding.

## Implementation steps and fixtures

1. Baseline full load containing 100 items and capture source and target counts.
2. Identify which table changes affect the grain and select a supported delta/mapping with the subscriber.
3. Exercise insert, quantity update, text-only change, hard delete and logical deletion.
4. Stop subscriber for two cycles, re-run/reinitialize and reconcile keys plus totals.

## Acceptance criteria

- Expected insert/update/delete behavior is verified individually.
- unsupported joins cannot be shipped as CDC.
- repeated load leaves exact target state.
- recover after checkpoint reset.

## Troubleshooting and portfolio evidence

Demo a failure and reinitialization; report timing, duplicate and missing-key counts rather than assuming reliability. If the first run fails, capture the failing fixture, release and observed result before changing the model. For performance, report the fixture, measurement method and result instead of claiming a universal response time.

## Code and verification

No new extraction code; verify object and annotation names in the target. **Illustrative; not executed or activated in an SAP system.** Separate local/mock evidence from checks requiring a compatible SAP tenant/system.

## Practise or review these modules

- [CDS-based extraction, ODP and change data capture (CDC)](../05-CDS/06-cds-extraction-and-cdc.md) (SAP-CDS-CDC-001)
- [Extraction and replication from SAP: ODP, CDS extraction and CDC, SLT, Datasphere replication flows, data products and APIs - decision matrix](../11-Data-Analytics/05-extraction-and-replication-decision-matrix.md) (SAP-DATA-REPLICATION-001)
- [CDS associations, compositions and path expressions](../05-CDS/02-associations-and-path-expressions.md) (SAP-CDS-ASSOCIATIONS-001)

## Sources

- [Analytics Annotations (ABAP Platform, CDS annotation reference)](https://help.sap.com/docs/ABAP_PLATFORM_NEW/cc0c305d2fab47bd808adcad3ca7ee9d/c2dd92fb83784c4a87e16e66abeeacbd.html) (SRC-CDS-008)
- [Working with Replication Flows (SAP Learning, Exploring SAP Datasphere)](https://learning.sap.com/courses/exploring-sap-datasphere-1/working-with-replication-flows_f38ca7cf-56b7-43a0-a8ae-62da2e0613b2) (SRC-DATA-006)
- [ABAP Keyword Documentation (latest) - ABAP CDS chapters](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/index.htm) (SRC-CDS-001)
- [ABAP Keyword Documentation - CDS View Entity, cardinality](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/ABENCDS_CARDINALITY_V2.html) (SRC-CDS-003)
