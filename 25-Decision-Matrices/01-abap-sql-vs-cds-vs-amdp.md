---
id: SAP-DM-ABAP-SQL-VS-CDS-VS-AMDP-001
title: ABAP SQL vs CDS vs AMDP
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-ABAP-SQL-001
- SAP-CDS-VIEW-ENTITIES-001
- SAP-HANA-AMDP-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- S4HANA_ON_PREMISE
- S4HANA_PRIVATE_CLOUD
- S4HANA_PUBLIC_CLOUD
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-15'
review_frequency: quarterly
volatility: moderate
tags:
- decision-matrix
- abap-sql-cds-amdp
sources:
- SRC-ABAP-002
- SRC-ABAP-009
- SRC-CDS-001
- SRC-CDS-002
- SRC-CDS-020
---

# ABAP SQL vs CDS vs AMDP

## Scenario and assumptions

> **Assumption:** A purchasing report needs monthly item totals over two million synthetic rows and a drilldown reused by a second app. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Matching totals by currency and company code; equivalent authorization filtering on every consumption path. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| ABAP SQL | best for one ABAP caller with a simple set-based aggregate | no reusable model contract | 3 / 2 / 3 / 3 | 2.70 |
| CDS view entity | reusable semantics and declarative model for both consumers | verify grain, DCL and plan at the exposed entity | 3 / 3 / 2 / 3 | 2.80 |
| AMDP | HANA-specific operations when a measured SQL bottleneck remains | extra lifecycle, portability and authorization review | 2 / 3 / 1 / 1 | 1.95 |

## Decision and reversal condition

> **Recommendation:** Start with CDS for reuse; if only the first report survives, re-score ABAP SQL. Specialized SQLScript needs a demonstrated gap, not simply a high row count.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Compare SQL executions, transferred rows, peak memory and p95 at typical and peak volumes. Confirm ABAP language version and permitted SQLScript objects.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [Modern ABAP SQL - expressions, joins, CTEs, window functions and performance](../02-Modern-ABAP/02-abap-sql.md) (SAP-ABAP-SQL-001)
- [CDS view entities and the modern CDS entity family](../05-CDS/01-cds-view-entities.md) (SAP-CDS-VIEW-ENTITIES-001)
- [ABAP Managed Database Procedures (AMDP)](../07-HANA-Performance/03-amdp.md) (SAP-HANA-AMDP-001)

## Sources

- [ABAP cheat sheet: ABAP SQL (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/03_ABAP_SQL.md) (SRC-ABAP-002)
- [ABAP cheat sheet: ABAP Performance Notes (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/32_Performance_Notes.md) (SRC-ABAP-009)
- [ABAP Keyword Documentation (latest) - ABAP CDS chapters](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/index.htm) (SRC-CDS-001)
- [ABAP Keyword Documentation - News for ABAP Release 8.1x (release mapping and CDS news for 8.16)](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/ABENNEWS-81.html) (SRC-CDS-002)
- [ABAP cheat sheet: AMDP (12_AMDP.md)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/12_AMDP.md) (SRC-CDS-020)
