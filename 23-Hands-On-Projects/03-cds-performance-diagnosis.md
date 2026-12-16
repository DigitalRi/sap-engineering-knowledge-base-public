---
id: SAP-PROJECT-CDS-PERFORMANCE-DIAGNOSIS-001
title: CDS performance diagnosis
domain: PROJECT
type: project
difficulty: intermediate
priority: P1
prerequisites:
- SAP-HANA-SQL-ANALYSIS-001
- SAP-HANA-CDS-PERF-001
- SAP-CDS-ASSOCIATIONS-001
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
- intermediate
sources:
- SRC-HANA-006
- SRC-HANA-002
- SRC-CDS-003
- SRC-CDS-001
estimated_hours: 10
---

# CDS performance diagnosis

## Goal and scope

Find why an article/site report duplicates inventory and becomes slow after adding supplier and text joins. Work with synthetic data only. Document the system, exact release and deployment model, ABAP language version where applicable, and which actions are not in scope.

## Prerequisites and access

S/4HANA development or QA sandbox with permitted SQL tracing. An offline plan sketch does not prove runtime. Pricing, trial availability and exact entitlements are **unverified**.

## Architecture, data model and objects

Fact rows feed a projection, joins to exact language and effective supplier, then consumer filter. Inventory grain is article/site/date.

Before writing code, capture business keys, transaction boundary, role matrix and rollback plan. Prefer standard functionality and released APIs; record and classify any unsupported dependency before proceeding.

## Implementation steps and fixtures

1. Generate 10k and 200k facts with multiple texts and supplier changes.
2. Capture baseline query results, query counts and representative p50/p95 at both sizes with repeated comparable runs.
3. Constrain language and valid supplier at the right stage, project needed columns and compare plans.
4. Check both roles, currency/unit fields and null matches before interpreting speed.

## Acceptance criteria

- No fact is silently lost or duplicated.
- totals tie by unit.
- report changes in p95 and plan/calls even if thresholds fail.
- authorization tests match baseline intent.

## Troubleshooting and portfolio evidence

Present a before/after trace plus a chart; explain why join cardinality and representative skew mattered. If the first run fails, capture the failing fixture, release and observed result before changing the model. For performance, report the fixture, measurement method and result instead of claiming a universal response time.

## Code and verification

No sample code supplied for this lab. **Illustrative; not executed or activated in an SAP system.** Separate local/mock evidence from checks requiring a compatible SAP tenant/system.

## Practise or review these modules

- [SQL performance analysis for ABAP on SAP HANA](../07-HANA-Performance/02-sql-performance-analysis.md) (SAP-HANA-SQL-ANALYSIS-001)
- [CDS performance - stacking, joins, parameters, calculations and buffering](../07-HANA-Performance/04-cds-performance.md) (SAP-HANA-CDS-PERF-001)
- [CDS associations, compositions and path expressions](../05-CDS/02-associations-and-path-expressions.md) (SAP-CDS-ASSOCIATIONS-001)

## Sources

- [Tools for performance analysis (ABAP Data Models guide, ABAP Cloud documentation)](https://help.sap.com/docs/abap-cloud/abap-data-models/tools-for-performance-analysis) (SRC-HANA-006)
- [Analyzing SQL statements (ABAP Development Tools user guide)](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/analyzing-sql-statements) (SRC-HANA-002)
- [ABAP Keyword Documentation - CDS View Entity, cardinality](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/ABENCDS_CARDINALITY_V2.html) (SRC-CDS-003)
- [ABAP Keyword Documentation (latest) - ABAP CDS chapters](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/index.htm) (SRC-CDS-001)
